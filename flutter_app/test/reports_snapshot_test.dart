import 'package:flutter_test/flutter_test.dart';
import 'package:kadan_kanakku/collection_models.dart';
import 'package:kadan_kanakku/dashboard_snapshot.dart';
import 'package:kadan_kanakku/emi_models.dart';
import 'package:kadan_kanakku/models.dart';

void main() {
  test('reports aggregate loans, EMIs, collections and savings', () {
    final now = DateTime(2026, 6, 15);
    final loan = Loan(
      id: 'loan',
      direction: 'given',
      person: 'Shared',
      principal: 10000,
      rate: 12,
      dueDay: 5,
      startDate: DateTime(2026, 1, 1),
      note: '',
      payments: [
        LoanPayment(
          id: 'loan-interest',
          type: 'interest',
          amount: 100,
          date: DateTime(2026, 6, 10),
          month: '2026-06',
        ),
      ],
    );
    final emi = EmiLoan(
      id: 'emi',
      direction: 'given',
      person: 'Shared',
      phone: '',
      principal: 20000,
      rate: 12,
      tenureMonths: 6,
      startDate: DateTime(2026, 1, 1),
      firstDueDate: DateTime(2026, 2, 1),
      interestMethod: 'reducing',
      note: '',
      payments: [
        EmiPayment(
          id: 'emi-payment',
          amount: 1000,
          date: DateTime(2026, 6, 8),
          installmentNumber: 1,
        ),
      ],
    );
    final collection = CollectionLoan(
      id: 'collection',
      direction: 'given',
      person: 'Shared',
      principal: 5000,
      rate: 12,
      type: CollectionLoanType.monthlyInterestOnly,
      startDate: DateTime(2026, 1, 1),
      firstDueDate: DateTime(2026, 2, 1),
      payments: [
        CollectionPayment(
          id: 'collection-payment',
          amount: 200,
          date: DateTime(2026, 6, 5),
          category: 'interest',
          allocations: const [
            CollectionAllocation(periodNumber: 1, interest: 200, principal: 0),
          ],
        ),
      ],
    );
    final savings = [
      SavingsEntry(
        id: 'savings',
        name: 'Emergency fund',
        type: 'bank',
        amount: 7000,
        updatedAt: now,
      ),
    ];

    final report = ReportsSnapshot.build(
      loans: [loan],
      emiLoans: [emi],
      collectionLoans: [collection],
      savings: savings,
      now: now,
    );

    expect(report.lent, greaterThan(loan.outstanding));
    expect(report.interestEarned, greaterThan(300));
    expect(report.monthlyActivity.last.earned, greaterThan(100));
    expect(report.savingsTotal, 7000);
    expect(report.savingsCount, 1);
    expect(report.topPeople, hasLength(1));
    expect(report.topPeople.single.person, 'Shared');
    expect(report.topPeople.single.amount, greaterThan(loan.outstanding));
  });
}
