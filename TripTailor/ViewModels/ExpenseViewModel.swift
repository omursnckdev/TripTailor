import Foundation
import SwiftUI

@MainActor
class ExpenseViewModel: ObservableObject {
    @Published var expenses: [Expense] = []
    @Published var debts: [Debt] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let firebaseService = FirebaseService.shared

    func loadExpenses(for tripId: String) async {
        isLoading = true

        do {
            expenses = try await firebaseService.getTripExpenses(tripId: tripId)
            calculateDebts(tripId: tripId)
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    func addExpense(_ expense: Expense) async {
        do {
            let expenseId = try await firebaseService.saveExpense(expense)
            var savedExpense = expense
            savedExpense.id = expenseId
            expenses.insert(savedExpense, at: 0)

            calculateDebts(tripId: expense.tripId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func deleteExpense(_ expense: Expense) async {
        guard let expenseId = expense.id else { return }

        do {
            try await firebaseService.deleteExpense(expenseId: expenseId)
            expenses.removeAll { $0.id == expenseId }
            calculateDebts(tripId: expense.tripId)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func getTotalExpenses() -> Double {
        expenses.reduce(0) { $0 + $1.amount }
    }

    func getExpensesByCategory() -> [ExpenseCategory: Double] {
        var categoryTotals: [ExpenseCategory: Double] = [:]

        for expense in expenses {
            categoryTotals[expense.category, default: 0] += expense.amount
        }

        return categoryTotals
    }

    func getUserBalance(userId: String) -> Double {
        let paid = expenses.filter { $0.paidBy == userId }.reduce(0) { $0 + $1.amount }
        let owed = expenses.filter { $0.splitBetween.contains(userId) }.reduce(0) { $0 + $1.amountPerPerson }

        return paid - owed
    }

    private func calculateDebts(tripId: String) {
        var balances: [String: Double] = [:]

        // Calculate net balance for each user
        for expense in expenses {
            // User who paid gets positive balance
            balances[expense.paidBy, default: 0] += expense.amount

            // Users who should split get negative balance
            let amountPerPerson = expense.amountPerPerson
            for userId in expense.splitBetween {
                balances[userId, default: 0] -= amountPerPerson
            }
        }

        // Simplify debts using greedy algorithm
        var creditors = balances.filter { $0.value > 0.01 }.sorted { $0.value > $1.value }
        var debtors = balances.filter { $0.value < -0.01 }.sorted { $0.value < $1.value }

        var newDebts: [Debt] = []

        while !creditors.isEmpty && !debtors.isEmpty {
            let creditor = creditors[0]
            let debtor = debtors[0]

            let amount = min(creditor.value, -debtor.value)

            let debt = Debt(
                debtor: debtor.key,
                creditor: creditor.key,
                amount: amount,
                currency: expenses.first?.currency ?? "USD",
                tripId: tripId,
                isSettled: false,
                settledAt: nil
            )

            newDebts.append(debt)

            // Update balances
            creditors[0].value -= amount
            debtors[0].value += amount

            // Remove if settled
            if creditors[0].value < 0.01 {
                creditors.removeFirst()
            }
            if debtors[0].value > -0.01 {
                debtors.removeFirst()
            }
        }

        debts = newDebts
    }

    func settleDebt(_ debt: Debt) {
        if let index = debts.firstIndex(where: { $0.id == debt.id }) {
            debts[index].isSettled = true
            debts[index].settledAt = Date()
        }
    }
}
