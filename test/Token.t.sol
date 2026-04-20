// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {Token} from "../src/Token.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

contract TokenTest is Test {
    Token token;
    address owner = makeAddr("owner");
    address alice = makeAddr("alice");
    address bob   = makeAddr("bob");

    uint256 constant MAX_SUPPLY   = 1_000_000e18;
    uint256 constant INITIAL_MINT = 100_000e18;

    function setUp() public {
        token = new Token("CappedToken", "CAP", MAX_SUPPLY, INITIAL_MINT, owner);
    }

    function test_InitialState() public view {
        assertEq(token.name(), "CappedToken");
        assertEq(token.symbol(), "CAP");
        assertEq(token.totalSupply(), INITIAL_MINT);
        assertEq(token.balanceOf(owner), INITIAL_MINT);
        assertEq(token.MAX_SUPPLY(), MAX_SUPPLY);
        assertEq(token.owner(), owner);
    }

    function test_OwnerCanMint() public {
        vm.prank(owner);
        token.mint(alice, 500e18);
        assertEq(token.balanceOf(alice), 500e18);
        assertEq(token.totalSupply(), INITIAL_MINT + 500e18);
    }

    function test_NonOwnerCannotMint() public {
        vm.prank(alice);
        vm.expectRevert(
            abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, alice)
        );
        token.mint(alice, 500e18);
    }

    function test_CannotMintAboveCap() public {
        uint256 remaining = MAX_SUPPLY - INITIAL_MINT;
        vm.prank(owner);
        vm.expectRevert(
            abi.encodeWithSelector(
                Token.MaxSupplyExceeded.selector,
                INITIAL_MINT + remaining + 1,
                MAX_SUPPLY
            )
        );
        token.mint(alice, remaining + 1);
    }

    function test_CanMintExactlyToCap() public {
        uint256 remaining = MAX_SUPPLY - INITIAL_MINT;
        vm.prank(owner);
        token.mint(alice, remaining);
        assertEq(token.totalSupply(), MAX_SUPPLY);
    }

    function test_Transfer() public {
        vm.prank(owner);
        token.transfer(alice, 1_000e18);
        assertEq(token.balanceOf(alice), 1_000e18);
        assertEq(token.balanceOf(owner), INITIAL_MINT - 1_000e18);
    }

    function test_TransferFromWithAllowance() public {
        vm.prank(owner);
        token.approve(alice, 1_000e18);
        vm.prank(alice);
        token.transferFrom(owner, bob, 400e18);
        assertEq(token.balanceOf(bob), 400e18);
        assertEq(token.allowance(owner, alice), 600e18);
    }

    function test_Burn() public {
        vm.prank(owner);
        token.burn(10_000e18);
        assertEq(token.totalSupply(), INITIAL_MINT - 10_000e18);
        assertEq(token.balanceOf(owner), INITIAL_MINT - 10_000e18);
    }

    function test_ConstructorRevertsIfInitialExceedsCap() public {
        vm.expectRevert(
            abi.encodeWithSelector(
                Token.MaxSupplyExceeded.selector,
                MAX_SUPPLY + 1,
                MAX_SUPPLY
            )
        );
        new Token("X", "X", MAX_SUPPLY, MAX_SUPPLY + 1, owner);
    }

    /// @dev invariant: no sequence of owner mints should ever exceed MAX_SUPPLY.
    function testFuzz_MintNeverExceedsCap(uint256 amount) public {
        amount = bound(amount, 0, MAX_SUPPLY - INITIAL_MINT);
        vm.prank(owner);
        token.mint(alice, amount);
        assertLe(token.totalSupply(), MAX_SUPPLY);
    }
}
