// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

import {CreditRegistry} from "src/core/CreditRegistry.sol";

abstract contract CreditProtocolWrite is CreditRegistry{

    
    function CreateProfile(address user) external returns(uint256){
        return createProfile(user);
    }

    function assetsDeposit(address user,address assetAddress,address protocolAddress,uint256 amount) external returns(uint256){
        //passing usd value with the help of chainlink
        return AssetsDeposit(user, assetAddress, protocolAddress, amount, 0);
    }
    
    function borrowAssets(
        address user,
        address assetAddress,
        address protocolAddress,
        uint256 loanAmount,
        uint256 dueDate) external returns(uint256){
            return borrow(user, assetAddress, protocolAddress, loanAmount, dueDate);
        }

    function withdrawAssetDeposit(
        address user,
        uint256 assetId,
        uint256 amount
    ) external {
        withdrawDeposits(user, assetId, amount);
    }

    function PayLoan(
        address user,
        uint256 loanId,
        uint256 paymentAmount
    ) external {
        payLoan(user, loanId, paymentAmount);
    }

    function RiskProfiles(address user,address protocolAddress,address assetsAddress,uint256 loanId,uint256 amount,uint256 valueInUsd) internal {
        riskProfile(user,protocolAddress,assetsAddress,loanId,amount,valueInUsd);
    }

}