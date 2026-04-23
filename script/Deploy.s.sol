// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import "forge-std/Script.sol";
import "../src/LeaseFlow.sol";
import "../lib/openzeppelin-contracts/contracts/token/ERC20/IERC20.sol";

/**
 * @title Deploy Script for LeaseFlow Protocol
 * @notice Deploys the LeaseFlow contract and sets up initial configuration
 */
contract DeployScript is Script {
    LeaseFlow public leaseFlow;
    
    function run() external {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);
        
        vm.startBroadcast(deployerPrivateKey);
        
        // Deploy LeaseFlow contract
        leaseFlow = new LeaseFlow();
        
        // Authorize common tokens (ETH is already authorized by default)
        // Add your ERC20 token addresses here as needed
        address[] memory tokens = new address[](2);
        tokens[0] = address(0xA0b86a33E6441a6c8c4a4C4c4c4c4c4c4c4c4c4c); // Example: DAI
        tokens[1] = address(0xdAC17F958D2ee523a2206206994597C13D831ec7); // Example: USDT
        
        for (uint i = 0; i < tokens.length; i++) {
            leaseFlow.authorizeToken(tokens[i], true);
        }
        
        vm.stopBroadcast();
        
        // Log deployment information
        console.log("LeaseFlow deployed at:", address(leaseFlow));
        console.log("Deployer:", deployer);
    }
}
