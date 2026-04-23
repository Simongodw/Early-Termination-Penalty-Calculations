// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

interface Vm {
    function prank(address) external;
    function expectRevert(bytes calldata) external;
    function expectEmit(bool, bool, bool, bool) external;
    function warp(uint256) external;
    function roll(uint256) external;
    function fail() external;
    function isPersistent() external returns (bool);
}
