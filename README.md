# Veritas Digital Asset Exchange

[![Stacks](https://img.shields.io/badge/Stacks-Clarity-blue)](https://stacks.org)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Tests](https://img.shields.io/badge/Tests-Vitest-yellow)](https://vitest.dev)

## Overview

Veritas is a next-generation digital asset marketplace that revolutionizes NFT ownership through advanced fractional ownership mechanics and yield-generating staking protocols. Built for the modern collector and institutional investor alike, Veritas transforms traditional NFT ownership by introducing sophisticated financial instruments.

## Key Features

### 🎯 **Core Functionality**

- **Collateral-Backed Minting**: Mint premium digital assets with STX collateral backing
- **Secure Marketplace**: Trade digital assets with automated fee distribution
- **Complete Ownership Transfer**: Full NFT ownership transfer with validation

### 💎 **Advanced Features**

- **Fractional Ownership**: Trade ownership percentages seamlessly
- **Yield-Generating Staking**: Earn passive income through innovative staking mechanism
- **Dynamic Pricing**: Protocol-level fee optimization
- **Enterprise Security**: Security measures designed for high-value digital asset transactions

### 📊 **Financial Instruments**

- Minimum 150% collateral backing requirement
- 2.5% platform fee structure
- 5% annual yield rate on staked assets
- Overflow protection and safe arithmetic operations

## Smart Contract Architecture

### Data Structures

- **Token Registry**: Comprehensive metadata with ownership, collateral, and staking status
- **Marketplace Listings**: Active listings with pricing and seller information
- **Fractional Ownership**: Distribution tracking for shared ownership
- **Staking Rewards**: Yield accumulation and distribution ledger

### Security Features

- Input validation for URIs and recipients
- Overflow protection on arithmetic operations
- Owner-only functions with comprehensive error handling
- Collateral backing requirements for asset minting

## Installation & Setup

### Prerequisites

- [Clarinet](https://docs.hiro.so/stacks/clarinet) v2.0+
- [Node.js](https://nodejs.org/) v18+
- [Stacks CLI](https://docs.hiro.so/stacks/stacks-cli)

### Quick Start

1. **Clone the repository**

   ```bash
   git clone https://github.com/leo-willy/veritas.git
   cd veritas
   ```

2. **Install dependencies**

   ```bash
   npm install
   ```

3. **Check contract syntax**

   ```bash
   clarinet check
   ```

4. **Run tests**

   ```bash
   npm test
   ```

5. **Start development environment**

   ```bash
   clarinet console
   ```

## Usage Examples

### Minting an Asset

```clarity
;; Mint a new digital asset with collateral
(contract-call? .veritas mint-nft 
  "https://example.com/metadata.json" 
  u1000000) ;; 1 STX collateral
```

### Creating a Marketplace Listing

```clarity
;; List an asset for sale
(contract-call? .veritas list-nft 
  u1          ;; token-id
  u5000000)   ;; 5 STX price
```

### Staking for Yield

```clarity
;; Stake an asset to earn yield
(contract-call? .veritas stake-nft u1)

;; Check accumulated rewards
(contract-call? .veritas calculate-rewards u1)
```

### Fractional Ownership Transfer

```clarity
;; Transfer 25% ownership shares
(contract-call? .veritas transfer-shares 
  u1                    ;; token-id
  'SP2EXAMPLE...        ;; recipient
  u25)                  ;; 25% shares
```

## Testing

The project uses Vitest with Clarinet SDK for comprehensive testing.

### Run Test Suite

```bash
# Run all tests
npm test

# Run tests with coverage and costs
npm run test:report

# Watch mode for development
npm run test:watch
```

### Test Structure

```text
tests/
├── veritas.test.ts     # Main contract tests
└── helpers/            # Test utilities (if needed)
```

## Contract Functions

### Public Functions

| Function | Description | Parameters |
|----------|-------------|------------|
| `mint-nft` | Create new digital asset with collateral | `uri`, `collateral` |
| `transfer-nft` | Transfer complete ownership | `token-id`, `recipient` |
| `list-nft` | Create marketplace listing | `token-id`, `price` |
| `purchase-nft` | Buy listed asset | `token-id` |
| `transfer-shares` | Transfer fractional ownership | `token-id`, `recipient`, `shares` |
| `stake-nft` | Activate yield generation | `token-id` |
| `unstake-nft` | Deactivate staking | `token-id` |

### Read-Only Functions

| Function | Description | Returns |
|----------|-------------|---------|
| `get-token-info` | Token metadata and status | Token details |
| `get-listing` | Marketplace listing info | Listing data |
| `get-fractional-shares` | Ownership share data | Share amount |
| `get-staking-rewards` | Current reward status | Reward info |
| `calculate-rewards` | Accumulated staking rewards | Reward amount |

## Error Codes

| Code | Error | Description |
|------|-------|-------------|
| 100 | `err-owner-only` | Function restricted to contract owner |
| 101 | `err-not-token-owner` | Caller doesn't own the token |
| 102 | `err-insufficient-balance` | Insufficient funds/shares |
| 103 | `err-invalid-token` | Token doesn't exist |
| 104 | `err-listing-not-found` | No active listing found |
| 105 | `err-invalid-price` | Price must be greater than 0 |
| 106 | `err-insufficient-collateral` | Below minimum collateral requirement |
| 107 | `err-already-staked` | Token is already staked |
| 108 | `err-not-staked` | Token is not currently staked |
| 109 | `err-invalid-percentage` | Invalid ownership percentage |
| 110 | `err-invalid-uri` | Invalid metadata URI |
| 111 | `err-invalid-recipient` | Cannot transfer to contract |
| 112 | `err-overflow` | Arithmetic overflow detected |

## Configuration Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `min-collateral-ratio` | 150% | Minimum collateral backing |
| `protocol-fee` | 2.5% | Platform transaction fee |
| `yield-rate` | 5% | Annual staking yield rate |

## Deployment

### Testnet Deployment

```bash
# Deploy to testnet
clarinet deployments generate --testnet

# Apply deployment
clarinet deployments apply --testnet
```

### Mainnet Deployment

```bash
# Generate mainnet deployment plan
clarinet deployments generate --mainnet

# Review and apply
clarinet deployments apply --mainnet
```

## Security Considerations

- **Collateral Requirements**: All minted assets require 150% STX collateral backing
- **Input Validation**: Comprehensive validation on all user inputs
- **Overflow Protection**: Safe arithmetic operations throughout
- **Access Controls**: Owner-only functions with proper authorization
- **Transfer Restrictions**: Prevents transfers to contract address

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Development Guidelines

- Follow Clarity best practices
- Add comprehensive tests for new features
- Update documentation for API changes
- Ensure all tests pass before submitting PR

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support & Community

- **Documentation**: [Stacks Documentation](https://docs.stacks.co)
- **Discord**: [Stacks Discord](https://discord.gg/stacks)

## Roadmap

- [ ] Advanced yield farming mechanisms
- [ ] Cross-chain asset bridging
- [ ] Governance token implementation
- [ ] Advanced analytics dashboard
- [ ] Mobile SDK development
