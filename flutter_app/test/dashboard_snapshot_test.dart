import 'package:flutter_test/flutter_test.dart';
import 'package:kadan_kanakku/collection_models.dart';
import 'package:kadan_kanakku/dashboard_snapshot.dart';
import 'package:kadan_kanakku/emi_models.dart';
import 'package:kadan_kanakku/models.dart';

void main() {
  final now = DateTime(2026, 11, 30);

  Loan loan({
    required String id,
    required String direction,
    required double principal,
    required double rate,
    DateTime? closedAt,
    List<LoanPayment> payments = const [],
  }) =>
      Loan(
        id: id,
        direction: direction,
        person: '$id person',
        principal: principal,
        rate: rate,
        dueDay: 5,
        startDate: DateTime(2026, 1, 1),
        note: '',
        payments: payments,
        closedAt: closedAt,
      );

  EmiLoan emi({
    required String id,
    required String direction,
    DateTime? closedAt,
    List<EmiPayment> payments = const [],
    DateTime? firstDueDate,
  }) =>
      EmiLoan(
        id: id,
        direction: direction,
        person: '$id person',
        phone: '',
        principal: 12000,
        rate: 12,
        tenureMonths: 12,
        startDate: DateTime(2026, 1, 1),
        firstDueDate: firstDueDate ?? DateTime(2026, 2, 1),
        interestMethod: 'reducing',
        note: '',
        payments: payments,
        closedAt: closedAt,
      );

  CollectionLoan collection({
    required String id,
    required String direction,
    required double rate,
    DateTime? closedAt,
    List<CollectionPayment> payments = const [],
    DateTime? firstDueDate,
  }) =>
      CollectionLoan(
        id: id,
        direction: direction,
        person: '$id person',
        principal: 6000,
        rate: rate,
        type: CollectionLoanType.monthlyInterestOnly,
        startDate: DateTime(2026, 1, 1),
        firstDueDate: firstDueDate ?? DateTime(2026, 2, 1),
        payments: payments,
        closedAt: closedAt,
      );

  test('keeps regular loan metrics and adds all account types', () {
    final snapshot = DashboardSnapshot.build(
      loans: [
        loan(id: 'l1', direction: 'given', principal: 10000, rate: 12),
        loan(id: 'l2', direction: 'taken', principal: 5000, rate: 0),
      ],
      emiLoans: [emi(id: 'e1', direction: 'given')],
      collectionLoans: [
        collection(id: 'c1', direction: 'taken', rate: 0),
      ],
      savings: [
        SavingsEntry(
          id: 's1',
          name: 'Bank',
          type: 'bank',
          amount: 2000,
          updatedAt: now,
        ),
      ],
      now: now,
    );

    expect(snapshot.regularLent, 10000);
    expect(snapshot.regularBorrowed, 5000);
    expect(snapshot.regularReceivableInterest, greaterThan(0));
    expect(
        snapshot.regularNetPosition,
        snapshot.regularLent +
            snapshot.regularReceivableInterest -
            snapshot.regularBorrowed -
            snapshot.regularPayableInterest);
    expect(snapshot.emiOutstanding, greaterThan(0));
    expect(snapshot.collectionOutstanding, 6000);
    expect(snapshot.savingsTotal, 2000);
    expect(snapshot.totalReceivable, greaterThan(snapshot.regularLent));
    expect(snapshot.totalPayable, greaterThanOrEqualTo(11000));
    expect(
      snapshot.netWorth,
      snapshot.savingsTotal + snapshot.totalReceivable - snapshot.totalPayable,
    );
    expect(snapshot.totalOutstanding,
        10000 + 5000 + snapshot.emiOutstanding + 6000);
    expect(snapshot.activeAccountCount, 4);
  });

  test('excludes closed accounts from active totals but keeps their activity',
      () {
    final emiPayment = EmiPayment(
      id: 'ep',
      amount: 100,
      date: DateTime(2026, 10, 1),
      installmentNumber: 1,
    );
    final collectionPayment = CollectionPayment(
      id: 'cp',
      amount: 50,
      date: DateTime(2026, 10, 2),
      category: 'interest',
      allocations: const [
        CollectionAllocation(periodNumber: 1, interest: 50, principal: 0),
      ],
    );
    final snapshot = DashboardSnapshot.build(
      loans: const [],
      emiLoans: [
        emi(
          id: 'closed-emi',
          direction: 'given',
          closedAt: DateTime(2026, 11, 1),
          payments: [emiPayment],
        ),
      ],
      collectionLoans: [
        collection(
          id: 'closed-collection',
          direction: 'given',
          rate: 12,
          closedAt: DateTime(2026, 11, 1),
          payments: [collectionPayment],
        ),
      ],
      savings: const [],
      now: now,
    );

    expect(snapshot.emiCount, 0);
    expect(snapshot.collectionCount, 0);
    expect(snapshot.emiOutstanding, 0);
    expect(snapshot.collectionOutstanding, 0);
    expect(snapshot.recentActivity, hasLength(2));
    expect(
      snapshot.recentActivity.map((item) => item.date).toList(),
      [DateTime(2026, 10, 2), DateTime(2026, 10, 1)],
    );
  });

  test('collects due items from regular, EMI and collection accounts', () {
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final snapshot = DashboardSnapshot.build(
      loans: [
        loan(id: 'l1', direction: 'given', principal: 10000, rate: 12),
      ],
      emiLoans: [
        emi(
          id: 'e1',
          direction: 'given',
          firstDueDate: yesterday,
        ),
      ],
      collectionLoans: [
        collection(
          id: 'c1',
          direction: 'given',
          rate: 12,
          firstDueDate: yesterday,
        ),
      ],
      savings: const [],
      now: now,
    );

    final kinds = snapshot.dueItems.map((item) => item.kind).toSet();
    expect(kinds, {
      DashboardAccountKind.loan,
      DashboardAccountKind.emi,
      DashboardAccountKind.collection,
    });
    expect(snapshot.dueItems.any((item) => item.isOverdue), isTrue);
    expect(snapshot.overdueAccountCount, greaterThanOrEqualTo(3));
  });
}
