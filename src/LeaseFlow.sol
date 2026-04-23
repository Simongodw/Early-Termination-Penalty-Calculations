// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/Pausable.sol";
import "@openzeppelin/contracts/utils/math/Math.sol";

/**
 * @title LeaseFlow Protocol
 * @notice Implements lease agreements with early termination penalty calculations
 * @dev Protects lessors from sudden revenue loss while providing lessee flexibility
 */
contract LeaseFlow is ReentrancyGuard, Ownable, Pausable {
    
    // ============ Constants ============
    uint256 private constant BPS_BASE = 10_000; // 100% = 10,000 basis points
    uint256 private constant SECONDS_PER_DAY = 86400;
    uint256 private constant SECONDS_PER_MONTH = 30 * SECONDS_PER_DAY;
    
    // ============ Events ============
    
    event LeaseCreated(
        uint256 indexed leaseId,
        address indexed lessor,
        address indexed lessee,
        address paymentToken,
        uint256 monthlyPayment,
        uint256 securityDeposit,
        uint256 startTime,
        uint256 endTime,
        uint256 earlyTerminationFeeBps,
        uint256 fixedPenalty
    );
    
    event EarlyTerminationExecuted(
        uint256 indexed leaseId,
        address indexed lessee,
        address indexed lessor,
        uint256 penaltyAmount,
        uint256 remainingDeposit,
        uint256 durationRemaining,
        uint256 timestamp
    );
    
    event LeaseCompleted(
        uint256 indexed leaseId,
        address indexed lessee,
        uint256 depositRefunded
    );
    
    event PaymentProcessed(
        uint256 indexed leaseId,
        address indexed lessee,
        uint256 amount,
        uint256 timestamp
    );
    
    event DefaultedBalanceRecorded(
        address indexed lessee,
        uint256 defaultedAmount,
        uint256 timestamp
    );
    
    // ============ Structs ============
    
    struct Lease {
        address lessor;
        address lessee;
        address paymentToken;
        uint256 monthlyPayment;
        uint256 securityDeposit;
        uint256 startTime;
        uint256 endTime;
        uint256 lastPaymentTime;
        uint256 earlyTerminationFeeBps; // Basis points for percentage penalty
        uint256 fixedPenalty; // Fixed penalty amount
        bool isActive;
        bool isTerminated;
        bool isCompleted;
    }
    
    struct EscrowVault {
        uint256 totalDeposited;
        uint256 totalLocked;
        mapping(uint256 => uint256) leaseDeposits; // leaseId => deposit amount
    }
    
    // ============ State Variables ============
    
    uint256 private _nextLeaseId;
    mapping(uint256 => Lease) public leases;
    mapping(address => uint256) public defaultedBalances; // lessee => defaulted amount
    mapping(address => bool) public authorizedTokens;
    
    EscrowVault public escrowVault;
    
    // ============ Modifiers ============
    
    modifier onlyLessee(uint256 leaseId) {
        require(msg.sender == leases[leaseId].lessee, "LeaseFlow: Not lessee");
        _;
    }
    
    modifier onlyLessor(uint256 leaseId) {
        require(msg.sender == leases[leaseId].lessor, "LeaseFlow: Not lessor");
        _;
    }
    
    modifier leaseExists(uint256 leaseId) {
        require(leaseId < _nextLeaseId, "LeaseFlow: Lease does not exist");
        _;
    }
    
    modifier leaseActive(uint256 leaseId) {
        require(leases[leaseId].isActive, "LeaseFlow: Lease not active");
        require(!leases[leaseId].isTerminated, "LeaseFlow: Lease terminated");
        require(!leases[leaseId].isCompleted, "LeaseFlow: Lease completed");
        _;
    }
    
    modifier validToken(address token) {
        require(authorizedTokens[token], "LeaseFlow: Token not authorized");
        _;
    }
    
    // ============ Constructor ============
    
    constructor() {
        // Initialize with common tokens as authorized
        authorizedTokens[address(0)] = true; // ETH
    }
    
    // ============ External Functions ============
    
    /**
     * @notice Creates a new lease agreement
     * @param lessee Address of the lessee
     * @param paymentToken Token used for payments (address(0) for ETH)
     * @param monthlyPayment Monthly payment amount
     * @param securityDeposit Security deposit amount
     * @param durationMonths Duration in months
     * @param earlyTerminationFeeBps Early termination fee in basis points
     * @param fixedPenalty Fixed penalty amount (0 if not used)
     */
    function createLease(
        address lessee,
        address paymentToken,
        uint256 monthlyPayment,
        uint256 securityDeposit,
        uint256 durationMonths,
        uint256 earlyTerminationFeeBps,
        uint256 fixedPenalty
    ) external whenNotPaused returns (uint256 leaseId) {
        require(lessee != address(0), "LeaseFlow: Invalid lessee");
        require(lessee != msg.sender, "LeaseFlow: Cannot lease to self");
        require(monthlyPayment > 0, "LeaseFlow: Invalid payment");
        require(securityDeposit > 0, "LeaseFlow: Invalid deposit");
        require(durationMonths > 0, "LeaseFlow: Invalid duration");
        require(authorizedTokens[paymentToken], "LeaseFlow: Token not authorized");
        require(
            (earlyTerminationFeeBps > 0 && fixedPenalty == 0) || 
            (earlyTerminationFeeBps == 0 && fixedPenalty > 0) ||
            (earlyTerminationFeeBps == 0 && fixedPenalty == 0),
            "LeaseFlow: Invalid penalty config"
        );
        require(earlyTerminationFeeBps <= BPS_BASE, "LeaseFlow: BPS exceeds base");
        
        leaseId = _nextLeaseId++;
        uint256 startTime = block.timestamp;
        uint256 endTime = startTime + (durationMonths * SECONDS_PER_MONTH);
        
        leases[leaseId] = Lease({
            lessor: msg.sender,
            lessee: lessee,
            paymentToken: paymentToken,
            monthlyPayment: monthlyPayment,
            securityDeposit: securityDeposit,
            startTime: startTime,
            endTime: endTime,
            lastPaymentTime: startTime,
            earlyTerminationFeeBps: earlyTerminationFeeBps,
            fixedPenalty: fixedPenalty,
            isActive: true,
            isTerminated: false,
            isCompleted: false
        });
        
        emit LeaseCreated(
            leaseId,
            msg.sender,
            lessee,
            paymentToken,
            monthlyPayment,
            securityDeposit,
            startTime,
            endTime,
            earlyTerminationFeeBps,
            fixedPenalty
        );
    }
    
    /**
     * @notice Executes early termination of a lease with penalty calculations
     * @param leaseId The lease ID to terminate
     */
    function executeEarlyTermination(uint256 leaseId) 
        external 
        nonReentrant 
        whenNotPaused 
        leaseExists(leaseId) 
        leaseActive(leaseId) 
        onlyLessee(leaseId) 
    {
        Lease storage lease = leases[leaseId];
        
        // Calculate penalty based on configuration
        uint256 penaltyAmount = _calculateEarlyTerminationPenalty(leaseId);
        
        // Get the deposited amount for this lease
        uint256 depositedAmount = escrowVault.leaseDeposits[leaseId];
        
        // Ensure deposit is sufficient for penalty
        uint256 actualPenalty = Math.min(penaltyAmount, depositedAmount);
        uint256 remainingDeposit = depositedAmount - actualPenalty;
        
        // Check if penalty exceeds deposit and handle default
        if (penaltyAmount > depositedAmount) {
            uint256 defaultedAmount = penaltyAmount - depositedAmount;
            defaultedBalances[lease.lessee] += defaultedAmount;
            
            emit DefaultedBalanceRecorded(
                lease.lessee,
                defaultedAmount,
                block.timestamp
            );
        }
        
        // Transfer penalty to lessor
        if (actualPenalty > 0) {
            _transferFunds(
                lease.paymentToken,
                address(this),
                lease.lessor,
                actualPenalty
            );
        }
        
        // Refund remaining deposit to lessee
        if (remainingDeposit > 0) {
            _transferFunds(
                lease.paymentToken,
                address(this),
                lease.lessee,
                remainingDeposit
            );
        }
        
        // Update escrow vault
        escrowVault.totalLocked -= depositedAmount;
        escrowVault.leaseDeposits[leaseId] = 0;
        
        // Update lease status
        lease.isTerminated = true;
        lease.isActive = false;
        
        uint256 durationRemaining = lease.endTime > block.timestamp ? 
            lease.endTime - block.timestamp : 0;
        
        emit EarlyTerminationExecuted(
            leaseId,
            lease.lessee,
            lease.lessor,
            actualPenalty,
            remainingDeposit,
            durationRemaining,
            block.timestamp
        );
    }
    
    /**
     * @notice Deposits security deposit for a lease
     * @param leaseId The lease ID
     */
    function depositSecurity(uint256 leaseId) 
        external 
        payable 
        nonReentrant 
        whenNotPaused 
        leaseExists(leaseId) 
        leaseActive(leaseId) 
    {
        Lease storage lease = leases[leaseId];
        require(msg.sender == lease.lessee, "LeaseFlow: Only lessee can deposit");
        
        uint256 depositAmount = lease.paymentToken == address(0) ? 
            msg.value : _handleTokenPayment(lease.paymentToken, lease.securityDeposit);
        
        require(depositAmount == lease.securityDeposit, "LeaseFlow: Incorrect deposit amount");
        
        escrowVault.totalDeposited += depositAmount;
        escrowVault.totalLocked += depositAmount;
        escrowVault.leaseDeposits[leaseId] = depositAmount;
    }
    
    /**
     * @notice Processes monthly payment
     * @param leaseId The lease ID
     */
    function processPayment(uint256 leaseId) 
        external 
        payable 
        nonReentrant 
        whenNotPaused 
        leaseExists(leaseId) 
        leaseActive(leaseId) 
    {
        Lease storage lease = leases[leaseId];
        require(msg.sender == lease.lessee, "LeaseFlow: Only lessee can pay");
        
        uint256 paymentAmount = lease.paymentToken == address(0) ? 
            msg.value : _handleTokenPayment(lease.paymentToken, lease.monthlyPayment);
        
        require(paymentAmount == lease.monthlyPayment, "LeaseFlow: Incorrect payment amount");
        
        // Transfer payment to lessor
        _transferFunds(
            lease.paymentToken,
            address(this),
            lease.lessor,
            paymentAmount
        );
        
        lease.lastPaymentTime = block.timestamp;
        
        emit PaymentProcessed(leaseId, lease.lessee, paymentAmount, block.timestamp);
    }
    
    /**
     * @notice Completes a lease and refunds deposit
     * @param leaseId The lease ID
     */
    function completeLease(uint256 leaseId) 
        external 
        nonReentrant 
        whenNotPaused 
        leaseExists(leaseId) 
        leaseActive(leaseId) 
    {
        Lease storage lease = leases[leaseId];
        require(block.timestamp >= lease.endTime, "LeaseFlow: Lease not ended");
        
        uint256 depositedAmount = escrowVault.leaseDeposits[leaseId];
        
        // Refund full deposit
        if (depositedAmount > 0) {
            _transferFunds(
                lease.paymentToken,
                address(this),
                lease.lessee,
                depositedAmount
            );
        }
        
        // Update escrow and lease status
        escrowVault.totalLocked -= depositedAmount;
        escrowVault.leaseDeposits[leaseId] = 0;
        lease.isCompleted = true;
        lease.isActive = false;
        
        emit LeaseCompleted(leaseId, lease.lessee, depositedAmount);
    }
    
    // ============ View Functions ============
    
    /**
     * @notice Calculates early termination penalty
     * @param leaseId The lease ID
     * @return penaltyAmount The calculated penalty
     */
    function calculateEarlyTerminationPenalty(uint256 leaseId) 
        external 
        view 
        leaseExists(leaseId) 
        returns (uint256 penaltyAmount) 
    {
        return _calculateEarlyTerminationPenalty(leaseId);
    }
    
    /**
     * @notice Gets lease information
     * @param leaseId The lease ID
     * @return Lease struct
     */
    function getLease(uint256 leaseId) 
        external 
        view 
        leaseExists(leaseId) 
        returns (Lease memory) 
    {
        return leases[leaseId];
    }
    
    /**
     * @notice Gets remaining lease duration
     * @param leaseId The lease ID
     * @return remainingDuration Remaining duration in seconds
     */
    function getRemainingDuration(uint256 leaseId) 
        external 
        view 
        leaseExists(leaseId) 
        returns (uint256 remainingDuration) 
    {
        Lease memory lease = leases[leaseId];
        if (block.timestamp >= lease.endTime) {
            return 0;
        }
        return lease.endTime - block.timestamp;
    }
    
    /**
     * @notice Gets remaining unpaid lease value
     * @param leaseId The lease ID
     * @return remainingValue Total remaining payments
     */
    function getRemainingLeaseValue(uint256 leaseId) 
        external 
        view 
        leaseExists(leaseId) 
        returns (uint256 remainingValue) 
    {
        Lease memory lease = leases[leaseId];
        uint256 remainingDuration = lease.endTime > block.timestamp ? 
            lease.endTime - block.timestamp : 0;
        
        uint256 remainingMonths = remainingDuration / SECONDS_PER_MONTH;
        return remainingMonths * lease.monthlyPayment;
    }
    
    // ============ Internal Functions ============
    
    /**
     * @notice Internal function to calculate early termination penalty
     */
    function _calculateEarlyTerminationPenalty(uint256 leaseId) 
        internal 
        view 
        returns (uint256 penaltyAmount) 
    {
        Lease memory lease = leases[leaseId];
        
        // Fixed penalty
        if (lease.fixedPenalty > 0) {
            return lease.fixedPenalty;
        }
        
        // Percentage-based penalty
        if (lease.earlyTerminationFeeBps > 0) {
            uint256 remainingValue = this.getRemainingLeaseValue(leaseId);
            return (remainingValue * lease.earlyTerminationFeeBps) / BPS_BASE;
        }
        
        return 0;
    }
    
    /**
     * @notice Handles ERC20 token payment
     */
    function _handleTokenPayment(address token, uint256 amount) 
        internal 
        returns (uint256) 
    {
        uint256 balanceBefore = IERC20(token).balanceOf(address(this));
        IERC20(token).transferFrom(msg.sender, address(this), amount);
        uint256 balanceAfter = IERC20(token).balanceOf(address(this));
        return balanceAfter - balanceBefore;
    }
    
    /**
     * @notice Transfers funds (ETH or ERC20)
     */
    function _transferFunds(
        address token,
        address from,
        address to,
        uint256 amount
    ) internal {
        if (token == address(0)) {
            // ETH transfer
            require(address(this).balance >= amount, "LeaseFlow: Insufficient ETH");
            (bool success, ) = payable(to).call{value: amount}("");
            require(success, "LeaseFlow: ETH transfer failed");
        } else {
            // ERC20 transfer
            uint256 balance = IERC20(token).balanceOf(from);
            require(balance >= amount, "LeaseFlow: Insufficient token balance");
            bool success = IERC20(token).transfer(to, amount);
            require(success, "LeaseFlow: Token transfer failed");
        }
    }
    
    // ============ Admin Functions ============
    
    /**
     * @notice Authorizes a token for use in leases
     * @param token The token address
     * @param authorized Whether to authorize
     */
    function authorizeToken(address token, bool authorized) external onlyOwner {
        authorizedTokens[token] = authorized;
    }
    
    /**
     * @notice Pauses the contract
     */
    function pause() external onlyOwner {
        _pause();
    }
    
    /**
     * @notice Unpauses the contract
     */
    function unpause() external onlyOwner {
        _unpause();
    }
    
    /**
     * @notice Emergency function to clear defaulted balance
     * @param lessee The lessee address
     */
    function clearDefaultedBalance(address lessee) external onlyOwner {
        defaultedBalances[lessee] = 0;
    }
    
    // ============ Receive Function ============
    
    receive() external payable {
        // Allow contract to receive ETH
    }
}
