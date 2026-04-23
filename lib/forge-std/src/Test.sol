// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./console.sol";
import "./Vm.sol";

contract Test {
    Vm public constant vm = Vm(address(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D));

    event log(string);
    event logs(bytes);
    event log_address(address);
    event log_bytes32(bytes32);
    event log_int(int);
    event log_uint(uint);
    event log_bytes(bytes);
    event log_string(string);
    event log_named_address(string key, address val);
    event log_named_bytes32(string key, bytes32 val);
    event log_named_int(string key, int val);
    event log_named_uint(string key, uint val);
    event log_named_bytes(string key, bytes val);
    event log_named_string(string key, string val);

    bool private _failed;

    function assertTrue(bool condition, string memory err) internal {
        if (!condition) {
            _failed = true;
            emit log(err);
            fail();
        }
    }

    function assertTrue(bool condition) internal {
        assertTrue(condition, "Assertion failed");
    }

    function assertEq(uint256 a, uint256 b, string memory err) internal {
        if (a != b) {
            _failed = true;
            emit log_named_uint("Expected", b);
            emit log_named_uint("Actual", a);
            emit log(err);
            fail();
        }
    }

    function assertEq(uint256 a, uint256 b) internal {
        assertEq(a, b, "Assertion failed");
    }

    function assertEq(int256 a, int256 b, string memory err) internal {
        if (a != b) {
            _failed = true;
            emit log_named_int("Expected", b);
            emit log_named_int("Actual", a);
            emit log(err);
            fail();
        }
    }

    function assertEq(int256 a, int256 b) internal {
        assertEq(a, b, "Assertion failed");
    }

    function assertEq(address a, address b, string memory err) internal {
        if (a != b) {
            _failed = true;
            emit log_named_address("Expected", b);
            emit log_named_address("Actual", a);
            emit log(err);
            fail();
        }
    }

    function assertEq(address a, address b) internal {
        assertEq(a, b, "Assertion failed");
    }

    function assertEq(bytes32 a, bytes32 b, string memory err) internal {
        if (a != b) {
            _failed = true;
            emit log_named_bytes32("Expected", b);
            emit log_named_bytes32("Actual", a);
            emit log(err);
            fail();
        }
    }

    function assertEq(bytes32 a, bytes32 b) internal {
        assertEq(a, b, "Assertion failed");
    }

    function assertEq(bytes memory a, bytes memory b, string memory err) internal {
        if (keccak256(a) != keccak256(b)) {
            _failed = true;
            emit log_named_bytes("Expected", b);
            emit log_named_bytes("Actual", a);
            emit log(err);
            fail();
        }
    }

    function assertEq(bytes memory a, bytes memory b) internal {
        assertEq(a, b, "Assertion failed");
    }

    function assertEq(string memory a, string memory b, string memory err) internal {
        if (keccak256(bytes(a)) != keccak256(bytes(b))) {
            _failed = true;
            emit log_named_string("Expected", b);
            emit log_named_string("Actual", a);
            emit log(err);
            fail();
        }
    }

    function assertEq(string memory a, string memory b) internal {
        assertEq(a, b, "Assertion failed");
    }

    function fail() internal {
        if (vm.isPersistent()) {
            vm.fail();
        } else {
            _failed = true;
            emit log("Test failed");
        }
    }

    function _checkFailed() internal {
        if (_failed) {
            revert("Test failed");
        }
    }

    modifier mayFail {
        _;
        _checkFailed();
    }

    function setUp() virtual public {
    }

    function tearDown() virtual public {
    }

    // Cheatcodes interface
    function prank(address) internal virtual returns (address);
    function expectRevert(bytes calldata) internal virtual;
    function expectEmit(bool, bool, bool, bool) internal virtual;
    function warp(uint256) internal virtual;
    function roll(uint256) internal virtual;
}
