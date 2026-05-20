// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {ERC20Demo} from "../src/ERC20Demo.sol";

contract ERC20DemoTest is Test {
    ERC20Demo public erc20Demo;

    address private owner = address(0x1);
    address private user = address(0x2);

    function setUp() public {
        vm.prank(owner);
        erc20Demo = new ERC20Demo("MyToken", "MTK", 20);
    }

    function test_NameAndSymbol() public view {
        assertEq(erc20Demo.name(), "MyToken");
        assertEq(erc20Demo.symbol(), "MTK");
    }

    function test_InitialSupply() public view {
        assertEq(erc20Demo.totalSupply(), 20 * 10 ** erc20Demo.decimals());
        assertEq(erc20Demo.balanceOf(owner), 20 * 10 ** erc20Demo.decimals());
    }
}
