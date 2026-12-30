
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

import {CreditRegistry} from "src/core/CreditRegistry.sol";

interface ICreditUser {

    function activateUserProfile()external returns (uint256);

    function getUserIdentity()external view returns (CreditRegistry.Identity memory);

    function isUserRegistered() external view returns (bool);

    function GetUserProfile() external view returns (
            uint256 identityIds,
            uint256 creditScoreValue,
            bool profileActive
        );

    function GetUserIdentity(address user)
        external
        view
        returns (CreditRegistry.Identity memory);

    function isUserRegistered(address user)
        external
        view
        returns (bool);

    function GetUserAssetsDeposit(
        address assetAddress,
        address protocolAddress
    )
        external
        view
        returns (CreditRegistry.DepositAssets memory depositAsset);

    function GetUserAssetLoanIds(
        address assetAddress,
        address protocolAddress
    )
        external
        view
        returns (uint256[] memory);

    function GetUserAllAssetsDeposit() external view returns(
            CreditRegistry.DepositAssets[] memory depositAssets);

    function GetUserLoanDetails(uint256 loanId)
        external
        view
        returns (CreditRegistry.ActiveLoan memory);

    function GetUserActiveLoans()
        external
        view
        returns (CreditRegistry.ActiveLoan[] memory);

    function GetUserAllLoans()
        external
        view
        returns (CreditRegistry.ActiveLoan[] memory);

    function GetRiskProfile(uint256 riskId) external view returns(CreditRegistry.RiskProfile memory);

    function GetALLRiskProfiles() external view  returns(CreditRegistry.RiskProfile[] memory);

    function GetClosedLoan(uint256 loanId,uint256 closedId) external view returns(CreditRegistry.ClosedLoans memory);

    function GetAllClosedLoans() external view returns(CreditRegistry.ClosedLoans[] memory);

    function GetMissedPaymentDetails(uint256 missedId) external view returns(CreditRegistry.MissedPayment memory);
    

    function GetAllMissedPayments() external view returns(CreditRegistry.MissedPayment[] memory);

    function GetLatePaymentDetails(uint256 lateId) external view returns(CreditRegistry.LatePayment memory);

    function GetAllLatePayments() external view returns(CreditRegistry.LatePayment[] memory);

}
