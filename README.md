# NanoSynth

A decentralized synthetic asset protocol for minting nanotech exposure tokens backed by oracle-fed materials innovation indices and advanced manufacturing data feeds on the Stacks blockchain.

## Overview

NanoSynth enables users to gain synthetic exposure to nanotechnology sector performance through collateralized tokens. The protocol tracks real-world nanotech innovation through two oracle-fed indices: materials innovation and advanced manufacturing metrics. Users deposit STX as collateral to mint NSYN tokens, creating a trustless bridge between blockchain assets and nanotech sector performance.

## Features

- **Collateralized Synthetic Tokens**: Mint NSYN tokens by depositing STX collateral with a minimum 150% collateralization ratio
- **Dual Oracle System**: Combines materials innovation index and advanced manufacturing index for comprehensive nanotech exposure
- **SIP-010 Compliance**: Fully compliant fungible token standard enabling seamless integration with Stacks ecosystem
- **Position Management**: Track and manage individual collateral positions with real-time health monitoring
- **Decentralized Oracle Network**: Multi-oracle support with authorization controls for reliable data feeds
- **Safety Mechanisms**: Protocol pause functionality, staleness checks, and collateralization ratio enforcement
- **Burn and Redeem**: Burn synthetic tokens to reclaim proportional collateral at any time

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Token Standard**: SIP-010 Fungible Token
- **Token Symbol**: NSYN
- **Token Name**: NanoSynth Token
- **Decimals**: 6
- **Minimum Collateral Ratio**: 150%
- **Oracle Data Freshness**: 144 blocks (~24 hours)
- **Index Precision**: Base 1,000,000

## Architecture

### Core Components

1. **Fungible Token**: SIP-010 compliant NSYN token representing synthetic nanotech exposure
2. **Collateral System**: STX-backed positions tracked per user with overcollateralization requirements
3. **Oracle Infrastructure**: Dual-index system averaging materials innovation and manufacturing data
4. **Position Tracking**: Mapping of user addresses to collateral amounts, minted tokens, and update timestamps

### Index Calculation

The protocol uses a combined index calculated as the average of:
- **Materials Innovation Index**: Tracks advancements in nanomaterials, composites, and material science
- **Advanced Manufacturing Index**: Monitors nanotech manufacturing capabilities and production metrics

Combined Index = (Materials Innovation Index + Manufacturing Index) / 2

### Collateralization Formula

**Mintable Amount** = (Collateral × Combined Index × 100) / (Min Collateral Ratio × 1,000,000)

**Collateral Required** = (Tokens × Min Collateral Ratio × Combined Index) / (100 × 1,000,000)

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) >= 2.0.0
- [Node.js](https://nodejs.org/) >= 16.x (for development tools)
- [Stacks CLI](https://docs.stacks.co/build-apps/references/stacks-cli) (for deployment)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd NanoSynth
```

2. Navigate to the contract directory:
```bash
cd NanoSynth_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify contract syntax:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Minting Synthetic Tokens

To mint NSYN tokens, deposit STX collateral. The amount of tokens you receive depends on the current combined index and collateralization ratio.

```clarity
;; Mint tokens by depositing 1000 STX as collateral
(contract-call? .NanoSynth mint-synth-tokens u1000000000)
```

**Example Calculation**:
- Collateral: 1,000 STX (1,000,000,000 microSTX)
- Combined Index: 1,000,000 (baseline)
- Min Collateral Ratio: 150%
- Mintable Amount: (1,000,000,000 × 1,000,000 × 100) / (150 × 1,000,000) = 666,666,666 NSYN (666.666666 NSYN)

### Burning Tokens and Withdrawing Collateral

Burn NSYN tokens to reclaim your collateral proportionally.

```clarity
;; Burn 500 NSYN tokens to withdraw collateral
(contract-call? .NanoSynth burn-synth-tokens u500000000)
```

### Adding Collateral to Position

Increase your collateral without minting additional tokens to improve your position's health ratio.

```clarity
;; Add 500 STX to existing position
(contract-call? .NanoSynth add-collateral u500000000)
```

### Checking Position Status

Query your collateral position details:

```clarity
;; Get user position
(contract-call? .NanoSynth get-user-position tx-sender)

;; Returns: (optional { collateral-amount: uint, minted-tokens: uint, last-updated: uint })
```

### Monitoring Collateral Ratio

Check if your position is healthy (above minimum 150% ratio):

```clarity
;; Check collateral ratio
(contract-call? .NanoSynth get-collateral-ratio tx-sender)

;; Check position health
(contract-call? .NanoSynth is-position-healthy tx-sender)
```

### Transferring NSYN Tokens

Transfer tokens to another address:

```clarity
;; Transfer 100 NSYN tokens
(contract-call? .NanoSynth transfer u100000000 tx-sender 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

## Contract Functions Documentation

### Public Functions

#### User Functions

**`mint-synth-tokens`**
```clarity
(mint-synth-tokens (collateral-amount uint))
```
Deposits STX collateral and mints proportional NSYN tokens based on current combined index.
- Parameters: `collateral-amount` - Amount of microSTX to deposit
- Returns: `(ok uint)` - Amount of tokens minted
- Errors: `err-invalid-amount`, `err-stale-data`, `err-not-authorized`

**`burn-synth-tokens`**
```clarity
(burn-synth-tokens (token-amount uint))
```
Burns NSYN tokens and returns proportional collateral to user.
- Parameters: `token-amount` - Amount of tokens to burn
- Returns: `(ok uint)` - Amount of collateral returned
- Errors: `err-invalid-amount`, `err-position-not-found`, `err-insufficient-balance`, `err-stale-data`

**`add-collateral`**
```clarity
(add-collateral (amount uint))
```
Adds additional STX collateral to existing position without minting tokens.
- Parameters: `amount` - Amount of microSTX to add
- Returns: `(ok bool)`
- Errors: `err-invalid-amount`, `err-position-not-found`

**`transfer`**
```clarity
(transfer (amount uint) (sender principal) (recipient principal))
```
Transfers NSYN tokens between addresses.
- Parameters: `amount`, `sender`, `recipient`
- Returns: `(ok bool)`
- Errors: `err-not-authorized`

#### Oracle Functions

**`update-materials-index`**
```clarity
(update-materials-index (new-index uint))
```
Updates the materials innovation index (authorized oracles only).
- Parameters: `new-index` - New index value (base 1,000,000)
- Returns: `(ok bool)`
- Errors: `err-not-authorized`, `err-invalid-amount`

**`update-manufacturing-index`**
```clarity
(update-manufacturing-index (new-index uint))
```
Updates the advanced manufacturing index (authorized oracles only).
- Parameters: `new-index` - New index value (base 1,000,000)
- Returns: `(ok bool)`
- Errors: `err-not-authorized`, `err-invalid-amount`

#### Admin Functions

**`initialize`**
```clarity
(initialize)
```
Initializes the contract and sets deployer as first authorized oracle (owner only).
- Returns: `(ok bool)`
- Errors: `err-owner-only`

**`add-oracle`**
```clarity
(add-oracle (oracle principal))
```
Authorizes a new oracle address (owner only).
- Parameters: `oracle` - Principal to authorize
- Returns: `(ok bool)`
- Errors: `err-owner-only`

**`remove-oracle`**
```clarity
(remove-oracle (oracle principal))
```
Removes oracle authorization (owner only).
- Parameters: `oracle` - Principal to deauthorize
- Returns: `(ok bool)`
- Errors: `err-owner-only`

**`pause-protocol`**
```clarity
(pause-protocol)
```
Pauses all minting operations (owner only).
- Returns: `(ok bool)`
- Errors: `err-owner-only`

**`unpause-protocol`**
```clarity
(unpause-protocol)
```
Resumes protocol operations (owner only).
- Returns: `(ok bool)`
- Errors: `err-owner-only`

### Read-Only Functions

**`get-name`** - Returns token name ("NanoSynth Token")

**`get-symbol`** - Returns token symbol ("NSYN")

**`get-decimals`** - Returns token decimals (6)

**`get-balance`** - Returns NSYN balance for an account

**`get-total-supply`** - Returns total NSYN token supply

**`get-user-position`** - Returns user's position details (collateral, minted tokens, last update)

**`get-combined-index`** - Returns current combined index value

**`get-materials-index`** - Returns materials innovation index with update timestamp

**`get-manufacturing-index`** - Returns manufacturing index with update timestamp

**`is-authorized-oracle`** - Checks if an address is an authorized oracle

**`get-protocol-status`** - Returns protocol status (paused, total collateral, total supply)

**`get-collateral-ratio`** - Calculates collateral ratio percentage for a user

**`is-position-healthy`** - Checks if a position meets minimum collateralization requirements

## Deployment Guide

### Local Development (Devnet)

1. Start local Clarinet console:
```bash
clarinet console
```

2. Deploy and initialize contract:
```clarity
(contract-call? .NanoSynth initialize)
```

### Testnet Deployment

1. Configure Testnet settings in `settings/Testnet.toml`

2. Deploy contract:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Initialize the contract:
```bash
stacks-cli call NanoSynth initialize --testnet
```

4. Add authorized oracles:
```bash
stacks-cli call NanoSynth add-oracle <oracle-address> --testnet
```

### Mainnet Deployment

1. Review and configure `settings/Mainnet.toml`

2. Audit contract thoroughly before deployment

3. Deploy to Mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Initialize and configure:
```bash
# Initialize contract
stacks-cli call NanoSynth initialize --mainnet

# Add production oracle addresses
stacks-cli call NanoSynth add-oracle <production-oracle-1> --mainnet
stacks-cli call NanoSynth add-oracle <production-oracle-2> --mainnet
```

### Post-Deployment Checklist

- [ ] Verify contract deployment on Stacks Explorer
- [ ] Initialize contract with owner account
- [ ] Add authorized oracle addresses
- [ ] Update initial materials innovation index
- [ ] Update initial manufacturing index
- [ ] Test minting small amount to verify functionality
- [ ] Monitor oracle data feed freshness
- [ ] Set up monitoring for collateralization ratios
- [ ] Document oracle update procedures

## Security Notes

### Oracle Security

- **Multi-Oracle Requirement**: Deploy multiple independent oracles to prevent single points of failure
- **Data Freshness**: Protocol rejects operations if oracle data is older than 144 blocks (~24 hours)
- **Authorization**: Only explicitly authorized addresses can update indices
- **Owner Controls**: Owner can add/remove oracles and pause protocol in emergencies

### Collateralization Safety

- **Minimum Ratio**: 150% collateralization ensures buffer against index volatility
- **Position Monitoring**: Users should regularly check collateral ratios via `get-collateral-ratio`
- **Health Checks**: Use `is-position-healthy` to verify positions remain above minimum requirements
- **No Liquidation**: Current version does not include automatic liquidation (consider monitoring positions off-chain)

### Protocol Risks

- **Oracle Dependency**: Protocol relies on accurate, timely oracle data feeds
- **Collateral Volatility**: STX price fluctuations affect real-world collateral value
- **Index Accuracy**: Synthetic exposure quality depends on oracle data representing actual nanotech sector performance
- **Smart Contract Risk**: Code should be thoroughly audited before mainnet deployment
- **Pause Mechanism**: Owner can pause minting but cannot seize user funds

### Best Practices

1. **For Users**:
   - Maintain collateral ratios well above 150% minimum
   - Monitor index values and position health regularly
   - Only invest amounts you can afford to lose
   - Verify oracle data freshness before large operations

2. **For Oracles**:
   - Update indices regularly (at least every 100 blocks)
   - Implement robust data validation before submission
   - Use secure key management for oracle addresses
   - Monitor for anomalous index values

3. **For Protocol Owner**:
   - Use multi-signature wallet for owner address
   - Document oracle selection and validation criteria
   - Establish emergency response procedures
   - Regular security audits and code reviews

### Audit Recommendations

Before mainnet deployment, the following areas should receive professional security audit attention:

- Collateralization calculation precision and overflow protection
- Oracle data validation and staleness checks
- Token minting and burning logic
- Position tracking and state management
- Access control mechanisms
- Reentrancy protection (Clarity's design helps prevent this)
- Edge cases in collateral ratio calculations

## Error Codes

- `u100` - `err-owner-only`: Caller is not contract owner
- `u101` - `err-not-authorized`: Caller lacks required authorization
- `u102` - `err-invalid-amount`: Amount parameter is invalid or zero
- `u103` - `err-insufficient-balance`: Insufficient token balance for operation
- `u104` - `err-oracle-not-found`: Oracle address not found
- `u105` - `err-stale-data`: Oracle data exceeds maximum age
- `u106` - `err-invalid-collateral-ratio`: Collateral ratio below minimum
- `u107` - `err-position-not-found`: User position does not exist
- `u108` - `err-undercollateralized`: Position is undercollateralized

## License

This project is provided as-is for educational and development purposes. Please conduct thorough audits and testing before any production use.

## Contributing

Contributions are welcome. Please ensure all changes include appropriate tests and documentation updates.

## Support

For questions, issues, or feature requests, please open an issue in the repository issue tracker.
