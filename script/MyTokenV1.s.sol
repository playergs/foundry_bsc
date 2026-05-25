// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Script} from "forge-std/Script.sol";
import {MyTokenV1} from "../src/MyTokenV1.sol";

contract MyTokenV1Script is Script {

    MyTokenV1 public myTokenV1;

    function setUp() public {

    }

    function run() public {
        uint256 pk = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(pk);

        vm.startBroadcast(pk);

        myTokenV1 = new MyTokenV1(deployer, "MyToken", "MTK", 200000000);

        vm.stopBroadcast();
    }

}