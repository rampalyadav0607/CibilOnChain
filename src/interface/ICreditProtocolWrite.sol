
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

interface ICreditProtocolWrite {


    function CreateProfile(
        address user
    ) external returns (uint256);


    function assetsDeposit(
        address user,
        address assetAddress,
        address protocolAddress,
        uint256 amount
    ) external returns (uint256);

    function borrowAssets(
        address user,
        address assetAddress,
        address protocolAddress,
        uint256 loanAmount,
        uint256 dueDate
    ) external returns (uint256);


    function withdrawAssetDeposit(
        address user,
        uint256 assetId,
        uint256 amount
    ) external;

    function PayLoan(
        address user,
        uint256 loanId,
        uint256 paymentAmount
    ) external;

    function RiskProfiles(
        address user,
        address protocolAddress,
        address assetsAddress,
        uint256 loanId,
        uint256 amount,
        uint256 valueInUsd) 
        external;
}
