// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import {IERC20} from "@openzeppelin/token/ERC20/IERC20.sol";
import {Ownable} from "@openzeppelin/access/Ownable.sol";

contract MyAirDropV2 is Ownable {

    error InvalidRecipientsAndAmountsSize(uint256 airDropType, address sender, uint256 recipientsLength, uint256 amountsLength);
    error InsufficientBalance(uint256 airDropType, address sender, uint256 ownerBalance, uint256 requiredBalance);
    error InsufficientAllowance(uint256 airDropType, address sender, uint256 ownerAllowance, uint256 requiredAllowance);

    error InvalidRecipient(uint256 airDropType, address sender, address recipient);
    error InvalidAmount(uint256 airDropType, address sender, address recipient, uint256 amount);

    error AirDropFailed(uint256 airDropType, address sender, address recipient, uint256 amount);

    event AirDropSuccess(uint256 airDropType, address sender, address recipient, uint256 amount);

    IERC20 private _token;

    constructor(address owner_, IERC20 token_) Ownable(owner_) {
        _token = token_;
    }

    function token() public view returns (IERC20) {
        return _token;
    }

    function airDropToken(address[] memory recipients, uint256[] memory amounts) external onlyOwner {
        // 获取 recipients 和 amounts 的长度
        uint256 recipientsLength = recipients.length;
        uint256 amountsLength = amounts.length;

        // 验证 recipients 和 amounts 的长度是否相等
        if (recipientsLength == 0 || recipientsLength != amountsLength) {
            revert InvalidRecipientsAndAmountsSize(1, owner(), recipientsLength, amountsLength);
        }

        // 所有金额的总和
        uint256 allAmounts = 0;
        // 临时变量
        address recipient;
        uint256 amount;
        uint256 i;
        
        // 验证每个 recipient 和 amount 的有效性，并计算所有金额的总和
        for (i = 0; i < amountsLength; i++) {
            recipient = recipients[i];
            amount = amounts[i];

            if (recipient == address(0)) {
                revert InvalidRecipient(1, owner(), recipient);
            }

            if (amount == 0) {
                revert InvalidAmount(1, owner(), recipient, amount);
            }

            allAmounts += amount;
        }

        // 获取 owner 的Token余额
        uint256 ownerBalance = _token.balanceOf(owner());

        // 验证 owner 的Token余额是否足够支付此次空投
        if (ownerBalance < allAmounts) {
            revert InsufficientBalance(1, owner(), ownerBalance, allAmounts);
        }

        // 获取 owner 的Token授权额度
        uint256 ownerAllowance = _token.allowance(owner(), address(this));

        // 验证 owner 的Token授权额度是否足够支付此次空投
        if (ownerAllowance < allAmounts) {
            revert InsufficientAllowance(1, owner(), ownerAllowance, allAmounts);
        }

        // 执行空投
        for (i = 0; i < recipientsLength; i++) {
            recipient = recipients[i];
            amount = amounts[i];
            bool success = _token.transferFrom(owner(), recipient, amount);

             // 验证空投是否成功
             if (!success) {
                revert AirDropFailed(1, owner(), recipient, amount);
            }

            emit AirDropSuccess(1, owner(), recipient, amount);
        }
    }

    function airDropBnb(address[] memory recipients, uint256[] memory amounts) external payable onlyOwner {
        // 获取 recipients 和 amounts 的长度
        uint256 recipientsLength = recipients.length;
        uint256 amountsLength = amounts.length;

        // 验证 recipients 和 amounts 的长度是否相等
        if (recipientsLength == 0 || recipientsLength != amountsLength) {
            revert InvalidRecipientsAndAmountsSize(2, owner(), recipientsLength, amountsLength);
        }

        // 所有金额的总和
        uint256 allAmounts = 0;
        // 临时变量
        address recipient;
        uint256 amount;
        uint256 i;
        
        // 验证每个 recipient 和 amount 的有效性，并计算所有金额的总和
        for (i = 0; i < amountsLength; i++) {
            recipient = recipients[i];
            amount = amounts[i];

            if (recipient == address(0)) {
                revert InvalidRecipient(2, owner(), recipient);
            }

            if (amount == 0) {
                revert InvalidAmount(2, owner(), recipient, amount);
            }

            allAmounts += amount;
        }

        // 验证发送的BNB金额是否足够支付此次空投
        if (msg.value < allAmounts) {
            revert InsufficientBalance(2, owner(), msg.value, allAmounts);
        }

        // 执行空投
        for (i = 0; i < recipientsLength; i++) {
            recipient = recipients[i];
            amount = amounts[i];
            (bool success, ) = recipient.call{value: amount}("");

             // 验证空投是否成功
             if (!success) {
                revert AirDropFailed(2, owner(), recipient, amount);
            }

            emit AirDropSuccess(2, owner(), recipient, amount);
        }
    }
}