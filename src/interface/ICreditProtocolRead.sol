
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

import {CreditRegistry} from "src/core/CreditRegistry.sol";

interface ICreditProtocolRead {

    function GetIdentity(address user)
        external
        view
        returns (CreditRegistry.Identity memory);

    function IsRegistered(address user)
        external
        view
        returns (bool);

    function GetProfile(address user)
        external
        view
        returns (
            uint256 identityIds,
            uint256 creditScoreValue,
            bool profileActive
        );

    function GetAssetsDeposit(
        address user,
        address assetAddress,
        address protocolAddress
    )
        external
        view
        returns (CreditRegistry.DepositAssets memory);

    function GetAllAssetsDeposit(
        address user) 
        external view returns(
        CreditRegistry.DepositAssets[] memory depositAssets);    

    function GetAssetLoanIds(
        address user,
        address assetAddress,
        address protocolAddress
    )
        external
        view
        returns (uint256[] memory);

    function GetLoanDetails(
        address user,
        uint256 loanId
    )
        external
        view
        returns (CreditRegistry.ActiveLoan memory);

    function GetActiveLoans(address user)
        external
        view
        returns (CreditRegistry.ActiveLoan[] memory);

    function GetAllLoans(address user)
        external
        view
        returns (CreditRegistry.ActiveLoan[] memory);

    function GetLatePaymentDetails(
        address user,
        uint256 lateId
    )
        external
        view
        returns (CreditRegistry.LatePayment memory);

    function GetAllLatePayments(address user)
        external
        view
        returns (CreditRegistry.LatePayment[] memory);

    function GetClosedLoanDetails(
        address user,
        uint256 loanId,
        uint256 closedId
    )
        external
        view
        returns (CreditRegistry.ClosedLoans memory);

    function GetAllClosedLoans(address user)
        external
        view
        returns (CreditRegistry.ClosedLoans[] memory);

    function GetMissedPaymentDetails(
        address user,
        uint256 missedId
    )
        external
        view
        returns (CreditRegistry.MissedPayment memory);

    function GetAllMissedPayments(address user)
        external
        view
        returns (CreditRegistry.MissedPayment[] memory);

    function GetRiskProfile(
        address user,
        uint256 riskId)
        external view 
        returns (CreditRegistry.RiskProfile memory);

    function GetALLRiskProfiles(
        address user) 
        external view 
        returns(CreditRegistry.RiskProfile[] memory);
    
}
