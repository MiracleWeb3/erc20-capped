// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {ERC20Burnable} from "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @title  CappedToken — capped ERC-20 with owner-gated minting
/// @notice MAX_SUPPLY is immutable: the owner can mint up to the cap
///         but can never raise it. Clients can verify this on Etherscan.
contract Token is ERC20, ERC20Burnable, Ownable {
    uint256 public immutable MAX_SUPPLY;

    /// @dev Reverts minting once it would push totalSupply past the cap.
    error MaxSupplyExceeded(uint256 attempted, uint256 maxSupply);

    constructor(
        string memory name_,
        string memory symbol_,
        uint256 maxSupply_,
        uint256 initialMint_,
        address initialOwner_
    ) ERC20(name_, symbol_) Ownable(initialOwner_) {
        if (initialMint_ > maxSupply_) {
            revert MaxSupplyExceeded(initialMint_, maxSupply_);
        }
        MAX_SUPPLY = maxSupply_;
        if (initialMint_ > 0) {
            _mint(initialOwner_, initialMint_);
        }
    }

    function mint(address to, uint256 amount) external onlyOwner {
        uint256 attempted = totalSupply() + amount;
        if (attempted > MAX_SUPPLY) {
            revert MaxSupplyExceeded(attempted, MAX_SUPPLY);
        }
        _mint(to, amount);
    }
}
