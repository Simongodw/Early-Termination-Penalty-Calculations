// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

library console {
    address constant CONSOLE_ADDRESS = address(0x000000000000000000636F6e736F6c652e6c6f67);

    function log() internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log()"));
    }

    function logInt(int256 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(int256)", p0));
    }

    function logUint(uint256 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(uint256)", p0));
    }

    function logString(string memory p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(string)", p0));
    }

    function logBool(bool p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bool)", p0));
    }

    function logAddress(address p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(address)", p0));
    }

    function logBytes(bytes memory p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes)", p0));
    }

    function logBytes1(bytes1 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes1)", p0));
    }

    function logBytes2(bytes2 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes2)", p0));
    }

    function logBytes3(bytes3 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes3)", p0));
    }

    function logBytes4(bytes4 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes4)", p0));
    }

    function logBytes5(bytes5 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes5)", p0));
    }

    function logBytes6(bytes6 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes6)", p0));
    }

    function logBytes7(bytes7 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes7)", p0));
    }

    function logBytes8(bytes8 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes8)", p0));
    }

    function logBytes9(bytes9 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes9)", p0));
    }

    function logBytes10(bytes10 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes10)", p0));
    }

    function logBytes11(bytes11 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes11)", p0));
    }

    function logBytes12(bytes12 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes12)", p0));
    }

    function logBytes13(bytes13 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes13)", p0));
    }

    function logBytes14(bytes14 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes14)", p0));
    }

    function logBytes15(bytes15 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes15)", p0));
    }

    function logBytes16(bytes16 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes16)", p0));
    }

    function logBytes17(bytes17 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes17)", p0));
    }

    function logBytes18(bytes18 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes18)", p0));
    }

    function logBytes19(bytes19 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes19)", p0));
    }

    function logBytes20(bytes20 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes20)", p0));
    }

    function logBytes21(bytes21 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes21)", p0));
    }

    function logBytes22(bytes22 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes22)", p0));
    }

    function logBytes23(bytes23 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes23)", p0));
    }

    function logBytes24(bytes24 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes24)", p0));
    }

    function logBytes25(bytes25 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes25)", p0));
    }

    function logBytes26(bytes26 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes26)", p0));
    }

    function logBytes27(bytes27 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes27)", p0));
    }

    function logBytes28(bytes28 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes28)", p0));
    }

    function logBytes29(bytes29 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes29)", p0));
    }

    function logBytes30(bytes30 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes30)", p0));
    }

    function logBytes31(bytes31 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes31)", p0));
    }

    function logBytes32(bytes32 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log(bytes32)", p0));
    }

    function log_uint(uint256 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_uint(uint256)", p0));
    }

    function log_int(int256 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_int(int256)", p0));
    }

    function log_string(string memory p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_string(string)", p0));
    }

    function log_bool(bool p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bool(bool)", p0));
    }

    function log_address(address p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_address(address)", p0));
    }

    function log_bytes(bytes memory p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes(bytes)", p0));
    }

    function log_bytes1(bytes1 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes1(bytes1)", p0));
    }

    function log_bytes2(bytes2 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes2(bytes2)", p0));
    }

    function log_bytes3(bytes3 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes3(bytes3)", p0));
    }

    function log_bytes4(bytes4 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes4(bytes4)", p0));
    }

    function log_bytes5(bytes5 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes5(bytes5)", p0));
    }

    function log_bytes6(bytes6 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes6(bytes6)", p0));
    }

    function log_bytes7(bytes7 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes7(bytes7)", p0));
    }

    function log_bytes8(bytes8 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes8(bytes8)", p0));
    }

    function log_bytes9(bytes9 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes9(bytes9)", p0));
    }

    function log_bytes10(bytes10 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes10(bytes10)", p0));
    }

    function log_bytes11(bytes11 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes11(bytes11)", p0));
    }

    function log_bytes12(bytes12 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes12(bytes12)", p0));
    }

    function log_bytes13(bytes13 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes13(bytes13)", p0));
    }

    function log_bytes14(bytes14 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes14(bytes14)", p0));
    }

    function log_bytes15(bytes15 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes15(bytes15)", p0));
    }

    function log_bytes16(bytes16 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes16(bytes16)", p0));
    }

    function log_bytes17(bytes17 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes17(bytes17)", p0));
    }

    function log_bytes18(bytes18 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes18(bytes18)", p0));
    }

    function log_bytes19(bytes19 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes19(bytes19)", p0));
    }

    function log_bytes20(bytes20 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes20(bytes20)", p0));
    }

    function log_bytes21(bytes21 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes21(bytes21)", p0));
    }

    function log_bytes22(bytes22 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes22(bytes22)", p0));
    }

    function log_bytes23(bytes23 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes23(bytes23)", p0));
    }

    function log_bytes24(bytes24 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes24(bytes24)", p0));
    }

    function log_bytes25(bytes25 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes25(bytes25)", p0));
    }

    function log_bytes26(bytes26 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes26(bytes26)", p0));
    }

    function log_bytes27(bytes27 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes27(bytes27)", p0));
    }

    function log_bytes28(bytes28 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes28(bytes28)", p0));
    }

    function log_bytes29(bytes29 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes29(bytes29)", p0));
    }

    function log_bytes30(bytes30 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes30(bytes30)", p0));
    }

    function log_bytes31(bytes31 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes31(bytes31)", p0));
    }

    function log_bytes32(bytes32 p0) internal pure {
        address(CONSOLE_ADDRESS).staticcall(abi.encodeWithSignature("log_bytes32(bytes32)", p0));
    }
}
