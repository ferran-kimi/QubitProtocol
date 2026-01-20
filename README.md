# QubitProtocol

Computational frontier protocol delivering on-chain exposure to quantum processing milestones, superpositional computing advances, and entanglement-based technology breakthroughs.

## Table of Contents

- [Overview](#overview)
- [Features](#features)
- [Technical Specifications](#technical-specifications)
- [Installation](#installation)
- [Usage Examples](#usage-examples)
- [Contract Functions](#contract-functions)
- [Deployment Guide](#deployment-guide)
- [Security Notes](#security-notes)
- [License](#license)

## Overview

QubitProtocol is a Clarity smart contract deployed on the Stacks blockchain that enables users to stake tokens on quantum computing milestones. The protocol creates a prediction market mechanism for tracking and incentivizing quantum technology breakthroughs across three core categories:

- **Quantum Processing**: Advances in quantum processor capabilities
- **Superposition Computing**: Developments in quantum superposition applications
- **Entanglement Technology**: Breakthroughs in quantum entanglement-based systems

Users can stake QUBIT tokens on active milestones and earn proportional rewards when milestones are achieved.

## Features

### Token System
- Native fungible token (QUBIT) with 6 decimal places
- Flexible token transfer with optional memo support
- Owner-controlled initial supply minting

### Milestone Management
- Create quantum technology milestones with customizable parameters
- Three milestone categories: quantum-processing, superposition, entanglement
- Four milestone status states: Pending, Active, Achieved, Expired
- Target date validation against blockchain height

### Staking Mechanism
- Stake QUBIT tokens on active milestones
- Configurable minimum stake amount (default: 1,000,000 micro-QUBIT)
- Proportional reward distribution based on stake percentage
- Track participant count and total staked per milestone

### Reward System
- Milestone-specific reward pools funded by protocol owner
- Community funding capability for reward pool expansion
- Automatic reward calculation based on stake proportion
- Combined reward + principal withdrawal upon milestone achievement

### User Statistics Tracking
- Individual user staking history
- Total rewards earned tracking
- Milestones participated counter

### Protocol Administration
- Emergency pause functionality
- Adjustable minimum stake requirements
- Owner-controlled milestone achievement verification

## Technical Specifications

| Specification | Value |
|--------------|-------|
| Blockchain | Stacks |
| Language | Clarity |
| Token Standard | SIP-010 Compatible |
| Token Name | Qubit Token |
| Token Symbol | QUBIT |
| Decimals | 6 |
| Default Min Stake | 1,000,000 (1 QUBIT) |

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Caller is not the contract owner |
| u101 | err-not-found | Requested resource does not exist |
| u102 | err-already-exists | Resource already exists |
| u103 | err-invalid-milestone | Invalid milestone parameters |
| u104 | err-insufficient-balance | Insufficient token balance |
| u105 | err-milestone-not-active | Milestone is not in active status |
| u106 | err-already-claimed | Rewards already claimed for this milestone |
| u107 | err-invalid-amount | Invalid amount specified |

### Milestone Status Codes

| Code | Status | Description |
|------|--------|-------------|
| u0 | Pending | Milestone created but not yet active |
| u1 | Active | Milestone accepting stakes |
| u2 | Achieved | Milestone completed, rewards claimable |
| u3 | Expired | Milestone deadline passed without achievement |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v16.0.0 or higher (for testing)

### Setup

1. Clone the repository:
```bash
git clone https://github.com/your-username/QubitProtocol.git
cd QubitProtocol
```

2. Install dependencies:
```bash
cd QubitProtocol_contract
npm install
```

3. Verify the installation:
```bash
clarinet check
```

4. Run tests:
```bash
clarinet test
```

Or using Vitest:
```bash
npm test
```

## Usage Examples

### Initialize Token Supply (Owner Only)

```clarity
;; Mint initial supply of 1 billion QUBIT tokens
(contract-call? .QubitProtocol initialize-supply u1000000000000000)
```

### Create a Quantum Milestone (Owner Only)

```clarity
;; Create a milestone for quantum supremacy achievement
(contract-call? .QubitProtocol create-milestone
    "1000 Qubit Processor"
    "First commercially available 1000+ qubit quantum processor"
    "quantum-processing"
    u150000                    ;; Target block height
    u100000000000)             ;; 100,000 QUBIT reward pool
```

### Stake on a Milestone

```clarity
;; Stake 5000 QUBIT on milestone #1
(contract-call? .QubitProtocol stake-on-milestone u1 u5000000000)
```

### Claim Rewards After Achievement

```clarity
;; Claim rewards from achieved milestone #1
(contract-call? .QubitProtocol claim-rewards u1)
```

### Fund a Milestone Reward Pool

```clarity
;; Add 10,000 QUBIT to milestone #1 reward pool
(contract-call? .QubitProtocol fund-milestone u1 u10000000000)
```

### Transfer QUBIT Tokens

```clarity
;; Transfer 1000 QUBIT to another user
(contract-call? .QubitProtocol transfer
    u1000000000
    tx-sender
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
    (some 0x68656c6c6f))       ;; Optional memo
```

### Query Functions

```clarity
;; Get milestone details
(contract-call? .QubitProtocol get-milestone u1)

;; Get user stake on a milestone
(contract-call? .QubitProtocol get-user-stake tx-sender u1)

;; Get milestone staking totals
(contract-call? .QubitProtocol get-milestone-stakes u1)

;; Get user statistics
(contract-call? .QubitProtocol get-user-stats tx-sender)

;; Estimate potential reward
(contract-call? .QubitProtocol estimate-reward u1 u5000000000)

;; Check token balance
(contract-call? .QubitProtocol get-balance tx-sender)

;; Get total staked in protocol
(contract-call? .QubitProtocol get-total-staked)
```

## Contract Functions

### Public Functions

#### `initialize-supply`
```clarity
(define-public (initialize-supply (initial-supply uint))
```
Mints the initial QUBIT token supply. Can only be called by the contract owner.

#### `create-milestone`
```clarity
(define-public (create-milestone
    (name (string-ascii 64))
    (description (string-ascii 256))
    (category (string-ascii 32))
    (target-date uint)
    (initial-reward uint))
```
Creates a new quantum milestone with specified parameters. Owner only.

#### `stake-on-milestone`
```clarity
(define-public (stake-on-milestone (milestone-id uint) (amount uint))
```
Stakes QUBIT tokens on an active milestone. Requires minimum stake amount.

#### `achieve-milestone`
```clarity
(define-public (achieve-milestone (milestone-id uint))
```
Marks a milestone as achieved, enabling reward claims. Owner only.

#### `claim-rewards`
```clarity
(define-public (claim-rewards (milestone-id uint))
```
Claims proportional rewards plus original stake from an achieved milestone.

#### `fund-milestone`
```clarity
(define-public (fund-milestone (milestone-id uint) (amount uint))
```
Adds tokens to a milestone's reward pool. Open to all users.

#### `transfer`
```clarity
(define-public (transfer (amount uint) (sender principal) (recipient principal) (memo (optional (buff 34))))
```
Transfers QUBIT tokens between accounts with optional memo.

#### `set-protocol-paused`
```clarity
(define-public (set-protocol-paused (paused bool))
```
Pauses or unpauses the protocol. Owner only.

#### `set-min-stake`
```clarity
(define-public (set-min-stake (amount uint))
```
Updates the minimum stake requirement. Owner only.

### Read-Only Functions

| Function | Returns |
|----------|---------|
| `get-milestone(milestone-id)` | Milestone details |
| `get-user-stake(user, milestone-id)` | User's stake info for milestone |
| `get-milestone-stakes(milestone-id)` | Total staked and participant count |
| `get-user-stats(user)` | User's protocol statistics |
| `get-milestone-count` | Total milestones created |
| `get-total-staked` | Total tokens staked protocol-wide |
| `is-protocol-paused` | Protocol pause status |
| `get-min-stake-amount` | Current minimum stake requirement |
| `get-balance(account)` | QUBIT token balance |
| `get-name` | Token name ("Qubit Token") |
| `get-symbol` | Token symbol ("QUBIT") |
| `get-decimals` | Token decimals (6) |
| `get-total-supply` | Total QUBIT token supply |
| `estimate-reward(milestone-id, stake-amount)` | Estimated reward for stake |

## Deployment Guide

### Local Development (Devnet)

1. Start the Clarinet console:
```bash
cd QubitProtocol_contract
clarinet console
```

2. Deploy and test functions interactively in the REPL.

### Testnet Deployment

1. Configure your deployment wallet in `settings/Devnet.toml` or `settings/Testnet.toml`.

2. Generate deployment transactions:
```bash
clarinet deployments generate --testnet
```

3. Apply the deployment:
```bash
clarinet deployments apply --testnet
```

### Mainnet Deployment

1. Update `settings/Mainnet.toml` with production wallet configuration.

2. Generate mainnet deployment:
```bash
clarinet deployments generate --mainnet
```

3. Review the generated deployment plan carefully.

4. Apply to mainnet:
```bash
clarinet deployments apply --mainnet
```

### Post-Deployment Setup

1. Initialize the token supply:
```clarity
(contract-call? .QubitProtocol initialize-supply u1000000000000000)
```

2. Create initial milestones for the community.

3. Distribute tokens to initial participants.

## Security Notes

### Access Control
- Critical functions (`initialize-supply`, `create-milestone`, `achieve-milestone`, `set-protocol-paused`, `set-min-stake`) are restricted to the contract owner.
- Token transfers require the sender to be the transaction sender (no unauthorized transfers).

### Protocol Safety
- Emergency pause functionality allows halting staking operations if vulnerabilities are discovered.
- Minimum stake amount prevents dust attacks and spam transactions.
- Target date validation ensures milestones cannot be created in the past.

### Token Security
- Tokens are held by the contract during staking, preventing double-spending.
- Reward claims are marked to prevent duplicate withdrawals.
- Balance checks are performed before all token operations.

### Considerations
- The contract owner has significant control over milestone achievement verification. Consider implementing a decentralized oracle system for production deployments.
- Milestone expiration logic should be implemented for unreached milestones to allow stake recovery.
- The reward calculation uses integer division, which may result in minor rounding discrepancies for very small stakes.

### Audit Recommendations
- Conduct a formal security audit before mainnet deployment.
- Test all edge cases with extensive unit and integration tests.
- Consider time-locked administrative functions for enhanced decentralization.

## License

This project is licensed under the MIT License. See the LICENSE file for details.

---

Built on [Stacks](https://www.stacks.co/) | Powered by [Clarity](https://clarity-lang.org/)
