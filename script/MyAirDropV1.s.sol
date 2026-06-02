// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {IERC20} from "@openzeppelin/token/ERC20/IERC20.sol";
import {Script} from "forge-std/Script.sol";

import {MyAirDropV1} from "../src/MyAirDropV1.sol";

contract MyAirDropV1Script is Script {
    MyAirDropV1 public myAirDrop;

    function setUp() public {}

    function run() public {
        uint256 pk = vm.envUint("PRIVATE_KEY");
        vm.startBroadcast(pk);
        address deployer = vm.addr(pk);

        myAirDrop = new MyAirDropV1(deployer, IERC20(0x5e72B9BcbDcE457AD8F183391489F58888Cbf159));

        vm.stopBroadcast();
    }
}