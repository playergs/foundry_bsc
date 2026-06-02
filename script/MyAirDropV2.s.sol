// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {IERC20} from "@openzeppelin/token/ERC20/IERC20.sol";
import {Script} from "forge-std/Script.sol";

import {MyAirDropV2} from "../src/MyAirDropV2.sol";

contract MyAirDropV2Script is Script {
    MyAirDropV2 public myAirDrop;

    function setUp() public {}

    function run() public {
        uint256 pk = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(pk);
        address deployer = vm.addr(pk);

        myAirDrop = new MyAirDropV2(deployer, IERC20(0x7e810Efd92c72c39523d8680766B67300c5c74ab));

        vm.stopBroadcast();
    }
}