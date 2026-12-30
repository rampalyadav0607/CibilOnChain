// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

import {CreditRegistry} from "src/core/CreditRegistry.sol";
import {ICreditProtocolRead} from "src/interface/ICreditProtocolRead.sol";

abstract contract CreditProtocolRead is CreditRegistry, ICreditProtocolRead {

    function GetIdentity(
        address user) 
        external view override returns(Identity memory){
        return getIdentity(user);
    }


    function IsRegistered(
        address user) 
        external view override returns(bool){
        return isRegistered(user);
    }

    function GetProfile(address user) external view override returns(
        uint256 identityIds,
        uint256 creditScoreValue,
        bool profileActive){
        (identityIds,creditScoreValue,profileActive) = getProfile(user);
    }

    function GetAssetsDeposit(
        address user,
        address assetAddress,
        address protocolAddress)
        external view override returns(
        DepositAssets memory depositAsset){
            return getAssetsDeposit(user,assetAddress, protocolAddress);
    }

    function GetAllAssetsDeposit(
        address user) 
        external view override returns(
        CreditRegistry.DepositAssets[] memory depositAssets){
        return getAllAssetsDeposit(user); 
    }  

    function GetAssetLoanIds(
        address user,
        address assetAddress,
        address protocolAddress) 
        external view override returns (uint256[] memory){
        return getAssetLoanIds(user,assetAddress,protocolAddress);
    }

    function GetLoanDetails(
    address user,
    uint256 loanId)
    external view override returns (ActiveLoan memory){
        return getLoanDetails(user,loanId);
    }

    function GetActiveLoans(
        address user) 
        external view override returns (ActiveLoan[] memory){
        return getActiveLoans(user);
    }

    function GetAllLoans(
        address user)
        external view override returns(ActiveLoan[] memory){
        return getAllLoans(user);        
    }

    function GetLatePaymentDetails(
        address user,
        uint256 lateId)
        external view override returns (LatePayment memory){
        return getLatePayment(user,lateId);
    }


    function GetAllLatePayments(
        address user)
        external view override returns(LatePayment[] memory){
        return getAllLatePayment(user);
    }

    function GetClosedLoanDetails(
        address user,
        uint256 loanId,
        uint256 closedId)
        external view override returns (ClosedLoans memory){
        return getClosedLoan(user,loanId,closedId);
    }

    function GetAllClosedLoans(address user) external view override returns(ClosedLoans[] memory){
        return getAllClosedLoan(user);
    }

    function GetMissedPaymentDetails(
        address user,
        uint256 missedId)
        external view override returns (MissedPayment memory){
        return getMissedPayment(user,missedId);
    }

    function GetAllMissedPayments(address user) external view override returns(MissedPayment[] memory){
        return getAllMissedPayment(user);
    }

    function GetRiskProfile(address user,uint256 riskId) external view override returns(RiskProfile memory){
        return getRiskProfile(user,riskId);
    }

    function GetALLRiskProfiles(address user) external view override returns(RiskProfile[] memory){
        return getAllRiskProfile(user);
    }
}