import 'dart:math' as math;

import 'collection_models.dart';
import 'emi_models.dart';
import 'models.dart';

enum DashboardAccountKind { loan, emi, collection }

class DashboardDueItem {
  const DashboardDueItem({
    required this.kind,
    required this.accountId,
    required this.person,
    required this.direction,
    required this.dueDate,
    required this.amount,
    required this.category,
    required this.isOverdue,
  });

  final DashboardAccountKind kind;
  final String accountId;
  final String person;
  final String direction;
  final DateTime dueDate;
  final double amount;
  final String category;
  final bool isOverdue;

  String get key =>
      '${kind.name}:$accountId:${dueDate.toIso8601String()}:$category';
}

class DashboardActivityEntry {
  const DashboardActivityEntry({
    required this.entryId,
    required this.kind,
    required this.accountId,
    required this.person,
    required this.direction,
    required this.category,
    required this.amount,
    required this.date,
  });

  final String entryId;
  final DashboardAccountKind kind;
  final String accountId;
  final String person;
  final String direction;
  final String category;
  final double amount;
  final DateTime date;
}

class DashboardSnapshot {
  DashboardSnapshot._({
    required this.asOf,
    required this.regularLent,
    required this.regularBorrowed,
    required this.regularReceivableInterest,
    required this.regularPayableInterest,
    required this.regularNetPosition,
    required this.totalReceivable,
    required this.totalPayable,
    required this.netWorth,
    required this.savingsTotal,
    required this.regularOutstanding,
    required this.interestFreeOutstanding,
    required this.emiOutstanding,
    required this.collectionOutstanding,
    required this.totalOutstanding,
    required this.regularCount,
    required this.interestFreeCount,
    required this.emiCount,
    required this.collectionCount,
    required this.activeAccountCount,
    required this.overdueAccountCount,
    required this.dueTodayCount,
    required this.upcomingCount,
    required this.emiMonthlyInstallment,
    required this.emiCollected,
    required this.emiOutstandingPrincipal,
    required this.emiInterestEarned,
    required this.collectionOverdue,
    required this.nextCollectionDate,
    required this.nextCollectionAmount,
    required this.dueItems,
    required this.nextDue,
    required this.recentActivity,
    required this.topSavings,
  });

  final DateTime asOf;
  final double regularLent;
  final double regularBorrowed;
  final double regularReceivableInterest;
  final double regularPayableInterest;
  final double regularNetPosition;
  final double totalReceivable;
  final double totalPayable;
  final double netWorth;
  final double savingsTotal;
  final double regularOutstanding;
  final double interestFreeOutstanding;
  final double emiOutstanding;
  final double collectionOutstanding;
  final double totalOutstanding;
  final int regularCount;
  final int interestFreeCount;
  final int emiCount;
  final int collectionCount;
  final int activeAccountCount;
  final int overdueAccountCount;
  final int dueTodayCount;
  final int upcomingCount;
  final double emiMonthlyInstallment;
  final double emiCollected;
  final double emiOutstandingPrincipal;
  final double emiInterestEarned;
  final double collectionOverdue;
  final DateTime? nextCollectionDate;
  final double nextCollectionAmount;
  final List<DashboardDueItem> dueItems;
  final DashboardDueItem? nextDue;
  final List<DashboardActivityEntry> recentActivity;
  final List<SavingsEntry> topSavings;

  factory DashboardSnapshot.build({
    required List<Loan> loans,
    required List<EmiLoan> emiLoans,
    required List<CollectionLoan> collectionLoans,
    required List<SavingsEntry> savings,
    DateTime? now,
  }) {
    final asOf = now ?? DateTime.now();
    final today = DateTime(asOf.year, asOf.month, asOf.day);
    final horizon = today.add(const Duration(days: 60));
    final horizon30 = today.add(const Duration(days: 30));

    final activeLoans = loans.where((item) => !item.isClosed).toList();
    final activeEmiLoans = emiLoans.where((item) => !item.isClosed).toList();
    final activeCollections =
        collectionLoans.where((item) => !item.isClosed).toList();

    final interestFreeLoans =
        activeLoans.where((item) => item.rate <= 0).toList();
    final interestBearingLoans =
        activeLoans.where((item) => item.rate > 0).toList();

    final regularLent = activeLoans
        .where((item) => item.direction == 'given')
        .fold<double>(0, (sum, item) => sum + item.outstanding);
    final regularBorrowed = activeLoans
        .where((item) => item.direction == 'taken')
        .fold<double>(0, (sum, item) => sum + item.outstanding);
    final regularReceivableInterest = interestBearingLoans
        .where((item) => item.direction == 'given')
        .fold<double>(
            0, (sum, item) => sum + item.overdueInterest(today: asOf));
    final regularPayableInterest = interestBearingLoans
        .where((item) => item.direction == 'taken')
        .fold<double>(
            0, (sum, item) => sum + item.overdueInterest(today: asOf));

    final regularOutstanding = interestBearingLoans.fold<double>(
      0,
      (sum, item) => sum + item.outstanding,
    );
    final interestFreeOutstanding = interestFreeLoans.fold<double>(
      0,
      (sum, item) => sum + item.outstanding,
    );
    final emiOutstanding = activeEmiLoans.fold<double>(
      0,
      (sum, item) => sum + item.outstandingBalance,
    );
    final collectionOutstanding = activeCollections.fold<double>(
      0,
      (sum, item) => sum + item.settlementOutstanding(today: asOf),
    );

    final givenEmi = activeEmiLoans
        .where((item) => item.direction == 'given')
        .fold<double>(0, (sum, item) => sum + item.outstandingBalance);
    final takenEmi = activeEmiLoans
        .where((item) => item.direction == 'taken')
        .fold<double>(0, (sum, item) => sum + item.outstandingBalance);
    final givenCollections = activeCollections
        .where((item) => item.direction == 'given')
        .fold<double>(
          0,
          (sum, item) => sum + item.settlementOutstanding(today: asOf),
        );
    final takenCollections = activeCollections
        .where((item) => item.direction == 'taken')
        .fold<double>(
          0,
          (sum, item) => sum + item.settlementOutstanding(today: asOf),
        );

    final savingsTotal =
        savings.fold<double>(0, (sum, item) => sum + item.amount);
    final totalReceivable =
        regularLent + regularReceivableInterest + givenEmi + givenCollections;
    final totalPayable =
        regularBorrowed + regularPayableInterest + takenEmi + takenCollections;
    final regularNetPosition = regularLent +
        regularReceivableInterest -
        regularBorrowed -
        regularPayableInterest;

    final dueItems = <DashboardDueItem>[];
    for (final loan in interestBearingLoans) {
      for (final month in loan.monthsThrough(horizon)) {
        final status = loan.statusFor(month, today: asOf);
        if (status.remaining <= .009) continue;
        final due = DateTime(
          status.dueDate.year,
          status.dueDate.month,
          status.dueDate.day,
        );
        if (due.isAfter(horizon)) continue;
        dueItems.add(
          DashboardDueItem(
            kind: DashboardAccountKind.loan,
            accountId: loan.id,
            person: loan.person,
            direction: loan.direction,
            dueDate: due,
            amount: status.remaining,
            category: 'interest',
            isOverdue: due.isBefore(today),
          ),
        );
      }
    }
    for (final loan in activeEmiLoans) {
      for (final installment in loan.schedule) {
        final remaining = loan.remainingForInstallment(installment.number);
        if (remaining <= emiTolerance) continue;
        final due = DateTime(
          installment.dueDate.year,
          installment.dueDate.month,
          installment.dueDate.day,
        );
        if (due.isAfter(horizon)) continue;
        dueItems.add(
          DashboardDueItem(
            kind: DashboardAccountKind.emi,
            accountId: loan.id,
            person: loan.person,
            direction: loan.direction,
            dueDate: due,
            amount: remaining,
            category: 'emi',
            isOverdue: due.isBefore(today),
          ),
        );
      }
    }
    for (final loan in activeCollections) {
      for (final period in loan.notificationPeriods(
        today: asOf,
        limit: 24,
      )) {
        final remaining = loan.remainingForPeriod(period.number);
        if (remaining <= collectionTolerance) continue;
        final due = DateTime(
          period.dueDate.year,
          period.dueDate.month,
          period.dueDate.day,
        );
        if (due.isAfter(horizon)) continue;
        dueItems.add(
          DashboardDueItem(
            kind: DashboardAccountKind.collection,
            accountId: loan.id,
            person: loan.person,
            direction: loan.direction,
            dueDate: due,
            amount: remaining,
            category: loan.isEmi ? 'emi' : 'interest',
            isOverdue: due.isBefore(today),
          ),
        );
      }
    }
    dueItems.sort((a, b) {
      final dateOrder = a.dueDate.compareTo(b.dueDate);
      return dateOrder != 0 ? dateOrder : a.key.compareTo(b.key);
    });

    final overdueAccounts = interestBearingLoans
            .where((item) => item.overdueInterest(today: asOf) > .009)
            .length +
        activeEmiLoans
            .where((item) => item.overdueAmount(today: asOf) > emiTolerance)
            .length +
        activeCollections
            .where(
              (item) => item.overdueAmount(today: asOf) > collectionTolerance,
            )
            .length;
    final dueTodayCount = dueItems
        .where((item) => !item.isOverdue && item.dueDate.isBefore(horizon30))
        .where((item) => item.dueDate.difference(today).inDays <= 0)
        .length;
    final upcomingCount = dueItems
        .where((item) => !item.isOverdue)
        .where((item) => item.dueDate.isAfter(today))
        .where((item) => !item.dueDate.isAfter(horizon30))
        .length;
    DashboardDueItem? nextDue;
    for (final item in dueItems) {
      if (item.isOverdue) continue;
      nextDue = item;
      break;
    }

    final activity = <DashboardActivityEntry>[];
    for (final loan in loans) {
      for (final payment in loan.payments) {
        activity.add(
          DashboardActivityEntry(
            entryId: 'loan:${loan.id}:${payment.id}',
            kind: DashboardAccountKind.loan,
            accountId: loan.id,
            person: loan.person,
            direction: loan.direction,
            category: payment.type,
            amount: payment.amount,
            date: payment.date,
          ),
        );
      }
    }
    for (final loan in emiLoans) {
      for (final payment in loan.payments) {
        activity.add(
          DashboardActivityEntry(
            entryId: 'emi:${loan.id}:${payment.id}',
            kind: DashboardAccountKind.emi,
            accountId: loan.id,
            person: loan.person,
            direction: loan.direction,
            category: 'emi',
            amount: payment.amount,
            date: payment.date,
          ),
        );
      }
    }
    for (final loan in collectionLoans) {
      for (final payment in loan.payments) {
        activity.add(
          DashboardActivityEntry(
            entryId: 'collection:${loan.id}:${payment.id}',
            kind: DashboardAccountKind.collection,
            accountId: loan.id,
            person: loan.person,
            direction: loan.direction,
            category: payment.category,
            amount: payment.amount,
            date: payment.date,
          ),
        );
      }
    }
    activity.sort((a, b) {
      final dateOrder = b.date.compareTo(a.date);
      return dateOrder != 0 ? dateOrder : a.entryId.compareTo(b.entryId);
    });

    DateTime? nextCollectionDate;
    double nextCollectionAmount = 0;
    for (final loan in activeCollections) {
      final date = loan.nextCollectionDate;
      if (date == null) continue;
      if (nextCollectionDate == null || date.isBefore(nextCollectionDate)) {
        nextCollectionDate = date;
        nextCollectionAmount = loan.nextCollectionAmount;
      }
    }

    final topSavings = savings.toList()
      ..sort((a, b) {
        final amountOrder = b.amount.compareTo(a.amount);
        return amountOrder != 0 ? amountOrder : a.id.compareTo(b.id);
      });

    return DashboardSnapshot._(
      asOf: asOf,
      regularLent: regularLent,
      regularBorrowed: regularBorrowed,
      regularReceivableInterest: regularReceivableInterest,
      regularPayableInterest: regularPayableInterest,
      regularNetPosition: regularNetPosition,
      totalReceivable: totalReceivable,
      totalPayable: totalPayable,
      netWorth: savingsTotal + totalReceivable - totalPayable,
      savingsTotal: savingsTotal,
      regularOutstanding: regularOutstanding,
      interestFreeOutstanding: interestFreeOutstanding,
      emiOutstanding: emiOutstanding,
      collectionOutstanding: collectionOutstanding,
      totalOutstanding: regularLent +
          regularBorrowed +
          emiOutstanding +
          collectionOutstanding,
      regularCount: interestBearingLoans.length,
      interestFreeCount: interestFreeLoans.length,
      emiCount: activeEmiLoans.length,
      collectionCount: activeCollections.length,
      activeAccountCount:
          activeLoans.length + activeEmiLoans.length + activeCollections.length,
      overdueAccountCount: overdueAccounts,
      dueTodayCount: dueTodayCount,
      upcomingCount: upcomingCount,
      emiMonthlyInstallment: activeEmiLoans.fold<double>(
        0,
        (sum, item) => sum + item.monthlyEmi,
      ),
      emiCollected: emiLoans.fold<double>(
        0,
        (sum, item) => sum + item.totalPaid,
      ),
      emiOutstandingPrincipal: activeEmiLoans.fold<double>(
        0,
        (sum, item) => sum + item.outstandingPrincipal,
      ),
      emiInterestEarned: emiLoans.fold<double>(
        0,
        (sum, item) => sum + item.interestPaid,
      ),
      collectionOverdue: activeCollections.fold<double>(
        0,
        (sum, item) => sum + item.overdueAmount(today: asOf),
      ),
      nextCollectionDate: nextCollectionDate,
      nextCollectionAmount: nextCollectionAmount,
      dueItems: dueItems,
      nextDue: nextDue,
      recentActivity: activity,
      topSavings: topSavings.take(3).toList(),
    );
  }
}

class ReportsMonth {
  const ReportsMonth({
    required this.month,
    required this.earned,
    required this.paid,
  });

  final DateTime month;
  final double earned;
  final double paid;
}

class ReportsPerson {
  const ReportsPerson({required this.person, required this.amount});

  final String person;
  final double amount;
}

class ReportsSnapshot {
  ReportsSnapshot._({
    required this.dashboard,
    required this.lent,
    required this.borrowed,
    required this.savingsTotal,
    required this.interestEarned,
    required this.interestPaid,
    required this.netInterest,
    required this.regularInterestEarned,
    required this.emiInterestEarned,
    required this.collectionInterestEarned,
    required this.regularInterestPaid,
    required this.emiInterestPaid,
    required this.collectionInterestPaid,
    required this.interestCollectionRate,
    required this.principalRecoveryRate,
    required this.savingsCount,
    required this.overdueAccounts,
    required this.totalExposure,
    required this.age30,
    required this.age60,
    required this.age90,
    required this.topPeople,
    required this.monthlyActivity,
  });

  final DashboardSnapshot dashboard;
  final double lent;
  final double borrowed;
  final double savingsTotal;
  final double interestEarned;
  final double interestPaid;
  final double netInterest;
  final double regularInterestEarned;
  final double emiInterestEarned;
  final double collectionInterestEarned;
  final double regularInterestPaid;
  final double emiInterestPaid;
  final double collectionInterestPaid;
  final double interestCollectionRate;
  final double principalRecoveryRate;
  final int savingsCount;
  final int overdueAccounts;
  final double totalExposure;
  final double age30;
  final double age60;
  final double age90;
  final List<ReportsPerson> topPeople;
  final List<ReportsMonth> monthlyActivity;

  factory ReportsSnapshot.build({
    required List<Loan> loans,
    required List<EmiLoan> emiLoans,
    required List<CollectionLoan> collectionLoans,
    required List<SavingsEntry> savings,
    DateTime? now,
  }) {
    final dashboard = DashboardSnapshot.build(
      loans: loans,
      emiLoans: emiLoans,
      collectionLoans: collectionLoans,
      savings: savings,
      now: now,
    );
    final asOf = dashboard.asOf;

    final regularEarned = loans
        .where((loan) => loan.direction == 'given')
        .expand((loan) => loan.payments)
        .where((payment) => payment.type == 'interest')
        .fold<double>(0, (sum, payment) => sum + payment.amount);
    final regularPaid = loans
        .where((loan) => loan.direction == 'taken')
        .expand((loan) => loan.payments)
        .where((payment) => payment.type == 'interest')
        .fold<double>(0, (sum, payment) => sum + payment.amount);
    final emiEarned = emiLoans
        .where((loan) => loan.direction == 'given')
        .fold<double>(0, (sum, loan) => sum + loan.interestPaid);
    final emiPaid = emiLoans
        .where((loan) => loan.direction == 'taken')
        .fold<double>(0, (sum, loan) => sum + loan.interestPaid);
    final collectionEarned = collectionLoans
        .where((loan) => loan.direction == 'given')
        .fold<double>(0, (sum, loan) => sum + loan.totalCollectedInterest);
    final collectionPaid = collectionLoans
        .where((loan) => loan.direction == 'taken')
        .fold<double>(0, (sum, loan) => sum + loan.totalCollectedInterest);
    final interestEarned = regularEarned + emiEarned + collectionEarned;
    final interestPaid = regularPaid + emiPaid + collectionPaid;

    final pendingEmi = emiLoans
        .where((loan) => loan.direction == 'given' && !loan.isClosed)
        .fold<double>(
          0,
          (sum, loan) =>
              sum + math.max(0, loan.totalInterest - loan.interestPaid),
        );
    final pendingCollection = collectionLoans
        .where((loan) => loan.direction == 'given' && !loan.isClosed)
        .fold<double>(
          0,
          (sum, loan) =>
              sum +
              math.max(
                  0, loan.totalScheduledInterest - loan.totalCollectedInterest),
        );
    final interestBase = interestEarned +
        dashboard.regularReceivableInterest +
        pendingEmi +
        pendingCollection;
    final interestCollectionRate = interestBase <= .009
        ? 100.0
        : math.min(100.0, math.max(0.0, interestEarned / interestBase * 100));

    final originalPrincipal = loans
            .where((loan) => loan.direction == 'given')
            .fold<double>(0, (sum, loan) => sum + loan.principal) +
        emiLoans
            .where((loan) => loan.direction == 'given')
            .fold<double>(0, (sum, loan) => sum + loan.principal) +
        collectionLoans
            .where((loan) => loan.direction == 'given')
            .fold<double>(0, (sum, loan) => sum + loan.principal);
    final outstandingPrincipal = loans
            .where((loan) => loan.direction == 'given' && !loan.isClosed)
            .fold<double>(0, (sum, loan) => sum + loan.outstanding) +
        emiLoans
            .where((loan) => loan.direction == 'given' && !loan.isClosed)
            .fold<double>(0, (sum, loan) => sum + loan.outstandingPrincipal) +
        collectionLoans
            .where((loan) => loan.direction == 'given' && !loan.isClosed)
            .fold<double>(0, (sum, loan) => sum + loan.outstandingPrincipal);
    final principalRecoveryRate = originalPrincipal <= .009
        ? 0.0
        : math.min(
            100.0,
            math.max(
              0.0,
              math.max(0, originalPrincipal - outstandingPrincipal) /
                  originalPrincipal *
                  100,
            ),
          );

    var age30 = 0.0;
    var age60 = 0.0;
    var age90 = 0.0;
    for (final item in dashboard.dueItems) {
      if (item.direction != 'given' || !item.isOverdue) continue;
      final days = asOf
          .difference(DateTime(
            item.dueDate.year,
            item.dueDate.month,
            item.dueDate.day,
          ))
          .inDays;
      if (days <= 30) {
        age30 += item.amount;
      } else if (days <= 60) {
        age60 += item.amount;
      } else {
        age90 += item.amount;
      }
    }

    final personBalances = <String, double>{};
    void addPerson(String person, double amount) {
      final name = person.trim();
      if (name.isEmpty || amount <= .009) return;
      personBalances.update(name, (value) => value + amount,
          ifAbsent: () => amount);
    }

    for (final loan in loans) {
      if (loan.direction != 'given' || loan.isClosed) continue;
      addPerson(loan.person, loan.outstanding);
    }
    for (final loan in emiLoans) {
      if (loan.direction != 'given' || loan.isClosed) continue;
      addPerson(loan.person, loan.outstandingBalance);
    }
    for (final loan in collectionLoans) {
      if (loan.direction != 'given' || loan.isClosed) continue;
      addPerson(loan.person, loan.outstandingPrincipal);
    }
    final topPeople = personBalances.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final monthlyActivity = List.generate(6, (index) {
      final month = DateTime(asOf.year, asOf.month - 5 + index);
      var earned = 0.0;
      var paid = 0.0;
      bool inMonth(DateTime date) =>
          date.year == month.year && date.month == month.month;

      for (final loan in loans) {
        for (final payment in loan.payments) {
          if (payment.type != 'interest' || !inMonth(payment.date)) continue;
          if (loan.direction == 'given') {
            earned += payment.amount;
          } else {
            paid += payment.amount;
          }
        }
      }
      for (final loan in emiLoans) {
        for (final payment in loan.payments) {
          if (!inMonth(payment.date)) continue;
          final installment = loan.schedule
              .where((item) => item.number == payment.installmentNumber)
              .firstOrNull;
          if (installment == null || installment.emi <= .009) continue;
          final portion = math.min(
            1.0,
            math.max(0.0, payment.amount / installment.emi),
          );
          final interest = installment.interest * portion;
          if (loan.direction == 'given') {
            earned += interest;
          } else {
            paid += interest;
          }
        }
      }
      for (final loan in collectionLoans) {
        for (final payment in loan.payments) {
          if (!inMonth(payment.date)) continue;
          if (loan.direction == 'given') {
            earned += payment.interestComponent;
          } else {
            paid += payment.interestComponent;
          }
        }
      }
      return ReportsMonth(month: month, earned: earned, paid: paid);
    });

    return ReportsSnapshot._(
      dashboard: dashboard,
      lent: dashboard.totalReceivable,
      borrowed: dashboard.totalPayable,
      savingsTotal: dashboard.savingsTotal,
      interestEarned: interestEarned,
      interestPaid: interestPaid,
      netInterest: interestEarned - interestPaid,
      regularInterestEarned: regularEarned,
      emiInterestEarned: emiEarned,
      collectionInterestEarned: collectionEarned,
      regularInterestPaid: regularPaid,
      emiInterestPaid: emiPaid,
      collectionInterestPaid: collectionPaid,
      interestCollectionRate: interestCollectionRate,
      principalRecoveryRate: principalRecoveryRate,
      savingsCount: savings.length,
      overdueAccounts: dashboard.overdueAccountCount,
      totalExposure: dashboard.totalReceivable,
      age30: age30,
      age60: age60,
      age90: age90,
      topPeople: topPeople
          .take(5)
          .map(
            (entry) => ReportsPerson(
              person: entry.key,
              amount: entry.value,
            ),
          )
          .toList(),
      monthlyActivity: monthlyActivity,
    );
  }
}

enum MoneyReportKind { loan, emi, collection }

class MoneyReportRow {
  const MoneyReportRow({
    required this.accountId,
    required this.person,
    required this.phone,
    required this.direction,
    required this.kind,
    required this.principal,
    required this.interest,
    required this.pending,
  });

  final String accountId;
  final String person;
  final String phone;
  final String direction;
  final MoneyReportKind kind;
  final double principal;
  final double interest;
  final double pending;
}

class MoneyReportData {
  const MoneyReportData({required this.given, required this.taken});

  final List<MoneyReportRow> given;
  final List<MoneyReportRow> taken;

  bool get isEmpty => given.isEmpty && taken.isEmpty;

  double _sum(
    List<MoneyReportRow> rows,
    double Function(MoneyReportRow row) pick,
  ) =>
      rows.fold<double>(0, (sum, row) => sum + pick(row));

  double get givenPrincipal => _sum(given, (row) => row.principal);
  double get givenInterest => _sum(given, (row) => row.interest);
  double get givenPending => _sum(given, (row) => row.pending);
  double get takenPrincipal => _sum(taken, (row) => row.principal);
  double get takenInterest => _sum(taken, (row) => row.interest);
  double get takenPending => _sum(taken, (row) => row.pending);
}

/// Builds a per-loan summary of every active account, split into money the
/// user has given (receivable) and money the user has taken (payable).
MoneyReportData buildMoneyReport({
  required List<Loan> loans,
  required List<EmiLoan> emiLoans,
  required List<CollectionLoan> collectionLoans,
  DateTime? now,
}) {
  final asOf = now ?? DateTime.now();
  final given = <MoneyReportRow>[];
  final taken = <MoneyReportRow>[];

  void add({
    required String accountId,
    required String person,
    required String phone,
    required String direction,
    required MoneyReportKind kind,
    required double principal,
    required double principalOutstanding,
    required double pending,
  }) {
    final row = MoneyReportRow(
      accountId: accountId,
      person: person,
      phone: phone,
      direction: direction,
      kind: kind,
      principal: principal,
      interest: math.max(0, pending - principalOutstanding),
      pending: pending,
    );
    if (direction == 'given') {
      given.add(row);
    } else {
      taken.add(row);
    }
  }

  for (final loan in loans) {
    if (loan.isClosed) continue;
    add(
      accountId: loan.id,
      person: loan.person,
      phone: loan.phone,
      direction: loan.direction,
      kind: MoneyReportKind.loan,
      principal: loan.principal,
      principalOutstanding: loan.outstanding,
      pending: loan.settlementOutstanding(today: asOf),
    );
  }
  for (final loan in emiLoans) {
    if (loan.isClosed) continue;
    add(
      accountId: loan.id,
      person: loan.person,
      phone: loan.phone,
      direction: loan.direction,
      kind: MoneyReportKind.emi,
      principal: loan.principal,
      principalOutstanding: loan.outstandingPrincipal,
      pending: loan.outstandingBalance,
    );
  }
  for (final loan in collectionLoans) {
    if (loan.isClosed) continue;
    add(
      accountId: loan.id,
      person: loan.person,
      phone: loan.phone,
      direction: loan.direction,
      kind: MoneyReportKind.collection,
      principal: loan.principal,
      principalOutstanding: loan.outstandingPrincipal,
      pending: loan.settlementOutstanding(today: asOf),
    );
  }

  int compare(MoneyReportRow a, MoneyReportRow b) {
    final byPending = b.pending.compareTo(a.pending);
    if (byPending != 0) return byPending;
    final byPerson = a.person.toLowerCase().compareTo(b.person.toLowerCase());
    if (byPerson != 0) return byPerson;
    return a.accountId.compareTo(b.accountId);
  }

  given.sort(compare);
  taken.sort(compare);
  return MoneyReportData(given: given, taken: taken);
}
