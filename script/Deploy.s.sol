// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script} from "forge-std/Script.sol";
import {Token} from "../src/Token.sol";

contract Deploy is Script {
    function run() external returns (Token token) {
        uint256 pk = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(pk);

        uint256 maxSupply   = 1_000_000e18;
        uint256 initialMint = 100_000e18;

        vm.startBroadcast(pk);
        token = new Token("CappedToken", "CAP", maxSupply, initialMint, deployer);
        vm.stopBroadcast();
    }
}
