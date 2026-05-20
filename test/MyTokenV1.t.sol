// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {MyTokenV1} from "../src/MyTokenV1.sol";

contract MyTokenV1Test is Test {
    MyTokenV1 public myTokenV1;

    address private owner = address(0x1);
    address private user = address(0x2);

    function setUp() public {
        vm.prank(owner);
        myTokenV1 = new MyTokenV1(owner, "MyToken", "MTK", 20);
    }

    function test_NameAndSymbol() public view {
        assertEq(myTokenV1.name(), "MyToken");
        assertEq(myTokenV1.symbol(), "MTK");
    }

    function test_InitialSupply() public view {
        assertEq(myTokenV1.totalSupply(), 20 * 10 ** myTokenV1.decimals());
        assertEq(myTokenV1.balanceOf(owner), 20 * 10 ** myTokenV1.decimals());
    }
}
