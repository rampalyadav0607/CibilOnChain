// SPDX-License-Identifier: MIT
pragma solidity ^0.8.33;

import {CreditStorage} from "src/core/CreditStorage.sol";
abstract contract CreditRegistry is CreditStorage {

    function createProfile(address user)internal returns(uint256){
        
        if(user == address(0)) revert InvalidAddress();
        if (walletToIdentity[user] != 0) revert IdentityAlreadyRegistered();

        uint256 identityIds = ++nextIdentityId;
        identities[identityIds] = Identity({
            identityId: identityIds,
            primaryWallet: user,
            createdAt: block.timestamp,
            isActive: true
        });

        walletToIdentity[user] = identityIds;   
        emit ProfileCreated(identityIds,msg.sender,block.timestamp);

        return assetProfile(user);

        }

    function assetProfile(
        address user
        ) internal returns (uint256) {
        if(user == address(0)) revert InvalidAddress();

        uint256 identityIds = walletToIdentity[user];
        if(identityIds == 0) revert InvalidUserId();

        address primaryWallet = identities[identityIds].primaryWallet;
        bool isActive = identities[identityIds].isActive;

        if(primaryWallet != user) revert InvalidWalletId();
        if(!isActive) revert ProfileNotActive();
        
        AssetProfile storage profile = assetProfiles[identityIds];

        if (profile.profileActive) revert ProfileAlreadyActive();
        
        profile.identityId = identityIds;
        profile.creditScore = 0;
        profile.profileActive = true;
        return identityIds;
    }


    function AssetsDeposit(
        address user,
        address assetAddress,
        address protocolAddress,
        uint256 amount,
        uint256 valueInUsd
    ) internal returns(uint256){
        if (user == address(0)) revert InvalidAddress();

        uint256 identityIds = walletToIdentity[user];
        if(identityIds == 0) revert InvalidUserId();

        address primaryWallet = identities[identityIds].primaryWallet;
        bool isActive = identities[identityIds].isActive;

        if(primaryWallet != user) revert InvalidWalletId();
        if(!isActive) revert ProfileNotActive();
        
        AssetProfile storage profile = assetProfiles[identityIds];

        if(!profile.profileActive) revert ProfileNotActive();
        if(assetAddress == address(0)) revert InvalidAssetId();
        if(amount == 0)revert AmountMustBeGreaterThanZero();
    
        uint256 assetId = profile.assetIdByAddress[assetAddress][protocolAddress];

        if (assetId == 0 || !profile.deposits[assetId].collateralLock) {
            assetId = ++profile.nextAssetId;
            profile.assetIdByAddress[assetAddress][protocolAddress] = assetId;
            profile.deposits[assetId].assetId = assetId;
            profile.deposits[assetId].assetAddress = assetAddress;
            profile.deposits[assetId].protocolAddress = protocolAddress;
        }

        DepositAssets storage deposit = profile.deposits[assetId];
        deposit.totalAmount += amount;
        deposit.totalValueInUsd += valueInUsd;
        deposit.collateralLock = true;
        deposit.depositHistory.push(
            paymentRecord({
                timeStamp: block.timestamp,
                value: amount
            })
        );
        profile.totalDepositValue +=amount;
        emit AssetDeposited(user,assetAddress,protocolAddress,amount,valueInUsd);
        return assetId;
    }

    function borrow(
        address user,
        address assetAddress,
        address protocolAddress,
        uint256 loanAmount,
        uint256 dueDate
    ) internal returns(uint256) {

        if(user == address(0)) revert InvalidAddress();

        if(assetAddress == address(0)) revert InvalidAssetAddress();
        if(protocolAddress == address(0)) revert InvalidProtocol();

        if(loanAmount == 0) revert AmountMustBeGreaterThanZero();
        if(dueDate <= block.timestamp) revert InvalidDueDate();

        uint256 identityIds = walletToIdentity[user];

        if(identityIds == 0) revert InvalidIdentity();

        address primaryWallet = identities[identityIds].primaryWallet;
        bool isActive = identities[identityIds].isActive;
        if(primaryWallet != user) revert InvalidWalletId();
        if(!isActive) revert ProfileNotActive();

        AssetProfile storage profile = assetProfiles[identityIds];

        if(!profile.profileActive) revert ProfileNotActive();

        uint256 loanId = ++profile.nextLoanId;
        

        ActiveLoan storage loan =
            profile.activeLoans[loanId];

        loan.loanId = loanId;
        loan.identityId = identityIds;
        loan.assetsAddress = assetAddress;
        loan.protocolAddress = protocolAddress;
        loan.loanAmount = loanAmount;
        loan.outstandingAmount = loanAmount;
        loan.dueDate = dueDate;
        loan.status = LoanStatus.Active;
        loan.loanHistory.push(
            paymentRecord({
                timeStamp: block.timestamp,
                value: loanAmount
            })
        );
        profile.assetLoanIds[assetAddress][protocolAddress].push(loanId);
        profile.loanExists[loanId] = true;

        BorrowerProfile storage borrower = profile.borrower;

        if (borrower.createdAt == 0) {
            borrower.borrowerId = identityIds;
            borrower.createdAt = block.timestamp;
        }

        borrower.totalBorrowed += loanAmount;
        borrower.outstandingDebt += loanAmount;
        borrower.borrowingCount++;
        borrower.activeLoan++;
        borrower.lastUpdated = block.timestamp;
        borrower.isActive = true;
        profile.totalBorrowValue += loanAmount;
        profile.totalActiveLoan++;
        emit BorrowAssets(user,assetAddress,protocolAddress,loanAmount,block.timestamp,loanId);
        return loanId;
    }

    function withdrawDeposits(
        address user,
        uint256 assetId,
        uint256 amount
    ) internal {
        uint256 valueInUsd;
        if(user == address(0)) revert InvalidUserId();
        if(assetId == 0) revert InvalidAssetId();
        if(amount == 0) revert AmountMustBeGreaterThanZero();

        uint256 identityIds = walletToIdentity[user];
        if(identityIds == 0) revert InvalidIdentity();

        
        address primaryWallet = identities[identityIds].primaryWallet;
        bool isActive = identities[identityIds].isActive;
        if(primaryWallet != user) revert InvalidWalletId();
        if(!isActive) revert ProfileNotActive();
        

        AssetProfile storage profile = assetProfiles[identityIds];

        if(!profile.profileActive) revert ProfileNotActive();

        DepositAssets storage deposit = profile.deposits[assetId];

        if(!deposit.collateralLock) revert CollateralNotLocked();

        uint256 maxDepositValue = deposit.totalAmount;

        if(maxDepositValue == 0) revert InvalidWithdrawAmount();

        uint256 withdrawAmount = amount == type(uint256).max
            ? maxDepositValue
            : amount;

        if(withdrawAmount > maxDepositValue)
            revert InvalidWithdrawAmount();

        if(withdrawAmount == maxDepositValue) {
            deposit.totalAmount = 0;
            deposit.totalValueInUsd = 0;
            deposit.collateralLock = false;
        } else {
            if(valueInUsd > deposit.totalValueInUsd)
                revert InvalidWithdrawAmount();

            deposit.totalAmount -= withdrawAmount;
            deposit.totalValueInUsd -= valueInUsd;
        }

        profile.totalDepositValue -= withdrawAmount;
        deposit.withdrawHistory.push(
            paymentRecord({
                timeStamp: block.timestamp,
                value: amount
            })
        );
        emit WithdrawDepositAsset(user,assetId,withdrawAmount);
    }
    function payLoan(
        address user,
        uint256 loanId,
        uint256 paymentAmount
    ) internal {

        if (paymentAmount == 0) revert AmountMustBeGreaterThanZero();

        uint256 identityIds = walletToIdentity[user];

        if (identityIds == 0) revert InvalidIdentity();

        AssetProfile storage profile = assetProfiles[identityIds];

        if (!profile.loanExists[loanId]) revert LoanNotFound();

        ActiveLoan storage loan = profile.activeLoans[loanId];


        if (loan.status != LoanStatus.Active) revert LoanNotActive();

        if (paymentAmount > loan.outstandingAmount) revert ExcessPayment();

        address assetsAddress = loan.assetsAddress;
        address protocolAddress = loan.protocolAddress;

        if (assetsAddress == address(0)) revert InvalidAssetAddress();
        if (protocolAddress == address(0)) revert InvalidProtocol();

        // Store payment history
        loan.loanHistory.push(
            paymentRecord({
                timeStamp: block.timestamp,
                value: paymentAmount
            })
        );

        // Update individual loan
        loan.outstandingAmount -= paymentAmount;

        // Update borrower summary
        BorrowerProfile storage borrower = profile.borrower;

        borrower.totalRepaid += paymentAmount;
        borrower.outstandingDebt -= paymentAmount;
        borrower.repaymentCount++;
        borrower.lastUpdated = block.timestamp;

        // Update total outstanding borrowing
        profile.totalBorrowValue -= paymentAmount;

        // Close loan if fully repaid
        if (loan.outstandingAmount == 0) {

            loan.status = LoanStatus.Repaid;

            borrower.activeLoan--;
            borrower.closedLoan++;

            profile.totalPaidLoan++;
            profile.totalActiveLoan--;

            closedLoan(
                identityIds,
                assetsAddress,
                protocolAddress,
                loan.loanAmount,
                loanId
            );
        }

        emit PayLoans(user, loanId, paymentAmount);
    }

    function creditScore() public {

    }

    function closedLoan(
        uint256 identityIds,
        address assetsAddress,
        address protocolAddress,
        uint256 amount,
        uint256 loanId
    ) internal {
        AssetProfile storage profile = assetProfiles[identityIds];

        ActiveLoan storage loan = profile.activeLoans[loanId];

        if(loan.status == LoanStatus.Active) revert LoanActive();

        uint256 closedId = ++profile.loanClosedId;

        profile.closedLoanIds[identityIds][assetsAddress][protocolAddress].push(closedId);

        ClosedLoans storage closed =
            profile.loanClosed[identityIds][closedId];

        closed.closedId = closedId;
        closed.identityId = identityIds;
        closed.closedLoan = 1;
        closed.assetsAddress = assetsAddress;
        closed.protocolAddress = protocolAddress;

        profile.totalClosedLoan++;

        closed.closeHistory.push(
            paymentRecord({
                value: amount,
                timeStamp: block.timestamp
            })
        );
    }

    function riskProfile(
        address user,
        address protocolAddress,
        address assetsAddress,
        uint256 loanId,
        uint256 amount,
        uint256 valueInUsd
    ) internal {

        if(user == address(0)) revert InvalidUserId();
        if(protocolAddress == address(0)) revert InvalidProtocol();
        if(assetsAddress == address(0)) revert InvalidAssetAddress();
        if(loanId == 0) revert InvalidBorrowerId();
        if(amount == 0) revert AmountMustBeGreaterThanZero();
        if(valueInUsd == 0) revert UsdMustBeGreaterThanZero();

        uint256 identityIds = walletToIdentity[user];

        if(identityIds == 0) revert InvalidIdentity();

        AssetProfile storage profile = assetProfiles[identityIds];

        if(!profile.loanExists[loanId]) revert LoanNotFound();

        ActiveLoan storage loan = profile.activeLoans[loanId];

        if(loan.assetsAddress != assetsAddress) revert InvalidAssetAddress();
        if(loan.protocolAddress != protocolAddress) revert InvalidProtocol();

        uint256 riskId =
            profile.riskIds[identityIds][assetsAddress][protocolAddress];

        if(riskId == 0) {

            riskId = ++profile.riskId;

            profile.riskIds[identityIds][assetsAddress][protocolAddress] = riskId;

        }

        RiskProfile storage risk =
            profile.riskProfiles[identityIds][riskId];

        if(risk.riskId == 0) {
            risk.riskId = riskId;
            risk.identityId = identityIds;
            risk.assetsAddress = assetsAddress;
            risk.protocolAddress = protocolAddress;
        }

        risk.lastLiquidationTime = block.timestamp;
        risk.liquidationCount++;

        profile.totalLiquidationCount++;
        profile.totalLiquidatedValue += valueInUsd;

        risk.riskHistory.push(
            paymentRecord({
                timeStamp: block.timestamp,
                value: amount
            })
        );

        emit ProfileRisk(user, assetsAddress, protocolAddress, amount, valueInUsd);
    }

    

    function missedPayment(
        address user,
        address protocolAddress,
        address assetsAddress,
        uint256 loanId,
        uint256 amount,uint256 valueInUsd
        ) internal {

        if(user == address(0)) revert InvalidUserId();
        if(protocolAddress == address(0)) revert InvalidProtocol();
        if(assetsAddress == address(0)) revert InvalidAssetAddress();
        if(loanId == 0) revert InvalidBorrowerId();
        if(amount == 0) revert AmountMustBeGreaterThanZero();
        if(valueInUsd == 0) revert UsdMustBeGreaterThanZero();

        uint256 identityIds = walletToIdentity[user];
        if(identityIds == 0) revert InvalidIdentity();

        AssetProfile storage profile = assetProfiles[identityIds];
        if(!profile.loanExists[loanId]) revert LoanNotFound();
        ActiveLoan storage loan = profile.activeLoans[loanId];

        if(loan.assetsAddress != assetsAddress) revert InvalidAssetAddress();
        if(loan.protocolAddress != protocolAddress) revert InvalidProtocol();

        uint256 missedId = profile.MissedPaymentIds[identityIds][assetsAddress][protocolAddress];
        if(missedId == 0){
            missedId = ++profile.missedId;
            profile.MissedPaymentIds[identityIds][assetsAddress][protocolAddress] = missedId;

        }
        
        MissedPayment storage missed = profile.missedPayments[identityIds][missedId];

        if(missed.missedPaymentId == 0){
            missed.missedPaymentId = missedId;
            missed.identityId = identityIds;
            missed.assetsAddress = assetsAddress;
            missed.protocolAddress = protocolAddress;
        }
            missed.lateMissedPayment = block.timestamp;
            missed.missedCount++;         
            missed.missedPaymentValue += amount;
            missed.totalMissedValueInUsd += valueInUsd;
            profile.totalMissed++;
            profile.totalMissedValue +=amount;
            missed.missedHistory.push(
                paymentRecord({
                    value : amount,
                    timeStamp : block.timestamp
                })
            );
    }

    
    function latePayment(
        address user,
        address protocolAddress,
        address assetsAddress,
        uint256 loanId,
        uint256 amount,
        uint256 valueInUsd
        ) internal {
            if(user == address(0)) revert InvalidUserId();
            if(protocolAddress == address(0)) revert InvalidProtocol();
            if(assetsAddress == address(0)) revert InvalidAssetAddress();
            if(loanId == 0) revert InvalidBorrowerId();
            if(amount == 0) revert AmountMustBeGreaterThanZero();
            if(valueInUsd == 0) revert UsdMustBeGreaterThanZero();

            uint256 identityIds = walletToIdentity[user];
            if(identityIds == 0) revert InvalidIdentity();
            
            AssetProfile storage profile = assetProfiles[identityIds];
            if(!profile.loanExists[loanId]) revert LoanNotFound();

            ActiveLoan storage loan = profile.activeLoans[loanId];
            if(loan.assetsAddress != assetsAddress) revert InvalidAssetAddress();
            if(loan.protocolAddress != protocolAddress) revert InvalidProtocol();

            uint256 lateIds = profile.LatePaymentIds[identityIds][assetsAddress][protocolAddress];
            if(lateIds == 0){
                lateIds = ++profile.LateId;
                profile.LatePaymentIds[identityIds][assetsAddress][protocolAddress] = lateIds;
            }

            LatePayment storage late = profile.latePayments[identityIds][lateIds];

            if(late.lateId == 0) {
                late.lateId = lateIds;
                late.identityId = identityIds;
                late.assetsAddress = assetsAddress;
                late.protocolAddress = protocolAddress;
            }
                late.latePaymentCount++;
                late.lastLatePayment = block.timestamp;
                late.lateMissedValue += amount;
                late.totalLateValueInUsd += valueInUsd;
                profile.totalLate++;
                profile.totalLatePaymentValue += amount;
                late.LateHistory.push(
                    paymentRecord({
                        value : amount,
                        timeStamp : block.timestamp
                    })
                );
    }


    // -------------------------------
    // VIEW Functions
    // -------------------------------

    function getProfile(
        address user) 
        internal
        view 
        returns(
            uint256 identityIds,
            uint256 creditScoreValue,
            bool profileActive){
            if(user == address(0)) revert InvalidUserId();
            identityIds = walletToIdentity[user];

            if(identityIds == 0) revert InvalidUserId();

            AssetProfile storage profile = assetProfiles[identityIds];

            return(
                identityIds = profile.identityId,
                creditScoreValue = profile.creditScore,
                profileActive = profile.profileActive
            );
        }


    function getAssetsDeposit(
        address user,
        address _assetAddress,
        address protocolAddress)
        internal 
        view 
        returns (DepositAssets memory depositAsset){
        if(user == address(0)) revert InvalidUserId();
        uint256 identityIds = walletToIdentity[user];
        if (identityIds == 0) revert InvalidUserId();
        AssetProfile storage profile = assetProfiles[identityIds];
        uint256 assetId = profile.assetIdByAddress[_assetAddress][protocolAddress];
        if (assetId == 0) revert InvalidAssetId();
        DepositAssets storage deposit = profile.deposits[assetId];
        return deposit;
    }

    function getAllAssetsDeposit(
        address user) 
        internal 
        view 
        returns(
            DepositAssets[] memory depositAssets){

        if(user == address(0)) revert InvalidUserId();

        uint256 identityIds = walletToIdentity[user];
        if (identityIds == 0) revert InvalidUserId();
        
        AssetProfile storage profile = assetProfiles[identityIds];
        depositAssets = new DepositAssets[](profile.nextAssetId);

            for(uint256 i=1;i<=profile.nextAssetId;i++){
                depositAssets[i-1] = profile.deposits[i];
            }
            return depositAssets;
    }

    function getAssetLoanIds(
        address user,
        address assetAddress,
        address protocolAddress
    ) internal view returns (uint256[] memory) {
        if(user == address(0)) revert InvalidUserId();
        if(assetAddress == address(0)) revert InvalidAssetAddress();
        if(protocolAddress == address(0)) revert InvalidProtocol();
        uint256 identityIds = walletToIdentity[user];

        if (identityIds == 0) revert InvalidIdentity();
        if (assetAddress == address(0)) revert InvalidAssetAddress();
        if (protocolAddress == address(0)) revert InvalidProtocol();

        AssetProfile storage profile = assetProfiles[identityIds];

        return profile.assetLoanIds[assetAddress][protocolAddress];
    }

    function getLoanDetails(
        address user,
        uint256 loanId)
        internal 
        view
        returns(ActiveLoan memory ){

        if(user == address(0)) revert InvalidUserId();
        if(loanId == 0) revert InvaildLoanId();
        uint256 identityIds = walletToIdentity[user];

        if (identityIds == 0) revert InvalidIdentity();

        AssetProfile storage profile = assetProfiles[identityIds];

        if (!profile.loanExists[loanId]) revert LoanNotFound();

        ActiveLoan storage loan = profile.activeLoans[loanId];

        return loan;
    }

    function getActiveLoans(
        address user
    ) internal view returns (ActiveLoan[] memory) {
        if(user == address(0)) revert InvalidUserId();
        uint256 identityIds = walletToIdentity[user];
        if (identityIds == 0) revert InvalidUserId();
        AssetProfile storage profile = assetProfiles[identityIds];

        uint256 activeCount;
        for (uint256 i = 1; i <= profile.nextLoanId; i++) {
            if (profile.activeLoans[i].status == LoanStatus.Active) {
                activeCount++;
            }
        }

        
        ActiveLoan[] memory activeLoans = new ActiveLoan[](activeCount);

        
        uint256 index;

        for (uint256 i = 1; i <= profile.nextLoanId; i++) {
            if (profile.activeLoans[i].status == LoanStatus.Active) {
                activeLoans[index] = profile.activeLoans[i];
                index++;
            }
        }

        return activeLoans;
    }

    function getAllLoans(
        address user
    ) internal view returns (ActiveLoan[] memory) {
        if(user == address(0)) revert InvalidUserId();
        uint256 identityIds = walletToIdentity[user];

        if (identityIds == 0) revert InvalidUserId();

        AssetProfile storage profile = assetProfiles[identityIds];

        ActiveLoan[] memory activeLoans = new ActiveLoan[](profile.nextLoanId);

        for (uint256 i=1; i<= profile.nextLoanId;i++) {
            activeLoans[i-1] = profile.activeLoans[i];
        }
        return activeLoans;
    }

    

    function getRiskProfile(address user,uint256 riskId) external view returns(RiskProfile memory){
        if(user == address(0)) revert InvalidUserId();
        uint256 identityIds = walletToIdentity[user];

        if (identityIds == 0) revert InvalidUserId();

        AssetProfile storage profile = assetProfiles[identityIds];

        RiskProfile storage riskProfiles = profile.riskProfiles[identityIds][riskId];

        return riskProfiles;
    }

    function getAllRiskProfile(address user) internal view returns(RiskProfile[] memory){
        if(user == address(0)) revert InvalidUserId();
        uint256 identityIds = walletToIdentity[user];

        if (identityIds == 0) revert InvalidUserId(); 

        AssetProfile storage profile = assetProfiles[identityIds];

        RiskProfile[] memory riskProfiles = new RiskProfile[] (profile.totalLiquidationCount);

        for(uint256 i = 1; i<= profile.riskId; i++){
            RiskProfile storage risk = profile.riskProfiles[identityIds][i];
            if(risk.protocolAddress != address(0)){
               riskProfiles[i-1] = risk;  
            }
        }
        return riskProfiles;
    }
   
    function getMissedPayment(address user,uint256 missedId) internal view returns(MissedPayment memory) {

        if(user == address(0)) revert InvalidUserId();
        uint256 identityIds = walletToIdentity[user];

        if (identityIds == 0) revert InvalidUserId(); 

        AssetProfile storage profile = assetProfiles[identityIds];

        MissedPayment memory missedPayments = profile.missedPayments[identityIds][missedId];

        return missedPayments;
    }

    function getAllMissedPayment(address user) internal view returns(MissedPayment[] memory) {

        if(user == address(0)) revert InvalidUserId();
        uint256 identityIds = walletToIdentity[user];

        if (identityIds == 0) revert InvalidUserId(); 

        AssetProfile storage profile = assetProfiles[identityIds];

        MissedPayment[] memory missedPayments = new MissedPayment[](profile.totalMissed);

        for(uint256 i = 1; i<= profile.missedId; i++){
            MissedPayment storage missed = profile.missedPayments[identityIds][i];
            if(missed.protocolAddress != address(0)){
                missedPayments[i-1] = missed;
            }
        }
        return missedPayments;
    }


    function getLatePayment(address user,uint256 lateId) internal view  returns(LatePayment memory){
        if(user == address(0)) revert InvalidUserId();
        uint256 identityIds = walletToIdentity[user];

        if (identityIds == 0) revert InvalidUserId(); 

        AssetProfile storage profile = assetProfiles[identityIds];
        
        LatePayment memory latePayments = profile.latePayments[identityIds][lateId];
        return latePayments;
    }

    function getAllLatePayment(address user) internal view returns(LatePayment[] memory){
        if(user == address(0)) revert InvalidUserId();
        uint256 identityIds = walletToIdentity[user];

        if (identityIds == 0) revert InvalidUserId(); 

        AssetProfile storage profile = assetProfiles[identityIds];

        LatePayment[] memory latePayments = new LatePayment[](profile.totalLate);

        for(uint256 i = 1; i<= profile.LateId; i++){
            LatePayment storage late = profile.latePayments[identityIds][i];
            if(late.protocolAddress != address(0)){
                latePayments[i-1] = late;
            }
        }
        return latePayments;
    }

    function getClosedLoan(
        address user,
        uint256 loanId,
        uint256 closedId
    ) internal view returns (ClosedLoans memory) {

        uint256 identityId = walletToIdentity[user];
        if (identityId == 0) revert InvalidIdentity();

        AssetProfile storage profile = assetProfiles[identityId];
        if (!profile.loanExists[loanId]) revert InvaildLoanId();

        ActiveLoan storage loan = profile.activeLoans[loanId];
        if (loan.status == LoanStatus.Active) revert LoanActive();

        ClosedLoans storage closed = profile.loanClosed[identityId][closedId];

        if (closed.protocolAddress != loan.protocolAddress) {
            revert InvalidProtocol();
        }
        if (closed.assetsAddress != loan.assetsAddress) {
            revert InvalidAssetAddress();
        }

        return closed;
    }

    function getAllClosedLoan(
        address user
    ) internal view returns (ClosedLoans[] memory) {

        if (user == address(0)) revert InvalidUserId();

        uint256 identityId = walletToIdentity[user];

        if (identityId == 0) revert InvalidIdentity();

        AssetProfile storage profile = assetProfiles[identityId];

        ClosedLoans[] memory closedLoans =
            new ClosedLoans[](profile.totalClosedLoan);

        for (uint256 i = 1; i <= profile.loanClosedId; i++) {
            ClosedLoans storage closed =
                profile.loanClosed[identityId][i];
            if (closed.protocolAddress != address(0)) {
                closedLoans[i - 1] = closed;
            }
        }
        return closedLoans;
    }



    function getIdentity(address wallet) internal view returns (Identity memory){
            uint256 identityIds = walletToIdentity[wallet];
            if (identityIds == 0) revert IdentityNotFound();
            return identities[identityIds];
        }


        function isRegistered(address wallet) internal view returns (bool){
            return walletToIdentity[wallet] != 0;
        }

        function deactivateIdentity() external{
            uint256 identityIds = walletToIdentity[msg.sender];
                if (identityIds == 0) {
                revert IdentityNotFound();
            }
            Identity storage identity = identities[identityIds];
            if (!identity.isActive) revert IdentityAlreadyInactive();
            identity.isActive = false;
            emit IdentityDeactivated(identityIds,msg.sender);
        }

}

