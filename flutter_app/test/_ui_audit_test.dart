import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kadan_kanakku/app_services.dart';
import 'package:kadan_kanakku/collection_models.dart';
import 'package:kadan_kanakku/emi_models.dart';
import 'package:kadan_kanakku/main.dart';
import 'package:kadan_kanakku/models.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final secureData = <String, String>{};

  setUp(() {
    secureData.clear();
    FlutterSecureStoragePlatform.instance =
        TestFlutterSecureStoragePlatform(secureData);
  });

  testWidgets('audit: narrow large text pages', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final loan = Loan(
      id: 'audit-loan',
      direction: 'given',
      person: 'Kumar',
      principal: 125000,
      rate: 12,
      dueDay: 5,
      startDate: DateTime(2025, 1, 1),
      note: 'A fairly long note that describes this loan in detail.',
      payments: const [],
    );
    final emi = EmiLoan(
      id: 'audit-emi',
      direction: 'given',
      person: 'Arun',
      phone: '',
      principal: 120000,
      rate: 12,
      tenureMonths: 6,
      startDate: DateTime(2025, 1, 1),
      firstDueDate: DateTime(2025, 2, 1),
      interestMethod: 'reducing',
      note: '',
    );
    final collection = CollectionLoan(
      id: 'audit-collection',
      direction: 'given',
      person: 'Priya',
      principal: 50000,
      rate: 12,
      type: CollectionLoanType.monthlyInterestOnly,
      startDate: DateTime(2025, 1, 1),
      firstDueDate: DateTime(2025, 2, 1),
      note: '',
    );
    final savings = SavingsEntry(
      id: 'audit-savings',
      name: 'Emergency fund bank account with a long label',
      type: 'bank',
      amount: 850000,
      targetAmount: 1000000,
      updatedAt: DateTime(2025, 6, 15),
      note: 'Keep this for emergencies only.',
    );
    secureData[SecureDataStore.loansKey] = jsonEncode([loan.toJson()]);
    secureData[SecureDataStore.emiLoansKey] = jsonEncode([emi.toJson()]);
    secureData[SecureDataStore.collectionsKey] =
        jsonEncode([collection.toJson()]);
    secureData[SecureDataStore.savingsKey] = jsonEncode([savings.toJson()]);

    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.binding.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(
        tester.binding.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();

    final errors = <String>[];
    void report(String where) {
      Object? error;
      while ((error = tester.takeException()) != null) {
        errors.add('$where -> $error');
      }
    }

    Finder navItem(String label) => find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.button == true &&
              widget.properties.label == label,
        );

    Future<void> openTab(String label) async {
      await tester.tap(navItem(label).last);
      await tester.pumpAndSettle();
      report(label);
    }

    report('home');
    await openTab('People');
    await openTab('Savings');
    await openTab('Reports');
    await openTab('Profile');
    await openTab('Home');

    if (errors.isNotEmpty) {
      fail(errors.join('\n\n'));
    }
  });

  testWidgets('audit: narrow large text forms and details', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final loan = Loan(
      id: 'audit-detail-loan',
      direction: 'given',
      person: 'Kumar',
      principal: 125000,
      rate: 12,
      dueDay: 5,
      startDate: DateTime(2025, 1, 1),
      note: 'A fairly long note that describes this loan in detail.',
      payments: const [],
    );
    final emi = EmiLoan(
      id: 'audit-detail-emi',
      direction: 'given',
      person: 'Arun',
      phone: '',
      principal: 120000,
      rate: 12,
      tenureMonths: 6,
      startDate: DateTime(2025, 1, 1),
      firstDueDate: DateTime(2025, 2, 1),
      interestMethod: 'reducing',
      note: '',
    );
    final collection = CollectionLoan(
      id: 'audit-detail-collection',
      direction: 'given',
      person: 'Priya',
      principal: 50000,
      rate: 12,
      type: CollectionLoanType.monthlyInterestOnly,
      startDate: DateTime(2025, 1, 1),
      firstDueDate: DateTime(2025, 2, 1),
      note: '',
    );
    final savings = SavingsEntry(
      id: 'audit-detail-savings',
      name: 'Emergency fund bank account with a long label',
      type: 'bank',
      amount: 850000,
      targetAmount: 1000000,
      updatedAt: DateTime(2025, 6, 15),
      note: 'Keep this for emergencies only.',
    );
    secureData[SecureDataStore.loansKey] = jsonEncode([loan.toJson()]);
    secureData[SecureDataStore.emiLoansKey] = jsonEncode([emi.toJson()]);
    secureData[SecureDataStore.collectionsKey] =
        jsonEncode([collection.toJson()]);
    secureData[SecureDataStore.savingsKey] = jsonEncode([savings.toJson()]);

    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.binding.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(
        tester.binding.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();

    final errors = <String>[];
    void report(String where) {
      Object? error;
      while ((error = tester.takeException()) != null) {
        errors.add('$where -> $error');
      }
    }

    Finder navItem(String label) => find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              widget.properties.button == true &&
              widget.properties.label == label,
        );

    Future<void> openTab(String label) async {
      await tester.tap(navItem(label).last);
      await tester.pumpAndSettle();
      report(label);
    }

    Future<void> openForm(String option, String tag) async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pumpWidget(const KadanKanakkuApp());
      await tester.pumpAndSettle();
      await tester.tap(
        find.widgetWithText(FloatingActionButton, 'New loan'),
      );
      await tester.pumpAndSettle();
      if (find.text(option).evaluate().isEmpty) {
        final texts = tester
            .widgetList<Text>(find.byType(Text))
            .map((text) => text.data)
            .whereType<String>()
            .toList();
        debugPrint('MISSING $option; visible=$texts');
      }
      await tester.tap(find.text(option).last);
      await tester.pumpAndSettle();
      report(tag);
    }

    await openForm('Regular loan', 'regular form');
    await openForm('EMI loan', 'emi form');
    await openForm('Weekly / monthly collection', 'collection form');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();
    report('reset after forms');

    await openTab('People');
    await tester.tap(find.text('Kumar').first);
    await tester.pumpAndSettle();
    report('loan details');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Arun'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Arun').first);
    await tester.pumpAndSettle();
    report('emi details');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Priya'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Priya').first);
    await tester.pumpAndSettle();
    report('collection details');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await openTab('Savings');
    await tester.tap(find.byTooltip('More').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit').last);
    await tester.pumpAndSettle();
    report('savings form');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    if (errors.isNotEmpty) {
      fail(errors.join('\n\n'));
    }
  });
}

