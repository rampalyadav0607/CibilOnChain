// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity  ^0.8.33;

import {CreditRegistry} from "src/core/CreditRegistry.sol";

contract CreditUser is CreditRegistry{

    function activateUserProfile()public returns (uint256){
        return createProfile(msg.sender);
    }

    function getUserIdentity()public view returns (Identity memory){
        return getIdentity(msg.sender);   
    }
    
    function isUserRegistered()external view returns(bool){
        return isRegistered(msg.sender);
    }
    
    function GetUserProfile()external view returns(
        uint256 identityIds,
        uint256 creditScoreValue,
        bool profileActive
    ){
        (identityIds,creditScoreValue,profileActive) = getProfile(msg.sender);
    }

       function GetUserIdentity(address user)external view returns(Identity memory){
        return getIdentity(user);
    }

    function isUserRegistered(address user)external view returns(bool){
        return isRegistered(user);
    }

    function GetUserAssetsDeposit(address assetAddress,address protocolAddress)external view returns(
        DepositAssets memory depositAsset){
            return getAssetsDeposit(msg.sender,assetAddress, protocolAddress);
    }

    function GetUserAllAssetsDeposit() internal view returns(
            DepositAssets[] memory depositAssets){
            return getAllAssetsDeposit(msg.sender); 
    }  

    function GetUserAssetLoanIds(address assetAddress,address protocolAddress) external view returns (uint256[] memory){
        return getAssetLoanIds(msg.sender,assetAddress,protocolAddress);
    }

    function GetUserLoanDetails(uint256 loanId) external view
    returns(ActiveLoan memory){
        return getLoanDetails(msg.sender,loanId);
    }

    function GetUserActiveLoans() external view returns(ActiveLoan[] memory) {
        return getActiveLoans(msg.sender);
    }

    function GetUserAllLoans() external view returns(ActiveLoan[] memory){
        return getAllLoans(msg.sender);        
    }
}