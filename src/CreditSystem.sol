
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

import {CreditUser} from "./core/CreditUser.sol";
import {CreditProtocolRead} from "./core/CreditProtocolRead.sol";
import {CreditProtocolWrite} from "./core/CreditProtocolWrite.sol";

contract CreditSystem is CreditUser,CreditProtocolRead,CreditProtocolWrite {

}
