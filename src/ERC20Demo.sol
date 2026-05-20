// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {IERC20} from "@openzeppelin/token/ERC20/IERC20.sol";

// ERC20Demo 是一个简单的 ERC20 代币合约 实现了 IERC20 接口
contract ERC20Demo is IERC20 {
    // 合约的基本定义

    // 代币的名称
    string private _name;

    // 代币的符号(简称)
    string private _symbol;

    // 合约当前存了多少代币
    uint256 private _totalSupply;

    // 每个地址有多少代币 所有地址加起来的代币数量就是 _tatalSupply 的数量
    mapping(address account => uint256) private _balances;

    // 每个拥有代币的地址 授权了多少代币给其他地址使用 其他地址可以使用这些代币
    mapping(address owner => mapping(address spender => uint256)) private _allowances;

    // 构造函数 在部署合约的时候执行一次 用来初始化合约的名字和符号
    constructor(string memory name_, string memory symbol_, uint256 initialSupply_) {
        _name = name_;
        _symbol = symbol_;
        _mint(msg.sender, initialSupply_ * 10 ** decimals());
    }

    // 代币的精度 小数点后有多少位
    function decimals() public pure returns (uint8) {
        return 18;
    }

    // 获取代币的名称
    function name() public view returns (string memory) {
        return _name;
    }

    // 获取代币的符号
    function symbol() public view returns (string memory) {
        return _symbol;
    }

    // 获取合约当前存了多少代币
    function totalSupply() public view override returns (uint256) {
        return _totalSupply;
    }

    // 获取某个地址当前有多少代币
    function balanceOf(address account) public view override returns (uint256) {
        return _balances[account];
    }

    // 合约内部流转

    // 转账 发起者将代币转给另一个地址
    function transfer(address to, uint256 amount) public override returns (bool) {
        // 获取发起者的地址
        address from = msg.sender;

        // 判断当前发起者的余额是否足够转账
        require(_balances[from] >= amount, "ERC20 Demo: transfer amount exceeds balance");

        // 获取当前发起者的余额
        uint256 fromBalance = _balances[from];

        // 发起者的余额减少
        _balances[from] = fromBalance - amount;

        // 接收者的余额增加
        _balances[to] += amount;
        return true;
    }

    // 授权 发起者授权另一个地址可以使用一定数量的代币
    function approve(address spender, uint256 amount) public override returns (bool) {
        // 获取发起者的地址
        address owner = msg.sender;

        _allowances[owner][spender] = amount;
        return true;
    }

    // 获取授权数量
    function allowance(address owner, address spender) public view override returns (uint256) {
        return _allowances[owner][spender];
    }

    // 转账 发起者使用授权的代币转给另一个地址
    function transferFrom(address from, address to, uint256 amount) public override returns (bool) {
        // 获取发起者的地址
        address spender = msg.sender;

        // 判断授权的数量是否足够
        require(_allowances[from][spender] >= amount, "ERC20Demo: transfer amount exceeds allowances");

        // 获取授权的数量
        uint256 currentAllowance = _allowances[from][spender];

        // 授权数量减少
        _allowances[from][spender] = currentAllowance - amount;

        // 获取转账发起者的余额
        uint256 fromBalance = _balances[from];

        // 判断转账发起者的余额是否足够
        require(fromBalance >= amount, "ERC20Demo: transfer amount exceeds balance");

        _balances[from] = fromBalance - amount;

        _balances[to] += amount;

        return true;
    }

    // 铸造 内部函数 只能被合约调用 用来增加代币的总量和某个地址的余额
    function _mint(address account, uint256 amount) internal {
        // 账户地址不能是0地址
        require(account != address(0), "ERC20Demo: mint to the zero address");

        // 增加合约代币总量
        _totalSupply += amount;

        // 增加账户的余额
        _balances[account] += amount;
    }
}
