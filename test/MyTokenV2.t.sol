// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {MyTokenV2} from "../src/MyTokenV2.sol";

contract MyTokenV2Test is Test {
    MyTokenV2 public myTokenV2;

    address private owner = address(0x1);
    address private user = address(0x2);

    function setUp() public {
        vm.prank(owner);
        myTokenV2 = new MyTokenV2(owner, "MyToken", "MTK", 20, 100);
    }

    function test_NameAndSymbol() public view {
        assertEq(myTokenV2.name(), "MyToken");
        assertEq(myTokenV2.symbol(), "MTK");
    }

    function test_InitialSupply() public view {
        assertEq(myTokenV2.totalSupply(), 20 * 10 ** myTokenV2.decimals());
        assertEq(myTokenV2.balanceOf(owner), 20 * 10 ** myTokenV2.decimals());
    }
}
