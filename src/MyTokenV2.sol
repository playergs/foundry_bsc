// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {ERC20} from "@openzeppelin/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin/access/Ownable.sol";

contract MyTokenV2 is ERC20, Ownable {

    error ERC20InvalidCap(uint256 cap);

    error ERC20ExceededCap(uint256 increasedSupply, uint256 cap);

    uint256 private immutable _CAP;

    constructor(
        address initialOwner_,
        string memory name_,
        string memory symbol_,
        uint initialSupply_,
        uint256 cap_
    ) ERC20(
        name_,
        symbol_
    ) Ownable(
        initialOwner_
    ) {
        if (cap_ == 0) {
            revert ERC20InvalidCap(cap_);
        }
        _CAP = cap_ * 10 ** decimals();
        _mint(initialOwner_, initialSupply_ * 10 ** decimals());
    }

    function mint(address to, uint256 amount) public onlyOwner {
        _mint(to, amount);
    }

    function version() public pure returns (string memory) {
        return "v2";
    }

    function cap() public view returns (uint256) {
        return _CAP;
    }

    function burn(uint256 amount) public {
        _burn(msg.sender, amount);
    }

    function burnFrom(address account, uint256 amount) public {
        _spendAllowance(account, msg.sender, amount);
        _burn(account, amount);
    }

    function _update(address from, address to, uint256 value) internal override {
        super._update(from, to, value);

        if (from == address(0)) {
            uint256 maxSupply = cap();
            uint256 supply = totalSupply();
            if (supply > maxSupply) {
                revert ERC20ExceededCap(supply, maxSupply);
            }
        }
    }
}