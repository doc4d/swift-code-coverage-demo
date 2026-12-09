import Testing
@testable import Toolbox

@Suite struct BankAccountTests {
    @Test func depositAndWithdraw() throws {
        let account = BankAccount(owner: "Ada", initialBalance: 100)
        try account.deposit(50)
        try account.withdraw(30)
        #expect(account.balance == 120)
        #expect(account.history == [.deposit(50), .withdrawal(30)])
    }

    @Test func invalidAmount() {
        let account = BankAccount(owner: "Ada")
        #expect(throws: BankError.invalidAmount) { try account.deposit(-1) }
    }

    @Test func insufficientFunds() {
        let account = BankAccount(owner: "Ada", initialBalance: 10)
        #expect(throws: BankError.insufficientFunds(balance: 10, requested: 20)) {
            try account.withdraw(20)
        }
    }

    @Test func transfer() throws {
        let a = BankAccount(owner: "Ada", initialBalance: 100)
        let b = BankAccount(owner: "Bob")
        try a.transfer(40, to: b)
        #expect(a.balance == 60)
        #expect(b.balance == 40)
    }
    // Frozen accounts, transfer rollback and applyInterest are intentionally untested.
}
