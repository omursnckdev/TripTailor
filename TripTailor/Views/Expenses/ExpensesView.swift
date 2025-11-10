import SwiftUI

struct ExpensesView: View {
    @Environment(\.dismiss) var dismiss
    @StateObject private var viewModel = ExpenseViewModel()
    let trip: Trip

    @State private var showingAddExpense = false

    var body: some View {
        NavigationView {
            VStack {
                // Summary Card
                ExpenseSummaryCard(
                    total: viewModel.getTotalExpenses(),
                    currency: trip.currency,
                    categoryBreakdown: viewModel.getExpensesByCategory()
                )
                .padding()

                // Tabs
                TabView {
                    ExpenseListTab(expenses: viewModel.expenses)
                        .tabItem {
                            Label("Expenses", systemImage: "list.bullet")
                        }

                    DebtsTab(debts: viewModel.debts, trip: trip)
                        .tabItem {
                            Label("Debts", systemImage: "arrow.left.arrow.right")
                        }
                }
            }
            .navigationTitle("Expenses")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Done") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingAddExpense = true }) {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddExpense) {
                AddExpenseView(trip: trip)
            }
        }
        .task {
            await viewModel.loadExpenses(for: trip.id ?? "")
        }
        .environmentObject(viewModel)
    }
}

struct ExpenseSummaryCard: View {
    let total: Double
    let currency: String
    let categoryBreakdown: [ExpenseCategory: Double]

    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            HStack {
                Text("Total Expenses")
                    .font(.headline)
                Spacer()
                Text("$\(Int(total))")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.blue)
            }

            Divider()

            if !categoryBreakdown.isEmpty {
                VStack(spacing: 8) {
                    ForEach(Array(categoryBreakdown.sorted(by: { $0.value > $1.value })), id: \.key) { category, amount in
                        HStack {
                            Image(systemName: category.icon)
                                .foregroundColor(.blue)
                            Text(category.rawValue)
                                .font(.subheadline)
                            Spacer()
                            Text("$\(Int(amount))")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(15)
    }
}

struct ExpenseListTab: View {
    let expenses: [Expense]

    var body: some View {
        List {
            ForEach(expenses) { expense in
                ExpenseRow(expense: expense)
            }
        }
    }
}

struct ExpenseRow: View {
    @EnvironmentObject var viewModel: ExpenseViewModel
    let expense: Expense

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Image(systemName: expense.category.icon)
                    .foregroundColor(.blue)

                VStack(alignment: .leading) {
                    Text(expense.description)
                        .font(.headline)

                    Text(formatDate(expense.date))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing) {
                    Text("$\(Int(expense.amount))")
                        .font(.headline)
                        .foregroundColor(.blue)

                    Text("Split \(expense.splitBetween.count) ways")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }

            if expense.splitBetween.count > 1 {
                Text("$\(String(format: "%.2f", expense.amountPerPerson)) per person")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 5)
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        return formatter.string(from: date)
    }
}

struct DebtsTab: View {
    @EnvironmentObject var viewModel: ExpenseViewModel
    let debts: [Debt]
    let trip: Trip

    var body: some View {
        List {
            if debts.isEmpty {
                VStack(spacing: 20) {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 60))
                        .foregroundColor(.green)

                    Text("All Settled Up!")
                        .font(.title2)
                        .fontWeight(.bold)

                    Text("No outstanding debts")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(40)
            } else {
                ForEach(debts) { debt in
                    DebtRow(debt: debt)
                }
            }
        }
    }
}

struct DebtRow: View {
    @EnvironmentObject var viewModel: ExpenseViewModel
    let debt: Debt

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                HStack {
                    Text("Debtor")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Image(systemName: "arrow.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("Creditor")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Text("$\(String(format: "%.2f", debt.amount))")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(debt.isSettled ? .green : .blue)
            }

            Spacer()

            if !debt.isSettled {
                Button(action: {
                    viewModel.settleDebt(debt)
                }) {
                    Text("Settle")
                        .font(.caption)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
            } else {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundColor(.green)
            }
        }
        .padding(.vertical, 5)
    }
}

struct AddExpenseView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var viewModel: ExpenseViewModel
    @EnvironmentObject var authViewModel: AuthenticationViewModel
    let trip: Trip

    @State private var description = ""
    @State private var amount = ""
    @State private var selectedCategory: ExpenseCategory = .food
    @State private var date = Date()
    @State private var splitBetween: Set<String> = []

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Expense Details")) {
                    TextField("Description", text: $description)

                    HStack {
                        Text("$")
                        TextField("Amount", text: $amount)
                            .keyboardType(.decimalPad)
                    }

                    Picker("Category", selection: $selectedCategory) {
                        ForEach(ExpenseCategory.allCases, id: \.self) { category in
                            HStack {
                                Image(systemName: category.icon)
                                Text(category.rawValue)
                            }
                            .tag(category)
                        }
                    }

                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }

                Section(header: Text("Split With")) {
                    ForEach(trip.participants, id: \.self) { participantId in
                        HStack {
                            Text("Participant")
                            Spacer()
                            if splitBetween.contains(participantId) {
                                Image(systemName: "checkmark")
                                    .foregroundColor(.blue)
                            }
                        }
                        .contentShape(Rectangle())
                        .onTapGesture {
                            if splitBetween.contains(participantId) {
                                splitBetween.remove(participantId)
                            } else {
                                splitBetween.insert(participantId)
                            }
                        }
                    }
                }

                if !splitBetween.isEmpty, let amountValue = Double(amount) {
                    Section {
                        HStack {
                            Text("Per Person")
                            Spacer()
                            Text("$\(String(format: "%.2f", amountValue / Double(splitBetween.count)))")
                                .foregroundColor(.blue)
                        }
                    }
                }
            }
            .navigationTitle("Add Expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }

                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveExpense()
                    }
                    .disabled(!canSave)
                }
            }
        }
        .onAppear {
            // Auto-select all participants
            splitBetween = Set(trip.participants)
        }
    }

    private var canSave: Bool {
        !description.isEmpty && !amount.isEmpty && Double(amount) != nil && !splitBetween.isEmpty
    }

    private func saveExpense() {
        guard let amountValue = Double(amount),
              let userId = authViewModel.user?.id,
              let tripId = trip.id else { return }

        let expense = Expense(
            tripId: tripId,
            amount: amountValue,
            currency: trip.currency,
            description: description,
            category: selectedCategory,
            paidBy: userId,
            splitBetween: Array(splitBetween),
            date: date,
            placeId: nil,
            createdAt: Date()
        )

        Task {
            await viewModel.addExpense(expense)
            dismiss()
        }
    }
}

struct ExpensesView_Previews: PreviewProvider {
    static var previews: some View {
        ExpensesView(trip: Trip(
            name: "Paris Trip",
            cities: [City(name: "Paris", country: "France", latitude: 48.8566, longitude: 2.3522)],
            startDate: Date(),
            endDate: Date().addingTimeInterval(7 * 24 * 60 * 60),
            budget: 2000,
            currency: "USD",
            interests: ["Food"],
            days: [],
            participants: ["user1"],
            createdBy: "user1",
            createdAt: Date(),
            updatedAt: Date(),
            isMultiCity: false
        ))
        .environmentObject(AuthenticationViewModel())
    }
}
