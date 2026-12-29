# CibilOnChain

### Universal On-Chain Credit Registry for DeFi


**Status: Work in Progress 🚧**

## Overview

CibilOnChain is a decentralised, cross-protocol credit infrastructure designed to maintain user borrowing, lending, collateral and repayment records on-chain.

The goal is to build a universal credit registry that enables integrated DeFi protocols to retrieve authorised user credit information and use it for borrower risk assessment and lending decisions.

The system aims to calculate on-chain credit scores using users' historical financial activities across supported DeFi protocols.

## Vision

To build a universal on-chain credit infrastructure that makes borrower credit history portable across DeFi ecosystems, helping protocols make more informed lending decisions.

## Planned Features

- On-chain borrower identity management.
- Borrower credit profile management.
- Asset and collateral tracking.
- Borrowing and lending history.
- Loan repayment history tracking.
- Late and missed payment records.
- On-chain credit score calculation.
- Cross-protocol credit data integration.
- Authorised credit profile retrieval.
- Protocol connector architecture.

## Smart Contract Architecture

The project is being developed using a modular smart contract architecture.

| Contract | Responsibility |
|---|---|
| CreditIdentity.sol | Borrower identity management |
| CreditRegistry.sol | Borrower credit profile and asset management |
| CreditHistory.sol | Borrowing and repayment records |
| CreditScoring.sol | Credit score calculation |
| CreditVerification.sol | Verification of authorised credit updates |
| CreditManager.sol | Protocol integration and coordination |

## Technology Stack

- Solidity
- Foundry
- Ethereum Virtual Machine (EVM)
- Smart Contract Development
- DeFi Protocol Integration

## Development Roadmap

- [✔] Initial project architecture.
- [✔] Credit identity module development.
- [✔] Initial credit registry development.
- [✔] Complete borrower asset tracking.
- [✔] Implement complete loan history management.
- [ ] Implement credit scoring mechanism.
- [ ] Develop protocol connector architecture.
- [ ] Integrate external DeFi lending protocols.
- [ ] Develop comprehensive unit and fuzz tests.
- [ ] Deploy and verify contracts on a testnet.

## Project Status

CibilOnChain is currently under active development.

The smart contract architecture and core modules are being developed incrementally. Features listed in the roadmap are planned milestones and may not yet be fully implemented or tested.

## Future Vision

The long-term objective is to create a reusable credit infrastructure that allows DeFi protocols to access verified, permissioned and portable borrower credit information across different lending ecosystems.

---

**Author:** Rampal Yadav

**GitHub:** https://github.com/rampalyadav0607

**Repository:** https://github.com/rampalyadav0607/CibilOnChain