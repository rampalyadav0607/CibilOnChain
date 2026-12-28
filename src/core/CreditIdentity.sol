
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

import {Initializable} from "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import {AccessControlUpgradeable} from "@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.sol";
import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import {CreditStorage} from "src/core/CreditStorage.sol";
import {CreditRegistry} from "src/core/CreditRegistry.sol";

    contract CreditIdentity is CreditStorage,CreditRegistry,Initializable,AccessControlUpgradeable,UUPSUpgradeable{
       

        bytes32 public constant UPGRADER_ROLE =
            keccak256("UPGRADER_ROLE");
        constructor() {
            _disableInitializers();
        }

        // -------------------------------
        // INITIALIZER
        // -------------------------------

        function initialize(address admin) external initializer {

            if (admin == address(0)) {
                revert InvalidAdmin();
            }

            __AccessControl_init();
            //__UUPSUpgradeable_init();

            _grantRole(DEFAULT_ADMIN_ROLE, admin);
            _grantRole(UPGRADER_ROLE, admin);

        }

        function _authorizeUpgrade(address newImplementation) internal override onlyRole(UPGRADER_ROLE)
        {}
}

