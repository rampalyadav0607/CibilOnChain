// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

import {Initializable} from
    "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";

import {UUPSUpgradeable} from
    "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";

import {OwnableUpgradeable} from
    "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";

import {CreditUser} from "./core/CreditUser.sol";
import {CreditProtocolRead} from "./core/CreditProtocolRead.sol";
import {CreditProtocolWrite} from "./core/CreditProtocolWrite.sol";

abstract contract CreditSystem is
    Initializable,
    UUPSUpgradeable,
    OwnableUpgradeable,
    CreditUser,
    CreditProtocolRead,
    CreditProtocolWrite
{
    constructor() {
        _disableInitializers();
    }

    function initialize(address initialOwner)
        external
        initializer
    {
        __Ownable_init(initialOwner);
    }

    function _authorizeUpgrade(address newImplementation)
        internal
        override
        onlyOwner
    {}
}