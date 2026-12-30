// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

import {Test,console} from "forge-std/Test.sol";
import {CreditSystem} from "src/CreditSystem.sol";
contract creditIdentity_test is Test{

   CreditSystem public creditSystem;
   address alice;
   address bob;

   function setUp() public{
      creditSystem = new CreditSystem();
      alice = makeAddr("alice");
      bob = makeAddr("bob");
   }
   

   function test_createProfile() public {
      vm.startPrank(alice);  
      uint256 id = creditSystem.CreateProfile(alice);
      console.log("identity alice",id);
      vm.stopPrank();
      vm.startPrank(bob);  
      uint256 id1 = creditSystem.activateUserProfile();
      console.log("identity bob",id1);
      vm.stopPrank();

   }

}