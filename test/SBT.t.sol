// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {SBT} from "../contracts/SBT.sol";

contract SBTTest is Test {
    SBT public soul;

    address public user = makeAddr("user");
    address public user2 = makeAddr("user2");

    function setUp() public {
        soul = new SBT("Soulbound ", "SBT", true);
    }

    function test_mint() public {
        vm.startBroadcast(user);
        soul.mint();
        assertEq(soul.balanceOf(user), 1);
        assertEq(soul.ownerOf(1), user);
        vm.stopBroadcast();
    }

    function test_mintTwice_shouldRevert() public {
        vm.startBroadcast(user);
        soul.mint();
        vm.expectRevert("Already has Soul");
        soul.mint();
        vm.stopBroadcast();
    }

    function test_tokenURI() public {
        vm.startBroadcast(user);
        soul.mint();
        assertEq(soul.tokenURI(1), "https://api.yourproject.com/soul/1");
        vm.stopBroadcast();
    }
}
