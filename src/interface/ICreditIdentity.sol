
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

    interface  ICreditIdentity {

        //function createProfile(address user)internal returns(uint256);
    

        function getIdentity(address wallet) external view returns (uint256);


        function isRegistered(address wallet) external view returns(bool);

        function deactivateIdentity() external;

        function reactivateIdentity() external; 
   
        }
