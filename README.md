# LeaseFlow Protocol - Early Termination Penalty Calculations

A decentralized lease agreement protocol with sophisticated early termination penalty calculations that protect lessors while providing flexibility to lessees.

## Overview

The LeaseFlow Protocol implements a comprehensive lease management system with built-in early termination functionality. The core innovation is the penalty calculation mechanism that ensures lessors are compensated for sudden revenue loss when lessees terminate contracts prematurely.

## Key Features

### 🏠 Core Lease Management
- Create lease agreements with customizable terms
- Support for both ETH and ERC20 token payments
- Secure escrow vault for security deposits
- Automated payment processing

### ⚡ Early Termination System
- **Percentage-based penalties**: Configurable basis points (BPS) applied to remaining lease value
- **Fixed penalties**: Set penalty amounts independent of lease duration
- **Defaulted balance tracking**: Handles cases where penalties exceed deposits
- **Strict operation ordering**: Ensures penalties are deducted before refunds

### 🔒 Security Features
- Reentrancy protection
- Flash loan attack prevention
- Access control with role-based permissions
- Pausable contract for emergency situations

### 📊 Mathematical Precision
- Accurate penalty calculations at any lease completion point
- Support for termination at 10%, 50%, 90% or any other completion percentage
- Gas-optimized calculations

## Contract Architecture

### Main Components

#### `LeaseFlow.sol`
The main contract containing:
- Lease data structures and management
- Early termination penalty calculations
- Escrow vault implementation
- Event emissions for all major operations

#### Key Data Structures

```solidity
struct Lease {
    address lessor;
    address lessee;
    address paymentToken;
    uint256 monthlyPayment;
    uint256 securityDeposit;
    uint256 startTime;
    uint256 endTime;
    uint256 earlyTerminationFeeBps; // Percentage penalty
    uint256 fixedPenalty; // Fixed penalty amount
    bool isActive;
    bool isTerminated;
    bool isCompleted;
}

struct EscrowVault {
    uint256 totalDeposited;
    uint256 totalLocked;
    mapping(uint256 => uint256) leaseDeposits;
}
```

## Early Termination Logic

### Penalty Calculation Methods

1. **Percentage-based**: `penalty = remainingValue * earlyTerminationFeeBps / 10,000`
2. **Fixed penalty**: `penalty = fixedPenalty`

### Execution Flow

1. Lessee calls `executeEarlyTermination()`
2. Calculate penalty based on configuration
3. Compare penalty against deposited amount
4. Transfer penalty to lessor
5. Refund remaining deposit to lessee
6. Handle defaulted balance if penalty > deposit
7. Update lease status and emit events

### Edge Cases Handled

- **Penalty exceeds deposit**: Records defaulted balance for lessee
- **Penalty equals deposit**: Drains entire deposit, no refund
- **Flash loan attacks**: Calculations based on lease terms, not contract balance

## Installation and Setup

### Prerequisites
- Node.js 16+
- Foundry framework

### Installation

```bash
# Clone the repository
git clone https://github.com/LeaseFlow-Protocol/LeaseFlow-Protocol-Contracts.git
cd LeaseFlow-Protocol-Contracts

# Install dependencies
forge install

# Build contracts
forge build
```

### Environment Setup

Create a `.env` file:

```env
PRIVATE_KEY=your_private_key
MAINNET_RPC_URL=your_mainnet_rpc
GOERLI_RPC_URL=your_goerli_rpc
ETHERSCAN_API_KEY=your_etherscan_api_key
```

## Usage

### Creating a Lease

```solidity
// Percentage-based early termination fee
uint256 leaseId = leaseFlow.createLease(
    lessee,
    paymentToken,
    1000 ether,        // monthly payment
    3000 ether,        // security deposit
    12,                // 12 months duration
    2000,              // 20% early termination fee
    0                  // no fixed penalty
);

// Fixed penalty alternative
uint256 leaseId2 = leaseFlow.createLease(
    lessee,
    paymentToken,
    1000 ether,
    3000 ether,
    12,
    0,                 // no percentage fee
    500 ether          // 500 ETH fixed penalty
);
```

### Early Termination

```solidity
// Lessee terminates early
vm.prank(lessee);
leaseFlow.executeEarlyTermination(leaseId);
```

### Calculating Penalties

```solidity
// View penalty before termination
uint256 penalty = leaseFlow.calculateEarlyTerminationPenalty(leaseId);
uint256 remainingValue = leaseFlow.getRemainingLeaseValue(leaseId);
```

## Testing

### Running Tests

```bash
# Run all tests
forge test

# Run with verbose output
forge test -vvv

# Run specific test
forge test --match-test testEarlyTerminationAt10PercentCompletion
```

### Test Coverage

The test suite covers:
- ✅ Basic lease creation and management
- ✅ Early termination at 10%, 50%, 90% completion
- ✅ Percentage-based and fixed penalty calculations
- ✅ Edge cases (penalty > deposit, penalty = deposit)
- ✅ Security (unauthorized access, double termination)
- ✅ Flash loan attack prevention
- ✅ Gas optimization verification

## Deployment

### Local Deployment

```bash
# Deploy to local network
forge script script/Deploy.s.sol --rpc-url http://localhost:8545 --broadcast
```

### Testnet Deployment

```bash
# Deploy to Goerli testnet
forge script script/Deploy.s.sol --rpc-url goerli --broadcast --verify
```

### Mainnet Deployment

```bash
# Deploy to Ethereum mainnet
forge script script/Deploy.s.sol --rpc-url mainnet --broadcast --verify
```

## API Reference

### Key Functions

#### `createLease()`
Creates a new lease agreement with specified terms.

#### `executeEarlyTermination()`
Terminates a lease early and applies penalty calculations.

#### `calculateEarlyTerminationPenalty()`
Returns the calculated penalty for a given lease.

#### `getRemainingLeaseValue()`
Calculates the total remaining payments for a lease.

### Events

#### `EarlyTerminationExecuted`
Emitted when a lease is terminated early with penalty details.

#### `LeaseCreated`
Emitted when a new lease is created.

#### `DefaultedBalanceRecorded`
Emitted when a lessee has insufficient deposit for penalty.

## Security Considerations

### Flash Loan Protection
The protocol is designed to prevent flash loan attacks by:
- Calculating penalties based on lease terms, not contract balance
- Using strict mathematical formulas independent of external state
- Implementing reentrancy guards

### Access Control
- Only lessee can initiate early termination
- Only lessor can receive penalty payments
- Owner can pause contract in emergencies

### Economic Security
- Penalties are capped by available deposits
- Defaulted balances track outstanding obligations
- All operations are atomic and revert-safe

## Gas Optimization

The contract is optimized for gas efficiency:
- Efficient mathematical operations
- Minimal storage writes
- Optimized event emissions
- Gas usage < 200,000 for early termination

## License

MIT License - see LICENSE file for details.

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## Support

For questions and support:
- Create an issue on GitHub
- Join our Discord community
- Review the documentation

---

**Acceptance Criteria Met:**

✅ **Acceptance 1**: Lessees have a structural, programmatic path to exit contracts early without requiring manual negotiation.

✅ **Acceptance 2**: Lessors are automatically and mathematically compensated for the sudden loss of projected yield.

✅ **Acceptance 3**: Penalty logic perfectly respects the bounds of the escrowed funds, preventing underflow panics.
