// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity  ^0.8.33;

import {CreditRegistry} from "src/core/CreditRegistry.sol";
import {ICreditUser} from "src/interface/ICreditUser.sol";
contract CreditUser is CreditRegistry,ICreditUser{

    function activateUserProfile()public  override returns (uint256){
        return createProfile(msg.sender);
    }

    function getUserIdentity()public view  override returns (Identity memory){
        return getIdentity(msg.sender);   
    }
    
    function isUserRegistered()external view  override returns(bool){
        return isRegistered(msg.sender);
    }
    
    function GetUserProfile()external view  override returns(
        uint256 identityIds,
        uint256 creditScoreValue,
        bool profileActive
    ){
        (identityIds,creditScoreValue,profileActive) = getProfile(msg.sender);
    }

       function GetUserIdentity(address user)external view  override returns(Identity memory){
        return getIdentity(user);
    }

    function isUserRegistered(address user)external view  override returns(bool){
        return isRegistered(user);
    }

    function GetUserAssetsDeposit(address assetAddress,address protocolAddress)external view  override returns(
        DepositAssets memory depositAsset){
            return getAssetsDeposit(msg.sender,assetAddress, protocolAddress);
    }

    function GetUserAllAssetsDeposit() external view  override returns(
            DepositAssets[] memory depositAssets){
            return getAllAssetsDeposit(msg.sender); 
    }  

    function GetUserAssetLoanIds(address assetAddress,address protocolAddress) external view  override returns (uint256[] memory){
        return getAssetLoanIds(msg.sender,assetAddress,protocolAddress);
    }

    function GetUserLoanDetails(uint256 loanId) external view  override
    returns(ActiveLoan memory){
        return getLoanDetails(msg.sender,loanId);
    }

    function GetUserActiveLoans() external view  override returns(ActiveLoan[] memory) {
        return getActiveLoans(msg.sender);
    }

    function GetUserAllLoans() external view  override returns(ActiveLoan[] memory){
        return getAllLoans(msg.sender);        
    }

    function GetRiskProfile(uint256 riskId) external view override returns(RiskProfile memory){
        return getRiskProfile(msg.sender,riskId);
    }

    function GetALLRiskProfiles() external view override returns(RiskProfile[] memory){
        return getAllRiskProfile(msg.sender);
    }
    
    function GetClosedLoan(uint256 loanId,uint256 closedId) external view override returns(ClosedLoans memory){
        return getClosedLoan(msg.sender,loanId,closedId);
    }

    function GetAllClosedLoans() external view override returns(ClosedLoans[] memory){
        return getAllClosedLoan(msg.sender);
    }

    function GetMissedPaymentDetails(uint256 missedId) external view override returns(MissedPayment memory){
        return getMissedPayment(msg.sender,missedId);
    }

    function GetAllMissedPayments() external view override returns(MissedPayment[] memory){
        return getAllMissedPayment(msg.sender);
    }

    function GetLatePaymentDetails(uint256 lateId) external view override returns(LatePayment memory){
        return getLatePayment(msg.sender,lateId);
    }

    function GetAllLatePayments() external view override returns(LatePayment[] memory){
        return getAllLatePayment(msg.sender);
    }
}