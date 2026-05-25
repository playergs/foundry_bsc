// SPDX-License-Identifier: MIT
pragma solidity ^0.8.31;

import {IERC20} from "@openzeppelin/token/ERC20/IERC20.sol";

contract MyTokenStakingRewardsV1 {

    // 质押数量错误
    error InvalidStakeAmount(uint256 amount);

    // 质押错误
    error InvalidStake(address staker, uint256 stakeAmount);

    // 质押周期错误
    error InvalidStakingPeriod(StakingPeriod period);

    // 质押单不存在
    error StakeNotFound(uint256 stakeId);

    // 质押未到期
    error StakeNotMatured(uint256 stakeId, uint256 currentTime, uint256 endTime);

    // 质押已领取
    error StakeAlreadyClaimed(uint256 stakeId);

    // 提取质押代币错误 - 非质押人提取
    error WithdrawalInvalidStaker(address realStaker, address sender);

    // 提取奖励代币错误
    error WithdrawRewardsFailed(address staker, uint256 stakeId);

    // 提取质押代币错误
    error WithdrawStakedFailed(address staker, uint256 stakeId);

    // 质押事件
    event Staked(address indexed staker, uint256 indexed stakeId);

    // 解除质押事件
    event Withdrawn(address indexed staker, uint256 indexed stakeId);

    // 质押&奖励的代币
    IERC20 public token;

    // 质押计数器
    uint256 private _stakeIdCounter;

    // 质押的周期
    enum StakingPeriod {
        OneMonth,
        ThreeMonths,
        HalfYear,
        OneYear
    }

    // 质押单信息
    struct StakeInfo {
        // 唯一质押编号
        uint256 id;
        // 质押人地址
        address staker;
        // 质押金额
        uint256 stakedAmount;
        // 质押周期
        StakingPeriod period;
        // 开始质押时间
        uint256 startTime;
        // 结束质押时间
        uint256 endTime;
        // 奖励金额
        uint256 rewardsAmount;
        // 认领状态
        bool claimed;
    }

    // 奖励率, 单位: %
    mapping (StakingPeriod => uint256) public rewardRates;

    // 质押人地址 => 质押单ID列表
    mapping(address => uint256[]) public stakedIds;

    // 质押单ID => 质押单
    mapping(uint256 => StakeInfo) public stakeIdToInfo;

    // 总质押量
    uint256 private _totalSupply;

    // 每个用户的质押量
    mapping(address => uint256) private _balances;

    // 用户待领取的奖励
    mapping(address => uint256) private _rewards;


    constructor(IERC20 token_) {
        // 初始化质押代币和奖励代币
        token = token_;

        // 设置不同质押周期的奖励率
        rewardRates[StakingPeriod.OneMonth] = 5;
        rewardRates[StakingPeriod.ThreeMonths] = 10;
        rewardRates[StakingPeriod.HalfYear] = 15;
        rewardRates[StakingPeriod.OneYear] = 20;
    }

    // 获取新的质押单ID
    function _nextStakeId() private returns (uint256) {
        return ++_stakeIdCounter;
    }

    // 获取质押周期对应的持续时间
    function _getStakingDuration(StakingPeriod period_) private pure returns (uint256) {
        if (period_ == StakingPeriod.OneMonth) {
            return 30 seconds;
        } else if (period_ == StakingPeriod.ThreeMonths) {
            return 90 seconds;
        } else if (period_ == StakingPeriod.HalfYear) {
            return 180 seconds;
        } else if (period_ == StakingPeriod.OneYear) {
            return 365 seconds;
        } else {
            revert InvalidStakingPeriod(period_);
        }
    }

    function stake(uint256 amount, StakingPeriod period_) external {
        // 验证质押数量
        if (amount == 0) {
            revert InvalidStakeAmount(amount);
        }

        // 获取质押人地址
        address staker = msg.sender;

        // 转移质押代币到合约
        bool success = token.transferFrom(staker, address(this), amount);

        // 验证转账是否成功
        if (!success) {
            revert InvalidStake(staker, amount);
        }

        // 获取当前时间
        uint256 currentTime = block.timestamp;

        // 获取质押周期对应的持续时间
        uint256 stakingDuration = _getStakingDuration(period_);

        // 计算奖励金额
        uint256 rewardRate = rewardRates[period_];
        uint256 rewardsAmount = (amount * rewardRate) / 100;

        // 获取新的质押单ID
        uint256 stakeId = _nextStakeId();

        // 创建质押单
        StakeInfo memory newStake = StakeInfo({
            id: stakeId,
            staker: staker,
            stakedAmount: amount,
            period: period_,
            startTime: currentTime,
            endTime: currentTime + stakingDuration,
            rewardsAmount: rewardsAmount,
            claimed: false
        });

        // 记录质押单信息
        stakeIdToInfo[stakeId] = newStake;
        stakedIds[staker].push(stakeId);

        // 更新总质押量、用户质押量、用户待领取奖励
        _totalSupply += amount;
        _balances[staker] += amount;
        _rewards[staker] += rewardsAmount;

        // 发出质押事件
        emit Staked(staker, stakeId);
    }

    function withdraw(uint256 stakeId_) external {
        // 获取当前操作者
        address sender = msg.sender;

        // 获取质押单信息
        StakeInfo storage stakeInfo = stakeIdToInfo[stakeId_];

        // 获取质押人地址
        address staker = stakeInfo.staker;
        
        // 验证质押单是否存在
        if (staker == address(0)) {
            revert StakeNotFound(stakeId_);
        }

        // 验证质押人是否为当前操作者
        if (staker != sender) {
            revert WithdrawalInvalidStaker(staker, sender);
        }

        // 验证质押单是否已被提取
        if (stakeInfo.claimed) {
            revert StakeAlreadyClaimed(stakeId_);
        }

        // 获取当前时间
        uint256 currentTime = block.timestamp;

        // 获取质押单结束时间
        uint256 endTime = stakeInfo.endTime;

        // 验证质押单是否到期
        if (currentTime < endTime) {
            revert StakeNotMatured(stakeId_, currentTime, endTime);
        }

        // 标记质押单为已领取
        stakeInfo.claimed = true;

        // 更新总质押量、用户质押量、用户待领取奖励
        _totalSupply -= stakeInfo.stakedAmount;
        _balances[staker] -= stakeInfo.stakedAmount;
        _rewards[staker] -= stakeInfo.rewardsAmount;

        // 转移奖励代币给用户
        bool success = token.transfer(staker, stakeInfo.rewardsAmount);

        // 验证奖励代币转账是否成功
        if (!success) {
            revert WithdrawRewardsFailed(staker, stakeId_);
        }

        // 转移质押代币给用户
        success = token.transfer(staker, stakeInfo.stakedAmount);

        // 验证质押代币转账是否成功
        if (!success) {
            revert WithdrawStakedFailed(staker, stakeId_);
        }

        // 发出提现事件
        emit Withdrawn(staker, stakeId_);
    }

    function balanceOf(address account) public view returns (uint256) {
        return _balances[account];
    }

    function rewardOf(address account) public view returns (uint256) {
        return _rewards[account];
    }

    function totalSupply() public view returns (uint256) {
        return _totalSupply;
    }
}