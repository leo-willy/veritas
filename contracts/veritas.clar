;; Title: Veritas Digital Asset Exchange

;; Summary
;; Veritas is a next-generation digital asset marketplace that revolutionizes NFT ownership
;; through advanced fractional ownership mechanics and yield-generating staking protocols.
;; Built for the modern collector and institutional investor alike.

;; Description
;; The Veritas ecosystem transforms traditional NFT ownership by introducing sophisticated
;; financial instruments including fractional shares, collateral-backed minting, and 
;; automated yield generation. Users can mint premium digital assets with collateral backing,
;; trade ownership percentages seamlessly, and earn passive income through our innovative
;; staking mechanism. The platform features dynamic pricing, protocol-level fee optimization,
;; and enterprise-grade security measures designed for high-value digital asset transactions.

;; CORE CONSTANTS & ERROR HANDLING

(define-constant contract-owner tx-sender)

;; Error constants for comprehensive error handling
(define-constant err-owner-only (err u100))
(define-constant err-not-token-owner (err u101))
(define-constant err-insufficient-balance (err u102))
(define-constant err-invalid-token (err u103))
(define-constant err-listing-not-found (err u104))
(define-constant err-invalid-price (err u105))
(define-constant err-insufficient-collateral (err u106))
(define-constant err-already-staked (err u107))
(define-constant err-not-staked (err u108))
(define-constant err-invalid-percentage (err u109))
(define-constant err-invalid-uri (err u110))
(define-constant err-invalid-recipient (err u111))
(define-constant err-overflow (err u112))

;; PROTOCOL CONFIGURATION VARIABLES

(define-data-var min-collateral-ratio uint u150) ;; 150% minimum collateral backing requirement
(define-data-var protocol-fee uint u25) ;; 2.5% platform fee (basis points)
(define-data-var total-staked uint u0) ;; Global staking counter
(define-data-var yield-rate uint u50) ;; 5% annual yield rate (basis points)
(define-data-var total-supply uint u0) ;; Total minted tokens tracker

;; CORE DATA STRUCTURES

;; Primary token registry with comprehensive metadata
(define-map tokens
  { token-id: uint }
  {
    owner: principal,
    uri: (string-ascii 256),
    collateral: uint,
    is-staked: bool,
    stake-timestamp: uint,
    fractional-shares: uint,
  }
)

;; Active marketplace listings with pricing data
(define-map token-listings
  { token-id: uint }
  {
    price: uint,
    seller: principal,
    active: bool,
  }
)

;; Fractional ownership distribution tracking
(define-map fractional-ownership
  {
    token-id: uint,
    owner: principal,
  }
  { shares: uint }
)

;; Yield accumulation and distribution ledger
(define-map staking-rewards
  { token-id: uint }
  {
    accumulated-yield: uint,
    last-claim: uint,
  }
)

;; UTILITY & VALIDATION FUNCTIONS

;; Validates URI format and length constraints
(define-private (validate-uri (uri (string-ascii 256)))
  (let ((uri-len (len uri)))
    (and
      (> uri-len u0)
      (<= uri-len u256)
    )
  )
)

;; Prevents transfers to contract address (security measure)
(define-private (validate-recipient (recipient principal))
  (not (is-eq recipient (as-contract tx-sender)))
)

;; Safe arithmetic operation with overflow protection
(define-private (safe-add
    (a uint)
    (b uint)
  )
  (let ((sum (+ a b)))
    (asserts! (>= sum a) err-overflow)
    (ok sum)
  )
)

;; NFT CORE FUNCTIONALITY

;; Mints new digital asset with collateral backing
(define-public (mint-nft
    (uri (string-ascii 256))
    (collateral uint)
  )
  (let (
      (token-id (+ (var-get total-supply) u1))
      (collateral-requirement (/ (* (var-get min-collateral-ratio) collateral) u100))
    )
    (asserts! (validate-uri uri) err-invalid-uri)
    (asserts! (>= (stx-get-balance tx-sender) collateral-requirement)
      err-insufficient-collateral
    )

    ;; Lock collateral in contract
    (try! (stx-transfer? collateral-requirement tx-sender (as-contract tx-sender)))

    ;; Register new token
    (map-set tokens { token-id: token-id } {
      owner: tx-sender,
      uri: uri,
      collateral: collateral,
      is-staked: false,
      stake-timestamp: u0,
      fractional-shares: u0,
    })

    (var-set total-supply token-id)
    (ok token-id)
  )
)

;; Transfers complete ownership of digital asset
(define-public (transfer-nft
    (token-id uint)
    (recipient principal)
  )
  (let ((token (unwrap! (get-token-info token-id) err-invalid-token)))
    (asserts! (validate-recipient recipient) err-invalid-recipient)
    (asserts! (is-eq tx-sender (get owner token)) err-not-token-owner)
    (asserts! (not (get is-staked token)) err-already-staked)

    ;; Update ownership record
    (map-set tokens { token-id: token-id } (merge token { owner: recipient }))
    (ok true)
  )
)

;; MARKETPLACE OPERATIONS

;; Creates active marketplace listing for digital asset
(define-public (list-nft
    (token-id uint)
    (price uint)
  )
  (let ((token (unwrap! (get-token-info token-id) err-invalid-token)))
    (asserts! (> price u0) err-invalid-price)
    (asserts! (is-eq tx-sender (get owner token)) err-not-token-owner)
    (asserts! (not (get is-staked token)) err-already-staked)

    ;; Create marketplace listing
    (map-set token-listings { token-id: token-id } {
      price: price,
      seller: tx-sender,
      active: true,
    })
    (ok true)
  )
)

;; Executes purchase transaction with automatic fee distribution
(define-public (purchase-nft (token-id uint))
  (let (
      (listing (unwrap! (get-listing token-id) err-listing-not-found))
      (price (get price listing))
      (seller (get seller listing))
      (fee (/ (* price (var-get protocol-fee)) u1000))
    )
    (asserts! (get active listing) err-listing-not-found)

    ;; Execute payment transfers
    (try! (stx-transfer? price tx-sender seller))
    (try! (stx-transfer? fee tx-sender (as-contract tx-sender)))

    ;; Transfer asset ownership
    (try! (transfer-nft token-id tx-sender))

    ;; Deactivate listing
    (map-set token-listings { token-id: token-id } {
      price: u0,
      seller: seller,
      active: false,
    })
    (ok true)
  )
)

;; FRACTIONAL OWNERSHIP SYSTEM

;; Transfers fractional ownership shares between users
(define-public (transfer-shares
    (token-id uint)
    (recipient principal)
    (share-amount uint)
  )
  (let (
      (sender-shares (unwrap! (get-fractional-shares token-id tx-sender)
        err-insufficient-balance
      ))
      (current-recipient-shares (default-to { shares: u0 } (get-fractional-shares token-id recipient)))
      (recipient-new-shares (unwrap! (safe-add (get shares current-recipient-shares) share-amount)
        err-overflow
      ))
    )
    (asserts! (validate-recipient recipient) err-invalid-recipient)
    (asserts! (>= (get shares sender-shares) share-amount)
      err-insufficient-balance
    )

    ;; Update sender's share allocation
    (map-set fractional-ownership {
      token-id: token-id,
      owner: tx-sender,
    } { shares: (- (get shares sender-shares) share-amount) }
    )

    ;; Update recipient's share allocation
    (map-set fractional-ownership {
      token-id: token-id,
      owner: recipient,
    } { shares: recipient-new-shares }
    )
    (ok true)
  )
)

;; YIELD-GENERATING STAKING PROTOCOL

;; Activates staking for yield generation on digital asset
(define-public (stake-nft (token-id uint))
  (let ((token (unwrap! (get-token-info token-id) err-invalid-token)))
    (asserts! (is-eq tx-sender (get owner token)) err-not-token-owner)
    (asserts! (not (get is-staked token)) err-already-staked)

    ;; Initialize staking state
    (map-set tokens { token-id: token-id }
      (merge token {
        is-staked: true,
        stake-timestamp: stacks-block-height,
      })
    )

    ;; Initialize reward tracking
    (map-set staking-rewards { token-id: token-id } {
      accumulated-yield: u0,
      last-claim: stacks-block-height,
    })

    (var-set total-staked (+ (var-get total-staked) u1))
    (ok true)
  )
)

;; Deactivates staking and finalizes reward distribution
(define-public (unstake-nft (token-id uint))
  (let (
      (token (unwrap! (get-token-info token-id) err-invalid-token))
      (rewards (unwrap! (get-staking-rewards token-id) err-not-staked))
    )
    (asserts! (is-eq tx-sender (get owner token)) err-not-token-owner)
    (asserts! (get is-staked token) err-not-staked)

    ;; Process final reward claim
    (try! (claim-staking-rewards token-id))

    ;; Reset staking state
    (map-set tokens { token-id: token-id }
      (merge token {
        is-staked: false,
        stake-timestamp: u0,
      })
    )

    (var-set total-staked (- (var-get total-staked) u1))
    (ok true)
  )
)

;; DATA QUERY INTERFACE

;; Retrieves comprehensive token metadata and status
(define-read-only (get-token-info (token-id uint))
  (map-get? tokens { token-id: token-id })
)

;; Fetches active marketplace listing information
(define-read-only (get-listing (token-id uint))
  (map-get? token-listings { token-id: token-id })
)

;; Returns fractional ownership data for specific token-owner pair
(define-read-only (get-fractional-shares
    (token-id uint)
    (owner principal)
  )
  (map-get? fractional-ownership {
    token-id: token-id,
    owner: owner,
  })
)

;; Accesses current staking reward status
(define-read-only (get-staking-rewards (token-id uint))
  (map-get? staking-rewards { token-id: token-id })
)

;; YIELD CALCULATION ENGINE

;; Calculates total accumulated rewards for staked asset
(define-read-only (calculate-rewards (token-id uint))
  (let (
      (token (unwrap! (get-token-info token-id) err-invalid-token))
      (rewards (unwrap! (get-staking-rewards token-id) err-not-staked))
      (blocks-staked (- stacks-block-height (get stake-timestamp token)))
      (yield-per-block (/ (var-get yield-rate) u52560)) ;; Annual rate conversion
      (new-rewards (* blocks-staked yield-per-block))
    )
    (ok (+ (get accumulated-yield rewards) new-rewards))
  )
)

;; REWARD DISTRIBUTION MECHANISM

;; Processes and distributes accumulated staking rewards
(define-private (claim-staking-rewards (token-id uint))
  (let (
      (rewards (unwrap! (calculate-rewards token-id) err-not-staked))
      (token (unwrap! (get-token-info token-id) err-invalid-token))
    )
    (asserts! (get is-staked token) err-not-staked)

    ;; Reset reward accumulator
    (map-set staking-rewards { token-id: token-id } {
      accumulated-yield: u0,
      last-claim: stacks-block-height,
    })

    ;; Distribute rewards to token owner
    (as-contract (stx-transfer? rewards (as-contract tx-sender) (get owner token)))
  )
)
