// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

import {CreditRegistry} from "src/core/CreditRegistry.sol";

abstract contract CreditProtocolRead is CreditRegistry{

    function GetIdentity(
        address user) 
        external view returns(Identity memory){
        return getIdentity(user);
    }

    function IsRegistered(
        address user) 
        external view returns(bool){
        return isRegistered(user);
    }

    function GetUserProfile() external view returns(
        uint256 identityIds,
        uint256 creditScoreValue,
        bool profileActive){
        (identityIds,creditScoreValue,profileActive) = getProfile(msg.sender);
    }

    function GetAssetsDeposit(
        address user,
        address assetAddress,
        address protocolAddress)
        external view returns(
        DepositAssets memory depositAsset){
            return getAssetsDeposit(user,assetAddress, protocolAddress);
    }

    function GetAllAssetsDeposit(
        address user) 
        internal view returns(
        DepositAssets[] memory depositAssets){
        return getAllAssetsDeposit(user); 
    }  

    function GetAssetLoanIds(
        address user,
        address assetAddress,
        address protocolAddress) 
        external view returns (uint256[] memory){
        return getAssetLoanIds(user,assetAddress,protocolAddress);
    }

    function GetLoanDetails(
    address user,
    uint256 loanId)
    external view returns (ActiveLoan memory){
        return getLoanDetails(user,loanId);
    }

    function GetActiveLoans(
        address user) 
        external view returns (ActiveLoan[] memory){
        return getActiveLoans(user);
    }

    function GetAllLoans(
        address user)
        external view returns(ActiveLoan[] memory){
        return getAllLoans(user);        
    }
    
}