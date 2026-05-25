// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {Script} from "forge-std/Script.sol";
import {MyTokenStakingRewardsV1} from "../src/MyTokenStakingRewardsV1.sol";
import {IERC20} from "@openzeppelin/token/ERC20/IERC20.sol";

contract MyTokenStakingRewardsV1Script is Script {

    MyTokenStakingRewardsV1 public token;

    function setUp() public {

    }

    function run() public {
        uint256 pk = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(pk);
        token = new MyTokenStakingRewardsV1(IERC20(0x94bCA58D90126718DAA20a98e260A6709002242E));
        vm.stopBroadcast();
    }
}