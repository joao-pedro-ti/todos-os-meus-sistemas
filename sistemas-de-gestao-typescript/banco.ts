// ============================================
// 1. TYPES
// ============================================

type AccountStatus = "ACTIVE" | "BLOCKED";

type TransactionType =
    | "DEPOSIT"
    | "WITHDRAWAL"
    | "TRANSFER";

interface Account {
    id: string;
    owner: string;
    balance: number;
    status: AccountStatus;
}

interface Transaction {
    id: string;
    type: TransactionType;
    amount: number;
    sourceAccount: string;
    destinationAccount?: string;
    date: Date;
}

interface BankState {
    accounts: Account[];
    transactions: Transaction[];
}


// ============================================
// 2. STATE
// ============================================

const state: BankState = {
    accounts: [],
    transactions: []
};


// ============================================
// 3. ID GENERATOR
// ============================================

const generateId = (): string =>
    crypto.randomUUID();


// ============================================
// 4. ACCOUNT REPOSITORY
// ============================================

const findAccount = (
    id: string,
    index: number = 0
): Account | undefined => {

    if (index >= state.accounts.length) {
        return undefined;
    }

    const account = state.accounts[index];

    return account.id === id
        ? account
        : findAccount(id, index + 1);
};


const saveAccount = (account: Account): void => {
    state.accounts = [...state.accounts, account];
};


const updateAccount = (
    updatedAccount: Account,
    index: number = 0
): void => {

    if (index >= state.accounts.length) {
        throw new Error("Conta não encontrada.");
    }

    if (state.accounts[index].id === updatedAccount.id) {
        state.accounts = state.accounts.map(
            (account, currentIndex) =>
                currentIndex === index
                    ? updatedAccount
                    : account
        );

        return;
    }

    updateAccount(updatedAccount, index + 1);
};


// ============================================
// 5. TRANSACTION REPOSITORY
// ============================================

const saveTransaction = (
    transaction: Transaction
): void => {

    state.transactions = [
        ...state.transactions,
        transaction
    ];
};


const getTransactions = (
    accountId: string,
    index: number = 0,
    result: Transaction[] = []
): Transaction[] => {

    if (index >= state.transactions.length) {
        return result;
    }

    const transaction = state.transactions[index];

    const belongsToAccount =
        transaction.sourceAccount === accountId ||
        transaction.destinationAccount === accountId;

    return getTransactions(
        accountId,
        index + 1,
        belongsToAccount
            ? [...result, transaction]
            : result
    );
};


// ============================================
// 6. ACCOUNT VALIDATION
// ============================================

const validateOwner = (owner: string): void => {

    if (!owner.trim()) {
        throw new Error("Nome do titular obrigatório.");
    }
};


const validateAmount = (amount: number): void => {

    if (!Number.isFinite(amount) || amount <= 0) {
        throw new Error("Valor financeiro inválido.");
    }
};


const validateAccount = (account: Account): void => {

    if (account.status !== "ACTIVE") {
        throw new Error("Conta bloqueada.");
    }
};


// ============================================
// 7. ACCOUNT SERVICE
// ============================================

const createAccount = (owner: string): Account => {

    validateOwner(owner);

    const account: Account = {
        id: generateId(),
        owner,
        balance: 0,
        status: "ACTIVE"
    };

    saveAccount(account);

    return account;
};


const getAccountBalance = (id: string): number => {

    const account = findAccount(id);

    if (!account) {
        throw new Error("Conta não encontrada.");
    }

    return account.balance;
};


const blockAccount = (id: string): void => {

    const account = findAccount(id);

    if (!account) {
        throw new Error("Conta não encontrada.");
    }

    updateAccount({
        ...account,
        status: "BLOCKED"
    });
};


const activateAccount = (id: string): void => {

    const account = findAccount(id);

    if (!account) {
        throw new Error("Conta não encontrada.");
    }

    updateAccount({
        ...account,
        status: "ACTIVE"
    });
};


// ============================================
// 8. TRANSACTION SERVICE
// ============================================

const createTransaction = (
    type: TransactionType,
    amount: number,
    sourceAccount: string,
    destinationAccount?: string
): Transaction => {

    return {
        id: generateId(),
        type,
        amount,
        sourceAccount,
        destinationAccount,
        date: new Date()
    };
};


// ============================================
// 9. DEPOSIT SERVICE
// ============================================

const deposit = (
    accountId: string,
    amount: number
): Account => {

    validateAmount(amount);

    const account = findAccount(accountId);

    if (!account) {
        throw new Error("Conta não encontrada.");
    }

    validateAccount(account);

    const updatedAccount: Account = {
        ...account,
        balance: account.balance + amount
    };

    updateAccount(updatedAccount);

    saveTransaction(
        createTransaction(
            "DEPOSIT",
            amount,
            accountId
        )
    );

    return updatedAccount;
};


// ============================================
// 10. WITHDRAWAL SERVICE
// ============================================

const withdraw = (
    accountId: string,
    amount: number
): Account => {

    validateAmount(amount);

    const account = findAccount(accountId);

    if (!account) {
        throw new Error("Conta não encontrada.");
    }

    validateAccount(account);

    if (account.balance < amount) {
        throw new Error("Saldo insuficiente.");
    }

    const updatedAccount: Account = {
        ...account,
        balance: account.balance - amount
    };

    updateAccount(updatedAccount);

    saveTransaction(
        createTransaction(
            "WITHDRAWAL",
            amount,
            accountId
        )
    );

    return updatedAccount;
};


// ============================================
// 11. TRANSFER SERVICE
// ============================================

const transfer = (
    sourceId: string,
    destinationId: string,
    amount: number
): void => {

    validateAmount(amount);

    if (sourceId === destinationId) {
        throw new Error("Transferência para a mesma conta.");
    }

    const source = findAccount(sourceId);
    const destination = findAccount(destinationId);

    if (!source || !destination) {
        throw new Error("Uma das contas não existe.");
    }

    validateAccount(source);
    validateAccount(destination);

    if (source.balance < amount) {
        throw new Error("Saldo insuficiente.");
    }

    const updatedSource: Account = {
        ...source,
        balance: source.balance - amount
    };

    const updatedDestination: Account = {
        ...destination,
        balance: destination.balance + amount
    };

    updateAccount(updatedSource);
    updateAccount(updatedDestination);

    saveTransaction(
        createTransaction(
            "TRANSFER",
            amount,
            sourceId,
            destinationId
        )
    );
};


// ============================================
// 12. ACCOUNT LISTING
// ============================================

const listAccounts = (
    index: number = 0,
    result: Account[] = []
): Account[] => {

    if (index >= state.accounts.length) {
        return result;
    }

    return listAccounts(
        index + 1,
        [...result, state.accounts[index]]
    );
};


// ============================================
// 13. BANK REPORT
// ============================================

interface BankReport {
    totalAccounts: number;
    activeAccounts: number;
    blockedAccounts: number;
    totalBalance: number;
}


const generateReport = (
    index: number = 0,
    report: BankReport = {
        totalAccounts: 0,
        activeAccounts: 0,
        blockedAccounts: 0,
        totalBalance: 0
    }
): BankReport => {

    if (index >= state.accounts.length) {
        return report;
    }

    const account = state.accounts[index];

    return generateReport(
        index + 1,
        {
            totalAccounts: report.totalAccounts + 1,

            activeAccounts:
                report.activeAccounts +
                (account.status === "ACTIVE" ? 1 : 0),

            blockedAccounts:
                report.blockedAccounts +
                (account.status === "BLOCKED" ? 1 : 0),

            totalBalance:
                report.totalBalance + account.balance
        }
    );
};


// ============================================
// 14. BANK APPLICATION
// ============================================

const BankApplication = {

    createAccount,

    findAccount,

    listAccounts,

    getAccountBalance,

    blockAccount,

    activateAccount,

    deposit,

    withdraw,

    transfer,

    getTransactions,

    generateReport

};


// ============================================
// 15. EXECUTION EXAMPLE
// ============================================

const account1 = BankApplication.createAccount(
    "João Pedro"
);

const account2 = BankApplication.createAccount(
    "Maria Silva"
);

BankApplication.deposit(
    account1.id,
    1500
);

BankApplication.deposit(
    account2.id,
    500
);

BankApplication.transfer(
    account1.id,
    account2.id,
    300
);

BankApplication.withdraw(
    account2.id,
    100
);

const balance1 = BankApplication.getAccountBalance(
    account1.id
);

const balance2 = BankApplication.getAccountBalance(
    account2.id
);

const transactions = BankApplication.getTransactions(
    account1.id
);

const accounts = BankApplication.listAccounts();

const report = BankApplication.generateReport();

console.log("CONTA 1:", account1);
console.log("CONTA 2:", account2);

console.log("SALDO 1:", balance1);
console.log("SALDO 2:", balance2);

console.log("TRANSAÇÕES:", transactions);
console.log("CONTAS:", accounts);
console.log("RELATÓRIO:", report);