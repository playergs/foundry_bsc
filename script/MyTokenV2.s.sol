// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Script} from "forge-std/Script.sol";
import {MyTokenV2} from "../src/MyTokenV2.sol";

contract MyTokenV2Script is Script {

    MyTokenV2 public myTokenV2;

    function setUp() public {

    }

    function run() public {
        uint256 pk = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(pk);

        vm.startBroadcast(pk);

        myTokenV2 = new MyTokenV2(deployer, "MyToken", "MTK", 20, 100);

        vm.stopBroadcast();
    }

}