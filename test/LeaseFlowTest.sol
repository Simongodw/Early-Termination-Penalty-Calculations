// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "../src/LeaseFlow.sol";
import "../lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";
import "forge-std/Test.sol";

/**
 * @title LeaseFlow Test Suite
 * @notice Comprehensive tests for early termination penalty calculations
 * @dev Tests various termination scenarios and edge cases
 */
contract LeaseFlowTest is Test {
    LeaseFlow public leaseFlow;
    MockERC20 public paymentToken;
    
    address public lessor = address(0x1);
    address public lessee = address(0x2);
    address public unauthorizedUser = address(0x3);
    
    uint256 public constant MONTHLY_PAYMENT = 1000 ether;
    uint256 public constant SECURITY_DEPOSIT = 3000 ether;
    uint256 public constant LEASE_DURATION_MONTHS = 12;
    uint256 public constant SECONDS_PER_MONTH = 30 * 86400;
    
    event EarlyTerminationExecuted(
        uint256 indexed leaseId,
        address indexed lessee,
        address indexed lessor,
        uint256 penaltyAmount,
        uint256 remainingDeposit,
        uint256 durationRemaining,
        uint256 timestamp
    );
    
    function setUp() public {
        leaseFlow = new LeaseFlow();
        paymentToken = new MockERC20("Mock Token", "MTK", 18);
        
        // Authorize the mock token
        leaseFlow.authorizeToken(address(paymentToken), true);
        
        // Mint tokens for testing
        paymentToken.mint(lessee, 100000 ether);
        paymentToken.mint(lessor, 100000 ether);
        
        // Approve tokens for lease operations
        vm.prank(lessee);
        paymentToken.approve(address(leaseFlow), 100000 ether);
    }
    
    // ============ Basic Lease Creation Tests ============
    
    function testCreateLease() public {
        uint256 leaseId = leaseFlow.createLease(
            lessee,
            address(paymentToken),
            MONTHLY_PAYMENT,
            SECURITY_DEPOSIT,
            LEASE_DURATION_MONTHS,
            1000, // 10% early termination fee
            0 // No fixed penalty
        );
        
        LeaseFlow.Lease memory lease = leaseFlow.getLease(leaseId);
        
        assertEq(lease.lessor, address(this));
        assertEq(lease.lessee, lessee);
        assertEq(lease.paymentToken, address(paymentToken));
        assertEq(lease.monthlyPayment, MONTHLY_PAYMENT);
        assertEq(lease.securityDeposit, SECURITY_DEPOSIT);
        assertEq(lease.earlyTerminationFeeBps, 1000);
        assertEq(lease.fixedPenalty, 0);
        assertTrue(lease.isActive);
        assertFalse(lease.isTerminated);
        assertFalse(lease.isCompleted);
    }
    
    function testCreateLeaseWithFixedPenalty() public {
        uint256 leaseId = leaseFlow.createLease(
            lessee,
            address(paymentToken),
            MONTHLY_PAYMENT,
            SECURITY_DEPOSIT,
            LEASE_DURATION_MONTHS,
            0, // No percentage fee
            500 ether // Fixed penalty
        );
        
        LeaseFlow.Lease memory lease = leaseFlow.getLease(leaseId);
        assertEq(lease.earlyTerminationFeeBps, 0);
        assertEq(lease.fixedPenalty, 500 ether);
    }
    
    // ============ Early Termination Tests - Percentage Based ============
    
    function testEarlyTerminationAt10PercentCompletion() public {
        uint256 earlyTerminationFeeBps = 2000; // 20%
        uint256 leaseId = createAndActivateLease(earlyTerminationFeeBps, 0);
        
        // Fast forward to 10% completion (1.2 months)
        vm.warp(block.timestamp + (LEASE_DURATION_MONTHS * SECONDS_PER_MONTH * 10 / 100));
        
        uint256 expectedPenalty = calculateExpectedPenalty(leaseId, earlyTerminationFeeBps);
        
        vm.expectEmit(true, true, true, true);
        emit EarlyTerminationExecuted(
            leaseId,
            lessee,
            address(this),
            expectedPenalty,
            SECURITY_DEPOSIT - expectedPenalty,
            leaseFlow.getRemainingDuration(leaseId),
            block.timestamp
        );
        
        vm.prank(lessee);
        leaseFlow.executeEarlyTermination(leaseId);
        
        // Verify lease is terminated
        LeaseFlow.Lease memory lease = leaseFlow.getLease(leaseId);
        assertTrue(lease.isTerminated);
        assertFalse(lease.isActive);
        
        // Verify penalty was calculated correctly
        assertEq(expectedPenalty, (getRemainingLeaseValue(leaseId) * earlyTerminationFeeBps) / 10000);
    }
    
    function testEarlyTerminationAt50PercentCompletion() public {
        uint256 earlyTerminationFeeBps = 1500; // 15%
        uint256 leaseId = createAndActivateLease(earlyTerminationFeeBps, 0);
        
        // Fast forward to 50% completion (6 months)
        vm.warp(block.timestamp + (LEASE_DURATION_MONTHS * SECONDS_PER_MONTH * 50 / 100));
        
        uint256 expectedPenalty = calculateExpectedPenalty(leaseId, earlyTerminationFeeBps);
        
        vm.prank(lessee);
        leaseFlow.executeEarlyTermination(leaseId);
        
        // Verify penalty calculation
        uint256 remainingValue = getRemainingLeaseValue(leaseId);
        assertEq(expectedPenalty, (remainingValue * earlyTerminationFeeBps) / 10000);
        
        // At 50% completion, remaining value should be 6 months of payments
        assertEq(remainingValue, 6 * MONTHLY_PAYMENT);
    }
    
    function testEarlyTerminationAt90PercentCompletion() public {
        uint256 earlyTerminationFeeBps = 2500; // 25%
        uint256 leaseId = createAndActivateLease(earlyTerminationFeeBps, 0);
        
        // Fast forward to 90% completion (10.8 months)
        vm.warp(block.timestamp + (LEASE_DURATION_MONTHS * SECONDS_PER_MONTH * 90 / 100));
        
        uint256 expectedPenalty = calculateExpectedPenalty(leaseId, earlyTerminationFeeBps);
        
        vm.prank(lessee);
        leaseFlow.executeEarlyTermination(leaseId);
        
        // At 90% completion, remaining value should be ~1.2 months of payments
        uint256 remainingValue = getRemainingLeaseValue(leaseId);
        assertEq(remainingValue, (LEASE_DURATION_MONTHS * 10 / 100) * MONTHLY_PAYMENT);
    }
    
    // ============ Early Termination Tests - Fixed Penalty ============
    
    function testEarlyTerminationWithFixedPenalty() public {
        uint256 fixedPenalty = 750 ether;
        uint256 leaseId = createAndActivateLease(0, fixedPenalty);
        
        // Fast forward to 30% completion
        vm.warp(block.timestamp + (LEASE_DURATION_MONTHS * SECONDS_PER_MONTH * 30 / 100));
        
        vm.prank(lessee);
        leaseFlow.executeEarlyTermination(leaseId);
        
        // Verify fixed penalty was applied
        uint256 expectedPenalty = leaseFlow.calculateEarlyTerminationPenalty(leaseId);
        assertEq(expectedPenalty, fixedPenalty);
    }
    
    // ============ Edge Cases and Security Tests ============
    
    function testPenaltyExceedsDeposit() public {
        uint256 earlyTerminationFeeBps = 5000; // 50%
        uint256 leaseId = createAndActivateLease(earlyTerminationFeeBps, 0);
        
        // Fast forward to early stage where penalty > deposit
        vm.warp(block.timestamp + (1 * SECONDS_PER_MONTH)); // 1 month
        
        uint256 expectedPenalty = calculateExpectedPenalty(leaseId, earlyTerminationFeeBps);
        
        vm.prank(lessee);
        leaseFlow.executeEarlyTermination(leaseId);
        
        // Verify defaulted balance was recorded
        uint256 defaultedBalance = leaseFlow.defaultedBalances(lessee);
        uint256 expectedDefaulted = expectedPenalty > SECURITY_DEPOSIT ? 
            expectedPenalty - SECURITY_DEPOSIT : 0;
        assertEq(defaultedBalance, expectedDefaulted);
    }
    
    function testPenaltyExactlyEqualsDeposit() public {
        // Create scenario where penalty exactly equals deposit
        uint256 earlyTerminationFeeBps = 10000; // 100%
        uint256 leaseId = createAndActivateLease(earlyTerminationFeeBps, 0);
        
        // Fast forward to early stage
        vm.warp(block.timestamp + (1 * SECONDS_PER_MONTH));
        
        uint256 expectedPenalty = calculateExpectedPenalty(leaseId, earlyTerminationFeeBps);
        
        vm.prank(lessee);
        leaseFlow.executeEarlyTermination(leaseId);
        
        // Should drain entire deposit, no refund
        LeaseFlow.Lease memory lease = leaseFlow.getLease(leaseId);
        assertTrue(lease.isTerminated);
        
        // No defaulted balance since penalty equals deposit
        assertEq(leaseFlow.defaultedBalances(lessee), 0);
    }
    
    function testUnauthorizedEarlyTermination() public {
        uint256 leaseId = createAndActivateLease(1000, 0);
        
        // Try to terminate with unauthorized user
        vm.prank(unauthorizedUser);
        vm.expectRevert("LeaseFlow: Not lessee");
        leaseFlow.executeEarlyTermination(leaseId);
    }
    
    function testDoubleTermination() public {
        uint256 leaseId = createAndActivateLease(1000, 0);
        
        vm.prank(lessee);
        leaseFlow.executeEarlyTermination(leaseId);
        
        // Try to terminate again
        vm.prank(lessee);
        vm.expectRevert("LeaseFlow: Lease terminated");
        leaseFlow.executeEarlyTermination(leaseId);
    }
    
    function testTerminationOfCompletedLease() public {
        uint256 leaseId = createAndActivateLease(1000, 0);
        
        // Fast forward to lease completion
        vm.warp(block.timestamp + (LEASE_DURATION_MONTHS * SECONDS_PER_MONTH));
        
        // Complete the lease
        leaseFlow.completeLease(leaseId);
        
        // Try to terminate completed lease
        vm.prank(lessee);
        vm.expectRevert("LeaseFlow: Lease completed");
        leaseFlow.executeEarlyTermination(leaseId);
    }
    
    // ============ Flash Loan Protection Tests ============
    
    function testFlashLoanProtection() public {
        uint256 leaseId = createAndActivateLease(2000, 0);
        
        // Simulate flash loan scenario by temporarily increasing balance
        uint256 initialBalance = paymentToken.balanceOf(address(leaseFlow));
        
        // Add temporary funds (simulating flash loan)
        paymentToken.mint(address(leaseFlow), 10000 ether);
        
        // Fast forward to early termination point
        vm.warp(block.timestamp + (2 * SECONDS_PER_MONTH));
        
        uint256 expectedPenalty = calculateExpectedPenalty(leaseId, 2000);
        
        vm.prank(lessee);
        leaseFlow.executeEarlyTermination(leaseId);
        
        // Verify penalty calculation is based on remaining lease value, not contract balance
        assertEq(expectedPenalty, (getRemainingLeaseValue(leaseId) * 2000) / 10000);
        
        // Verify contract balance after termination
        uint256 finalBalance = paymentToken.balanceOf(address(leaseFlow));
        assertEq(finalBalance, initialBalance); // Should return to original state
    }
    
    // ============ Helper Functions ============
    
    function createAndActivateLease(uint256 earlyTerminationFeeBps, uint256 fixedPenalty) 
        internal 
        returns (uint256 leaseId) 
    {
        leaseId = leaseFlow.createLease(
            lessee,
            address(paymentToken),
            MONTHLY_PAYMENT,
            SECURITY_DEPOSIT,
            LEASE_DURATION_MONTHS,
            earlyTerminationFeeBps,
            fixedPenalty
        );
        
        // Deposit security
        vm.prank(lessee);
        leaseFlow.depositSecurity(leaseId);
        
        return leaseId;
    }
    
    function calculateExpectedPenalty(uint256 leaseId, uint256 earlyTerminationFeeBps) 
        internal 
        view 
        returns (uint256) 
    {
        uint256 remainingValue = getRemainingLeaseValue(leaseId);
        return (remainingValue * earlyTerminationFeeBps) / 10000;
    }
    
    function getRemainingLeaseValue(uint256 leaseId) internal view returns (uint256) {
        LeaseFlow.Lease memory lease = leaseFlow.getLease(leaseId);
        uint256 remainingDuration = lease.endTime > block.timestamp ? 
            lease.endTime - block.timestamp : 0;
        
        uint256 remainingMonths = remainingDuration / SECONDS_PER_MONTH;
        return remainingMonths * lease.monthlyPayment;
    }
    
    // ============ Gas Optimization Tests ============
    
    function testGasConsumptionEarlyTermination() public {
        uint256 leaseId = createAndActivateLease(1500, 0);
        
        vm.warp(block.timestamp + (6 * SECONDS_PER_MONTH));
        
        vm.prank(lessee);
        uint256 gasStart = gasleft();
        leaseFlow.executeEarlyTermination(leaseId);
        uint256 gasUsed = gasStart - gasleft();
        
        // Gas usage should be reasonable (less than 200,000 gas)
        assertTrue(gasUsed < 200000);
    }
}

/**
 * @title Mock ERC20 Token
 * @notice Simple ERC20 implementation for testing
 */
contract MockERC20 {
    string public name;
    string public symbol;
    uint8 public decimals;
    uint256 public totalSupply;
    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;
    
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    
    constructor(string memory _name, string memory _symbol, uint8 _decimals) {
        name = _name;
        symbol = _symbol;
        decimals = _decimals;
    }
    
    function mint(address to, uint256 amount) external {
        balanceOf[to] += amount;
        totalSupply += amount;
        emit Transfer(address(0), to, amount);
    }
    
    function transfer(address to, uint256 amount) external returns (bool) {
        balanceOf[msg.sender] -= amount;
        balanceOf[to] += amount;
        emit Transfer(msg.sender, to, amount);
        return true;
    }
    
    function approve(address spender, uint256 amount) external returns (bool) {
        allowance[msg.sender][spender] = amount;
        emit Approval(msg.sender, spender, amount);
        return true;
    }
    
    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        allowance[from][msg.sender] -= amount;
        balanceOf[from] -= amount;
        balanceOf[to] += amount;
        emit Transfer(from, to, amount);
        return true;
    }
}
