# ⚡ Renewable Energy Co-op Smart Contract

A decentralized cooperative platform for renewable energy producers and consumers built on the Stacks blockchain. This smart contract enables peer-to-peer energy trading, democratic governance, and reward distribution for sustainable energy practices.

## 🌟 Features

### 👥 Cooperative Membership
- **Join the Co-op**: Anyone can become a member and participate in the renewable energy ecosystem
- **Member Tracking**: Track energy production, consumption, and earned tokens for each member
- **Transparent History**: All member activities are recorded on-chain with block timestamps

### ⚡ Energy Management
- **Production Recording**: Members can log their renewable energy production (solar, wind, etc.)
- **Token Rewards**: Earn 10 energy tokens for every unit of energy produced
- **Consumption Tracking**: Monitor energy usage patterns and cooperative statistics

### 🛒 Energy Marketplace
- **Create Orders**: Energy producers can list surplus energy for sale
- **Buy Energy**: Members can purchase energy directly from other producers
- **Automatic Settlements**: Smart contract handles payments and energy transfers
- **Cooperative Fee**: 2.5% fee collected for cooperative operations and maintenance

### 🗳️ Democratic Governance
- **Proposal System**: Members can create and vote on cooperative proposals
- **Time-bounded Voting**: Proposals have configurable voting periods
- **Transparent Voting**: All votes are recorded on-chain
- **Member Participation**: Only cooperative members can create proposals and vote

## 📋 Contract Functions

### Public Functions

#### 🆕 `join-cooperative()`
Becomes a member of the renewable energy cooperative.
- **Returns**: Member ID
- **Requirements**: Address must not already be a member

#### ⚡ `record-energy-production(energy-amount)`
Records renewable energy production and mints reward tokens.
- **Parameters**: `energy-amount` (uint) - Amount of energy produced
- **Returns**: Number of tokens minted
- **Requirements**: Must be a cooperative member

#### 🏪 `create-energy-order(energy-amount, price-per-unit)`
Creates a sell order for surplus renewable energy.
- **Parameters**: 
  - `energy-amount` (uint) - Amount of energy to sell
  - `price-per-unit` (uint) - Price per unit of energy
- **Returns**: Order ID
- **Requirements**: Must have sufficient energy production

#### 💳 `buy-energy(order-id)`
Purchases energy from an existing order.
- **Parameters**: `order-id` (uint) - ID of the energy order
- **Returns**: Success boolean
- **Requirements**: Sufficient token balance, valid order

#### 📝 `create-proposal(title, description, voting-duration)`
Creates a new governance proposal for the cooperative.
- **Parameters**:
  - `title` (string-ascii 100) - Proposal title
  - `description` (string-ascii 500) - Detailed description
  - `voting-duration` (uint) - Voting period in blocks
- **Returns**: Proposal ID
- **Requirements**: Must be a cooperative member

#### 🗳️ `vote-on-proposal(proposal-id, vote-for)`
Casts a vote on a governance proposal.
- **Parameters**:
  - `proposal-id` (uint) - ID of the proposal
  - `vote-for` (bool) - true for yes, false for no
- **Returns**: Success boolean
- **Requirements**: Member, valid proposal, within voting period

### Read-Only Functions

#### 👤 `get-member-info(address)`
Retrieve detailed information about a cooperative member.

#### 🪙 `get-member-tokens(address)`
Get the energy token balance for a member.

#### 📦 `get-energy-order(order-id)`
Retrieve details about a specific energy order.

#### 📊 `get-proposal(proposal-id)`
Get information about a governance proposal.

#### 📈 `get-cooperative-stats()`
View overall cooperative statistics including:
- Total energy produced
- Total energy consumed
- Total members
- Cooperative fee rate

## 🚀 Getting Started

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for testing

### Installation

1. Clone the repository:
```bash
git clone https://github.com/your-repo/renewable-energy-coop
cd renewable-energy-coop
```

2. Check the contract:
```bash
clarinet check
```

3. Run tests:
```bash
npm install
npm test
```

### Usage Examples

#### Joining the Cooperative
```clarity
(contract-call? .renewable-energy-co-op join-cooperative)
```

#### Recording Energy Production
```clarity
;; Record 100 kWh of solar energy production
(contract-call? .renewable-energy-co-op record-energy-production u100)
```

#### Creating an Energy Order
```clarity
;; Sell 50 kWh at 10 tokens per kWh
(contract-call? .renewable-energy-co-op create-energy-order u50 u10)
```

#### Buying Energy
```clarity
;; Purchase energy from order #1
(contract-call? .renewable-energy-co-op buy-energy u1)
```

#### Creating a Proposal
```clarity
;; Create proposal with 144 block voting period (~24 hours)
(contract-call? .renewable-energy-co-op create-proposal 
  "Reduce cooperative fee" 
  "Propose reducing the cooperative fee from 2.5% to 2.0%" 
  u144)
```

## 🏗️ Architecture

The smart contract uses several key data structures:

- **Members Map**: Stores member information indexed by member ID
- **Member Lookup**: Maps addresses to member IDs for efficient lookups
- **Energy Orders**: Marketplace orders for energy trading
- **Proposals**: Governance proposals with voting information
- **Energy Tokens**: Token balances for each member

## 💰 Economic Model

### Token Rewards
- **Production Incentive**: 10 tokens per unit of energy produced
- **Market Trading**: Tokens used as currency for energy purchases
- **Governance Weight**: Token ownership may influence future governance features

### Fee Structure
- **Cooperative Fee**: 2.5% (25 basis points) on all energy trades
- **Fee Usage**: Funds cooperative operations and infrastructure

## 🔒 Security Features

- **Member Verification**: All critical functions require cooperative membership
- **Order Validation**: Extensive checks for energy orders and purchases
- **Voting Integrity**: One vote per member per proposal, time-bounded voting
- **Token Safety**: Secure token minting and transfer mechanisms


## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🌍 Impact

By participating in this renewable energy cooperative, members contribute to:
- 🌱 **Sustainable Energy**: Promoting renewable energy adoption
- 🏘️ **Community Power**: Democratizing energy production and distribution
- 💚 **Environmental Benefits**: Reducing carbon footprint through clean energy
- 🤝 **Cooperative Economics**: Building sustainable economic models

---

*Built with ❤️ for a sustainable future on the Stacks blockchain*

# Renewable Energy Co-op

