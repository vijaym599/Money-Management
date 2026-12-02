import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/test/test_flutter_secure_storage_platform.dart';
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:kadan_kanakku/app_services.dart';
import 'package:kadan_kanakku/collection_models.dart';
import 'package:kadan_kanakku/emi_models.dart';
import 'package:kadan_kanakku/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final secureData = <String, String>{};

  setUp(() {
    secureData.clear();
    FlutterSecureStoragePlatform.instance =
        TestFlutterSecureStoragePlatform(secureData);
  });

  testWidgets('uses English for a fresh install', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();

    expect(find.text('No loans yet'), findsOneWidget);
    expect(find.text('New loan'), findsWidgets);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('amount privacy toggle masks values across pages',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final loan = Loan(
      id: 'privacy-test-loan',
      direction: 'given',
      person: 'Kumar',
      principal: 5000,
      rate: 0,
      dueDay: 5,
      startDate: DateTime(2026, 1, 1),
      note: '',
      payments: const [],
    );
    secureData[SecureDataStore.loansKey] = jsonEncode([loan.toJson()]);

    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();

    expect(find.text('₹5,000'), findsWidgets);
    await tester.tap(find.byTooltip('Hide amounts'));
    await tester.pump();
    expect(find.text('₹ ••••••'), findsWidgets);
    expect(find.text('₹5,000'), findsNothing);

    await tester.tap(find.text('Loans'));
    await tester.pumpAndSettle();
    expect(find.text('₹ ••••••'), findsWidgets);
    expect(find.text('₹5,000'), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('collection amounts respect amount privacy on home',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final collection = CollectionLoan(
      id: 'privacy-collection',
      direction: 'given',
      person: 'Kumar',
      principal: 7500,
      rate: 0,
      type: CollectionLoanType.monthlyInterestOnly,
      startDate: DateTime(2026, 1, 1),
      firstDueDate: DateTime(2026, 2, 1),
      note: '',
    );
    secureData[SecureDataStore.collectionsKey] = jsonEncode([
      collection.toJson(),
    ]);

    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();

    expect(find.text('₹7,500'), findsWidgets);
    await tester.tap(find.byTooltip('Hide amounts'));
    await tester.pumpAndSettle();
    expect(find.text('₹7,500'), findsNothing);
    expect(find.text('₹ ••••••'), findsWidgets);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('adds and securely stores a savings record', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Savings'));
    await tester.pumpAndSettle();
    expect(find.text('No savings records yet'), findsOneWidget);

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Add savings'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Emergency fund bank');
    await tester.enterText(fields.at(1), '25000');
    await tester.enterText(fields.at(2), '100000');
    final saveButton = find.widgetWithText(FilledButton, 'Add savings');
    await tester.ensureVisible(saveButton);
    await tester.pumpAndSettle();
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(find.text('Emergency fund bank'), findsOneWidget);
    expect(find.text('₹25,000'), findsWidgets);
    expect(find.textContaining('25%'), findsWidgets);
    final stored = jsonDecode(
      secureData[SecureDataStore.savingsKey]!,
    ) as List<dynamic>;
    final entry = SavingsEntry.fromJson(
      Map<String, Object?>.from(stored.single as Map),
    );
    expect(entry.amount, 25000);
    expect(entry.targetAmount, 100000);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('adds a loan and saves an interest payment locally',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'kadan-kanakku-language': 'ta',
    });
    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();

    expect(find.text('இன்னும் கடன் இல்லை'), findsOneWidget);
    await tester.tap(find.text('புதிய கடன்'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('சாதாரண கடன்'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'அருண்');
    await tester.enterText(find.byType(TextFormField).at(1), '10000');
    await tester.enterText(find.byType(TextFormField).at(2), '2');
    expect(find.text('தானியங்கி வட்டி அட்டவணை'), findsOneWidget);
    final optionalDetails = find.text('கூடுதல் விவரங்கள்');
    await tester.scrollUntilVisible(
      optionalDetails,
      280,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(optionalDetails);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(3), '9876543210');
    await tester.ensureVisible(find.text('சேமி'));
    await tester.tap(find.text('சேமி'));
    await tester.pumpAndSettle();

    expect(find.text('அருண்'), findsWidgets);
    final paymentButton =
        find.widgetWithText(OutlinedButton, 'செலுத்தல் பதிவு').first;
    await tester.scrollUntilVisible(
      paymentButton,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(paymentButton);
    await tester.pumpAndSettle();
    await tester.tap(find.text('பதிவு செய்'));
    await tester.pumpAndSettle();

    final stored = jsonDecode(
      secureData[SecureDataStore.loansKey]!,
    ) as List<dynamic>;
    final loan = Loan.fromJson(
      Map<String, Object?>.from(stored.single as Map),
    );
    expect(loan.person, 'அருண்');
    expect(loan.phone, '9876543210');
    expect(loan.interestStartDate, loan.startDate);
    expect(loan.firstInterestDueDate.isAfter(loan.startDate), isTrue);
    expect(loan.dueDay, loan.firstInterestDueDate.day);
    expect(loan.payments, hasLength(1));
    expect(loan.payments.single.type, 'interest');
    expect(loan.payments.single.amount, greaterThan(0));
    expect(loan.payments.single.amount, lessThan(200));
  });

  testWidgets('premium navigation and interest calculator work',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'kadan-kanakku-language': 'ta',
    });
    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('கடன்கள்'));
    await tester.pumpAndSettle();
    expect(find.text('0 செயலில் • 0 மூடப்பட்டது'), findsOneWidget);

    await tester.tap(find.text('நபர்கள்'));
    await tester.pumpAndSettle();
    expect(find.text('நபர்கள் இல்லை'), findsOneWidget);

    await tester.tap(find.text('அறிக்கை'));
    await tester.pumpAndSettle();
    expect(find.text('அறிக்கை தரவு இல்லை'), findsOneWidget);

    await tester.tap(find.text('சுயவிவரம்'));
    await tester.pumpAndSettle();
    expect(find.text('தனிப்பட்ட விவரங்கள்'), findsOneWidget);

    await tester.tap(find.text('முகப்பு'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('கணக்கீடு'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('கணக்கீடு'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '10000');
    await tester.enterText(fields.at(1), '2');
    await tester.enterText(fields.at(2), '3');
    await tester.tap(find.text('கணக்கிடு'));
    await tester.pumpAndSettle();

    expect(find.text('₹600'), findsOneWidget);
    expect(find.text('மொத்த தொகை: ₹10,600'), findsOneWidget);

    await tester.tap(find.text('தேதிகள்'));
    await tester.pumpAndSettle();
    expect(find.text('தொடக்க தேதி'), findsOneWidget);
    expect(find.text('முடிவு தேதி'), findsOneWidget);
  });

  testWidgets('creates and lists an interest-free loan separately',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'kadan-kanakku-language': 'ta',
    });
    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();

    await tester.tap(
      find.widgetWithText(FloatingActionButton, 'புதிய கடன்'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('சாதாரண கடன்'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'முருகன்');
    await tester.enterText(find.byType(TextFormField).at(1), '5000');
    await tester.ensureVisible(find.text('வட்டி இல்லா கடன்'));
    await tester.tap(find.text('வட்டி இல்லா கடன்'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('சேமி'));
    await tester.tap(find.text('சேமி'));
    await tester.pumpAndSettle();

    final stored = jsonDecode(
      secureData[SecureDataStore.loansKey]!,
    ) as List<dynamic>;
    final loan = Loan.fromJson(
      Map<String, Object?>.from(stored.single as Map),
    );
    expect(loan.rate, 0);
    expect(loan.principal, 5000);
    expect(loan.phone, isEmpty);

    await tester.tap(find.text('கடன்கள்'));
    await tester.pumpAndSettle();

    final filterScroller = find.byWidgetPredicate(
      (widget) =>
          widget is SingleChildScrollView &&
          widget.scrollDirection == Axis.horizontal,
    );
    await tester.drag(filterScroller.first, const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('வட்டி இல்லாமல்'));
    await tester.pumpAndSettle();

    expect(find.text('வட்டி இல்லா கடன்கள்'), findsOneWidget);
    expect(find.text('முருகன்'), findsOneWidget);
    expect(find.text('முதல்தொகை நிலுவை'), findsOneWidget);
    expect(find.text('கடன் தேதி'), findsOneWidget);
    expect(find.text('₹5,000'), findsWidgets);
  });

  testWidgets('settled loan closes before it can be permanently deleted',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final today = DateTime.now();
    final settledLoan = Loan(
      id: 'settled-close-flow',
      direction: 'given',
      person: 'Kumar',
      principal: 5000,
      rate: 0,
      dueDay: 5,
      startDate: DateTime(today.year - 1, 1, 1),
      note: '',
      payments: [
        LoanPayment(
          id: 'full-principal-payment',
          type: 'principal',
          amount: 5000,
          date: today,
        ),
      ],
    );
    secureData[SecureDataStore.loansKey] = jsonEncode([settledLoan.toJson()]);

    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Loans'));
    await tester.pumpAndSettle();

    expect(find.text('Close loan'), findsOneWidget);
    expect(find.text('Delete'), findsNothing);
    await tester.tap(find.text('Close loan'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Close loan').last);
    await tester.pumpAndSettle();

    var stored = jsonDecode(secureData[SecureDataStore.loansKey]!) as List;
    expect(Loan.fromJson(Map<String, Object?>.from(stored.single)).isClosed,
        isTrue);

    final filterScroller = find.byWidgetPredicate(
      (widget) =>
          widget is SingleChildScrollView &&
          widget.scrollDirection == Axis.horizontal,
    );
    await tester.drag(filterScroller.first, const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Closed'));
    await tester.pumpAndSettle();
    expect(find.text('Kumar'), findsOneWidget);
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    stored = jsonDecode(secureData[SecureDataStore.loansKey]!) as List;
    expect(stored, isEmpty);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('app lock rejects a wrong PIN and unlocks with the saved PIN',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'kadan-kanakku-language': 'ta',
    });
    final preferences = await SharedPreferences.getInstance();
    await SecureDataStore.instance.setPin(preferences, '2468');

    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();

    expect(find.text('கடன் கணக்கு பூட்டப்பட்டுள்ளது'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '1111');
    await tester.tap(find.text('திற'));
    await tester.pumpAndSettle();
    expect(find.text('PIN தவறாக உள்ளது'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '2468');
    await tester.tap(find.text('திற'));
    await tester.pumpAndSettle();
    expect(find.text('முகப்பு'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('reports show advanced analytics from real loan data',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'kadan-kanakku-language': 'ta',
    });
    final loan = Loan(
      id: 'analytics-loan',
      direction: 'given',
      person: 'குமார்',
      principal: 10000,
      rate: 2,
      dueDay: 5,
      startDate: DateTime(2026, 1, 1),
      note: '',
      payments: const [],
    );
    secureData[SecureDataStore.loansKey] = jsonEncode([loan.toJson()]);

    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('அறிக்கை'));
    await tester.pumpAndSettle();

    expect(find.text('மேம்பட்ட நிதி பகுப்பாய்வு'), findsOneWidget);
    expect(find.text('வட்டி வசூல் விகிதம்'), findsOneWidget);
    expect(find.text('வட்டி நிலுவை காலப் பகுப்பு'), findsOneWidget);
    expect(find.text('குமார்'), findsWidgets);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('reports include all account types', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final emi = EmiLoan(
      id: 'reports-emi',
      direction: 'given',
      person: 'Kumar',
      phone: '',
      principal: 12000,
      rate: 12,
      tenureMonths: 6,
      startDate: DateTime(2026, 1, 1),
      firstDueDate: DateTime(2026, 2, 1),
      interestMethod: 'reducing',
      note: '',
    );
    final collection = CollectionLoan(
      id: 'reports-collection',
      direction: 'given',
      person: 'Kumar',
      principal: 5000,
      rate: 12,
      type: CollectionLoanType.monthlyInterestOnly,
      startDate: DateTime(2026, 1, 1),
      firstDueDate: DateTime(2026, 2, 1),
      note: '',
    );
    final savings = SavingsEntry(
      id: 'reports-savings',
      name: 'Emergency fund',
      type: 'bank',
      amount: 8000,
      updatedAt: DateTime(2026, 6, 15),
    );
    secureData[SecureDataStore.emiLoansKey] = jsonEncode([emi.toJson()]);
    secureData[SecureDataStore.collectionsKey] =
        jsonEncode([collection.toJson()]);
    secureData[SecureDataStore.savingsKey] = jsonEncode([savings.toJson()]);

    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();

    expect(find.text('Account mix'), findsOneWidget);
    expect(find.text('Portfolio allocation'), findsOneWidget);
    expect(find.text('Interest overview'), findsOneWidget);
    expect(find.text('EMI loans'), findsOneWidget);
    expect(find.text('Collections'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('dashboard separates receivable and payable interest',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final start = DateTime(2025, 1, 1);
    final given = Loan(
      id: 'dashboard-given',
      direction: 'given',
      person: 'Given person',
      principal: 1000,
      rate: 10,
      dueDay: 1,
      startDate: start,
      note: '',
      payments: const [],
    );
    final taken = Loan(
      id: 'dashboard-taken',
      direction: 'taken',
      person: 'Taken person',
      principal: 500,
      rate: 10,
      dueDay: 1,
      startDate: start,
      note: '',
      payments: const [],
    );
    secureData[SecureDataStore.loansKey] =
        jsonEncode([given.toJson(), taken.toJson()]);

    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();

    final givenOverdue = given.overdueInterest();
    final takenOverdue = taken.overdueInterest();
    expect(givenOverdue, greaterThan(0));
    expect(takenOverdue, greaterThan(0));
    String money(double value) => NumberFormat.currency(
          locale: 'en_IN',
          symbol: '₹',
          decimalDigits: value % 1 == 0 ? 0 : 2,
        ).format(value);

    expect(find.text(money(1000 + givenOverdue)), findsWidgets);
    expect(find.text(money(500 + takenOverdue)), findsWidgets);
    expect(find.text(money(500 + givenOverdue + takenOverdue)), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('detail page refreshes after recording a payment',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final loan = Loan(
      id: 'detail-refresh-loan',
      direction: 'given',
      person: 'Kumar',
      principal: 5000,
      rate: 2,
      dueDay: 5,
      startDate: DateTime(2026, 1, 1),
      note: '',
      payments: const [],
    );
    secureData[SecureDataStore.loansKey] = jsonEncode([loan.toJson()]);

    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.people_outline_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kumar'));
    await tester.pumpAndSettle();

    expect(find.text('Payment history'), findsNothing);
    final recordPayment = find.widgetWithText(FilledButton, 'Record payment');
    await tester.ensureVisible(recordPayment);
    await tester.pumpAndSettle();
    await tester.tap(recordPayment);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Record'));
    await tester.pumpAndSettle();

    final stored = jsonDecode(secureData[SecureDataStore.loansKey]!) as List;
    final saved = Loan.fromJson(
      Map<String, Object?>.from(stored.single as Map),
    );
    expect(saved.payments, hasLength(1));
    await tester.scrollUntilVisible(
      find.text('Payment history'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(find.text('Payment history'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('people with one loan open the redesigned detail page directly',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'kadan-kanakku-language': 'ta',
    });
    final loan = Loan(
      id: 'direct-person-loan',
      direction: 'given',
      person: 'Perumal Sasi',
      phone: '9566455321',
      principal: 200000,
      rate: 2,
      dueDay: 5,
      startDate: DateTime(2026, 8, 1),
      note: 'Direct detail flow',
      payments: const [],
    );
    secureData[SecureDataStore.loansKey] = jsonEncode([loan.toJson()]);

    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.people_outline_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Perumal Sasi'));
    await tester.pumpAndSettle();

    expect(find.text('கணக்கு சுருக்கம்'), findsOneWidget);
    expect(find.text('செலுத்தல் பதிவு'), findsOneWidget);
    expect(find.text('1 loan accounts'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('முக்கிய தேதிகள்'),
      200,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(find.text('முக்கிய தேதிகள்'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('மாதாந்திர வட்டி கணக்கு'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    expect(find.text('மாதாந்திர வட்டி கணக்கு'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('creates, stores and lists an EMI loan', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FloatingActionButton, 'New loan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('EMI loan'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Arun');
    await tester.enterText(fields.at(1), '9876543210');
    await tester.enterText(fields.at(2), '100000');
    final saveButton = find.widgetWithText(FilledButton, 'Save EMI loan');
    tester.widget<FilledButton>(saveButton).onPressed!();
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();

    expect(find.text('EMI summary'), findsOneWidget);
    final stored = jsonDecode(secureData[SecureDataStore.emiLoansKey]!) as List;
    final loan = EmiLoan.fromJson(
      Map<String, Object?>.from(stored.single as Map),
    );
    expect(loan.person, 'Arun');
    expect(loan.principal, 100000);
    expect(loan.tenureMonths, 12);
    expect(loan.monthlyEmi, greaterThan(0));

    await tester.tap(find.text('Loans'));
    await tester.pumpAndSettle();
    final filterScroller = find.byWidgetPredicate(
      (widget) =>
          widget is SingleChildScrollView &&
          widget.scrollDirection == Axis.horizontal,
    );
    await tester.drag(filterScroller.first, const Offset(-500, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('EMI').last);
    await tester.pumpAndSettle();
    expect(find.text('Arun'), findsOneWidget);
    expect(find.text('Monthly EMI'), findsOneWidget);

    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('Tamil dashboard renders with large text', (tester) async {
    SharedPreferences.setMockInitialValues({
      'kadan-kanakku-language': 'ta',
    });
    tester.binding.platformDispatcher.textScaleFactorTestValue = 1.8;
    addTearDown(
        tester.binding.platformDispatcher.clearTextScaleFactorTestValue);
    final loan = Loan(
      id: 'large-text-loan',
      direction: 'given',
      person: 'குமார்',
      principal: 12500,
      rate: 12,
      dueDay: 5,
      startDate: DateTime(2026, 1, 1),
      note: '',
      payments: const [],
    );
    secureData[SecureDataStore.loansKey] = jsonEncode([loan.toJson()]);

    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();

    expect(find.text('நிகர சொத்து'), findsOneWidget);
    expect(find.text('கவனம் தேவை'), findsOneWidget);
    expect(find.text('பண நிலை'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('dark theme applies to the dashboard', (tester) async {
    SharedPreferences.setMockInitialValues({
      'kadan-kanakku-dark-mode': true,
    });
    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();

    expect(find.text('Net worth'), findsOneWidget);
    expect(
      Theme.of(tester.element(find.text('Net worth'))).brightness,
      Brightness.dark,
    );
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('tablet layout uses a navigation rail', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(const Size(1200, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('Net worth'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('bottom navigation switches screens without desyncing',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();

    int currentPage() {
      final controller =
          tester.widget<PageView>(find.byType(PageView)).controller!;
      return controller.page!.round();
    }

    expect(currentPage(), 0);

    await tester.tap(find.text('Loans'));
    await tester.pumpAndSettle();
    expect(currentPage(), 1);

    await tester.tap(find.text('People'));
    await tester.pumpAndSettle();
    expect(currentPage(), 1);
    expect(find.text('People list'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);

    await tester.tap(find.text('Savings'));
    await tester.pumpAndSettle();
    expect(currentPage(), 2);
    expect(
      find.widgetWithText(FloatingActionButton, 'Add savings'),
      findsOneWidget,
    );

    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();
    expect(currentPage(), 3);
    expect(find.byType(FloatingActionButton), findsNothing);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(currentPage(), 4);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(currentPage(), 0);
    expect(
      find.widgetWithText(FloatingActionButton, 'New loan'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('back button returns to home from another tab', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();
    final controller =
        tester.widget<PageView>(find.byType(PageView)).controller!;
    expect(controller.page!.round(), 3);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(controller.page!.round(), 0);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('bottom navigation stays usable on narrow screens',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsNothing);
    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();

    final controller =
        tester.widget<PageView>(find.byType(PageView)).controller!;
    expect(controller.page!.round(), 3);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('short tablet layout keeps the rail usable', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(const Size(1200, 430));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    await tester.tap(find.byIcon(Icons.bar_chart_outlined));
    await tester.pumpAndSettle();

    final controller =
        tester.widget<PageView>(find.byType(PageView)).controller!;
    expect(controller.page!.round(), 3);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });

  testWidgets('rapid tab taps settle on the final destination', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const KadanKanakkuApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Savings'));
    await tester.tap(find.text('Reports'));
    await tester.pumpAndSettle();

    final controller =
        tester.widget<PageView>(find.byType(PageView)).controller!;
    expect(controller.page!.round(), 3);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
  });
}
