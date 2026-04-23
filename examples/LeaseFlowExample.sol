// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "../src/LeaseFlow.sol";
import "../lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";

/**
 * @title LeaseFlow Example Usage
 * @notice Demonstrates practical usage of the LeaseFlow Protocol
 * @dev This contract shows how to integrate and use LeaseFlow in real scenarios
 */
contract LeaseFlowExample {
    LeaseFlow public immutable leaseFlow;
    IERC20 public immutable paymentToken;
    
    struct LeaseExample {
        uint256 leaseId;
        address lessor;
        address lessee;
        uint256 monthlyPayment;
        uint256 securityDeposit;
        uint256 duration;
        uint256 earlyTerminationFeeBps;
        uint256 fixedPenalty;
        string description;
    }
    
    LeaseExample[] public leaseExamples;
    mapping(uint256 => bool) public isExampleLease;
    
    event ExampleLeaseCreated(
        uint256 indexed leaseId,
        string description,
        uint256 monthlyPayment,
        uint256 earlyTerminationFeeBps
    );
    
    constructor(address _leaseFlow, address _paymentToken) {
        leaseFlow = LeaseFlow(_leaseFlow);
        paymentToken = IERC20(_paymentToken);
    }
    
    /**
     * @notice Creates an example lease with 20% early termination penalty
     * @dev Demonstrates percentage-based penalty configuration
     */
    function createExampleLease1() external returns (uint256 leaseId) {
        leaseId = leaseFlow.createLease(
            msg.sender,                    // lessee
            address(paymentToken),         // payment token
            1000 ether,                    // $1000 monthly payment
            3000 ether,                    // $3000 security deposit
            12,                            // 12 months duration
            2000,                          // 20% early termination fee
            0                              // no fixed penalty
        );
        
        leaseExamples.push(LeaseExample({
            leaseId: leaseId,
            lessor: address(this),
            lessee: msg.sender,
            monthlyPayment: 1000 ether,
            securityDeposit: 3000 ether,
            duration: 12,
            earlyTerminationFeeBps: 2000,
            fixedPenalty: 0,
            description: "Standard 12-month lease with 20% early termination penalty"
        }));
        
        isExampleLease[leaseId] = true;
        
        emit ExampleLeaseCreated(leaseId, "Standard 12-month lease", 1000 ether, 2000);
        
        return leaseId;
    }
    
    /**
     * @notice Creates an example lease with fixed penalty
     * @dev Demonstrates fixed penalty configuration
     */
    function createExampleLease2() external returns (uint256 leaseId) {
        leaseId = leaseFlow.createLease(
            msg.sender,
            address(paymentToken),
            2000 ether,                    // $2000 monthly payment
            6000 ether,                    // $6000 security deposit
            24,                            // 24 months duration
            0,                             // no percentage fee
            1500 ether                     // $1500 fixed penalty
        );
        
        leaseExamples.push(LeaseExample({
            leaseId: leaseId,
            lessor: address(this),
            lessee: msg.sender,
            monthlyPayment: 2000 ether,
            securityDeposit: 6000 ether,
            duration: 24,
            earlyTerminationFeeBps: 0,
            fixedPenalty: 1500 ether,
            description: "Premium 24-month lease with $1500 fixed early termination penalty"
        }));
        
        isExampleLease[leaseId] = true;
        
        emit ExampleLeaseCreated(leaseId, "Premium 24-month lease", 2000 ether, 0);
        
        return leaseId;
    }
    
    /**
     * @notice Creates an example lease with high penalty for early termination
     * @dev Demonstrates strict lease terms
     */
    function createExampleLease3() external returns (uint256 leaseId) {
        leaseId = leaseFlow.createLease(
            msg.sender,
            address(paymentToken),
            500 ether,                     // $500 monthly payment
            1500 ether,                    // $1500 security deposit
            6,                             // 6 months duration
            5000,                          // 50% early termination fee
            0                              // no fixed penalty
        });
        
        leaseExamples.push(LeaseExample({
            leaseId: leaseId,
            lessor: address(this),
            lessee: msg.sender,
            monthlyPayment: 500 ether,
            securityDeposit: 1500 ether,
            duration: 6,
            earlyTerminationFeeBps: 5000,
            fixedPenalty: 0,
            description: "Short-term 6-month lease with 50% early termination penalty"
        }));
        
        isExampleLease[leaseId] = true;
        
        emit ExampleLeaseCreated(leaseId, "Short-term strict lease", 500 ether, 5000);
        
        return leaseId;
    }
    
    /**
     * @notice Demonstrates early termination with penalty calculation
     * @param leaseId The lease to terminate
     */
    function demonstrateEarlyTermination(uint256 leaseId) external {
        require(isExampleLease[leaseId], "Not an example lease");
        
        LeaseFlow.Lease memory lease = leaseFlow.getLease(leaseId);
        require(lease.lessee == msg.sender, "Not the lessee");
        
        // Calculate penalty before termination
        uint256 penalty = leaseFlow.calculateEarlyTerminationPenalty(leaseId);
        uint256 remainingValue = leaseFlow.getRemainingLeaseValue(leaseId);
        uint256 remainingDuration = leaseFlow.getRemainingDuration(leaseId);
        
        // Execute early termination
        leaseFlow.executeEarlyTermination(leaseId);
        
        // Log the results for demonstration
        emit EarlyTerminationDemo(
            leaseId,
            penalty,
            remainingValue,
            remainingDuration,
            block.timestamp
        );
    }
    
    /**
     * @notice Shows penalty calculation at different completion points
     * @param leaseId The lease to analyze
     */
    function analyzePenaltyAtCompletionPoints(uint256 leaseId) external view returns (
        uint256 penaltyAt10Percent,
        uint256 penaltyAt50Percent,
        uint256 penaltyAt90Percent
    ) {
        require(isExampleLease[leaseId], "Not an example lease");
        
        LeaseFlow.Lease memory lease = leaseFlow.getLease(leaseId);
        uint256 totalDuration = lease.endTime - lease.startTime;
        
        // Calculate penalties at different completion points
        // Note: This is a simplified calculation for demonstration
        
        // At 10% completion (90% remaining)
        uint256 remainingValue10 = (lease.monthlyPayment * lease.duration * 90) / 100;
        if (lease.earlyTerminationFeeBps > 0) {
            penaltyAt10Percent = (remainingValue10 * lease.earlyTerminationFeeBps) / 10000;
        } else {
            penaltyAt10Percent = lease.fixedPenalty;
        }
        
        // At 50% completion (50% remaining)
        uint256 remainingValue50 = (lease.monthlyPayment * lease.duration * 50) / 100;
        if (lease.earlyTerminationFeeBps > 0) {
            penaltyAt50Percent = (remainingValue50 * lease.earlyTerminationFeeBps) / 10000;
        } else {
            penaltyAt50Percent = lease.fixedPenalty;
        }
        
        // At 90% completion (10% remaining)
        uint256 remainingValue90 = (lease.monthlyPayment * lease.duration * 10) / 100;
        if (lease.earlyTerminationFeeBps > 0) {
            penaltyAt90Percent = (remainingValue90 * lease.earlyTerminationFeeBps) / 10000;
        } else {
            penaltyAt90Percent = lease.fixedPenalty;
        }
    }
    
    /**
     * @notice Gets detailed information about an example lease
     * @param leaseId The lease ID
     */
    function getExampleLeaseDetails(uint256 leaseId) external view returns (
        address lessor,
        address lessee,
        uint256 monthlyPayment,
        uint256 securityDeposit,
        uint256 duration,
        uint256 earlyTerminationFeeBps,
        uint256 fixedPenalty,
        string memory description,
        uint256 currentPenalty,
        uint256 remainingValue,
        uint256 remainingDuration
    ) {
        require(isExampleLease[leaseId], "Not an example lease");
        
        LeaseFlow.Lease memory lease = leaseFlow.getLease(leaseId);
        
        // Find the example details
        for (uint i = 0; i < leaseExamples.length; i++) {
            if (leaseExamples[i].leaseId == leaseId) {
                LeaseExample memory example = leaseExamples[i];
                
                currentPenalty = leaseFlow.calculateEarlyTerminationPenalty(leaseId);
                remainingValue = leaseFlow.getRemainingLeaseValue(leaseId);
                remainingDuration = leaseFlow.getRemainingDuration(leaseId);
                
                return (
                    example.lessor,
                    example.lessee,
                    example.monthlyPayment,
                    example.securityDeposit,
                    example.duration,
                    example.earlyTerminationFeeBps,
                    example.fixedPenalty,
                    example.description,
                    currentPenalty,
                    remainingValue,
                    remainingDuration
                );
            }
        }
        
        revert("Example lease not found");
    }
    
    /**
     * @notice Returns all example leases
     */
    function getAllExampleLeases() external view returns (LeaseExample[] memory) {
        return leaseExamples;
    }
    
    event EarlyTerminationDemo(
        uint256 indexed leaseId,
        uint256 penaltyAmount,
        uint256 remainingValue,
        uint256 remainingDuration,
        uint256 timestamp
    );
}
