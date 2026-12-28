// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

abstract contract CreditStorage {

    // Identity Errors
    error InvalidIdentity();
    error InvalidAddress();
    error InvalidUserId();
    error InvalidWalletId();
    error IdentityAlreadyRegistered();
    error IdentityNotFound();
    error IdentityAlreadyActive();
    error IdentityAlreadyInactive();
    error IdentityInactive();

    // Profile Errors
    error ProfileAlreadyActive();
    error ProfileNotActive();

    // Asset Errors
    error InvalidAssetAddress();
    error InvalidAssetId();
    error AmountMustBeGreaterThanZero();
    error InvalidWithdrawAmount();
    error CollateralNotLocked();
    error UsdMustBeGreaterThanZero();

    // Borrower Errors
    error InvalidBorrowerId();

    // Loan Errors
    error InvalidDueDate();
    error LoanNotFound();
    error LoanActive();
    error LoanNotActive();
    error ExcessPayment();
    error InvaildLoanId();

    // Admin Errors
    error InvalidAdmin();

    // Protocol Errors
    error InvalidProtocol();

    enum LoanStatus {Active,Repaid,Defaulted}

    struct Identity {
        uint256 identityId;
        address primaryWallet;
        uint256 createdAt;
        bool isActive;
    }
        

    struct paymentRecord {
        uint256 value;
        uint256 timeStamp;
    }

    struct DepositAssets {
        uint256 assetId;
        uint256 totalAmount;
        address assetAddress;
        address protocolAddress;
        uint256 totalValueInUsd;
        bool collateralLock;
        uint256 totalCollateralWithdrawn;
        paymentRecord[] withdrawHistory;
        paymentRecord[] depositHistory;
    }

    struct BorrowerProfile {
        uint256 borrowerId;
        uint256 borrowedAmount;
        uint256 totalBorrowed;
        uint256 totalRepaid;
        uint256 outstandingDebt;
        uint256 borrowingCount;
        uint256 repaymentCount;
        uint256 createdAt;
        uint256 lastUpdated;
        bool isActive;
        uint256 activeLoan;
        uint256 closedLoan;
    }

    struct ActiveLoan {
        uint256 loanId;
        address assetsAddress;
        address protocolAddress;
        uint256 identityId;
        uint256 loanAmount;
        uint256 outstandingAmount;
        paymentRecord[] loanHistory;
        paymentRecord[] loanPayHistory;
        uint256 dueDate;
        LoanStatus status;
    }

    
    struct RiskProfile {
        uint256 riskId;
        uint256 identityId;
        uint256 liquidationCount;
        uint256 lastLiquidationTime;
        uint256 totalLiquidatedValue;
        address assetsAddress;
        address protocolAddress;
        paymentRecord[] riskHistory;
    }

    struct LatePayment {
        uint256 lateId;
        uint256 identityId;
        uint256 latePaymentCount;
        uint256 lastLatePayment;
        uint256 lateMissedValue;
        uint256 totalLateValueInUsd;
        address assetsAddress;
        address protocolAddress;
        paymentRecord[] LateHistory;
    }

    struct MissedPayment {
        uint256 missedPaymentId;
        uint256 identityId;
        uint256 missedCount;
        uint256 missedPaymentValue;
        uint256 totalMissedValueInUsd;
        uint256 lateMissedPayment;
        address assetsAddress;
        address protocolAddress;
        paymentRecord[] missedHistory;
    }

    struct ClosedLoans {
        uint256 closedId;
        uint256 identityId;
        uint256 closedLoan;
        address assetsAddress;
        address protocolAddress;
        paymentRecord[] closeHistory;
    }
        
    struct AssetProfile {
        uint256 identityId;
        uint256 creditScore;
        bool profileActive;

        //Depositer
        mapping(address => mapping(address => uint256))assetIdByAddress;
        mapping(uint256 => DepositAssets) deposits;
        uint256 nextAssetId;
        uint256 totalDepositValue; // all assets total deposits value

        //Borrower
        BorrowerProfile borrower;
        mapping(uint256 => ActiveLoan) activeLoans;
        mapping(address => mapping(address => uint256[])) assetLoanIds;
        mapping(uint256 => bool) loanExists;
        uint256 nextLoanId;
        uint256 totalBorrowValue;
        uint256 totalPaidLoan; 
        uint256 totalActiveLoan;

        //Risk profile
        uint256 riskId;
        uint256 totalLiquidationCount;
        uint256 totalLiquidatedValue;
        mapping(uint256 => mapping(address => mapping(address => uint256))) riskIds;
        mapping(uint256 => mapping(uint256 => RiskProfile)) riskProfiles;

        //Missed payment profile
        uint256 missedId;
        uint256 totalMissed;
        uint256 totalMissedValue;
        mapping(uint256 => mapping(uint256 => MissedPayment)) missedPayments;
        mapping(uint256 => mapping(address => mapping(address => uint256))) MissedPaymentIds;

        //Late payment profile
        uint256 LateId;
        uint256 totalLate;
        uint256 totalLatePaymentValue;
        mapping(uint256 => mapping(uint256 => LatePayment)) latePayments;
        mapping(uint256 => mapping(address => mapping(address => uint256))) LatePaymentIds;

        //closed loan 
        uint256 loanClosedId;
        uint256 totalClosedLoan;
        mapping(uint256 => mapping(uint256 => ClosedLoans)) loanClosed;
        mapping(uint256 => mapping(address => mapping(address => uint256[]))) closedLoanIds;
    }
    uint256 public nextIdentityId;

    mapping(uint256 => AssetProfile) public assetProfiles;
    mapping(uint256 => Identity) public identities;
    mapping(address => uint256) public walletToIdentity;
    
    event ProfileCreated(
        uint256 indexed identityId,
        address indexed user,
        uint256 time
    );

    event IdentityDeactivated(
        uint256 indexed identityId,
        address indexed user
    );

    event IdentityReactivated(
        uint256 indexed identityId,
        address indexed user
    );

    event AssetProfileUpdated(
        uint256 indexed identityId,
        uint256 creditScore,
        bool isActive
    );

    event AssetDeposited(
        address indexed user,
        address indexed assetAddress,
        address indexed protocolAddress,
        uint256 amount,
        uint256 valueInUsd
    );

    event BorrowAssets(
        address indexed user,
        address indexed assetAddress,
        address indexed protocolAddress,
        uint256 loanAmount,
        uint256 dueDate,
        uint256 loanId
    );

    event WithdrawDepositAsset(
        address indexed user,
        uint256 indexed assetid,
        uint256 WithdrawAmount
    );

    event PayLoans(
        address indexed user,
        uint256 indexed loanId,
        uint256 indexed amount
    );

    event ProfileRisk(
        address indexed user,
        address indexed assetAddress,
        address indexed protocolAddress,
        uint256 amount,
        uint256 valueInsued
    );
}
// Order	Component	Purpose
// 1	SPDX License	Licence
// 2	Pragma	Solidity version
// 3	Imports	External contracts/libraries
// 4	Errors	Custom errors
// 5	Interfaces	External interfaces
// 6	Enums	Constant options
// 7	Structs	Data structures
// 8	State Variables	Storage variables
// 9	Mappings	Data relationships
// 10	Events	Logs
// 11	Modifiers	Access checks
// 12	Constructor / Initializer	Initialisation
// 13	External Functions	External interactions
// 14	Public Functions	Public interactions
// 15	Internal Functions	Internal logic
// 16	Private Functions	Internal-only logic
// 17	View / Pure Functions	Read-only logic