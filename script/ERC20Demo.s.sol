// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Script} from "forge-std/Script.sol";
import {ERC20Demo} from "../src/ERC20Demo.sol";

contract ERC20DemoScript is Script {
    ERC20Demo public erc20Demo;

    function setUp() public {}

    function run() public {
        // uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");

        // vm.startBroadcast(deployerPrivateKey);
        vm.startBroadcast();

        erc20Demo = new ERC20Demo("MyToken", "MTK", 20);

        vm.stopBroadcast();
    }
}
