import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'amount_privacy.dart';
import 'collection_models.dart';
import 'dashboard_snapshot.dart';
import 'emi_models.dart';
import 'models.dart';

part 'dashboard_widgets.dart';
part 'savings_page.dart';

const defaultAccentKey = 'violet';

class AppAccentOption {
  const AppAccentOption({
    required this.key,
    required this.tamilName,
    required this.englishName,
    required this.color,
  });

  final String key;
  final String tamilName;
  final String englishName;
  final Color color;

  String label(bool isTamil) => isTamil ? tamilName : englishName;
}

const appAccentOptions = <AppAccentOption>[
  AppAccentOption(
    key: 'violet',
    tamilName: 'ஊதா',
    englishName: 'Violet',
    color: Color(0xFF7B2CF3),
  ),
  AppAccentOption(
    key: 'ocean',
    tamilName: 'கடல் நீலம்',
    englishName: 'Ocean blue',
    color: Color(0xFF1769FF),
  ),
  AppAccentOption(
    key: 'emerald',
    tamilName: 'மரகதம்',
    englishName: 'Emerald',
    color: Color(0xFF0F9D76),
  ),
  AppAccentOption(
    key: 'sunset',
    tamilName: 'சூரியன்',
    englishName: 'Sunset',
    color: Color(0xFFF0683E),
  ),
  AppAccentOption(
    key: 'rose',
    tamilName: 'ரோஜா',
    englishName: 'Rose',
    color: Color(0xFFE0447B),
  ),
];

bool isAppAccentKey(String? key) =>
    appAccentOptions.any((option) => option.key == key);

Color appAccentColor(String? key) => appAccentOptions
    .firstWhere(
      (option) => option.key == key,
      orElse: () => appAccentOptions.first,
    )
    .color;

Color appAccentOnColor(Color color) =>
    color.computeLuminance() > 0.42 ? const Color(0xFF14121A) : Colors.white;

Color _accent(BuildContext context) => Theme.of(context).colorScheme.primary;

Color _softAccent(BuildContext context) =>
    _accent(context).withValues(alpha: .13);

Color _deepAccent(BuildContext context) =>
    _mixColors(_accent(context), Colors.black, .32);

Color _darkAccent(BuildContext context) =>
    _mixColors(_accent(context), Colors.black, .66);

Color _lightAccent(BuildContext context) =>
    _mixColors(_accent(context), Colors.white, .48);

Color _mixColors(Color base, Color target, double targetWeight) =>
    Color.fromARGB(
      (base.a * 255.0).round(),
      _mixChannel(base.r, target.r, targetWeight),
      _mixChannel(base.g, target.g, targetWeight),
      _mixChannel(base.b, target.b, targetWeight),
    );

int _mixChannel(double base, double target, double targetWeight) {
  final value =
      ((base * 255) * (1 - targetWeight) + (target * 255) * targetWeight)
          .round();
  if (value < 0) return 0;
  if (value > 255) return 255;
  return value;
}

const _navRailBreakpoint = 900.0;
const _compactNavBreakpoint = 380.0;
const _navBarRadius = 30.0;
const _navBarHeight = 76.0;
const _compactNavBarHeight = 68.0;
const _navAnimationDuration = Duration(milliseconds: 280);

enum _PremiumDestination {
  home(Icons.home_outlined, Icons.home_rounded, 'முகப்பு', 'Home'),
  loans(
    Icons.account_balance_wallet_outlined,
    Icons.account_balance_wallet_rounded,
    'கடன்கள்',
    'Loans',
  ),
  people(
      Icons.people_outline_rounded, Icons.people_rounded, 'நபர்கள்', 'People'),
  savings(Icons.savings_outlined, Icons.savings_rounded, 'சேமிப்பு', 'Savings'),
  reports(
      Icons.bar_chart_outlined, Icons.bar_chart_rounded, 'அறிக்கை', 'Reports'),
  profile(
    Icons.person_outline_rounded,
    Icons.person_rounded,
    'சுயவிவரம்',
    'Profile',
  );

  const _PremiumDestination(
    this.outlineIcon,
    this.filledIcon,
    this.tamilLabel,
    this.englishLabel,
  );

  final IconData outlineIcon;
  final IconData filledIcon;
  final String tamilLabel;
  final String englishLabel;

  String label(bool isTamil) => isTamil ? tamilLabel : englishLabel;

  int get viewIndex => switch (this) {
        home => 0,
        loans => 1,
        people => 1,
        savings => 2,
        reports => 3,
        profile => 4,
      };

  int? get loansPeopleTab => switch (this) {
        loans => 0,
        people => 1,
        _ => null,
      };
}

const _success = Color(0xFF16A085);
const _warning = Color(0xFFFF9F43);
const _supportName = String.fromEnvironment('SUPPORT_NAME');
const _supportPhone = String.fromEnvironment('SUPPORT_PHONE');
const _supportEmail = String.fromEnvironment('SUPPORT_EMAIL');
Future<String>? _appVersionFuture;

Future<String> _readAppVersion() => _appVersionFuture ??=
    PackageInfo.fromPlatform().then((info) => info.version).catchError(
          (_) => '',
        );

class PremiumSplash extends StatelessWidget {
  const PremiumSplash({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                _darkAccent(context),
                _deepAccent(context),
                _accent(context)
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 28,
                        offset: Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.account_balance_wallet_rounded,
                    color: _accent(context),
                    size: 38,
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'LoanTrack',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.4,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Your money. Clearly managed.',
                  style: TextStyle(
                    color: Color(0xB8FFFFFF),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 36),
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2.4,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class PremiumAppShell extends StatefulWidget {
  const PremiumAppShell({
    required this.loans,
    required this.emiLoans,
    required this.collectionLoans,
    required this.savings,
    required this.isTamil,
    required this.darkMode,
    required this.accentKey,
    required this.profileName,
    required this.profilePhone,
    required this.profileImageBase64,
    required this.loadError,
    required this.initialPage,
    required this.onPageChanged,
    required this.onAddLoan,
    required this.onAddEmiLoan,
    required this.onAddCollectionLoan,
    required this.onEditLoan,
    required this.onPayment,
    required this.onEmiPayment,
    required this.onCollectionPayment,
    required this.onEditPhone,
    required this.onSharePdf,
    required this.onEmiSharePdf,
    required this.onCollectionSharePdf,
    required this.onClose,
    required this.onEmiClose,
    required this.onCollectionSettle,
    required this.onCollectionDelete,
    required this.onDelete,
    required this.onEmiDelete,
    required this.onEmiDetails,
    required this.onCollectionDetails,
    required this.onAddSavings,
    required this.onShareDuesReport,
    required this.onEditSavings,
    required this.onDeleteSavings,
    required this.onUpdateSavingsAmount,
    required this.onDetails,
    required this.onLanguageChanged,
    required this.onThemeChanged,
    required this.onAccentChanged,
    required this.onProfileSaved,
    required this.onProfileImageChanged,
    required this.appLockEnabled,
    required this.biometricEnabled,
    required this.biometricAvailable,
    required this.notificationsEnabled,
    required this.onConfigureSecurity,
    required this.onNotificationsChanged,
    required this.onBackup,
    super.key,
  });

  final List<Loan> loans;
  final List<EmiLoan> emiLoans;
  final List<CollectionLoan> collectionLoans;
  final List<SavingsEntry> savings;
  final bool isTamil;
  final bool darkMode;
  final String accentKey;
  final String profileName;
  final String profilePhone;
  final String? profileImageBase64;
  final String? loadError;
  final int initialPage;
  final ValueChanged<int> onPageChanged;
  final VoidCallback onAddLoan;
  final VoidCallback onAddEmiLoan;
  final VoidCallback onAddCollectionLoan;
  final ValueChanged<Loan> onEditLoan;
  final ValueChanged<Loan> onPayment;
  final ValueChanged<EmiLoan> onEmiPayment;
  final ValueChanged<CollectionLoan> onCollectionPayment;
  final ValueChanged<Loan> onEditPhone;
  final ValueChanged<Loan> onSharePdf;
  final ValueChanged<EmiLoan> onEmiSharePdf;
  final ValueChanged<CollectionLoan> onCollectionSharePdf;
  final ValueChanged<Loan> onClose;
  final ValueChanged<EmiLoan> onEmiClose;
  final ValueChanged<CollectionLoan> onCollectionSettle;
  final ValueChanged<CollectionLoan> onCollectionDelete;
  final ValueChanged<Loan> onDelete;
  final ValueChanged<EmiLoan> onEmiDelete;
  final void Function(BuildContext context, EmiLoan loan) onEmiDetails;
  final void Function(BuildContext context, CollectionLoan loan)
      onCollectionDetails;
  final VoidCallback onAddSavings;
  final VoidCallback onShareDuesReport;
  final ValueChanged<SavingsEntry> onEditSavings;
  final ValueChanged<SavingsEntry> onDeleteSavings;
  final Future<void> Function(SavingsEntry entry, double amount)
      onUpdateSavingsAmount;
  final void Function(BuildContext context, Loan loan) onDetails;
  final ValueChanged<String> onLanguageChanged;
  final ValueChanged<bool> onThemeChanged;
  final ValueChanged<String> onAccentChanged;
  final Future<void> Function(String name, String phone) onProfileSaved;
  final Future<void> Function(String? encodedImage) onProfileImageChanged;
  final bool appLockEnabled;
  final bool biometricEnabled;
  final bool biometricAvailable;
  final bool notificationsEnabled;
  final VoidCallback onConfigureSecurity;
  final ValueChanged<bool> onNotificationsChanged;
  final VoidCallback onBackup;

  @override
  State<PremiumAppShell> createState() => _PremiumAppShellState();
}

class _PremiumAppShellState extends State<PremiumAppShell> {
  late final PageController _pageController;
  int _currentViewIndex = 0;
  int _loansPeopleTab = 0;
  String _loansFilter = 'all';
  int _loansFilterVersion = 0;

  String _tr(String ta, String en) => widget.isTamil ? ta : en;

  int get _selectedNavIndex {
    if (_currentViewIndex == 0) return 0;
    if (_currentViewIndex == 1) return 1 + _loansPeopleTab;
    return _currentViewIndex + 1;
  }

  _PremiumDestination get _selectedDestination =>
      _PremiumDestination.values[_selectedNavIndex];

  @override
  void initState() {
    super.initState();
    final initialIndex = widget.initialPage < 0
        ? 0
        : math.min(widget.initialPage, _PremiumDestination.values.length - 1);
    final initialDestination = _PremiumDestination.values[initialIndex];
    _currentViewIndex = initialDestination.viewIndex;
    _loansPeopleTab = initialDestination.loansPeopleTab ?? 0;
    _pageController = PageController(initialPage: _currentViewIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _openDestination(_PremiumDestination destination) async {
    final view = destination.viewIndex;
    final tab = destination.loansPeopleTab;
    if (tab != null && tab != _loansPeopleTab) {
      setState(() => _loansPeopleTab = tab);
    }
    widget.onPageChanged(destination.index);
    if (view == _currentViewIndex) return;
    final distance = (view - _currentViewIndex).abs();
    await _pageController.animateToPage(
      view,
      duration: _navAnimationDuration +
          Duration(milliseconds: math.min(distance, 2) * 45),
      curve: Curves.easeOutCubic,
    );
  }

  void _handlePageChanged(int viewIndex) {
    if (_currentViewIndex == viewIndex) return;
    setState(() => _currentViewIndex = viewIndex);
    widget.onPageChanged(_selectedNavIndex);
  }

  void _changeLoansPeopleTab(int tab) {
    if (_loansPeopleTab == tab) return;
    setState(() => _loansPeopleTab = tab);
    widget.onPageChanged(1 + tab);
  }

  void _openLoansWithFilter(String filter) {
    setState(() {
      _loansFilter = filter;
      _loansFilterVersion++;
    });
    _openDestination(_PremiumDestination.loans);
  }

  Future<void> _chooseLoanType() async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _tr('கடன் வகையைத் தேர்ந்தெடுக்கவும்', 'Choose loan type'),
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: _softAccent(context),
                  child: Icon(Icons.receipt_long_outlined,
                      color: _accent(context)),
                ),
                title: Text(_tr('சாதாரண கடன்', 'Regular loan')),
                subtitle: Text(_tr(
                  'மாத வட்டி மற்றும் முதல்தொகை பதிவுகள்',
                  'Monthly interest and principal tracking',
                )),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.pop(sheetContext, 'regular'),
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: _softAccent(context),
                  child:
                      Icon(Icons.event_repeat_rounded, color: _accent(context)),
                ),
                title: Text(_tr('EMI கடன்', 'EMI loan')),
                subtitle: Text(_tr(
                  'மாத தவணை, வட்டி மற்றும் அட்டவணை',
                  'Monthly instalments, interest and schedule',
                )),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.pop(sheetContext, 'emi'),
              ),
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: _softAccent(context),
                  child: Icon(Icons.autorenew_rounded, color: _accent(context)),
                ),
                title: Text(_tr(
                  'வார/மாத வட்டி வசூல்',
                  'Weekly / monthly collection',
                )),
                subtitle: Text(_tr(
                  'வட்டி மட்டும் அல்லது வார/மாத EMI',
                  'Interest only or weekly / monthly EMI',
                )),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.pop(sheetContext, 'collection'),
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || choice == null) return;
    if (choice == 'emi') {
      widget.onAddEmiLoan();
    } else if (choice == 'collection') {
      widget.onAddCollectionLoan();
    } else {
      widget.onAddLoan();
    }
  }

  @override
  Widget build(BuildContext context) {
    final loans = widget.loans;
    final emiLoans = widget.emiLoans;
    final collectionLoans = widget.collectionLoans;
    final savings = widget.savings;
    final activeLoans = loans.where((loan) => !loan.isClosed).toList();
    final isTamil = widget.isTamil;
    final darkMode = widget.darkMode;
    final accentKey = widget.accentKey;
    final profileName = widget.profileName;
    final profilePhone = widget.profilePhone;
    final profileImageBase64 = widget.profileImageBase64;
    final loadError = widget.loadError;
    final onAddLoan = widget.onAddLoan;
    final onAddEmiLoan = widget.onAddEmiLoan;
    final onAddCollectionLoan = widget.onAddCollectionLoan;
    final onEditLoan = widget.onEditLoan;
    final onPayment = widget.onPayment;
    final onEmiPayment = widget.onEmiPayment;
    final onCollectionPayment = widget.onCollectionPayment;
    final onEditPhone = widget.onEditPhone;
    final onSharePdf = widget.onSharePdf;
    final onEmiSharePdf = widget.onEmiSharePdf;
    final onCollectionSharePdf = widget.onCollectionSharePdf;
    final onClose = widget.onClose;
    final onEmiClose = widget.onEmiClose;
    final onCollectionSettle = widget.onCollectionSettle;
    final onCollectionDelete = widget.onCollectionDelete;
    final onDelete = widget.onDelete;
    final onEmiDelete = widget.onEmiDelete;
    final onEmiDetails = widget.onEmiDetails;
    final onCollectionDetails = widget.onCollectionDetails;
    final onAddSavings = widget.onAddSavings;
    final onEditSavings = widget.onEditSavings;
    final onDeleteSavings = widget.onDeleteSavings;
    final onUpdateSavingsAmount = widget.onUpdateSavingsAmount;
    final onDetails = widget.onDetails;
    final onLanguageChanged = widget.onLanguageChanged;
    final onThemeChanged = widget.onThemeChanged;
    final onAccentChanged = widget.onAccentChanged;
    final onProfileSaved = widget.onProfileSaved;
    final onProfileImageChanged = widget.onProfileImageChanged;
    final appLockEnabled = widget.appLockEnabled;
    final biometricEnabled = widget.biometricEnabled;
    final biometricAvailable = widget.biometricAvailable;
    final notificationsEnabled = widget.notificationsEnabled;
    final onConfigureSecurity = widget.onConfigureSecurity;
    final onNotificationsChanged = widget.onNotificationsChanged;
    final onBackup = widget.onBackup;
    final pages = <Widget>[
      _DashboardPage(
        loans: loans,
        emiLoans: emiLoans,
        collectionLoans: collectionLoans,
        savings: savings,
        isTamil: isTamil,
        profileName: profileName,
        loadError: loadError,
        onAddLoan: onAddLoan,
        onAddEmiLoan: onAddEmiLoan,
        onAddCollectionLoan: onAddCollectionLoan,
        onEditLoan: onEditLoan,
        onPayment: onPayment,
        onEmiPayment: onEmiPayment,
        onCollectionPayment: onCollectionPayment,
        onEditPhone: onEditPhone,
        onSharePdf: onSharePdf,
        onDetails: onDetails,
        onEmiDetails: onEmiDetails,
        onCollectionDetails: onCollectionDetails,
        onOpenLoans: () => _openDestination(_PremiumDestination.loans),
        onOpenPeople: () => _openDestination(_PremiumDestination.people),
        onOpenSavings: () => _openDestination(_PremiumDestination.savings),
        onOpenReports: () => _openDestination(_PremiumDestination.reports),
        onOpenLoansFilter: _openLoansWithFilter,
        onBackup: onBackup,
      ),
      _LoansPeoplePage(
        loans: loans,
        emiLoans: emiLoans,
        collectionLoans: collectionLoans,
        activeLoans: activeLoans,
        activeEmiLoans: emiLoans.where((loan) => !loan.isClosed).toList(),
        activeCollectionLoans:
            collectionLoans.where((loan) => !loan.isClosed).toList(),
        isTamil: isTamil,
        onAddLoan: onAddLoan,
        onAddEmiLoan: onAddEmiLoan,
        onAddCollectionLoan: onAddCollectionLoan,
        onEditLoan: onEditLoan,
        onPayment: onPayment,
        onEmiPayment: onEmiPayment,
        onCollectionPayment: onCollectionPayment,
        onEditPhone: onEditPhone,
        onSharePdf: onSharePdf,
        onEmiSharePdf: onEmiSharePdf,
        onCollectionSharePdf: onCollectionSharePdf,
        onClose: onClose,
        onEmiClose: onEmiClose,
        onCollectionSettle: onCollectionSettle,
        onCollectionDelete: onCollectionDelete,
        onDelete: onDelete,
        onEmiDelete: onEmiDelete,
        onDetails: onDetails,
        onEmiDetails: onEmiDetails,
        onCollectionDetails: onCollectionDetails,
        initialFilter: _loansFilter,
        filterVersion: _loansFilterVersion,
        tab: _loansPeopleTab,
        onTabChanged: _changeLoansPeopleTab,
      ),
      _SavingsPage(
        savings: savings,
        isTamil: isTamil,
        onAdd: onAddSavings,
        onEdit: onEditSavings,
        onDelete: onDeleteSavings,
        onUpdateAmount: onUpdateSavingsAmount,
      ),
      _ReportsPage(
        loans: loans,
        emiLoans: emiLoans,
        collectionLoans: collectionLoans,
        savings: savings,
        isTamil: isTamil,
        onShareDuesReport: widget.onShareDuesReport,
      ),
      _ProfilePage(
        loans: loans,
        isTamil: isTamil,
        darkMode: darkMode,
        accentKey: accentKey,
        profileName: profileName,
        profilePhone: profilePhone,
        profileImageBase64: profileImageBase64,
        onLanguageChanged: onLanguageChanged,
        onThemeChanged: onThemeChanged,
        onAccentChanged: onAccentChanged,
        onProfileSaved: onProfileSaved,
        onProfileImageChanged: onProfileImageChanged,
        appLockEnabled: appLockEnabled,
        biometricEnabled: biometricEnabled,
        biometricAvailable: biometricAvailable,
        notificationsEnabled: notificationsEnabled,
        onConfigureSecurity: onConfigureSecurity,
        onNotificationsChanged: onNotificationsChanged,
        onBackup: onBackup,
      ),
    ];

    return PopScope<void>(
      canPop: _selectedNavIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop || _selectedNavIndex == 0) return;
        _openDestination(_PremiumDestination.home);
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final useRail = constraints.maxWidth >= _navRailBreakpoint;
          final selectedDestination = _selectedDestination;
          final isSavingsFab =
              selectedDestination == _PremiumDestination.savings;
          final showFab = selectedDestination == _PremiumDestination.home ||
              selectedDestination == _PremiumDestination.loans ||
              isSavingsFab;
          final fabLabel = isSavingsFab
              ? _tr('சேமிப்பைச் சேர்', 'Add savings')
              : _tr('புதிய கடன்', 'New loan');
          return Scaffold(
            extendBody: true,
            body: SafeArea(
              bottom: useRail,
              child: Row(
                children: [
                  if (useRail)
                    _PremiumRail(
                      selectedDestination: selectedDestination,
                      isTamil: isTamil,
                      onChanged: _openDestination,
                    ),
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      onPageChanged: _handlePageChanged,
                      physics: const BouncingScrollPhysics(
                        parent: AlwaysScrollableScrollPhysics(),
                      ),
                      children: pages,
                    ),
                  ),
                ],
              ),
            ),
            floatingActionButton: showFab
                ? FloatingActionButton.extended(
                    onPressed: isSavingsFab ? onAddSavings : _chooseLoanType,
                    tooltip: fabLabel,
                    icon: const Icon(Icons.add_rounded),
                    label: Text(fabLabel),
                  )
                : null,
            bottomNavigationBar: useRail
                ? null
                : _PremiumNavigationBar(
                    selectedDestination: selectedDestination,
                    isTamil: isTamil,
                    onChanged: _openDestination,
                  ),
          );
        },
      ),
    );
  }
}

class _DashboardPage extends StatelessWidget {
  const _DashboardPage({
    required this.loans,
    required this.emiLoans,
    required this.collectionLoans,
    required this.savings,
    required this.isTamil,
    required this.profileName,
    required this.loadError,
    required this.onAddLoan,
    required this.onAddEmiLoan,
    required this.onAddCollectionLoan,
    required this.onEditLoan,
    required this.onPayment,
    required this.onEmiPayment,
    required this.onCollectionPayment,
    required this.onEditPhone,
    required this.onSharePdf,
    required this.onDetails,
    required this.onEmiDetails,
    required this.onCollectionDetails,
    required this.onOpenLoans,
    required this.onOpenPeople,
    required this.onOpenSavings,
    required this.onOpenReports,
    required this.onOpenLoansFilter,
    required this.onBackup,
  });

  final List<Loan> loans;
  final List<EmiLoan> emiLoans;
  final List<CollectionLoan> collectionLoans;
  final List<SavingsEntry> savings;
  final bool isTamil;
  final String profileName;
  final String? loadError;
  final VoidCallback onAddLoan;
  final VoidCallback onAddEmiLoan;
  final VoidCallback onAddCollectionLoan;
  final ValueChanged<Loan> onEditLoan;
  final ValueChanged<Loan> onPayment;
  final ValueChanged<EmiLoan> onEmiPayment;
  final ValueChanged<CollectionLoan> onCollectionPayment;
  final ValueChanged<Loan> onEditPhone;
  final ValueChanged<Loan> onSharePdf;
  final void Function(BuildContext, Loan) onDetails;
  final void Function(BuildContext, EmiLoan) onEmiDetails;
  final void Function(BuildContext, CollectionLoan) onCollectionDetails;
  final VoidCallback onOpenLoans;
  final VoidCallback onOpenPeople;
  final VoidCallback onOpenSavings;
  final VoidCallback onOpenReports;
  final ValueChanged<String> onOpenLoansFilter;
  final VoidCallback onBackup;

  String _tr(String ta, String en) => isTamil ? ta : en;

  void _payDue(BuildContext context, DashboardDueItem item) {
    if (item.kind == DashboardAccountKind.loan) {
      for (final loan in loans) {
        if (loan.id == item.accountId) {
          onPayment(loan);
          return;
        }
      }
      return;
    }
    if (item.kind == DashboardAccountKind.emi) {
      for (final loan in emiLoans) {
        if (loan.id == item.accountId) {
          onEmiPayment(loan);
          return;
        }
      }
      return;
    }
    for (final loan in collectionLoans) {
      if (loan.id == item.accountId) {
        onCollectionPayment(loan);
        return;
      }
    }
  }

  void _openActivity(BuildContext context, DashboardActivityEntry entry) {
    if (entry.kind == DashboardAccountKind.loan) {
      for (final loan in loans) {
        if (loan.id == entry.accountId) {
          onDetails(context, loan);
          return;
        }
      }
      return;
    }
    if (entry.kind == DashboardAccountKind.emi) {
      for (final loan in emiLoans) {
        if (loan.id == entry.accountId) {
          onEmiDetails(context, loan);
          return;
        }
      }
      return;
    }
    for (final loan in collectionLoans) {
      if (loan.id == entry.accountId) {
        onCollectionDetails(context, loan);
        return;
      }
    }
  }

  void _openNextDue(BuildContext context, DashboardDueItem item) =>
      _openActivity(
          context,
          DashboardActivityEntry(
            entryId: item.key,
            kind: item.kind,
            accountId: item.accountId,
            person: item.person,
            direction: item.direction,
            category: item.category,
            amount: item.amount,
            date: item.dueDate,
          ));

  @override
  Widget build(BuildContext context) {
    final snapshot = DashboardSnapshot.build(
      loans: loans,
      emiLoans: emiLoans,
      collectionLoans: collectionLoans,
      savings: savings,
    );
    final now = snapshot.asOf;
    final activeLoans = loans.where((item) => !item.isClosed).toList();
    final activeEmiLoans = emiLoans.where((item) => !item.isClosed).toList();
    final activeCollections =
        collectionLoans.where((item) => !item.isClosed).toList();
    final recentLoans = activeLoans.take(3).toList();
    final allAccountsEmpty = snapshot.activeAccountCount == 0;

    return _PageScroll(
      storageId: 'dashboard',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TopHeader(
            title: profileName.isEmpty
                ? _tr('வணக்கம் 👋', 'Welcome back 👋')
                : _tr('வணக்கம், $profileName', 'Welcome, $profileName'),
            subtitle:
                DateFormat('EEEE, d MMMM', isTamil ? 'ta' : 'en').format(now),
            trailing: _NotificationButton(
              snapshot: snapshot,
              isTamil: isTamil,
            ),
          ),
          if (loadError != null) ...[
            const SizedBox(height: 14),
            _InlineNotice(text: loadError!),
          ],
          const SizedBox(height: 20),
          _BalanceHero(
            netWorth: snapshot.netWorth,
            totalReceivable: snapshot.totalReceivable,
            totalPayable: snapshot.totalPayable,
            savingsTotal: snapshot.savingsTotal,
            loanPosition: snapshot.regularNetPosition,
            isTamil: isTamil,
          ),
          Transform.translate(
            offset: const Offset(0, -18),
            child: _QuickActions(
              isTamil: isTamil,
              hasLoans: snapshot.activeAccountCount > 0,
              onAdd: onAddLoan,
              onAddEmi: onAddEmiLoan,
              onAddCollection: onAddCollectionLoan,
              onPayment: () => _pickDashboardAccountForPayment(
                context,
                loans: activeLoans,
                emiLoans: activeEmiLoans,
                collectionLoans: activeCollections,
                isTamil: isTamil,
                onLoanPayment: onPayment,
                onEmiPayment: onEmiPayment,
                onCollectionPayment: onCollectionPayment,
              ),
              onCalculator: () => _showCalculator(context, isTamil),
              onBackup: onBackup,
            ),
          ),
          const SizedBox(height: 10),
          _DashboardAttentionCard(
            snapshot: snapshot,
            isTamil: isTamil,
            onPay: (item) => _payDue(context, item),
            onViewAll: () =>
                _showDashboardNotifications(context, snapshot, isTamil),
          ),
          const SizedBox(height: 18),
          _SectionHeading(
            title: _tr('பண நிலை', 'Money overview'),
          ),
          const SizedBox(height: 12),
          _ResponsiveSummaryGrid(
            children: [
              _MetricCard(
                label: _tr('பெற வேண்டியது', 'Total receivable'),
                value: _money(context, snapshot.totalReceivable),
                icon: Icons.call_made_rounded,
                color: _accent(context),
              ),
              _MetricCard(
                label: _tr('செலுத்த வேண்டியது', 'Total payable'),
                value: _money(context, snapshot.totalPayable),
                icon: Icons.call_received_rounded,
                color: _warning,
              ),
              _MetricCard(
                label: _tr('பெற வேண்டிய வட்டி', 'Interest to receive'),
                value: _money(context, snapshot.regularReceivableInterest),
                icon: Icons.schedule_rounded,
                color: snapshot.regularReceivableInterest > 0
                    ? _success
                    : _accent(context),
              ),
              _MetricCard(
                label: _tr('செலுத்த வேண்டிய வட்டி', 'Interest to pay'),
                value: _money(context, snapshot.regularPayableInterest),
                icon: Icons.schedule_rounded,
                color: snapshot.regularPayableInterest > 0
                    ? const Color(0xFFEF5350)
                    : _success,
              ),
              _MetricCard(
                label: _tr('செயலில் உள்ள கணக்குகள்', 'Active accounts'),
                value: '${snapshot.activeAccountCount}',
                icon: Icons.account_balance_wallet_rounded,
                color: _accent(context),
              ),
              _MetricCard(
                label: _tr('நிலுவை கணக்குகள்', 'Overdue accounts'),
                value: '${snapshot.overdueAccountCount}',
                icon: Icons.warning_amber_rounded,
                color: snapshot.overdueAccountCount > 0
                    ? const Color(0xFFEF5350)
                    : _success,
              ),
              _MetricCard(
                label: _tr('நிகர கடன் நிலை', 'Loan position'),
                value: _money(context, snapshot.regularNetPosition),
                icon: Icons.balance_rounded,
                color: snapshot.regularNetPosition >= 0
                    ? _accent(context)
                    : const Color(0xFFEF5350),
              ),
              _MetricCard(
                label: _tr('மொத்த சேமிப்பு', 'Total savings'),
                value: _money(context, snapshot.savingsTotal),
                icon: Icons.savings_rounded,
                color: _success,
              ),
            ],
          ),
          const SizedBox(height: 18),
          _SectionHeading(
            title: _tr('கடன் வகைகள்', 'Loan categories'),
          ),
          const SizedBox(height: 12),
          _ResponsiveSummaryGrid(
            children: [
              _LoanCategoryCard(
                title: _tr('சாதாரண கடன்கள்', 'Normal loans'),
                value: _money(context, snapshot.regularOutstanding),
                caption: _tr(
                  '${snapshot.regularCount} கடன்',
                  '${snapshot.regularCount} ${snapshot.regularCount == 1 ? 'loan' : 'loans'}',
                ),
                icon: Icons.account_balance_wallet_rounded,
                color: _accent(context),
                onTap: () => onOpenLoansFilter('regular'),
              ),
              _LoanCategoryCard(
                title: _tr('EMI கடன்கள்', 'EMI loans'),
                value: _money(context, snapshot.emiOutstanding),
                caption: _tr(
                  '${snapshot.emiCount} கடன்',
                  '${snapshot.emiCount} ${snapshot.emiCount == 1 ? 'loan' : 'loans'}',
                ),
                icon: Icons.event_repeat_rounded,
                color: const Color(0xFF3D7EFF),
                onTap: () => onOpenLoansFilter('emi'),
              ),
              _LoanCategoryCard(
                title: _tr('வட்டியில்லா கடன்கள்', 'Without interest'),
                value: _money(context, snapshot.interestFreeOutstanding),
                caption: _tr(
                  '${snapshot.interestFreeCount} கடன்',
                  '${snapshot.interestFreeCount} ${snapshot.interestFreeCount == 1 ? 'loan' : 'loans'}',
                ),
                icon: Icons.favorite_rounded,
                color: _success,
                onTap: () => onOpenLoansFilter('interest_free'),
              ),
              _LoanCategoryCard(
                title: _tr('அனைத்து வகைகள்', 'All categories'),
                value: _money(context, snapshot.totalOutstanding),
                caption: _tr(
                  '${snapshot.activeAccountCount} கடன்',
                  '${snapshot.activeAccountCount} ${snapshot.activeAccountCount == 1 ? 'loan' : 'loans'}',
                ),
                icon: Icons.grid_view_rounded,
                color: _warning,
                onTap: () => onOpenLoansFilter('all'),
              ),
            ],
          ),
          if (activeEmiLoans.isNotEmpty) ...[
            const SizedBox(height: 16),
            _EmiDashboardCard(emiLoans: activeEmiLoans, isTamil: isTamil),
          ],
          if (activeCollections.isNotEmpty) ...[
            const SizedBox(height: 16),
            _CollectionDashboardCard(
              collectionLoans: activeCollections,
              isTamil: isTamil,
              onOpen: onOpenLoans,
            ),
          ],
          if (snapshot.nextDue != null) ...[
            const SizedBox(height: 16),
            _UnifiedNextDueCard(
              item: snapshot.nextDue!,
              isTamil: isTamil,
              onTap: () => _openNextDue(context, snapshot.nextDue!),
            ),
          ],
          const SizedBox(height: 24),
          _DashboardSavingsCard(
            entries: snapshot.topSavings,
            isTamil: isTamil,
            onOpen: onOpenSavings,
          ),
          if (snapshot.topSavings.isNotEmpty) const SizedBox(height: 24),
          _SectionHeading(
            title: _tr('சமீபத்திய கடன்கள்', 'Recent loans'),
            action: activeLoans.isEmpty ? null : _tr('அனைத்தும்', 'View all'),
            onAction: activeLoans.isEmpty ? null : onOpenLoans,
          ),
          const SizedBox(height: 12),
          if (allAccountsEmpty)
            _PremiumEmptyState(
              title: _tr('இன்னும் கடன் இல்லை', 'No loans yet'),
              subtitle: _tr(
                'முதல் கடனைச் சேர்த்து உங்கள் பணத்தை தெளிவாகக் கண்காணிக்கத் தொடங்குங்கள்.',
                'Add your first loan and start tracking your money clearly.',
              ),
              actionLabel: _tr('கடன் சேர்க்க', 'Add a loan'),
              onAction: onAddLoan,
            )
          else if (activeLoans.isEmpty)
            _InlineNotice(
              text: _tr(
                'சாதாரண கடன்கள் இல்லை. EMI அல்லது வசூல் கணக்குகள் கீழே உள்ளன.',
                'No regular loans. EMI or collection accounts are shown below.',
              ),
            )
          else
            for (final loan in recentLoans)
              _PremiumLoanCard(
                loan: loan,
                isTamil: isTamil,
                onEdit: () => onEditLoan(loan),
                onPayment: () => onPayment(loan),
                onEditPhone: () => onEditPhone(loan),
                onSharePdf: () => onSharePdf(loan),
                onDetails: () => onDetails(context, loan),
              ),
          const SizedBox(height: 24),
          _DashboardActivityCard(
            entries: snapshot.recentActivity,
            isTamil: isTamil,
            onTap: (entry) => _openActivity(context, entry),
            onViewAll: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => _DashboardActivityPage(
                  entries: snapshot.recentActivity,
                  isTamil: isTamil,
                  onTap: (entry) => _openActivity(context, entry),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          _SectionHeading(
            title: _tr('முழு பகுப்பாய்வு', 'Full analytics'),
            action: _tr('அறிக்கையைக் காண்க', 'Open reports'),
            onAction: onOpenReports,
          ),
          const SizedBox(height: 12),
          _SurfaceCard(
            child: Text(
              _tr(
                'மாத வருமானம், வட்டி வசூல் விகிதம், மீட்பு மற்றும் காலப் பகுப்பு ஆகியவற்றை அறிக்கைப் பக்கத்தில் காண்க.',
                'View monthly trends, collection rate, recovery and aging in the reports page.',
              ),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}

class _LoansPeoplePage extends StatefulWidget {
  const _LoansPeoplePage({
    required this.loans,
    required this.emiLoans,
    required this.collectionLoans,
    required this.activeLoans,
    required this.activeEmiLoans,
    required this.activeCollectionLoans,
    required this.isTamil,
    required this.onAddLoan,
    required this.onAddEmiLoan,
    required this.onAddCollectionLoan,
    required this.onEditLoan,
    required this.onPayment,
    required this.onEmiPayment,
    required this.onCollectionPayment,
    required this.onEditPhone,
    required this.onSharePdf,
    required this.onEmiSharePdf,
    required this.onCollectionSharePdf,
    required this.onClose,
    required this.onEmiClose,
    required this.onCollectionSettle,
    required this.onCollectionDelete,
    required this.onDelete,
    required this.onEmiDelete,
    required this.onDetails,
    required this.onEmiDetails,
    required this.onCollectionDetails,
    required this.initialFilter,
    required this.filterVersion,
    required this.tab,
    required this.onTabChanged,
  });

  final List<Loan> loans;
  final List<EmiLoan> emiLoans;
  final List<CollectionLoan> collectionLoans;
  final List<Loan> activeLoans;
  final List<EmiLoan> activeEmiLoans;
  final List<CollectionLoan> activeCollectionLoans;
  final bool isTamil;
  final VoidCallback onAddLoan;
  final VoidCallback onAddEmiLoan;
  final VoidCallback onAddCollectionLoan;
  final ValueChanged<Loan> onEditLoan;
  final ValueChanged<Loan> onPayment;
  final ValueChanged<EmiLoan> onEmiPayment;
  final ValueChanged<CollectionLoan> onCollectionPayment;
  final ValueChanged<Loan> onEditPhone;
  final ValueChanged<Loan> onSharePdf;
  final ValueChanged<EmiLoan> onEmiSharePdf;
  final ValueChanged<CollectionLoan> onCollectionSharePdf;
  final ValueChanged<Loan> onClose;
  final ValueChanged<EmiLoan> onEmiClose;
  final ValueChanged<CollectionLoan> onCollectionSettle;
  final ValueChanged<CollectionLoan> onCollectionDelete;
  final ValueChanged<Loan> onDelete;
  final ValueChanged<EmiLoan> onEmiDelete;
  final void Function(BuildContext, Loan) onDetails;
  final void Function(BuildContext, EmiLoan) onEmiDetails;
  final void Function(BuildContext, CollectionLoan) onCollectionDetails;
  final String initialFilter;
  final int filterVersion;
  final int tab;
  final ValueChanged<int> onTabChanged;

  @override
  State<_LoansPeoplePage> createState() => _LoansPeoplePageState();
}

class _LoansPeoplePageState extends State<_LoansPeoplePage>
    with AutomaticKeepAliveClientMixin<_LoansPeoplePage> {
  String _tr(String ta, String en) => widget.isTamil ? ta : en;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final activeCount = widget.activeLoans.length +
        widget.activeEmiLoans.length +
        widget.activeCollectionLoans.length;
    final closedCount = widget.loans.where((loan) => loan.isClosed).length +
        widget.emiLoans.where((loan) => loan.isClosed).length +
        widget.collectionLoans.where((loan) => loan.isClosed).length;
    final peopleCount = <String>{
      ...widget.activeLoans.map((loan) => loan.person),
      ...widget.activeEmiLoans.map((loan) => loan.person),
      ...widget.activeCollectionLoans.map((loan) => loan.person),
    }.length;
    final showPeople = widget.tab == 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TopHeader(
          title:
              showPeople ? _tr('நபர்கள்', 'People') : _tr('கடன்கள்', 'Loans'),
          subtitle: showPeople
              ? _tr(
                  '$peopleCount தொடர்புகள்', '$peopleCount financial contacts')
              : _tr(
                  '$activeCount செயலில் • $closedCount மூடப்பட்டது',
                  '$activeCount active • $closedCount closed',
                ),
          trailing: showPeople
              ? null
              : IconButton.filledTonal(
                  tooltip: _tr('புதிய கடன்', 'New loan'),
                  onPressed: widget.onAddLoan,
                  icon: const Icon(Icons.add_rounded),
                ),
        ),
        const SizedBox(height: 16),
        _LoansPeopleTabs(
          selected: widget.tab,
          isTamil: widget.isTamil,
          onChanged: widget.onTabChanged,
        ),
        const SizedBox(height: 16),
        Expanded(
          child: IndexedStack(
            index: widget.tab,
            children: [
              _LoansPage(
                loans: widget.loans,
                emiLoans: widget.emiLoans,
                collectionLoans: widget.collectionLoans,
                isTamil: widget.isTamil,
                onAddLoan: widget.onAddLoan,
                onAddEmiLoan: widget.onAddEmiLoan,
                onAddCollectionLoan: widget.onAddCollectionLoan,
                onEditLoan: widget.onEditLoan,
                onPayment: widget.onPayment,
                onEmiPayment: widget.onEmiPayment,
                onCollectionPayment: widget.onCollectionPayment,
                onEditPhone: widget.onEditPhone,
                onSharePdf: widget.onSharePdf,
                onEmiSharePdf: widget.onEmiSharePdf,
                onCollectionSharePdf: widget.onCollectionSharePdf,
                onClose: widget.onClose,
                onEmiClose: widget.onEmiClose,
                onCollectionSettle: widget.onCollectionSettle,
                onCollectionDelete: widget.onCollectionDelete,
                onDelete: widget.onDelete,
                onEmiDelete: widget.onEmiDelete,
                onDetails: widget.onDetails,
                onEmiDetails: widget.onEmiDetails,
                onCollectionDetails: widget.onCollectionDetails,
                initialFilter: widget.initialFilter,
                filterVersion: widget.filterVersion,
              ),
              _PeoplePage(
                loans: widget.activeLoans,
                emiLoans: widget.activeEmiLoans,
                collectionLoans: widget.activeCollectionLoans,
                isTamil: widget.isTamil,
                onEditLoan: widget.onEditLoan,
                onPayment: widget.onPayment,
                onEditPhone: widget.onEditPhone,
                onSharePdf: widget.onSharePdf,
                onDetails: widget.onDetails,
                onEmiDetails: widget.onEmiDetails,
                onCollectionDetails: widget.onCollectionDetails,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LoansPeopleTabs extends StatelessWidget {
  const _LoansPeopleTabs({
    required this.selected,
    required this.isTamil,
    required this.onChanged,
  });

  final int selected;
  final bool isTamil;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Center(
        child: SegmentedButton<int>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment<int>(
              value: 0,
              label: Text(isTamil ? 'கடன் பட்டியல்' : 'Loan list'),
              icon: const Icon(Icons.list_alt_rounded),
            ),
            ButtonSegment<int>(
              value: 1,
              label: Text(isTamil ? 'நபர் பட்டியல்' : 'People list'),
              icon: const Icon(Icons.groups_2_outlined),
            ),
          ],
          selected: {selected},
          onSelectionChanged: (value) => onChanged(value.first),
        ),
      );
}

class _LoansPage extends StatefulWidget {
  const _LoansPage({
    required this.loans,
    required this.emiLoans,
    required this.collectionLoans,
    required this.isTamil,
    required this.onAddLoan,
    required this.onAddEmiLoan,
    required this.onAddCollectionLoan,
    required this.onEditLoan,
    required this.onPayment,
    required this.onEmiPayment,
    required this.onCollectionPayment,
    required this.onEditPhone,
    required this.onSharePdf,
    required this.onEmiSharePdf,
    required this.onCollectionSharePdf,
    required this.onClose,
    required this.onEmiClose,
    required this.onCollectionSettle,
    required this.onCollectionDelete,
    required this.onDelete,
    required this.onEmiDelete,
    required this.onDetails,
    required this.onEmiDetails,
    required this.onCollectionDetails,
    this.initialFilter = 'all',
    this.filterVersion = 0,
  });

  final List<Loan> loans;
  final List<EmiLoan> emiLoans;
  final List<CollectionLoan> collectionLoans;
  final bool isTamil;
  final String initialFilter;
  final int filterVersion;
  final VoidCallback onAddLoan;
  final VoidCallback onAddEmiLoan;
  final VoidCallback onAddCollectionLoan;
  final ValueChanged<Loan> onEditLoan;
  final ValueChanged<Loan> onPayment;
  final ValueChanged<EmiLoan> onEmiPayment;
  final ValueChanged<CollectionLoan> onCollectionPayment;
  final ValueChanged<Loan> onEditPhone;
  final ValueChanged<Loan> onSharePdf;
  final ValueChanged<EmiLoan> onEmiSharePdf;
  final ValueChanged<CollectionLoan> onCollectionSharePdf;
  final ValueChanged<Loan> onClose;
  final ValueChanged<EmiLoan> onEmiClose;
  final ValueChanged<CollectionLoan> onCollectionSettle;
  final ValueChanged<CollectionLoan> onCollectionDelete;
  final ValueChanged<Loan> onDelete;
  final ValueChanged<EmiLoan> onEmiDelete;
  final void Function(BuildContext, Loan) onDetails;
  final void Function(BuildContext, EmiLoan) onEmiDetails;
  final void Function(BuildContext, CollectionLoan) onCollectionDetails;

  @override
  State<_LoansPage> createState() => _LoansPageState();
}

class _LoansPageState extends State<_LoansPage>
    with AutomaticKeepAliveClientMixin<_LoansPage> {
  String _query = '';
  String _filter = 'all';

  String _tr(String ta, String en) => widget.isTamil ? ta : en;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
  }

  @override
  void didUpdateWidget(covariant _LoansPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.filterVersion != oldWidget.filterVersion) {
      setState(() => _filter = widget.initialFilter);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final shown = widget.loans.where((loan) {
      final directionMatches = switch (_filter) {
        'regular' => !loan.isClosed && loan.rate > 0,
        'given' => !loan.isClosed && loan.direction == 'given' && loan.rate > 0,
        'taken' => !loan.isClosed && loan.direction == 'taken',
        'interest_free' =>
          !loan.isClosed && loan.direction == 'given' && loan.rate == 0,
        'closed' => loan.isClosed,
        'emi' => false,
        'collection' => false,
        _ => !loan.isClosed,
      };
      final queryMatches =
          loan.person.toLowerCase().contains(_query.toLowerCase());
      return directionMatches && queryMatches;
    }).toList();
    final emiShown = widget.emiLoans
        .where(
          (loan) => loan.person.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();
    final collectionShown = widget.collectionLoans
        .where(
          (loan) => loan.person.toLowerCase().contains(_query.toLowerCase()),
        )
        .toList();

    return _PageScroll(
      storageId: 'loans',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            onChanged: (value) => setState(() => _query = value.trim()),
            decoration: InputDecoration(
              hintText: _tr('பெயரைத் தேடுங்கள்', 'Search by person'),
              prefixIcon: const Icon(Icons.search_rounded),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: 'all',
                  label: Text(_tr('அனைத்தும்', 'All')),
                  icon: const Icon(Icons.grid_view_rounded),
                ),
                ButtonSegment(
                  value: 'given',
                  label: Text(_tr('கொடுத்தது', 'Lent')),
                  icon: const Icon(Icons.call_made_rounded),
                ),
                ButtonSegment(
                  value: 'taken',
                  label: Text(_tr('வாங்கியது', 'Borrowed')),
                  icon: const Icon(Icons.call_received_rounded),
                ),
                ButtonSegment(
                  value: 'interest_free',
                  label: Text(_tr('வட்டி இல்லாமல்', 'Interest-free')),
                  icon: const Icon(Icons.favorite_outline_rounded),
                ),
                ButtonSegment(
                  value: 'emi',
                  label: Text(_tr('EMI', 'EMI')),
                  icon: const Icon(Icons.event_repeat_rounded),
                ),
                ButtonSegment(
                  value: 'closed',
                  label: Text(_tr('மூடப்பட்டது', 'Closed')),
                  icon: const Icon(Icons.inventory_2_outlined),
                ),
                ButtonSegment(
                  value: 'collection',
                  label: Text(_tr('வசூல்', 'Collection')),
                  icon: const Icon(Icons.autorenew_rounded),
                ),
                ButtonSegment(
                  value: 'regular',
                  label: Text(_tr('சாதாரண', 'Regular')),
                  icon: const Icon(Icons.account_balance_wallet_outlined),
                ),
              ],
              selected: {_filter},
              onSelectionChanged: (value) =>
                  setState(() => _filter = value.first),
            ),
          ),
          const SizedBox(height: 20),
          if (_filter == 'interest_free' && shown.isNotEmpty) ...[
            _InterestFreeSummary(loans: shown, isTamil: widget.isTamil),
            const SizedBox(height: 16),
          ],
          if (_filter == 'emi') ...[
            if (emiShown.isEmpty)
              _PremiumEmptyState(
                title: widget.emiLoans.isEmpty
                    ? _tr('இன்னும் EMI கடன் இல்லை', 'No EMI loans yet')
                    : _tr('பொருத்தமான EMI கடன் இல்லை', 'No matching EMI loans'),
                subtitle: widget.emiLoans.isEmpty
                    ? _tr('புதிய EMI கடனைச் சேர்க்கவும்.',
                        'Add a new EMI loan to begin.')
                    : _tr('தேடலை மாற்றவும்.', 'Try changing the search.'),
                actionLabel: widget.emiLoans.isEmpty
                    ? _tr('புதிய EMI கடன்', 'New EMI loan')
                    : null,
                onAction: widget.emiLoans.isEmpty ? widget.onAddEmiLoan : null,
              )
            else
              for (final loan in emiShown)
                _EmiLoanCard(
                  loan: loan,
                  isTamil: widget.isTamil,
                  onPayment: () => widget.onEmiPayment(loan),
                  onSharePdf: () => widget.onEmiSharePdf(loan),
                  onDetails: () => widget.onEmiDetails(context, loan),
                  onClose: () => widget.onEmiClose(loan),
                  onDelete: () => widget.onEmiDelete(loan),
                ),
          ] else if (_filter == 'collection') ...[
            if (collectionShown.isEmpty)
              _PremiumEmptyState(
                title: widget.collectionLoans.isEmpty
                    ? _tr('இன்னும் வசூல் கடன் இல்லை', 'No collection loans yet')
                    : _tr('பொருத்தமான வசூல் கடன் இல்லை',
                        'No matching collection loans'),
                subtitle: widget.collectionLoans.isEmpty
                    ? _tr(
                        'வார/மாத வட்டி அல்லது வார/மாத EMI வசூலைத் தொடங்குங்கள்.',
                        'Start a weekly or monthly interest or EMI collection.',
                      )
                    : _tr('தேடலை மாற்றவும்.', 'Try changing the search.'),
                actionLabel: widget.collectionLoans.isEmpty
                    ? _tr('புதிய வசூல் கடன்', 'New collection loan')
                    : null,
                onAction: widget.collectionLoans.isEmpty
                    ? widget.onAddCollectionLoan
                    : null,
              )
            else
              for (final loan in collectionShown)
                _CollectionLoanCard(
                  loan: loan,
                  isTamil: widget.isTamil,
                  onPayment: () => widget.onCollectionPayment(loan),
                  onSharePdf: () => widget.onCollectionSharePdf(loan),
                  onDetails: () => widget.onCollectionDetails(context, loan),
                  onSettle: () => widget.onCollectionSettle(loan),
                  onDelete: () => widget.onCollectionDelete(loan),
                ),
          ] else if (shown.isEmpty)
            _PremiumEmptyState(
              title: widget.loans.isEmpty
                  ? _tr('இன்னும் கடன் இல்லை', 'No loans yet')
                  : _tr('பொருத்தமான கடன் இல்லை', 'No matching loans'),
              subtitle: widget.loans.isEmpty
                  ? _tr('புதிய கடனைச் சேர்க்கவும்.', 'Add a new loan to begin.')
                  : _tr('தேடல் அல்லது வடிகட்டியை மாற்றவும்.',
                      'Try changing the search or filter.'),
              actionLabel:
                  widget.loans.isEmpty ? _tr('புதிய கடன்', 'New loan') : null,
              onAction: widget.loans.isEmpty ? widget.onAddLoan : null,
            )
          else
            for (final loan in shown)
              _PremiumLoanCard(
                loan: loan,
                isTamil: widget.isTamil,
                showClose: !loan.isClosed && loan.canClose(),
                showDelete: loan.isClosed,
                onEdit: () => widget.onEditLoan(loan),
                onPayment: () => widget.onPayment(loan),
                onEditPhone: () => widget.onEditPhone(loan),
                onSharePdf: () => widget.onSharePdf(loan),
                onDetails: () => widget.onDetails(context, loan),
                onClose: () => widget.onClose(loan),
                onDelete: () => widget.onDelete(loan),
              ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}

class _PeoplePage extends StatelessWidget {
  const _PeoplePage({
    required this.loans,
    required this.emiLoans,
    required this.collectionLoans,
    required this.isTamil,
    required this.onEditLoan,
    required this.onPayment,
    required this.onEditPhone,
    required this.onSharePdf,
    required this.onDetails,
    required this.onEmiDetails,
    required this.onCollectionDetails,
  });

  final List<Loan> loans;
  final List<EmiLoan> emiLoans;
  final List<CollectionLoan> collectionLoans;
  final bool isTamil;
  final ValueChanged<Loan> onEditLoan;
  final ValueChanged<Loan> onPayment;
  final ValueChanged<Loan> onEditPhone;
  final ValueChanged<Loan> onSharePdf;
  final void Function(BuildContext, Loan) onDetails;
  final void Function(BuildContext, EmiLoan) onEmiDetails;
  final void Function(BuildContext, CollectionLoan) onCollectionDetails;

  String _tr(String ta, String en) => isTamil ? ta : en;

  List<MapEntry<String, T>> _sorted<T>(Map<String, T> grouped) =>
      grouped.entries.toList()
        ..sort((a, b) => a.key.toLowerCase().compareTo(b.key.toLowerCase()));

  List<Widget> _regularTiles(
    BuildContext context,
    Map<String, List<Loan>> grouped,
  ) {
    final people = _sorted(grouped);
    return [
      for (var i = 0; i < people.length; i++) ...[
        _PersonTile(
          name: people[i].key,
          loans: people[i].value,
          isTamil: isTamil,
          onTap: () {
            final personLoans = people[i].value;
            if (personLoans.length == 1) {
              // Most people have one account. Open it directly so
              // People -> loan details is a two-screen flow.
              onDetails(context, personLoans.single);
              return;
            }
            _showPersonDetails(
              context,
              people[i].key,
              personLoans,
              isTamil,
              onEditLoan,
              onPayment,
              onEditPhone,
              onSharePdf,
              onDetails,
            );
          },
        ),
        if (i < people.length - 1) const Divider(height: 1, indent: 72),
      ],
    ];
  }

  List<Widget> _emiTiles(
    BuildContext context,
    Map<String, List<EmiLoan>> grouped,
  ) {
    final people = _sorted(grouped);
    return [
      for (var i = 0; i < people.length; i++) ...[
        _CategoryPersonTile(
          name: people[i].key,
          color: const Color(0xFF3D7EFF),
          caption: _tr(
            '${people[i].value.length} EMI கடன்',
            '${people[i].value.length} EMI ${people[i].value.length == 1 ? 'loan' : 'loans'}',
          ),
          amount: _money(
            context,
            people[i].value.fold<double>(
                  0,
                  (sum, loan) => sum + loan.outstandingBalance,
                ),
          ),
          onTap: () {
            final personLoans = people[i].value;
            if (personLoans.length == 1) {
              onEmiDetails(context, personLoans.single);
              return;
            }
            _showPersonLoanPicker(
              context,
              title: people[i].key,
              isTamil: isTamil,
              options: [
                for (final loan in personLoans)
                  _PersonLoanOption(
                    title: _money(context, loan.outstandingBalance),
                    subtitle: _tr(
                      'மாத தவணை ${_money(context, loan.monthlyEmi)}',
                      'EMI ${_money(context, loan.monthlyEmi)} / month',
                    ),
                    onTap: () => onEmiDetails(context, loan),
                  ),
              ],
            );
          },
        ),
        if (i < people.length - 1) const Divider(height: 1, indent: 72),
      ],
    ];
  }

  List<Widget> _collectionTiles(
    BuildContext context,
    Map<String, List<CollectionLoan>> grouped,
    DateTime now,
  ) {
    final people = _sorted(grouped);
    return [
      for (var i = 0; i < people.length; i++) ...[
        _CategoryPersonTile(
          name: people[i].key,
          color: _warning,
          caption: _tr(
            '${people[i].value.length} வசூல் கடன்',
            '${people[i].value.length} collection ${people[i].value.length == 1 ? 'loan' : 'loans'}',
          ),
          amount: _money(
            context,
            people[i].value.fold<double>(
                  0,
                  (sum, loan) => sum + loan.settlementOutstanding(today: now),
                ),
          ),
          onTap: () {
            final personLoans = people[i].value;
            if (personLoans.length == 1) {
              onCollectionDetails(context, personLoans.single);
              return;
            }
            _showPersonLoanPicker(
              context,
              title: people[i].key,
              isTamil: isTamil,
              options: [
                for (final loan in personLoans)
                  _PersonLoanOption(
                    title: _money(
                      context,
                      loan.settlementOutstanding(today: now),
                    ),
                    subtitle: _collectionTypeText(loan, isTamil),
                    onTap: () => onCollectionDetails(context, loan),
                  ),
              ],
            );
          },
        ),
        if (i < people.length - 1) const Divider(height: 1, indent: 72),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final normal = <String, List<Loan>>{};
    final interestFree = <String, List<Loan>>{};
    for (final loan in loans) {
      final bucket = loan.rate > 0 ? normal : interestFree;
      bucket.putIfAbsent(loan.person, () => []).add(loan);
    }
    final emi = <String, List<EmiLoan>>{};
    for (final loan in emiLoans) {
      emi.putIfAbsent(loan.person, () => []).add(loan);
    }
    final collection = <String, List<CollectionLoan>>{};
    for (final loan in collectionLoans) {
      collection.putIfAbsent(loan.person, () => []).add(loan);
    }
    final peopleNames = <String>{
      ...normal.keys,
      ...interestFree.keys,
      ...emi.keys,
      ...collection.keys,
    };
    final hasPeople = peopleNames.isNotEmpty;

    return _PageScroll(
      storageId: 'people',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!hasPeople)
            _PremiumEmptyState(
              title: _tr('நபர்கள் இல்லை', 'No people yet'),
              subtitle: _tr(
                'கடன் சேர்க்கும்போது நபர்கள் தானாக இங்கே தோன்றுவார்கள்.',
                'People appear here automatically when you add loans.',
              ),
            )
          else ...[
            if (normal.isNotEmpty) ...[
              _PeopleSectionHeader(
                title: _tr('சாதாரண கடன்கள்', 'Normal loans'),
                icon: Icons.account_balance_wallet_rounded,
                color: _accent(context),
                count: normal.length,
              ),
              const SizedBox(height: 10),
              _SurfaceCard(
                padding: EdgeInsets.zero,
                child: Column(children: _regularTiles(context, normal)),
              ),
              const SizedBox(height: 22),
            ],
            if (emi.isNotEmpty) ...[
              _PeopleSectionHeader(
                title: _tr('EMI கடன்கள்', 'EMI loans'),
                icon: Icons.event_repeat_rounded,
                color: const Color(0xFF3D7EFF),
                count: emi.length,
              ),
              const SizedBox(height: 10),
              _SurfaceCard(
                padding: EdgeInsets.zero,
                child: Column(children: _emiTiles(context, emi)),
              ),
              const SizedBox(height: 22),
            ],
            if (interestFree.isNotEmpty) ...[
              _PeopleSectionHeader(
                title: _tr('வட்டி இல்லாத கடன்கள்', 'No-interest loans'),
                icon: Icons.favorite_rounded,
                color: _success,
                count: interestFree.length,
              ),
              const SizedBox(height: 10),
              _SurfaceCard(
                padding: EdgeInsets.zero,
                child: Column(children: _regularTiles(context, interestFree)),
              ),
              const SizedBox(height: 22),
            ],
            if (collection.isNotEmpty) ...[
              _PeopleSectionHeader(
                title: _tr('வசூல் கடன்கள்', 'Collection loans'),
                icon: Icons.autorenew_rounded,
                color: _warning,
                count: collection.length,
              ),
              const SizedBox(height: 10),
              _SurfaceCard(
                padding: EdgeInsets.zero,
                child: Column(
                    children: _collectionTiles(context, collection, now)),
              ),
              const SizedBox(height: 22),
            ],
          ],
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}

class _PeopleSectionHeader extends StatelessWidget {
  const _PeopleSectionHeader({
    required this.title,
    required this.icon,
    required this.color,
    required this.count,
  });

  final String title;
  final IconData icon;
  final Color color;
  final int count;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: .14),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: color.withValues(alpha: .12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
        ],
      );
}

class _CategoryPersonTile extends StatelessWidget {
  const _CategoryPersonTile({
    required this.name,
    required this.caption,
    required this.amount,
    required this.color,
    required this.onTap,
  });

  final String name;
  final String caption;
  final String amount;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: .12),
          child: Text(
            _initial(name),
            style: TextStyle(color: color, fontWeight: FontWeight.w800),
          ),
        ),
        title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(caption),
        trailing: Text(
          amount,
          style: TextStyle(color: color, fontWeight: FontWeight.w700),
        ),
        onTap: onTap,
      );
}

class _PersonLoanOption {
  const _PersonLoanOption({
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final VoidCallback onTap;
}

Future<void> _showPersonLoanPicker(
  BuildContext context, {
  required String title,
  required bool isTamil,
  required List<_PersonLoanOption> options,
}) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * .7,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            children: [
              Text(
                title,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(
                isTamil ? 'கணக்கைத் தேர்ந்தெடுக்கவும்' : 'Choose an account',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              const SizedBox(height: 10),
              for (final option in options)
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _softAccent(context),
                    child: Text(
                      _initial(title),
                      style: TextStyle(
                        color: _accent(context),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  title: Text(
                    option.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(option.subtitle),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    option.onTap();
                  },
                ),
            ],
          ),
        ),
      ),
    );

class _ReportsPage extends StatelessWidget {
  const _ReportsPage({
    required this.loans,
    required this.emiLoans,
    required this.collectionLoans,
    required this.savings,
    required this.isTamil,
    required this.onShareDuesReport,
  });

  final List<Loan> loans;
  final List<EmiLoan> emiLoans;
  final List<CollectionLoan> collectionLoans;
  final List<SavingsEntry> savings;
  final bool isTamil;
  final VoidCallback onShareDuesReport;

  String _tr(String ta, String en) => isTamil ? ta : en;

  @override
  Widget build(BuildContext context) {
    final report = ReportsSnapshot.build(
      loans: loans,
      emiLoans: emiLoans,
      collectionLoans: collectionLoans,
      savings: savings,
    );
    final dues = buildMoneyReport(
      loans: loans,
      emiLoans: emiLoans,
      collectionLoans: collectionLoans,
    );
    final monthly = report.monthlyActivity
        .map(
          (month) => _MonthReport(
            label: DateFormat('MMM', isTamil ? 'ta' : 'en').format(month.month),
            earned: month.earned,
            paid: month.paid,
          ),
        )
        .toList();
    final hasData = loans.isNotEmpty ||
        emiLoans.isNotEmpty ||
        collectionLoans.isNotEmpty ||
        savings.isNotEmpty;

    return _PageScroll(
      storageId: 'reports',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TopHeader(
            title: _tr('புள்ளிவிவரம்', 'Statistics'),
            subtitle: _tr('உங்கள் நிதி நிலையின் சுருக்கம்',
                'A clear view of your financial position'),
          ),
          const SizedBox(height: 22),
          if (!hasData)
            _PremiumEmptyState(
              title: _tr('அறிக்கை தரவு இல்லை', 'No report data yet'),
              subtitle: _tr(
                'கடன், EMI, கலெக்ஷன் மற்றும் சேமிப்பு பதிவுகள் சேர்ந்ததும் அறிக்கைகள் தோன்றும்.',
                'Reports appear when loans, EMIs, collections or savings are recorded.',
              ),
            )
          else ...[
            _MonthlyChartCard(months: monthly, isTamil: isTamil),
            const SizedBox(height: 18),
            _AccountMixCard(report: report, isTamil: isTamil),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 680;
                final allocation = _AllocationCard(
                  lent: report.lent,
                  borrowed: report.borrowed,
                  isTamil: isTamil,
                );
                final interest = _InterestOverviewCard(
                  report: report,
                  isTamil: isTamil,
                );
                return wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: allocation),
                          const SizedBox(width: 16),
                          Expanded(child: interest),
                        ],
                      )
                    : Column(
                        children: [
                          allocation,
                          const SizedBox(height: 16),
                          interest,
                        ],
                      );
              },
            ),
            const SizedBox(height: 18),
            _AdvancedAnalyticsCard(report: report, isTamil: isTamil),
            const SizedBox(height: 18),
            _DuesReportCard(
              data: dues,
              isTamil: isTamil,
              onShare: onShareDuesReport,
            ),
          ],
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}

class _AdvancedAnalyticsCard extends StatelessWidget {
  const _AdvancedAnalyticsCard({
    required this.report,
    required this.isTamil,
  });

  final ReportsSnapshot report;
  final bool isTamil;

  String _tr(String ta, String en) => isTamil ? ta : en;

  @override
  Widget build(BuildContext context) {
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _SettingsIcon(icon: Icons.insights_rounded),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _tr('மேம்பட்ட நிதி பகுப்பாய்வு', 'Advanced analytics'),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    Text(
                      _tr('கடன், EMI, கலெக்ஷன் மற்றும் சேமிப்பு தரவு',
                          'Loans, EMIs, collections and savings data'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _AnalyticsMetric(
                label: _tr('வட்டி வசூல் விகிதம்', 'Interest collection'),
                value: '${report.interestCollectionRate.toStringAsFixed(1)}%',
                color: _accent(context),
              ),
              _AnalyticsMetric(
                label: _tr('முதல்தொகை மீட்பு', 'Principal recovery'),
                value: '${report.principalRecoveryRate.toStringAsFixed(1)}%',
                color: _success,
              ),
              _AnalyticsMetric(
                label: _tr('நிலுவை கணக்குகள்', 'Overdue accounts'),
                value: '${report.overdueAccounts}',
                color: const Color(0xFFEF5350),
              ),
              _AnalyticsMetric(
                label: _tr('மொத்த exposure', 'Total exposure'),
                value: _money(context, report.totalExposure),
                color: _warning,
              ),
              _AnalyticsMetric(
                label: _tr('சேமிப்பு தளம்', 'Savings base'),
                value: _money(context, report.savingsTotal),
                color: const Color(0xFF00897B),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            _tr('வட்டி நிலுவை காலப் பகுப்பு', 'Interest overdue aging'),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          _AgingRow(
              label: '1–30 ${_tr('நாட்கள்', 'days')}', value: report.age30),
          _AgingRow(
              label: '31–60 ${_tr('நாட்கள்', 'days')}', value: report.age60),
          _AgingRow(
              label: '60+ ${_tr('நாட்கள்', 'days')}', value: report.age90),
          if (report.topPeople.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text(
              _tr('அதிக நிலுவை உள்ள நபர்கள்', 'Top outstanding people'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            for (var index = 0;
                index < math.min(5, report.topPeople.length);
                index++)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  radius: 17,
                  backgroundColor: _softAccent(context),
                  child: Text('${index + 1}',
                      style: TextStyle(
                          color: _accent(context),
                          fontWeight: FontWeight.w800)),
                ),
                title: Text(report.topPeople[index].person),
                trailing: Text(
                  _money(context, report.topPeople[index].amount),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
          ],
        ],
      ),
    );
  }
}

class _DuesReportCard extends StatelessWidget {
  const _DuesReportCard({
    required this.data,
    required this.isTamil,
    required this.onShare,
  });

  final MoneyReportData data;
  final bool isTamil;
  final VoidCallback onShare;

  String _tr(String ta, String en) => isTamil ? ta : en;

  @override
  Widget build(BuildContext context) {
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _SettingsIcon(icon: Icons.receipt_long_rounded),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _tr('கடன் நிலுவை அறிக்கை', 'Dues report'),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    Text(
                      _tr(
                        'நபர் வாரியாக தொகை, வட்டி மற்றும் நிலுவை',
                        'Person-wise amount, interest and pending balance',
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                tooltip: _tr('PDF பங்கிடு', 'Share PDF'),
                onPressed: onShare,
                icon: const Icon(Icons.ios_share_rounded),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (data.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                _tr(
                  'நிலுவை கடன் பதிவுகள் இல்லை.',
                  'No pending loan records.',
                ),
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            )
          else ...[
            _DuesSection(
              title: _tr('வசூலிக்க வேண்டியவை', 'Money to collect'),
              rows: data.given,
              total: data.givenPending,
              color: _success,
              isTamil: isTamil,
            ),
            if (data.given.isNotEmpty && data.taken.isNotEmpty)
              const SizedBox(height: 16),
            _DuesSection(
              title: _tr('செலுத்த வேண்டியவை', 'Money to pay'),
              rows: data.taken,
              total: data.takenPending,
              color: const Color(0xFFEF5350),
              isTamil: isTamil,
            ),
          ],
        ],
      ),
    );
  }
}

class _DuesSection extends StatelessWidget {
  const _DuesSection({
    required this.title,
    required this.rows,
    required this.total,
    required this.color,
    required this.isTamil,
  });

  final String title;
  final List<MoneyReportRow> rows;
  final double total;
  final Color color;
  final bool isTamil;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              _money(context, total),
              style: TextStyle(
                color: color,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        for (final row in rows) _DuesRow(row: row, isTamil: isTamil),
      ],
    );
  }
}

class _DuesRow extends StatelessWidget {
  const _DuesRow({required this.row, required this.isTamil});

  final MoneyReportRow row;
  final bool isTamil;

  String _tr(String ta, String en) => isTamil ? ta : en;

  String get _typeLabel => switch (row.kind) {
        MoneyReportKind.loan => _tr('கடன்', 'Loan'),
        MoneyReportKind.emi => 'EMI',
        MoneyReportKind.collection => _tr('வசூல்', 'Collection'),
      };

  @override
  Widget build(BuildContext context) {
    final accent = _accent(context);
    final meta = [
      if (row.phone.trim().isNotEmpty) row.phone.trim(),
      _typeLabel,
    ].join(' • ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: _softAccent(context),
            child: Text(
              _initial(row.person),
              style: TextStyle(
                color: accent,
                fontSize: 13,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.person,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 14,
                  runSpacing: 2,
                  children: [
                    _DuesMetric(
                      label: _tr('தொகை', 'Amount'),
                      value: _money(context, row.principal),
                    ),
                    _DuesMetric(
                      label: _tr('வட்டி', 'Interest'),
                      value: _money(context, row.interest),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _money(context, row.pending),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              Text(
                _tr('நிலுவை', 'Pending'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DuesMetric extends StatelessWidget {
  const _DuesMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => RichText(
        text: TextSpan(
          style: Theme.of(context).textTheme.bodySmall,
          children: [
            TextSpan(text: '$label '),
            TextSpan(
              text: value,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ],
        ),
      );
}

class _AnalyticsMetric extends StatelessWidget {
  const _AnalyticsMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$label, $value',
        child: Container(
          width: 145,
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: color.withValues(alpha: .08),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.labelSmall),
              const SizedBox(height: 5),
              FittedBox(
                child: Text(value,
                    style: TextStyle(
                      color: color,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    )),
              ),
            ],
          ),
        ),
      );
}

class _AgingRow extends StatelessWidget {
  const _AgingRow({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    final amount = _money(context, value);
    return Semantics(
      label: '$label, $amount',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(child: Text(label)),
            Text(amount, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}

class _ProfilePage extends StatefulWidget {
  const _ProfilePage({
    required this.loans,
    required this.isTamil,
    required this.darkMode,
    required this.accentKey,
    required this.profileName,
    required this.profilePhone,
    required this.profileImageBase64,
    required this.onLanguageChanged,
    required this.onThemeChanged,
    required this.onAccentChanged,
    required this.onProfileSaved,
    required this.onProfileImageChanged,
    required this.appLockEnabled,
    required this.biometricEnabled,
    required this.biometricAvailable,
    required this.notificationsEnabled,
    required this.onConfigureSecurity,
    required this.onNotificationsChanged,
    required this.onBackup,
  });

  final List<Loan> loans;
  final bool isTamil;
  final bool darkMode;
  final String accentKey;
  final String profileName;
  final String profilePhone;
  final String? profileImageBase64;
  final ValueChanged<String> onLanguageChanged;
  final ValueChanged<bool> onThemeChanged;
  final ValueChanged<String> onAccentChanged;
  final Future<void> Function(String name, String phone) onProfileSaved;
  final Future<void> Function(String? encodedImage) onProfileImageChanged;
  final bool appLockEnabled;
  final bool biometricEnabled;
  final bool biometricAvailable;
  final bool notificationsEnabled;
  final VoidCallback onConfigureSecurity;
  final ValueChanged<bool> onNotificationsChanged;
  final VoidCallback onBackup;

  @override
  State<_ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<_ProfilePage>
    with AutomaticKeepAliveClientMixin<_ProfilePage> {
  late final TextEditingController _name;
  late final TextEditingController _phone;

  String _tr(String ta, String en) => widget.isTamil ? ta : en;

  Future<void> _pickProfileImage() async {
    try {
      final image = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 720,
        maxHeight: 720,
        imageQuality: 78,
      );
      if (image == null) return;
      final bytes = await image.readAsBytes();
      if (bytes.length > 900000) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(_tr(
              'படம் மிகவும் பெரியது. சிறிய படத்தைத் தேர்வு செய்யவும்.',
              'The photo is too large. Choose a smaller image.',
            )),
          ));
        }
        return;
      }
      await widget.onProfileImageChanged(base64Encode(bytes));
    } catch (error) {
      debugPrint('Could not select profile image: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(_tr(
            'படத்தைத் தேர்வு செய்ய முடியவில்லை.',
            'Could not select the photo.',
          )),
        ));
      }
    }
  }

  Future<void> _openContact(Uri uri) async {
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_tr('திறக்க முடியவில்லை.', 'Could not open.'))),
      );
    }
  }

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.profileName);
    _phone = TextEditingController(text: widget.profilePhone);
  }

  @override
  void didUpdateWidget(covariant _ProfilePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.profileName != widget.profileName) {
      _name.text = widget.profileName;
    }
    if (oldWidget.profilePhone != widget.profilePhone) {
      _phone.text = widget.profilePhone;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return _PageScroll(
      storageId: 'profile',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TopHeader(
            title: _tr('சுயவிவரம்', 'Profile'),
            subtitle:
                _tr('கணக்கு மற்றும் விருப்பங்கள்', 'Account and preferences'),
          ),
          const SizedBox(height: 22),
          _ProfileHero(
            name: widget.profileName,
            phone: widget.profilePhone,
            profileImageBase64: widget.profileImageBase64,
            loanCount: widget.loans.length,
            isTamil: widget.isTamil,
            onPhotoTap: _pickProfileImage,
          ),
          const SizedBox(height: 18),
          _SettingsSection(
            title: _tr('தனிப்பட்ட விவரங்கள்', 'Personal details'),
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: _ProfileAvatar(
                    name: widget.profileName,
                    encodedImage: widget.profileImageBase64,
                    radius: 25,
                  ),
                  title: Text(_tr('சுயவிவரப் படம்', 'Profile photo')),
                  subtitle: Text(_tr(
                    'சாதனத்திலிருந்து ஒரு படத்தைத் தேர்வு செய்யவும்',
                    'Choose a photo from this device',
                  )),
                  trailing: const Icon(Icons.add_a_photo_outlined),
                  onTap: _pickProfileImage,
                ),
                if (widget.profileImageBase64 != null) ...[
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () => widget.onProfileImageChanged(null),
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: Text(_tr('படத்தை நீக்கு', 'Remove photo')),
                    ),
                  ),
                  const Divider(),
                ],
                TextField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: _tr('உங்கள் பெயர்', 'Your name'),
                    prefixIcon: const Icon(Icons.person_outline_rounded),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: _tr('தொலைபேசி எண்', 'Phone number'),
                    prefixIcon: const Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () =>
                        widget.onProfileSaved(_name.text, _phone.text),
                    icon: const Icon(Icons.check_rounded),
                    label: Text(_tr('சுயவிவரத்தைச் சேமி', 'Save profile')),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SettingsSection(
            title: _tr('விருப்பங்கள்', 'Preferences'),
            child: Column(
              children: [
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  secondary:
                      const _SettingsIcon(icon: Icons.dark_mode_outlined),
                  title: Text(_tr('இருண்ட தோற்றம்', 'Dark theme')),
                  subtitle: Text(_tr('இரவு நேரத்தில் கண்களுக்கு எளிது',
                      'Comfortable viewing at night')),
                  value: widget.darkMode,
                  onChanged: widget.onThemeChanged,
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const _SettingsIcon(icon: Icons.language_rounded),
                  title: Text(_tr('மொழி', 'Language')),
                  subtitle: Text(widget.isTamil ? 'தமிழ்' : 'English'),
                  trailing: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: widget.isTamil ? 'ta' : 'en',
                      items: const [
                        DropdownMenuItem(value: 'ta', child: Text('தமிழ்')),
                        DropdownMenuItem(value: 'en', child: Text('English')),
                      ],
                      onChanged: (value) {
                        if (value != null) widget.onLanguageChanged(value);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SettingsSection(
            title: _tr('தரவு மற்றும் பாதுகாப்பு', 'Data and security'),
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading:
                      const _SettingsIcon(icon: Icons.lock_outline_rounded),
                  title: Text(_tr(
                      'PIN & Biometric app lock', 'PIN & biometric app lock')),
                  subtitle: Text(widget.appLockEnabled
                      ? (widget.biometricEnabled
                          ? _tr(
                              'PIN மற்றும் biometric பாதுகாப்பு இயக்கப்பட்டுள்ளது',
                              'PIN and biometric protection are enabled')
                          : _tr('PIN பாதுகாப்பு இயக்கப்பட்டுள்ளது',
                              'PIN protection is enabled'))
                      : widget.biometricAvailable
                          ? _tr('App lock அமைக்கப்படவில்லை • Biometric தயார்',
                              'App lock is not configured • Biometrics ready')
                          : _tr(
                              'App lock அமைக்கப்படவில்லை • PIN பயன்படுத்தலாம்',
                              'App lock is not configured • PIN is available')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: widget.onConfigureSecurity,
                ),
                const Divider(),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  secondary: const _SettingsIcon(
                    icon: Icons.notifications_active_outlined,
                  ),
                  title: Text(_tr('தவணை reminders', 'Payment reminders')),
                  subtitle: Text(_tr(
                    'Due date-க்கு ஒரு நாள் முன்பும் அன்றும் அறிவிப்பு',
                    'Notify one day before and on the due date',
                  )),
                  value: widget.notificationsEnabled,
                  onChanged: widget.onNotificationsChanged,
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const _SettingsIcon(icon: Icons.backup_outlined),
                  title:
                      Text(_tr('காப்புப் பிரதி / மீட்டமை', 'Backup / restore')),
                  subtitle: Text(_tr('JSON காப்புப் பிரதியை நிர்வகிக்கவும்',
                      'Manage your JSON backup')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: widget.onBackup,
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const _SettingsIcon(
                    icon: Icons.phonelink_lock_outlined,
                  ),
                  title: Text(_tr('Encrypted on-device storage',
                      'Encrypted on-device storage')),
                  subtitle: Text(_tr(
                    'கடன் தரவு Android Keystore மூலம் encrypt செய்யப்படுகிறது.',
                    'Loan data is encrypted using Android Keystore.',
                  )),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _SettingsSection(
            title: _tr('செயலி பற்றி', 'About the app'),
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const _SettingsIcon(
                    icon: Icons.account_balance_wallet_rounded,
                  ),
                  title: const Text('LoanTrack'),
                  subtitle: FutureBuilder<String>(
                    future: _readAppVersion(),
                    builder: (context, snapshot) {
                      final version = snapshot.data;
                      final suffix = version == null || version.isEmpty
                          ? ''
                          : ' • ${_tr('பதிப்பு', 'Version')} $version';
                      return Text(
                        '${_tr('தனிப்பட்ட கடன் மற்றும் வட்டி கண்காணிப்பு', 'Private loan and interest tracker')}$suffix',
                      );
                    },
                  ),
                ),
                if (_supportPhone.isNotEmpty || _supportEmail.isNotEmpty) ...[
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const _SettingsIcon(
                      icon: Icons.design_services_outlined,
                    ),
                    title: Text(_tr(
                      'செயலி அல்லது இணையதளம் வேண்டுமா?',
                      'Need an app or website?',
                    )),
                    subtitle:
                        _supportName.isEmpty ? null : const Text(_supportName),
                  ),
                  if (_supportPhone.isNotEmpty)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.phone_outlined),
                      title: const Text(_supportPhone),
                      subtitle: Text(_tr('அழைக்க தட்டவும்', 'Tap to call')),
                      onTap: () => _openContact(Uri(
                        scheme: 'tel',
                        path: _supportPhone.replaceAll(' ', ''),
                      )),
                    ),
                  if (_supportEmail.isNotEmpty)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.email_outlined),
                      title: const Text(_supportEmail),
                      subtitle: Text(_tr('மின்னஞ்சல் அனுப்ப தட்டவும்',
                          'Tap to send an email')),
                      onTap: () => _openContact(Uri(
                        scheme: 'mailto',
                        path: _supportEmail,
                      )),
                    ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}

class _PremiumNavigationBar extends StatelessWidget {
  const _PremiumNavigationBar({
    required this.selectedDestination,
    required this.isTamil,
    required this.onChanged,
  });

  final _PremiumDestination selectedDestination;
  final bool isTamil;
  final ValueChanged<_PremiumDestination> onChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < _compactNavBreakpoint;
        final horizontalInset = compact ? 8.0 : 14.0;
        final bottomInset = compact ? 6.0 : 10.0;
        final barHeight = compact ? _compactNavBarHeight : _navBarHeight;
        final dark = Theme.of(context).brightness == Brightness.dark;
        final surface = Theme.of(context).colorScheme.surface;
        return SafeArea(
          top: false,
          minimum: EdgeInsets.fromLTRB(
            horizontalInset,
            0,
            horizontalInset,
            bottomInset,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(_navBarRadius),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                height: barHeight,
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 4 : 7,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: surface.withValues(alpha: dark ? 0.66 : 0.74),
                  borderRadius: BorderRadius.circular(_navBarRadius),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: dark ? 0.10 : 0.55),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _accent(context)
                          .withValues(alpha: dark ? 0.26 : 0.18),
                      blurRadius: 30,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    for (final destination in _PremiumDestination.values)
                      Expanded(
                        child: _PremiumNavItem(
                          destination: destination,
                          label: destination.label(isTamil),
                          selected: destination == selectedDestination,
                          compact: compact,
                          onTap: () => onChanged(destination),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _PremiumNavItem extends StatelessWidget {
  const _PremiumNavItem({
    required this.destination,
    required this.label,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final _PremiumDestination destination;
  final String label;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final accent = dark ? _lightAccent(context) : _accent(context);
    final inactive = theme.colorScheme.onSurfaceVariant;
    final isPeople = destination == _PremiumDestination.people;
    final bubbleSize =
        compact ? (isPeople ? 34.0 : 28.0) : (isPeople ? 40.0 : 30.0);
    final iconSize = compact ? 19.0 : 22.0;
    final labelStyle =
        (theme.textTheme.labelSmall ?? const TextStyle(fontSize: 11)).copyWith(
      color: selected ? accent : inactive,
      fontSize: compact ? 9 : 10.5,
      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
    );
    final textScaler = MediaQuery.textScalerOf(context).clamp(
      minScaleFactor: 0.9,
      maxScaleFactor: 1.2,
    );
    final iconColor = selected ? (isPeople ? Colors.white : accent) : inactive;
    BoxDecoration? bubbleDecoration;
    if (selected && isPeople) {
      bubbleDecoration = BoxDecoration(
        gradient:
            LinearGradient(colors: [_accent(context), _deepAccent(context)]),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: _accent(context).withValues(alpha: .33),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      );
    } else if (selected) {
      bubbleDecoration = BoxDecoration(
        color: accent.withValues(alpha: dark ? .22 : .14),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: .40),
            blurRadius: 16,
            spreadRadius: 1,
          ),
        ],
      );
    }

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding:
              EdgeInsets.symmetric(horizontal: compact ? 1 : 3, vertical: 2),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSlide(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutBack,
                offset: selected ? const Offset(0, -0.08) : Offset.zero,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 320),
                  curve: Curves.easeOutCubic,
                  width: bubbleSize,
                  height: bubbleSize,
                  decoration: bubbleDecoration,
                  alignment: Alignment.center,
                  child: Icon(
                    selected ? destination.filledIcon : destination.outlineIcon,
                    color: iconColor,
                    size: isPeople ? iconSize + 1 : iconSize,
                  ),
                ),
              ),
              SizedBox(height: compact ? 2 : 3),
              SizedBox(
                height: compact ? 12 : 14,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    textScaler: textScaler,
                    style: labelStyle,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              AnimatedScale(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutBack,
                scale: selected ? 1 : 0,
                child: Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: accent.withValues(alpha: .65),
                        blurRadius: 8,
                        spreadRadius: 0.5,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PremiumRail extends StatelessWidget {
  const _PremiumRail({
    required this.selectedDestination,
    required this.isTamil,
    required this.onChanged,
  });

  final _PremiumDestination selectedDestination;
  final bool isTamil;
  final ValueChanged<_PremiumDestination> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final accent = dark ? _lightAccent(context) : _accent(context);
    final inactive = theme.colorScheme.onSurfaceVariant;
    final surface = theme.colorScheme.surface;
    final destinations = _PremiumDestination.values;
    return LayoutBuilder(
      builder: (context, constraints) {
        final compactHeight = constraints.maxHeight < 640;
        final shortHeight = constraints.maxHeight < 520;
        return Container(
          decoration: BoxDecoration(
            color: surface,
            border: Border(right: BorderSide(color: theme.dividerColor)),
          ),
          child: NavigationRail(
            selectedIndex: destinations.indexOf(selectedDestination),
            onDestinationSelected: (index) => onChanged(destinations[index]),
            labelType: shortHeight
                ? NavigationRailLabelType.none
                : compactHeight
                    ? NavigationRailLabelType.selected
                    : NavigationRailLabelType.all,
            groupAlignment: shortHeight ? 0 : (compactHeight ? -0.82 : -0.9),
            minWidth: shortHeight ? 64 : (compactHeight ? 72 : 88),
            backgroundColor: surface,
            indicatorColor: _softAccent(context),
            selectedIconTheme: IconThemeData(color: accent, size: 23),
            unselectedIconTheme: IconThemeData(color: inactive, size: 23),
            selectedLabelTextStyle: TextStyle(
              color: accent,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
            unselectedLabelTextStyle: TextStyle(
              color: inactive,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
            leading: shortHeight
                ? null
                : Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: _accent(context),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: Icon(
                        Icons.account_balance_wallet_rounded,
                        color: appAccentOnColor(_accent(context)),
                      ),
                    ),
                  ),
            destinations: [
              for (final destination in destinations)
                NavigationRailDestination(
                  icon: Icon(destination.outlineIcon),
                  selectedIcon: Icon(destination.filledIcon),
                  label: Text(destination.label(isTamil)),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _PageScroll extends StatelessWidget {
  const _PageScroll({required this.storageId, required this.child});

  final String storageId;
  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: ListView(
            key: PageStorageKey<String>('premium-page-$storageId'),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 24),
            children: [child],
          ),
        ),
      );
}

class _TopHeader extends StatelessWidget {
  const _TopHeader({
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -.35,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      );
}

class _NotificationButton extends StatelessWidget {
  const _NotificationButton({
    required this.snapshot,
    required this.isTamil,
  });

  final DashboardSnapshot snapshot;
  final bool isTamil;

  @override
  Widget build(BuildContext context) {
    final count = snapshot.overdueAccountCount +
        snapshot.dueTodayCount +
        snapshot.upcomingCount;
    return Badge(
      isLabelVisible: count > 0,
      label: Text('$count'),
      child: IconButton.filledTonal(
        tooltip: isTamil ? 'அறிவிப்புகள்' : 'Notifications',
        onPressed: () =>
            _showDashboardNotifications(context, snapshot, isTamil),
        icon: const Icon(Icons.notifications_none_rounded),
      ),
    );
  }
}

class _EmiDashboardCard extends StatelessWidget {
  const _EmiDashboardCard({
    required this.emiLoans,
    required this.isTamil,
  });

  final List<EmiLoan> emiLoans;
  final bool isTamil;

  String _tr(String ta, String en) => isTamil ? ta : en;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final active = emiLoans.where((loan) => !loan.isClosed).toList();
    final totalEmi =
        active.fold<double>(0, (sum, loan) => sum + loan.monthlyEmi);
    final collected =
        emiLoans.fold<double>(0, (sum, loan) => sum + loan.totalPaid);
    final outstandingPrincipal = active.fold<double>(
      0,
      (sum, loan) => sum + loan.outstandingPrincipal,
    );
    final interestEarned =
        emiLoans.fold<double>(0, (sum, loan) => sum + loan.interestPaid);
    final upcoming = active.fold<double>(
      0,
      (sum, loan) => sum + loan.upcomingDue(today: now),
    );
    final overdue = active.fold<double>(
      0,
      (sum, loan) => sum + loan.overdueAmount(today: now),
    );

    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _SettingsIcon(icon: Icons.event_repeat_rounded),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _tr('EMI கணக்கு சுருக்கம்', 'EMI summary'),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    Text(
                      _tr(
                        '${active.length} செயலில் உள்ள EMI கடன்கள்',
                        '${active.length} active EMI loans',
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (overdue > .009)
                _StatusPill(
                  text: _tr('தாமதம்', 'Overdue'),
                  color: const Color(0xFFEF5350),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _AnalyticsMetric(
                label: _tr('மொத்த மாத EMI', 'Total monthly EMI'),
                value: _money(context, totalEmi),
                color: _accent(context),
              ),
              _AnalyticsMetric(
                label: _tr('வசூலான தொகை', 'Collected amount'),
                value: _money(context, collected),
                color: _success,
              ),
              _AnalyticsMetric(
                label: _tr('முதல்தொகை நிலுவை', 'Outstanding principal'),
                value: _money(context, outstandingPrincipal),
                color: _warning,
              ),
              _AnalyticsMetric(
                label: _tr('வட்டி வருமானம்', 'Interest earned'),
                value: _money(context, interestEarned),
                color: _accent(context),
              ),
              _AnalyticsMetric(
                label: _tr('அடுத்த 30 நாள் தவணை', 'Upcoming dues (30d)'),
                value: _money(context, upcoming),
                color: upcoming > .009 ? _warning : _success,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BalanceHero extends StatelessWidget {
  const _BalanceHero({
    required this.netWorth,
    required this.totalReceivable,
    required this.totalPayable,
    required this.savingsTotal,
    required this.loanPosition,
    required this.isTamil,
  });

  final double netWorth;
  final double totalReceivable;
  final double totalPayable;
  final double savingsTotal;
  final double loanPosition;
  final bool isTamil;

  String _tr(String ta, String en) => isTamil ? ta : en;

  @override
  Widget build(BuildContext context) {
    final amountsVisible = AmountPrivacyScope.isVisible(context);
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _accent(context),
            _deepAccent(context),
            _darkAccent(context)
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: _accent(context).withValues(alpha: .3),
            blurRadius: 32,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -35,
            top: -55,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: .07),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _tr('நிகர சொத்து', 'Net worth'),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: .75),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: amountsVisible
                        ? _tr('தொகைகளை மறை', 'Hide amounts')
                        : _tr('தொகைகளைக் காட்டு', 'Show amounts'),
                    onPressed: () => AmountPrivacyScope.toggle(context),
                    icon: Icon(
                      amountsVisible
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: Colors.white.withValues(alpha: .9),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 7),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  _money(context, netWorth),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -.8,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 24,
                runSpacing: 14,
                children: [
                  _HeroStat(
                    label: _tr('பெற வேண்டியது', 'To receive'),
                    value: _money(context, totalReceivable),
                  ),
                  _HeroStat(
                    label: _tr('செலுத்த வேண்டியது', 'To pay'),
                    value: _money(context, totalPayable),
                  ),
                  _HeroStat(
                    label: _tr('சேமிப்பு நிலுவை', 'Savings balance'),
                    value: _money(context, savingsTotal),
                  ),
                  _HeroStat(
                    label: _tr('கடன் நிலை', 'Loan position'),
                    value: _money(context, loanPosition),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$label, $value',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: .66),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
}

class _QuickActions extends StatelessWidget {
  const _QuickActions({
    required this.isTamil,
    required this.hasLoans,
    required this.onAdd,
    required this.onAddEmi,
    required this.onAddCollection,
    required this.onPayment,
    required this.onCalculator,
    required this.onBackup,
  });

  final bool isTamil;
  final bool hasLoans;
  final VoidCallback onAdd;
  final VoidCallback onAddEmi;
  final VoidCallback onAddCollection;
  final VoidCallback onPayment;
  final VoidCallback onCalculator;
  final VoidCallback onBackup;

  @override
  Widget build(BuildContext context) {
    final actions = [
      (Icons.add_rounded, isTamil ? 'கடன் சேர்' : 'Add loan', onAdd),
      (
        Icons.payments_outlined,
        isTamil ? 'செலுத்தல்' : 'Payment',
        hasLoans ? onPayment : onAdd,
      ),
      (
        Icons.event_repeat_rounded,
        isTamil ? 'EMI சேர்' : 'Add EMI',
        onAddEmi,
      ),
      (
        Icons.autorenew_rounded,
        isTamil ? 'வசூல் சேர்' : 'Add collection',
        onAddCollection,
      ),
      (
        Icons.calculate_outlined,
        isTamil ? 'கணக்கீடு' : 'Calculator',
        onCalculator,
      ),
      (Icons.cloud_download_outlined, isTamil ? 'காப்பு' : 'Backup', onBackup),
    ];
    return _SurfaceCard(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 520 ? 6 : 3;
          final width = (constraints.maxWidth - 16) / columns;
          return Wrap(
            children: [
              for (final action in actions)
                SizedBox(
                  width: width,
                  child: _QuickAction(
                    icon: action.$1,
                    label: action.$2,
                    onTap: action.$3,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 4),
              child: Column(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: _softAccent(context),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: Icon(icon, color: _accent(context), size: 20),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    label,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _ResponsiveSummaryGrid extends StatelessWidget {
  const _ResponsiveSummaryGrid({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 900 ? 4 : 2;
          final width = (constraints.maxWidth - (columns - 1) * 12) / columns;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final child in children)
                SizedBox(width: width, child: child),
            ],
          );
        },
      );
}

class _LoanCategoryCard extends StatelessWidget {
  const _LoanCategoryCard({
    required this.title,
    required this.value,
    required this.caption,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String value;
  final String caption;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: '$title, $value, $caption',
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Ink(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    color.withValues(alpha: .16),
                    color.withValues(alpha: .04),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: color.withValues(alpha: .22)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: .16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(icon, color: color, size: 22),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: color.withValues(alpha: .8),
                      ),
                    ],
                  ),
                  const SizedBox(height: 13),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                        color: color,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    caption,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$label, $value',
        child: _SurfaceCard(
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 4),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        value,
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}

class _InterestFreeSummary extends StatelessWidget {
  const _InterestFreeSummary({required this.loans, required this.isTamil});

  final List<Loan> loans;
  final bool isTamil;

  @override
  Widget build(BuildContext context) {
    final original = loans.fold<double>(0, (sum, loan) => sum + loan.principal);
    final outstanding =
        loans.fold<double>(0, (sum, loan) => sum + loan.outstanding);
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F9D84), Color(0xFF087A69)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2616A085),
            blurRadius: 20,
            offset: Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.favorite_rounded, color: Colors.white),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  isTamil ? 'வட்டி இல்லா கடன்கள்' : 'Interest-free loans',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '${loans.length}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _HeroStat(
                  label: isTamil ? 'மொத்தம் கொடுத்தது' : 'Total lent',
                  value: _money(context, original),
                ),
              ),
              Expanded(
                child: _HeroStat(
                  label: isTamil ? 'திரும்ப வரவேண்டியது' : 'Outstanding',
                  value: _money(context, outstanding),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmiLoanCard extends StatelessWidget {
  const _EmiLoanCard({
    required this.loan,
    required this.isTamil,
    required this.onPayment,
    required this.onSharePdf,
    required this.onDetails,
    required this.onClose,
    required this.onDelete,
  });

  final EmiLoan loan;
  final bool isTamil;
  final VoidCallback onPayment;
  final VoidCallback onSharePdf;
  final VoidCallback onDetails;
  final VoidCallback onClose;
  final VoidCallback onDelete;

  String _tr(String ta, String en) => isTamil ? ta : en;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final overdue = loan.overdueAmount(today: now);
    final next = loan.nextUnpaidInstallment;
    final settled = loan.isSettled;
    final accent = loan.isClosed
        ? Theme.of(context).colorScheme.outline
        : settled
            ? _success
            : overdue > .009
                ? const Color(0xFFEF5350)
                : _accent(context);
    final progress = loan.totalRepayment <= .009
        ? 0.0
        : (loan.totalPaid / loan.totalRepayment).clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 23,
                  backgroundColor: accent.withValues(alpha: .11),
                  child: Text(
                    _initial(loan.person),
                    style:
                        TextStyle(color: accent, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: onDetails,
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            loan.person,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${_tr(loan.direction == 'given' ? 'கொடுத்தது' : 'வாங்கியது', loan.direction == 'given' ? 'Lent' : 'Borrowed')}  •  ${loan.tenureMonths} ${_tr('மாதம்', 'months')}  •  ${loan.rate}%',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (loan.phone.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          loan.phone,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: accent,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ],
                    ],
                  ),
                ),
                _StatusPill(
                  text: loan.isClosed
                      ? _tr('மூடப்பட்டது', 'Closed')
                      : settled
                          ? _tr('முடிந்தது', 'Settled')
                          : overdue > .009
                              ? _tr('தாமதம்', 'Overdue')
                              : _tr('செயலில்', 'Active'),
                  color: accent,
                ),
                PopupMenuButton<String>(
                  tooltip: _tr('மேலும்', 'More'),
                  onSelected: (value) {
                    if (value == 'pdf') onSharePdf();
                    if (value == 'close') onClose();
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'pdf',
                      child: Row(
                        children: [
                          const Icon(Icons.picture_as_pdf_outlined),
                          const SizedBox(width: 9),
                          Flexible(
                            child: Text(_tr(
                                'PDF அறிக்கை பகிர்', 'Share PDF statement')),
                          ),
                        ],
                      ),
                    ),
                    if (!loan.isClosed && loan.canClose())
                      PopupMenuItem(
                        value: 'close',
                        child: Row(
                          children: [
                            const Icon(Icons.task_alt_rounded),
                            const SizedBox(width: 9),
                            Flexible(
                              child:
                                  Text(_tr('EMI கடனை மூடு', 'Close EMI loan')),
                            ),
                          ],
                        ),
                      ),
                    if (loan.isClosed)
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            const Icon(Icons.delete_outline_rounded),
                            const SizedBox(width: 9),
                            Flexible(child: Text(_tr('நீக்கு', 'Delete'))),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 17),
            Row(
              children: [
                Expanded(
                  child: _LoanAmount(
                    label: _tr('மாத தவணை', 'Monthly EMI'),
                    value: _money(context, loan.monthlyEmi),
                  ),
                ),
                Container(
                  height: 40,
                  width: 1,
                  color: Theme.of(context).dividerColor,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _LoanAmount(
                    label: _tr('முதல்தொகை நிலுவை', 'Outstanding principal'),
                    value: _money(context, loan.outstandingPrincipal),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 7,
                backgroundColor: accent.withValues(alpha: .12),
                color: accent,
              ),
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _tr(
                      '${(progress * 100).toStringAsFixed(0)}% செலுத்தப்பட்டது',
                      '${(progress * 100).toStringAsFixed(0)}% paid',
                    ),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
                if (next != null)
                  Text(
                    _tr(
                      'அடுத்தது ${DateFormat('d MMM', isTamil ? 'ta' : 'en').format(next.dueDate)}',
                      'Next ${DateFormat('d MMM', isTamil ? 'ta' : 'en').format(next.dueDate)}',
                    ),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
              ],
            ),
            if (overdue > .009) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF5350).withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _tr(
                    '${loan.overdueCount(today: now)} தவணைகள் • ${_money(context, overdue)} நிலுவை',
                    '${loan.overdueCount(today: now)} instalments • ${_money(context, overdue)} overdue',
                  ),
                  style: const TextStyle(
                    color: Color(0xFFDC3C3C),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: loan.isClosed
                      ? OutlinedButton.icon(
                          onPressed: null,
                          icon:
                              const Icon(Icons.inventory_2_outlined, size: 18),
                          label: Text(_tr(
                            'மூடப்பட்ட கணக்கு',
                            'Closed account',
                          )),
                        )
                      : loan.canClose()
                          ? FilledButton.icon(
                              onPressed: onClose,
                              icon:
                                  const Icon(Icons.task_alt_rounded, size: 18),
                              label:
                                  Text(_tr('EMI கடனை மூடு', 'Close EMI loan')),
                            )
                          : FilledButton.icon(
                              onPressed: onPayment,
                              icon:
                                  const Icon(Icons.add_card_rounded, size: 18),
                              label:
                                  Text(_tr('தவணை செலுத்து', 'Pay instalment')),
                            ),
                ),
                const SizedBox(width: 10),
                IconButton.filledTonal(
                  tooltip: _tr('PDF பகிர்வு', 'Share PDF'),
                  onPressed: onSharePdf,
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                ),
                const SizedBox(width: 10),
                IconButton.filledTonal(
                  tooltip: _tr('விவரங்கள்', 'Details'),
                  onPressed: onDetails,
                  icon: const Icon(Icons.arrow_forward_rounded),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PremiumLoanCard extends StatelessWidget {
  const _PremiumLoanCard({
    required this.loan,
    required this.isTamil,
    required this.onEdit,
    required this.onPayment,
    required this.onEditPhone,
    required this.onSharePdf,
    required this.onDetails,
    this.showDelete = false,
    this.showClose = false,
    this.onClose,
    this.onDelete,
  });

  final Loan loan;
  final bool isTamil;
  final VoidCallback onEdit;
  final VoidCallback onPayment;
  final VoidCallback onEditPhone;
  final VoidCallback onSharePdf;
  final VoidCallback onDetails;
  final bool showDelete;
  final bool showClose;
  final VoidCallback? onClose;
  final VoidCallback? onDelete;

  String _tr(String ta, String en) => isTamil ? ta : en;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final status = loan.statusFor(DateFormat('yyyy-MM').format(now));
    final overdue = loan.overdueInterest(today: now);
    final isGiven = loan.direction == 'given';
    final interestFree = loan.rate <= 0;
    final accent =
        interestFree ? _success : (isGiven ? _accent(context) : _warning);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 23,
                  backgroundColor: accent.withValues(alpha: .11),
                  child: Text(
                    _initial(loan.person),
                    style:
                        TextStyle(color: accent, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: onDetails,
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Text(
                            loan.person,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        interestFree
                            ? _tr('வட்டி இல்லா கடன்', 'Interest-free loan')
                            : '${_tr(isGiven ? 'கொடுத்தது' : 'வாங்கியது', isGiven ? 'Lent' : 'Borrowed')}  •  ${loan.rate}% ${_tr('மாதம்', 'monthly')}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (loan.phone.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          loan.phone,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: accent,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ],
                    ],
                  ),
                ),
                _StatusPill(
                  text: loan.isClosed
                      ? _tr('மூடப்பட்டது', 'Closed')
                      : loan.isCompleted(today: now)
                          ? _tr('முடிந்தது', 'Settled')
                          : overdue > .009
                              ? _tr('நிலுவை', 'Overdue')
                              : !interestFree && status.remaining <= .009
                                  ? _tr('செலுத்தியது', 'Settled')
                                  : _tr('செயலில்', 'Active'),
                  color: loan.isClosed
                      ? Theme.of(context).colorScheme.outline
                      : loan.isCompleted(today: now)
                          ? _success
                          : overdue > .009
                              ? const Color(0xFFEF5350)
                              : !interestFree && status.remaining <= .009
                                  ? _success
                                  : accent,
                ),
                PopupMenuButton<String>(
                  tooltip: _tr('மேலும்', 'More'),
                  onSelected: (value) {
                    if (value == 'edit') onEdit();
                    if (value == 'contact') onEditPhone();
                    if (value == 'pdf') onSharePdf();
                    if (value == 'close') onClose?.call();
                    if (value == 'delete') onDelete?.call();
                  },
                  itemBuilder: (_) => [
                    if (!loan.isClosed)
                      PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            const Icon(Icons.edit_calendar_outlined),
                            const SizedBox(width: 9),
                            Flexible(
                              child: Text(_tr('கடன் அமைப்புகளைத் திருத்து',
                                  'Edit loan settings')),
                            ),
                          ],
                        ),
                      ),
                    if (!loan.isClosed)
                      PopupMenuItem(
                        value: 'contact',
                        child: Row(
                          children: [
                            const Icon(Icons.phone_outlined),
                            const SizedBox(width: 9),
                            Flexible(
                              child: Text(_tr('தொடர்பு எண்', 'Contact number')),
                            ),
                          ],
                        ),
                      ),
                    PopupMenuItem(
                      value: 'pdf',
                      child: Row(
                        children: [
                          const Icon(Icons.picture_as_pdf_outlined),
                          const SizedBox(width: 9),
                          Flexible(
                            child: Text(_tr(
                                'PDF அறிக்கை பகிர்', 'Share PDF statement')),
                          ),
                        ],
                      ),
                    ),
                    if (showClose)
                      PopupMenuItem(
                        value: 'close',
                        child: Row(
                          children: [
                            const Icon(Icons.task_alt_rounded),
                            const SizedBox(width: 9),
                            Flexible(
                              child: Text(_tr('கடனை மூடு', 'Close loan')),
                            ),
                          ],
                        ),
                      ),
                    if (showDelete)
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            const Icon(Icons.delete_outline_rounded),
                            const SizedBox(width: 9),
                            Flexible(
                              child: Text(_tr('நீக்கு', 'Delete')),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 17),
            Row(
              children: [
                Expanded(
                  child: _LoanAmount(
                    label: interestFree
                        ? _tr('முதல்தொகை நிலுவை', 'Principal outstanding')
                        : _tr('முதல்தொகை நிலுவை', 'Outstanding'),
                    value: _money(context, loan.outstanding),
                  ),
                ),
                Container(
                  height: 40,
                  width: 1,
                  color: Theme.of(context).dividerColor,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _LoanAmount(
                    label: interestFree
                        ? _tr('கடன் தேதி', 'Loan date')
                        : _tr('மாத வட்டி', 'Monthly interest'),
                    value: interestFree
                        ? DateFormat('d MMM yyyy', isTamil ? 'ta' : 'en')
                            .format(loan.startDate)
                        : _money(context, loan.monthlyInterest),
                  ),
                ),
              ],
            ),
            if (overdue > .009) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF5350).withValues(alpha: .08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  _tr(
                    '${loan.overdueMonthCount(today: now)} மாதங்கள் • ${_money(context, overdue)} வட்டி நிலுவை',
                    '${loan.overdueMonthCount(today: now)} months • ${_money(context, overdue)} interest overdue',
                  ),
                  style: const TextStyle(
                    color: Color(0xFFDC3C3C),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: loan.isClosed
                      ? OutlinedButton.icon(
                          onPressed: null,
                          icon:
                              const Icon(Icons.inventory_2_outlined, size: 18),
                          label: Text(_tr(
                            'மூடப்பட்ட கணக்கு',
                            'Closed account',
                          )),
                        )
                      : showClose
                          ? FilledButton.icon(
                              onPressed: onClose,
                              icon:
                                  const Icon(Icons.task_alt_rounded, size: 18),
                              label: Text(_tr('கடனை மூடு', 'Close loan')),
                            )
                          : OutlinedButton.icon(
                              onPressed: onPayment,
                              icon:
                                  const Icon(Icons.add_card_rounded, size: 18),
                              label: Text(
                                  _tr('செலுத்தல் பதிவு', 'Record payment')),
                            ),
                ),
                const SizedBox(width: 10),
                IconButton.filledTonal(
                  tooltip: _tr('PDF பகிர்வு', 'Share PDF'),
                  onPressed: onSharePdf,
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                ),
                const SizedBox(width: 10),
                IconButton.filledTonal(
                  tooltip: _tr('விவரங்கள்', 'Details'),
                  onPressed: onDetails,
                  icon: const Icon(Icons.arrow_forward_rounded),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LoanAmount extends StatelessWidget {
  const _LoanAmount({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
        ],
      );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w700,
            fontSize: 10,
          ),
        ),
      );
}

class _PersonTile extends StatelessWidget {
  const _PersonTile({
    required this.name,
    required this.loans,
    required this.isTamil,
    required this.onTap,
  });

  final String name;
  final List<Loan> loans;
  final bool isTamil;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final lent = loans
        .where((loan) => loan.direction == 'given')
        .fold<double>(0, (sum, loan) => sum + loan.outstanding);
    final borrowed = loans
        .where((loan) => loan.direction == 'taken')
        .fold<double>(0, (sum, loan) => sum + loan.outstanding);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
      leading: CircleAvatar(
        backgroundColor: _softAccent(context),
        child: Text(
          _initial(name),
          style:
              TextStyle(color: _accent(context), fontWeight: FontWeight.w800),
        ),
      ),
      title: Text(name, style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(
        isTamil
            ? '${loans.length} கடன்கள் • ${loans.expand((loan) => loan.payments).length} செலுத்தல்கள்'
            : '${loans.length} loans • ${loans.expand((loan) => loan.payments).length} payments',
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (lent > 0)
            Text(
              '+${_money(context, lent)}',
              style:
                  const TextStyle(color: _success, fontWeight: FontWeight.w700),
            ),
          if (borrowed > 0)
            Text(
              '-${_money(context, borrowed)}',
              style: const TextStyle(
                  color: Color(0xFFEF5350), fontWeight: FontWeight.w700),
            ),
        ],
      ),
      onTap: onTap,
    );
  }
}

class _AllocationCard extends StatelessWidget {
  const _AllocationCard({
    required this.lent,
    required this.borrowed,
    required this.isTamil,
  });

  final double lent;
  final double borrowed;
  final bool isTamil;

  @override
  Widget build(BuildContext context) => _SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isTamil ? 'நிதி பகிர்வு' : 'Portfolio allocation',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                SizedBox(
                  width: 116,
                  height: 116,
                  child: CustomPaint(
                    painter: _DonutPainter(
                      lent: lent,
                      borrowed: borrowed,
                      accent: _accent(context),
                    ),
                    child: Center(
                      child: Text(
                        '${lent + borrowed == 0 ? 0 : (lent / (lent + borrowed) * 100).round()}%',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    children: [
                      _LegendRow(
                        color: _accent(context),
                        label: isTamil ? 'கொடுத்தது' : 'Lent',
                        value: _money(context, lent),
                      ),
                      const SizedBox(height: 14),
                      _LegendRow(
                        color: _warning,
                        label: isTamil ? 'வாங்கியது' : 'Borrowed',
                        value: _money(context, borrowed),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      );
}

class _AccountMixCard extends StatelessWidget {
  const _AccountMixCard({required this.report, required this.isTamil});

  final ReportsSnapshot report;
  final bool isTamil;

  String _tr(String ta, String en) => isTamil ? ta : en;

  @override
  Widget build(BuildContext context) {
    final suffix = _tr('கணக்குகள்', 'accounts');
    final tiles = [
      _AccountMixTile(
        icon: Icons.account_balance_wallet_outlined,
        color: _accent(context),
        label: _tr('வழக்கமான கடன்', 'Regular loans'),
        value: _money(
          context,
          report.dashboard.regularNetPosition,
        ),
        subtitle:
            '${report.dashboard.regularCount + report.dashboard.interestFreeCount} $suffix',
      ),
      _AccountMixTile(
        icon: Icons.calendar_month_outlined,
        color: _warning,
        label: _tr('EMI கடன்', 'EMI loans'),
        value: _money(context, report.dashboard.emiOutstanding),
        subtitle: '${report.dashboard.emiCount} $suffix',
      ),
      _AccountMixTile(
        icon: Icons.event_repeat_outlined,
        color: const Color(0xFF00897B),
        label: _tr('கலெக்ஷன்கள்', 'Collections'),
        value: _money(context, report.dashboard.collectionOutstanding),
        subtitle: '${report.dashboard.collectionCount} $suffix',
      ),
      _AccountMixTile(
        icon: Icons.savings_outlined,
        color: _success,
        label: _tr('சேமிப்பு', 'Savings'),
        value: _money(context, report.savingsTotal),
        subtitle: '${report.savingsCount} $suffix',
      ),
    ];

    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _tr('கணக்கு மிக்ச்', 'Account mix'),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            _tr('அனைத்து நிதி வகைகளும் ஒரே கண்ணோட்டத்தில்',
                'Every account type in one view'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth >= 620;
              if (wide) {
                return Row(
                  children: [
                    for (var index = 0; index < tiles.length; index++) ...[
                      if (index > 0) const SizedBox(width: 12),
                      Expanded(child: tiles[index]),
                    ],
                  ],
                );
              }
              return Column(
                children: [
                  for (var index = 0; index < tiles.length; index++) ...[
                    if (index > 0) const SizedBox(height: 12),
                    tiles[index],
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AccountMixTile extends StatelessWidget {
  const _AccountMixTile({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Semantics(
        label: '$label, $value, $subtitle',
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: color.withValues(alpha: .08),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(icon, color: color, size: 18),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              FittedBox(
                child: Text(
                  value,
                  style: TextStyle(
                    color: color,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
        ),
      );
}

class _InterestOverviewCard extends StatelessWidget {
  const _InterestOverviewCard({
    required this.report,
    required this.isTamil,
  });

  final ReportsSnapshot report;
  final bool isTamil;

  @override
  Widget build(BuildContext context) => _SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isTamil ? 'வட்டி சுருக்கம்' : 'Interest overview',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 18),
            _ReportValue(
              label: isTamil ? 'பெற்ற வட்டி' : 'Interest earned',
              value: _money(context, report.interestEarned),
              color: _success,
              icon: Icons.trending_up_rounded,
            ),
            const SizedBox(height: 14),
            _ReportValue(
              label: isTamil ? 'செலுத்திய வட்டி' : 'Interest paid',
              value: _money(context, report.interestPaid),
              color: const Color(0xFFEF5350),
              icon: Icons.trending_down_rounded,
            ),
            const Divider(height: 26),
            _ReportValue(
              label: isTamil ? 'நிகர வட்டி' : 'Net interest',
              value: _money(context, report.netInterest),
              color: _accent(context),
              icon: Icons.balance_rounded,
            ),
            const SizedBox(height: 14),
            _LegendRow(
              color: _accent(context),
              label: isTamil ? 'கடன் வட்டி' : 'Loan interest',
              value: _money(
                context,
                report.regularInterestEarned - report.regularInterestPaid,
              ),
            ),
            const SizedBox(height: 10),
            _LegendRow(
              color: _warning,
              label: isTamil ? 'EMI வட்டி' : 'EMI interest',
              value: _money(
                context,
                report.emiInterestEarned - report.emiInterestPaid,
              ),
            ),
            const SizedBox(height: 10),
            _LegendRow(
              color: const Color(0xFF00897B),
              label: isTamil ? 'கலெக்ஷன் வட்டி' : 'Collection interest',
              value: _money(
                context,
                report.collectionInterestEarned - report.collectionInterestPaid,
              ),
            ),
          ],
        ),
      );
}

class _MonthlyChartCard extends StatelessWidget {
  const _MonthlyChartCard({required this.months, required this.isTamil});

  final List<_MonthReport> months;
  final bool isTamil;

  @override
  Widget build(BuildContext context) {
    final maxValue = months.fold<double>(
      0,
      (max, month) => math.max(max, math.max(month.earned, month.paid)),
    );
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isTamil ? '6 மாத வட்டி செயல்பாடு' : '6-month interest activity',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            isTamil
                ? 'உண்மையான செலுத்தல் பதிவுகளின் அடிப்படையில்'
                : 'Based on recorded payments',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 190,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final month in months)
                  Expanded(
                    child: _MonthBars(
                      report: month,
                      maxValue: maxValue,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ChartLegend(
                color: _accent(context),
                label: isTamil ? 'பெற்றது' : 'Earned',
              ),
              const SizedBox(width: 18),
              _ChartLegend(
                color: _warning,
                label: isTamil ? 'செலுத்தியது' : 'Paid',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MonthBars extends StatelessWidget {
  const _MonthBars({required this.report, required this.maxValue});

  final _MonthReport report;
  final double maxValue;

  @override
  Widget build(BuildContext context) {
    double height(double value) =>
        maxValue <= 0 ? 4 : math.max(4, value / maxValue * 135);
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                width: 12,
                height: height(report.earned),
                decoration: BoxDecoration(
                  color: _accent(context),
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(5)),
                ),
              ),
              const SizedBox(width: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 500),
                width: 12,
                height: height(report.paid),
                decoration: const BoxDecoration(
                  color: _warning,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(5)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 9),
        Text(report.label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({
    required this.lent,
    required this.borrowed,
    required this.accent,
  });

  final double lent;
  final double borrowed;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final stroke = size.width * .13;
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFE8EDF6);
    canvas.drawArc(rect.deflate(stroke / 2), 0, math.pi * 2, false, base);
    final total = lent + borrowed;
    if (total <= 0) return;
    final start = -math.pi / 2;
    final lentSweep = math.pi * 2 * lent / total;
    final lentPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = accent;
    final borrowedPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = _warning;
    canvas.drawArc(
        rect.deflate(stroke / 2), start, lentSweep, false, lentPaint);
    canvas.drawArc(
      rect.deflate(stroke / 2),
      start + lentSweep,
      math.pi * 2 - lentSweep,
      false,
      borrowedPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.lent != lent || oldDelegate.borrowed != borrowed;
}

class _SurfaceCard extends StatelessWidget {
  const _SurfaceCard({
    required this.child,
    this.padding = const EdgeInsets.all(17),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: dark
            ? null
            : const [
                BoxShadow(
                  color: Color(0x12260052),
                  blurRadius: 24,
                  offset: Offset(0, 10),
                ),
              ],
      ),
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(
            color: Theme.of(context)
                .colorScheme
                .outlineVariant
                .withValues(alpha: .45),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({
    required this.title,
    this.action,
    this.onAction,
  });

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
          ),
          if (action != null)
            TextButton(onPressed: onAction, child: Text(action!)),
        ],
      );
}

class _PremiumEmptyState extends StatelessWidget {
  const _PremiumEmptyState({
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => _SurfaceCard(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 12),
          child: Column(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: _softAccent(context),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  Icons.account_balance_wallet_outlined,
                  color: _accent(context),
                  size: 30,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 17),
                FilledButton.icon(
                  onPressed: onAction,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(actionLabel!),
                ),
              ],
            ],
          ),
        ),
      );
}

class _InlineNotice extends StatelessWidget {
  const _InlineNotice({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(Icons.error_outline,
                color: Theme.of(context).colorScheme.error),
            const SizedBox(width: 10),
            Expanded(child: Text(text)),
          ],
        ),
      );
}

class _ProfileHero extends StatelessWidget {
  const _ProfileHero({
    required this.name,
    required this.phone,
    required this.profileImageBase64,
    required this.loanCount,
    required this.isTamil,
    required this.onPhotoTap,
  });

  final String name;
  final String phone;
  final String? profileImageBase64;
  final int loanCount;
  final bool isTamil;
  final VoidCallback onPhotoTap;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
              colors: [_darkAccent(context), _deepAccent(context)]),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                InkWell(
                  onTap: onPhotoTap,
                  customBorder: const CircleBorder(),
                  child: _ProfileAvatar(
                    name: name.isEmpty ? (isTamil ? 'ப' : 'U') : name,
                    encodedImage: profileImageBase64,
                    radius: 34,
                  ),
                ),
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 25,
                    height: 25,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: _accent(context), width: 2),
                    ),
                    child: Icon(
                      Icons.camera_alt_rounded,
                      color: _accent(context),
                      size: 13,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name.isEmpty
                        ? (isTamil ? 'உங்கள் சுயவிவரம்' : 'Your profile')
                        : name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    phone.isEmpty
                        ? (isTamil
                            ? 'விவரங்களைச் சேர்க்கவும்'
                            : 'Add your details')
                        : phone,
                    style: TextStyle(color: Colors.white.withValues(alpha: .7)),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    isTamil
                        ? '$loanCount கடன் கணக்குகள்'
                        : '$loanCount loan accounts',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .9),
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({
    required this.name,
    required this.encodedImage,
    required this.radius,
  });

  final String name;
  final String? encodedImage;
  final double radius;

  ImageProvider<Object>? get _image {
    final value = encodedImage;
    if (value == null || value.isEmpty) return null;
    try {
      return MemoryImage(base64Decode(value));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final image = _image;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: CircleAvatar(
        key: ValueKey(encodedImage ?? name),
        radius: radius,
        backgroundColor: _softAccent(context),
        backgroundImage: image,
        child: image == null
            ? Text(
                _initial(name.isEmpty ? 'U' : name),
                style: TextStyle(
                  color: _accent(context),
                  fontSize: radius * .7,
                  fontWeight: FontWeight.w900,
                ),
              )
            : null,
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => _SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 15),
            child,
          ],
        ),
      );
}

class _SettingsIcon extends StatelessWidget {
  const _SettingsIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: _softAccent(context),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Icon(icon, color: _accent(context), size: 21),
      );
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      );
}

class _ReportValue extends StatelessWidget {
  const _ReportValue({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, color: color, size: 21),
          const SizedBox(width: 10),
          Expanded(child: Text(label)),
          Text(
            value,
            style: TextStyle(color: color, fontWeight: FontWeight.w800),
          ),
        ],
      );
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      );
}

class _SectionSheetHeader extends StatelessWidget {
  const _SectionSheetHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 4),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      );
}

class _TransactionsPage extends StatefulWidget {
  const _TransactionsPage({required this.loans, required this.isTamil});

  final List<Loan> loans;
  final bool isTamil;

  @override
  State<_TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<_TransactionsPage> {
  String _query = '';
  String _filter = 'all';

  String _tr(String ta, String en) => widget.isTamil ? ta : en;

  @override
  Widget build(BuildContext context) {
    final entries = _paymentEntries(widget.loans).where((entry) {
      final typeMatches = _filter == 'all' || entry.payment.type == _filter;
      return typeMatches &&
          entry.loan.person.toLowerCase().contains(_query.toLowerCase());
    }).toList();
    return Scaffold(
      appBar: AppBar(title: Text(_tr('பரிவர்த்தனைகள்', 'Transactions'))),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              TextField(
                onChanged: (value) => setState(() => _query = value.trim()),
                decoration: InputDecoration(
                  hintText: _tr('பெயரைத் தேடுங்கள்', 'Search by person'),
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SegmentedButton<String>(
                  segments: [
                    ButtonSegment(
                        value: 'all', label: Text(_tr('அனைத்தும்', 'All'))),
                    ButtonSegment(
                        value: 'interest',
                        label: Text(_tr('வட்டி', 'Interest'))),
                    ButtonSegment(
                        value: 'principal',
                        label: Text(_tr('முதல்தொகை', 'Principal'))),
                  ],
                  selected: {_filter},
                  onSelectionChanged: (value) =>
                      setState(() => _filter = value.first),
                ),
              ),
              const SizedBox(height: 18),
              if (entries.isEmpty)
                _PremiumEmptyState(
                  title: _tr('பரிவர்த்தனைகள் இல்லை', 'No transactions'),
                  subtitle: _tr(
                      'செலுத்தல்கள் பதிவு செய்யப்பட்டதும் இங்கே தோன்றும்.',
                      'Recorded payments will appear here.'),
                )
              else
                _SurfaceCard(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    children: [
                      for (var i = 0; i < entries.length; i++) ...[
                        _TransactionTile(
                            entry: entries[i], isTamil: widget.isTamil),
                        if (i < entries.length - 1)
                          const Divider(height: 1, indent: 64),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({required this.entry, required this.isTamil});

  final _PaymentEntry entry;
  final bool isTamil;

  @override
  Widget build(BuildContext context) {
    final isInterest = entry.payment.type == 'interest';
    return ListTile(
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color:
              (isInterest ? _accent(context) : _success).withValues(alpha: .1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          isInterest ? Icons.percent_rounded : Icons.payments_outlined,
          color: isInterest ? _accent(context) : _success,
          size: 20,
        ),
      ),
      title: Text(entry.loan.person,
          style: const TextStyle(fontWeight: FontWeight.w700)),
      subtitle: Text(
        '${isTamil ? (isInterest ? 'வட்டி' : 'முதல்தொகை') : (isInterest ? 'Interest' : 'Principal')} • ${DateFormat('d MMM yyyy').format(entry.payment.date)}',
      ),
      trailing: Text(
        _money(context, entry.payment.amount),
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _InterestCalculatorSheet extends StatefulWidget {
  const _InterestCalculatorSheet({required this.isTamil});

  final bool isTamil;

  @override
  State<_InterestCalculatorSheet> createState() =>
      _InterestCalculatorSheetState();
}

class _InterestCalculatorSheetState extends State<_InterestCalculatorSheet> {
  final _principal = TextEditingController();
  final _rate = TextEditingController();
  final _duration = TextEditingController();
  String _method = 'simple';
  String _period = 'monthly';
  String _inputMode = 'duration';
  DateTime _fromDate = DateTime.now();
  DateTime _endDate = DateTime.now().add(const Duration(days: 30));
  double? _interest;
  double? _total;
  String? _calculationPeriod;

  String _tr(String ta, String en) => widget.isTamil ? ta : en;

  @override
  void dispose() {
    _principal.dispose();
    _rate.dispose();
    _duration.dispose();
    super.dispose();
  }

  void _calculate() {
    final principal = double.tryParse(_principal.text);
    final rate = double.tryParse(_rate.text);
    final duration = _inputMode == 'dates'
        ? _datePeriodUnits().$1
        : double.tryParse(_duration.text);
    if (principal == null ||
        rate == null ||
        duration == null ||
        principal <= 0 ||
        rate < 0 ||
        duration <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                _tr('சரியான மதிப்புகளை உள்ளிடவும்.', 'Enter valid values.'))),
      );
      return;
    }
    final periods = duration;
    final periodicRate = rate / 100;
    final total = _method == 'simple'
        ? principal * (1 + periodicRate * periods)
        : principal * math.pow(1 + periodicRate, periods).toDouble();
    setState(() {
      _total = total;
      _interest = total - principal;
      _calculationPeriod = _inputMode == 'dates' ? _datePeriodUnits().$2 : null;
    });
  }

  (double, String) _datePeriodUnits() {
    if (_endDate.isBefore(_fromDate)) return (0, '');
    var cursor = DateTime(_fromDate.year, _fromDate.month, _fromDate.day);
    final end = DateTime(_endDate.year, _endDate.month, _endDate.day);
    var completePeriods = 0;

    DateTime completionDate(DateTime start) {
      final target = _period == 'monthly'
          ? DateTime(start.year, start.month + 1, 1)
          : DateTime(start.year + 1, start.month, 1);
      final lastDay = DateTime(target.year, target.month + 1, 0).day;
      final anniversary = DateTime(
        target.year,
        target.month,
        math.min(start.day, lastDay),
      );
      return anniversary.subtract(const Duration(days: 1));
    }

    var completion = completionDate(cursor);
    while (!completion.isAfter(end)) {
      completePeriods++;
      cursor = completion.add(const Duration(days: 1));
      completion = completionDate(cursor);
    }
    final remainingDays =
        end.isBefore(cursor) ? 0 : end.difference(cursor).inDays + 1;
    final partialPeriodDays = completion.difference(cursor).inDays + 1;
    final units = completePeriods + remainingDays / partialPeriodDays;
    final unitLabel =
        _period == 'monthly' ? _tr('மாதம்', 'month') : _tr('ஆண்டு', 'year');
    final label = remainingDays == 0
        ? '$completePeriods $unitLabel'
        : '$completePeriods $unitLabel + $remainingDays ${_tr('நாட்கள்', 'days')}';
    return (units, label);
  }

  Future<void> _pickCalculatorDate({required bool from}) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: from ? _fromDate : _endDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (selected == null) return;
    setState(() {
      if (from) {
        _fromDate = selected;
        if (_endDate.isBefore(selected)) _endDate = selected;
      } else {
        _endDate = selected;
      }
      _interest = null;
      _total = null;
      _calculationPeriod = null;
    });
  }

  Widget _periodDropdown() => DropdownButtonFormField<String>(
        initialValue: _period,
        decoration: InputDecoration(labelText: _tr('காலம்', 'Period')),
        items: [
          DropdownMenuItem(
            value: 'monthly',
            child: Text(_tr('மாதங்கள்', 'Months')),
          ),
          DropdownMenuItem(
            value: 'yearly',
            child: Text(_tr('ஆண்டுகள்', 'Years')),
          ),
        ],
        onChanged: (value) {
          if (value != null) {
            setState(() {
              _period = value;
              _interest = null;
              _total = null;
              _calculationPeriod = null;
            });
          }
        },
      );

  @override
  Widget build(BuildContext context) => SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            20,
            12,
            20,
            20 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionSheetHeader(
                title: _tr('வட்டி கணக்கீடு', 'Interest calculator'),
                subtitle: _tr('இந்த கணக்கீடு சேமிக்கப்படாது.',
                    'Calculations are not saved.'),
              ),
              const SizedBox(height: 18),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(
                      value: 'simple', label: Text(_tr('தனி வட்டி', 'Simple'))),
                  ButtonSegment(
                      value: 'compound',
                      label: Text(_tr('கூட்டு வட்டி', 'Compound'))),
                ],
                selected: {_method},
                onSelectionChanged: (value) =>
                    setState(() => _method = value.first),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _principal,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: _tr('முதல்தொகை', 'Principal'),
                  prefixText: '₹ ',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _rate,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: _period == 'monthly'
                      ? _tr('மாத வட்டி விகிதம்', 'Monthly interest rate')
                      : _tr('ஆண்டு வட்டி விகிதம்', 'Yearly interest rate'),
                  suffixText: '%',
                ),
              ),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: 'duration',
                    icon: const Icon(Icons.timelapse_rounded),
                    label: Text(_tr('கால அளவு', 'Duration')),
                  ),
                  ButtonSegment(
                    value: 'dates',
                    icon: const Icon(Icons.date_range_outlined),
                    label: Text(_tr('தேதிகள்', 'Dates')),
                  ),
                ],
                selected: {_inputMode},
                onSelectionChanged: (value) => setState(() {
                  _inputMode = value.first;
                  _interest = null;
                  _total = null;
                  _calculationPeriod = null;
                }),
              ),
              const SizedBox(height: 12),
              if (_inputMode == 'duration')
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _duration,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: InputDecoration(
                          labelText: _tr('கால அளவு', 'Duration'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(child: _periodDropdown()),
                  ],
                )
              else ...[
                _periodDropdown(),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _DateField(
                        label: _tr('தொடக்க தேதி', 'From date'),
                        date: _fromDate,
                        onTap: () => _pickCalculatorDate(from: true),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _DateField(
                        label: _tr('முடிவு தேதி', 'End date'),
                        date: _endDate,
                        onTap: () => _pickCalculatorDate(from: false),
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _calculate,
                  icon: const Icon(Icons.calculate_outlined),
                  label: Text(_tr('கணக்கிடு', 'Calculate')),
                ),
              ),
              if (_interest != null && _total != null) ...[
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                        colors: [_accent(context), _deepAccent(context)]),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_tr('மொத்த வட்டி', 'Total interest'),
                          style: TextStyle(
                              color: Colors.white.withValues(alpha: .72))),
                      const SizedBox(height: 4),
                      Text(_money(context, _interest!),
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 25,
                              fontWeight: FontWeight.w800)),
                      if (_calculationPeriod != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          _calculationPeriod!,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: .78),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      Text(
                          '${_tr('மொத்த தொகை', 'Total amount')}: ${_money(context, _total!)}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      );
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.date,
    required this.onTap,
  });

  final String label;
  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            suffixIcon: const Icon(Icons.calendar_month_outlined),
          ),
          child: Text(
            MaterialLocalizations.of(context).formatMediumDate(date),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      );
}

class _PaymentEntry {
  const _PaymentEntry({required this.loan, required this.payment});

  final Loan loan;
  final LoanPayment payment;
}

class _MonthReport {
  const _MonthReport(
      {required this.label, required this.earned, required this.paid});

  final String label;
  final double earned;
  final double paid;
}

List<_PaymentEntry> _paymentEntries(List<Loan> loans) {
  final entries = <_PaymentEntry>[
    for (final loan in loans)
      for (final payment in loan.payments)
        _PaymentEntry(loan: loan, payment: payment),
  ];
  entries.sort((a, b) => b.payment.date.compareTo(a.payment.date));
  return entries;
}

Future<void> _showCalculator(BuildContext context, bool isTamil) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _InterestCalculatorSheet(isTamil: isTamil),
    );

Future<void> _showPersonDetails(
  BuildContext context,
  String name,
  List<Loan> loans,
  bool isTamil,
  ValueChanged<Loan> onEditLoan,
  ValueChanged<Loan> onPayment,
  ValueChanged<Loan> onEditPhone,
  ValueChanged<Loan> onSharePdf,
  void Function(BuildContext, Loan) onDetails,
) =>
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (pageContext) => Scaffold(
          appBar: AppBar(title: Text(name)),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                  children: [
                    Text(
                      isTamil
                          ? '${loans.length} கடன் கணக்குகள்'
                          : '${loans.length} loan accounts',
                      style: Theme.of(pageContext).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 16),
                    for (final loan in loans)
                      _PremiumLoanCard(
                        loan: loan,
                        isTamil: isTamil,
                        onEdit: () {
                          Navigator.pop(pageContext);
                          onEditLoan(loan);
                        },
                        onPayment: () {
                          Navigator.pop(pageContext);
                          onPayment(loan);
                        },
                        onEditPhone: () {
                          Navigator.pop(pageContext);
                          onEditPhone(loan);
                        },
                        onSharePdf: () {
                          Navigator.pop(pageContext);
                          onSharePdf(loan);
                        },
                        onDetails: () => onDetails(pageContext, loan),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

String _money(BuildContext context, double value) =>
    privateMoney(context, value);

String _initial(String value) {
  final text = value.trim();
  return text.isEmpty ? '?' : text.characters.first;
}

String _collectionTypeText(CollectionLoan loan, bool isTamil) {
  if (loan.isEmi) {
    if (loan.isWeekly) return isTamil ? 'வாராந்திர EMI' : 'Weekly EMI';
    return isTamil ? 'மாதாந்திர EMI' : 'Monthly EMI';
  }
  if (loan.isWeekly) {
    return isTamil ? 'வாராந்திர வட்டி' : 'Weekly interest';
  }
  return isTamil ? 'மாதாந்திர வட்டி' : 'Monthly interest';
}

class _CollectionDashboardCard extends StatelessWidget {
  const _CollectionDashboardCard({
    required this.collectionLoans,
    required this.isTamil,
    required this.onOpen,
  });

  final List<CollectionLoan> collectionLoans;
  final bool isTamil;
  final VoidCallback onOpen;

  String _tr(String ta, String en) => isTamil ? ta : en;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final active = collectionLoans.where((loan) => !loan.isClosed).toList();
    final overdue = active.fold<double>(
      0,
      (sum, loan) => sum + loan.overdueAmount(today: now),
    );
    final outstanding = active.fold<double>(
      0,
      (sum, loan) => sum + loan.settlementOutstanding(today: now),
    );
    DateTime? nextDate;
    CollectionLoan? nextLoan;
    for (final loan in active) {
      final date = loan.nextCollectionDate;
      if (date == null) continue;
      if (nextDate == null || date.isBefore(nextDate)) {
        nextDate = date;
        nextLoan = loan;
      }
    }
    return _SurfaceCard(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: _softAccent(context),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(Icons.autorenew_rounded, color: _accent(context)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _tr('வார/மாத வசூல்', 'Weekly / monthly collection'),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        _tr(
                          '${active.length} செயலில் • ${overdue > .009 ? 'தாமதம் ${_money(context, overdue)}' : 'தாமதம் இல்லை'}',
                          '${active.length} active • ${overdue > .009 ? '${_money(context, overdue)} overdue' : 'nothing overdue'}',
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _CollectionStat(
                    label: _tr('மொத்த நிலுவை', 'Outstanding'),
                    value: _money(context, outstanding),
                  ),
                ),
                Expanded(
                  child: _CollectionStat(
                    label: _tr('அடுத்த வசூல்', 'Next collection'),
                    value: nextDate == null
                        ? '—'
                        : DateFormat('dd MMM').format(nextDate),
                    caption: nextLoan == null
                        ? null
                        : _collectionTypeText(nextLoan, isTamil),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CollectionStat extends StatelessWidget {
  const _CollectionStat({
    required this.label,
    required this.value,
    this.caption,
  });

  final String label;
  final String value;
  final String? caption;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 2),
          Text(
            value,
            style: Theme.of(context)
                .textTheme
                .titleSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          if (caption != null)
            Text(caption!, style: Theme.of(context).textTheme.bodySmall),
        ],
      );
}

class _CollectionLoanCard extends StatelessWidget {
  const _CollectionLoanCard({
    required this.loan,
    required this.isTamil,
    required this.onPayment,
    required this.onSharePdf,
    required this.onDetails,
    required this.onSettle,
    required this.onDelete,
  });

  final CollectionLoan loan;
  final bool isTamil;
  final VoidCallback onPayment;
  final VoidCallback onSharePdf;
  final VoidCallback onDetails;
  final VoidCallback onSettle;
  final VoidCallback onDelete;

  String _tr(String ta, String en) => isTamil ? ta : en;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final overdue = loan.overdueAmount(today: now);
    final next = loan.nextUnpaidPeriod;
    final isGiven = loan.direction == 'given';
    final accent = loan.isClosed
        ? Theme.of(context).colorScheme.outline
        : (isGiven ? _accent(context) : _warning);
    final statusColor = loan.isClosed
        ? Theme.of(context).colorScheme.outline
        : (overdue > .009 ? const Color(0xFFEF5350) : _success);
    return _SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: accent.withValues(alpha: .12),
                child: Icon(
                  loan.isClosed
                      ? Icons.inventory_2_outlined
                      : (loan.isEmi
                          ? Icons.event_repeat_rounded
                          : Icons.autorenew_rounded),
                  color: accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      loan.person,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      _tr(
                        '${_collectionTypeText(loan, isTamil)} • ${isGiven ? 'கொடுத்தது' : 'வாங்கியது'}',
                        '${_collectionTypeText(loan, isTamil)} • ${isGiven ? 'Lent' : 'Borrowed'}',
                      ),
                    ),
                  ],
                ),
              ),
              _StatusPill(
                text: loan.isClosed
                    ? _tr('மூடப்பட்டது', 'Closed')
                    : overdue > .009
                        ? _tr('தாமதம்', 'Overdue')
                        : _tr('செயலில்', 'Active'),
                color: statusColor,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _LoanAmount(
                  label: _tr('முதல்தொகை', 'Principal'),
                  value: _money(context, loan.principal),
                ),
              ),
              Expanded(
                child: _LoanAmount(
                  label: _tr('வசூலித்தது', 'Collected'),
                  value: _money(context, loan.totalCollected),
                ),
              ),
              Expanded(
                child: _LoanAmount(
                  label: _tr('நிலுவை', 'Outstanding'),
                  value:
                      _money(context, loan.settlementOutstanding(today: now)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.event_available_rounded, size: 18, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  loan.isClosed
                      ? _tr(
                          'மூடப்பட்டது ${DateFormat('dd MMM yyyy').format(loan.closedAt!)}',
                          'Closed ${DateFormat('dd MMM yyyy').format(loan.closedAt!)}',
                        )
                      : next == null
                          ? _tr('நிலுவை இல்லை', 'Nothing pending')
                          : _tr(
                              'அடுத்தது ${DateFormat('dd MMM').format(next.dueDate)} • ${_money(context, loan.remainingForPeriod(next.number))}',
                              'Next ${DateFormat('dd MMM').format(next.dueDate)} • ${_money(context, loan.remainingForPeriod(next.number))}',
                            ),
                ),
              ),
              if (!loan.isClosed && loan.isPartialFor(next?.number ?? 1))
                _StatusPill(
                  text: _tr('பகுதி', 'Partial'),
                  color: _warning,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 4,
            children: [
              if (!loan.isClosed)
                TextButton.icon(
                  onPressed: onPayment,
                  icon: const Icon(Icons.payments_outlined, size: 18),
                  label: Text(_tr('வசூல்', 'Collect')),
                ),
              IconButton(
                tooltip: _tr('விவரங்கள்', 'Details'),
                onPressed: onDetails,
                icon: const Icon(Icons.visibility_outlined),
              ),
              IconButton(
                tooltip: _tr('PDF', 'PDF'),
                onPressed: onSharePdf,
                icon: const Icon(Icons.picture_as_pdf_outlined),
              ),
              if (!loan.isClosed)
                IconButton(
                  tooltip: _tr('தீர்த்து மூடு', 'Settle & close'),
                  onPressed: onSettle,
                  icon: const Icon(Icons.done_all_rounded),
                ),
              if (loan.isClosed)
                IconButton(
                  tooltip: _tr('நீக்கு', 'Delete'),
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline_rounded),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
