/// Errors raised by `BankAccount`.
public enum BankError: Error, Equatable {
    case invalidAmount
    case insufficientFunds(balance: Double, requested: Double)
    case accountFrozen
}

/// A toy bank account with a transaction log.
public final class BankAccount {
    public enum Transaction: Equatable {
        case deposit(Double)
        case withdrawal(Double)
        case interest(Double)
    }

    public let owner: String
    public private(set) var balance: Double
    public private(set) var history: [Transaction] = []
    public var isFrozen = false

    public init(owner: String, initialBalance: Double = 0) {
        self.owner = owner
        self.balance = initialBalance
    }

    public func deposit(_ amount: Double) throws {
        guard !isFrozen else { throw BankError.accountFrozen }
        guard amount > 0 else { throw BankError.invalidAmount }
        balance += amount
        history.append(.deposit(amount))
    }

    public func withdraw(_ amount: Double) throws {
        guard !isFrozen else { throw BankError.accountFrozen }
        guard amount > 0 else { throw BankError.invalidAmount }
        guard amount <= balance else {
            throw BankError.insufficientFunds(balance: balance, requested: amount)
        }
        balance -= amount
        history.append(.withdrawal(amount))
    }

    public func transfer(_ amount: Double, to other: BankAccount) throws {
        try withdraw(amount)
        do {
            try other.deposit(amount)
        } catch {
            // Roll back if the destination refuses the money.
            balance += amount
            history.removeLast()
            throw error
        }
    }

    /// Applies yearly interest. Intentionally left untested to show uncovered lines.
    public func applyInterest(rate: Double) {
        guard rate > 0, !isFrozen else { return }
        let interest = balance * rate
        balance += interest
        history.append(.interest(interest))
    }
}
