part of 'premium_ui.dart';

String _dashboardAccountKindText(
  DashboardAccountKind kind,
  bool isTamil,
) =>
    switch (kind) {
      DashboardAccountKind.loan => isTamil ? 'கடன்' : 'Loan',
      DashboardAccountKind.emi => 'EMI',
      DashboardAccountKind.collection => isTamil ? 'வசூல்' : 'Collection',
    };

String _dashboardCategoryText(String category, bool isTamil) =>
    switch (category) {
      'interest' => isTamil ? 'வட்டி' : 'Interest',
      'principal' => isTamil ? 'முதல்தொகை' : 'Principal',
      'emi' => isTamil ? 'EMI தவணை' : 'EMI instalment',
      'settlement' => isTamil ? 'முழு மீட்பு' : 'Settlement',
      _ => category,
    };

String _dashboardDueDateText(DateTime date, bool isTamil) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final due = DateTime(date.year, date.month, date.day);
  final days = due.difference(today).inDays;
  if (days < 0) {
    return isTamil
        ? '${-days} நாட்கள் நிலுவை'
        : '${-days} day${-days == 1 ? '' : 's'} overdue';
  }
  if (days == 0) return isTamil ? 'இன்று தேதி' : 'Due today';
  if (days == 1) return isTamil ? 'நாளை தேதி' : 'Due tomorrow';
  return DateFormat('d MMM', isTamil ? 'ta' : 'en').format(due);
}

class _UnifiedNextDueCard extends StatelessWidget {
  const _UnifiedNextDueCard({
    required this.item,
    required this.isTamil,
    required this.onTap,
  });

  final DashboardDueItem item;
  final bool isTamil;
  final VoidCallback onTap;

  String _tr(String ta, String en) => isTamil ? ta : en;

  @override
  Widget build(BuildContext context) => _SurfaceCard(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _warning.withValues(alpha: .12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.event_available_rounded,
                  color: _warning,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _tr('அடுத்த தவணை', 'Next due'),
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${_dashboardAccountKindText(item.kind, isTamil)} • '
                      '${item.person} • '
                      '${_dashboardDueDateText(item.dueDate, isTamil)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 120),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    _money(context, item.amount),
                    maxLines: 1,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _DashboardAttentionCard extends StatelessWidget {
  const _DashboardAttentionCard({
    required this.snapshot,
    required this.isTamil,
    required this.onPay,
    required this.onViewAll,
  });

  final DashboardSnapshot snapshot;
  final bool isTamil;
  final ValueChanged<DashboardDueItem> onPay;
  final VoidCallback onViewAll;

  String _tr(String ta, String en) => isTamil ? ta : en;

  @override
  Widget build(BuildContext context) {
    final items = snapshot.dueItems.take(4).toList();
    return _SurfaceCard(
      padding: const EdgeInsets.all(0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 17, 10, 0),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF5350).withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.notifications_active_outlined,
                    color: Color(0xFFEF5350),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _tr('கவனம் தேவை', 'Needs attention'),
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                      ),
                      Text(
                        _tr(
                          'நிலுவை, இன்று மற்றும் அடுத்த 30 நாட்கள்',
                          'Overdue, today and next 30 days',
                        ),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Flexible(
                  child: TextButton(
                    onPressed: onViewAll,
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(48, 48),
                    ),
                    child: Text(
                      _tr('அனைத்தும்', 'View all'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 17),
            child: Row(
              children: [
                Expanded(
                  child: _DashboardAttentionStat(
                    label: _tr('நிலுவை', 'Overdue'),
                    value: '${snapshot.overdueAccountCount}',
                    color: const Color(0xFFEF5350),
                  ),
                ),
                Expanded(
                  child: _DashboardAttentionStat(
                    label: _tr('இன்று', 'Today'),
                    value: '${snapshot.dueTodayCount}',
                    color: _warning,
                  ),
                ),
                Expanded(
                  child: _DashboardAttentionStat(
                    label: _tr('30 நாட்கள்', '30 days'),
                    value: '${snapshot.upcomingCount}',
                    color: _accent(context),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(17, 0, 17, 17),
              child: _InlineNotice(
                text: _tr(
                  'அடுத்த 30 நாட்களில் எந்த தவணையும் இல்லை.',
                  'Nothing due in the next 30 days.',
                ),
              ),
            )
          else
            Column(
              children: [
                for (var index = 0; index < items.length; index++) ...[
                  _DashboardDueTile(
                    item: items[index],
                    isTamil: isTamil,
                    onPay: () => onPay(items[index]),
                  ),
                  if (index < items.length - 1)
                    const Divider(height: 1, indent: 17, endIndent: 17),
                ],
              ],
            ),
        ],
      ),
    );
  }
}

class _DashboardAttentionStat extends StatelessWidget {
  const _DashboardAttentionStat({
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
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: color.withValues(alpha: .07),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
      );
}

class _DashboardDueTile extends StatelessWidget {
  const _DashboardDueTile({
    required this.item,
    required this.isTamil,
    required this.onPay,
  });

  final DashboardDueItem item;
  final bool isTamil;
  final VoidCallback onPay;

  @override
  Widget build(BuildContext context) => Semantics(
        label:
            '${item.person}, ${_dashboardAccountKindText(item.kind, isTamil)}, '
            '${_dashboardCategoryText(item.category, isTamil)}, '
            '${_dashboardDueDateText(item.dueDate, isTamil)}, '
            '${_money(context, item.amount)}',
        child: ListTile(
          onTap: onPay,
          leading: CircleAvatar(
            radius: 20,
            backgroundColor:
                (item.isOverdue ? const Color(0xFFEF5350) : _accent(context))
                    .withValues(alpha: .11),
            child: Icon(
              item.isOverdue
                  ? Icons.warning_amber_rounded
                  : Icons.event_available_outlined,
              color: item.isOverdue ? const Color(0xFFEF5350) : _accent(context),
              size: 19,
            ),
          ),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  item.person,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              Flexible(
                child: _StatusPill(
                  text: _dashboardAccountKindText(item.kind, isTamil),
                  color: item.kind == DashboardAccountKind.loan
                      ? _accent(context)
                      : item.kind == DashboardAccountKind.emi
                          ? const Color(0xFF71951E)
                          : _success,
                ),
              ),
            ],
          ),
          subtitle: Text(
            '${_dashboardCategoryText(item.category, isTamil)} • '
            '${_dashboardDueDateText(item.dueDate, isTamil)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 110),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                _money(context, item.amount),
                maxLines: 1,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ),
      );
}

class _DashboardActivityCard extends StatelessWidget {
  const _DashboardActivityCard({
    required this.entries,
    required this.isTamil,
    required this.onTap,
    required this.onViewAll,
  });

  final List<DashboardActivityEntry> entries;
  final bool isTamil;
  final ValueChanged<DashboardActivityEntry> onTap;
  final VoidCallback onViewAll;

  String _tr(String ta, String en) => isTamil ? ta : en;

  @override
  Widget build(BuildContext context) {
    final visible = entries.take(5).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeading(
          title: _tr('சமீபத்திய செயல்பாடு', 'Recent activity'),
          action: entries.isEmpty ? null : _tr('வரலாறு', 'History'),
          onAction: entries.isEmpty ? null : onViewAll,
        ),
        const SizedBox(height: 12),
        if (entries.isEmpty)
          _PremiumEmptyState(
            title: _tr('பரிவர்த்தனைகள் இல்லை', 'No transactions'),
            subtitle: _tr(
              'கடன், EMI அல்லது வசூல் செலுத்தல்கள் பதிவு செய்யப்பட்டதும் இங்கே தோன்றும்.',
              'Loan, EMI or collection payments will appear here.',
            ),
          )
        else
          _SurfaceCard(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              children: [
                for (var index = 0; index < visible.length; index++) ...[
                  _DashboardActivityTile(
                    entry: visible[index],
                    isTamil: isTamil,
                    onTap: () => onTap(visible[index]),
                  ),
                  if (index < visible.length - 1)
                    const Divider(height: 1, indent: 64),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _DashboardActivityTile extends StatelessWidget {
  const _DashboardActivityTile({
    required this.entry,
    required this.isTamil,
    required this.onTap,
  });

  final DashboardActivityEntry entry;
  final bool isTamil;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = entry.category == 'interest' ? _accent(context) : _success;
    final amount = _money(context, entry.amount);
    return Semantics(
      label:
          '${entry.person}, ${_dashboardAccountKindText(entry.kind, isTamil)}, '
          '${_dashboardCategoryText(entry.category, isTamil)}, $amount',
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: color.withValues(alpha: .1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(
            entry.category == 'interest'
                ? Icons.percent_rounded
                : Icons.payments_outlined,
            color: color,
            size: 20,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                entry.person,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            _StatusPill(
              text: _dashboardAccountKindText(entry.kind, isTamil),
              color: entry.kind == DashboardAccountKind.loan
                  ? _accent(context)
                  : entry.kind == DashboardAccountKind.emi
                      ? const Color(0xFF71951E)
                      : _success,
            ),
          ],
        ),
        subtitle: Text(
          '${_dashboardCategoryText(entry.category, isTamil)} • '
          '${DateFormat('d MMM yyyy', isTamil ? 'ta' : 'en').format(entry.date)}',
        ),
        trailing: Text(
          amount,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}

class _DashboardSavingsCard extends StatelessWidget {
  const _DashboardSavingsCard({
    required this.entries,
    required this.isTamil,
    required this.onOpen,
  });

  final List<SavingsEntry> entries;
  final bool isTamil;
  final VoidCallback onOpen;

  String _tr(String ta, String en) => isTamil ? ta : en;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionHeading(
          title: _tr('சேமிப்பு முன்னேற்றம்', 'Savings progress'),
          action: _tr('அனைத்தும்', 'View all'),
          onAction: onOpen,
        ),
        const SizedBox(height: 12),
        _SurfaceCard(
          child: Column(
            children: [
              for (var index = 0; index < entries.length; index++) ...[
                _DashboardSavingsTile(entry: entries[index], isTamil: isTamil),
                if (index < entries.length - 1)
                  const Divider(height: 1, indent: 42),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _DashboardSavingsTile extends StatelessWidget {
  const _DashboardSavingsTile({
    required this.entry,
    required this.isTamil,
  });

  final SavingsEntry entry;
  final bool isTamil;

  @override
  Widget build(BuildContext context) {
    final amount = _money(context, entry.amount);
    return Semantics(
      label: '${entry.name}, $amount',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    entry.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                Text(
                  amount,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            if (entry.targetAmount != null && entry.targetAmount! > 0) ...[
              const SizedBox(height: 7),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: entry.progress,
                  minHeight: 6,
                  backgroundColor: _softAccent(context),
                  color: _success,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isTamil
                    ? '${(entry.progress * 100).round()}% • இலக்கு ${_money(context, entry.targetAmount!)}'
                    : '${(entry.progress * 100).round()}% • Target ${_money(context, entry.targetAmount!)}',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DashboardActivityPage extends StatefulWidget {
  const _DashboardActivityPage({
    required this.entries,
    required this.isTamil,
    required this.onTap,
  });

  final List<DashboardActivityEntry> entries;
  final bool isTamil;
  final ValueChanged<DashboardActivityEntry> onTap;

  @override
  State<_DashboardActivityPage> createState() => _DashboardActivityPageState();
}

class _DashboardActivityPageState extends State<_DashboardActivityPage> {
  String _query = '';
  String _filter = 'all';

  String _tr(String ta, String en) => widget.isTamil ? ta : en;

  @override
  Widget build(BuildContext context) {
    final entries = widget.entries.where((entry) {
      final matchesType = _filter == 'all' || entry.category == _filter;
      return matchesType &&
          entry.person.toLowerCase().contains(_query.toLowerCase());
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
                      value: 'all',
                      label: Text(_tr('அனைத்தும்', 'All')),
                    ),
                    ButtonSegment(
                      value: 'interest',
                      label: Text(_tr('வட்டி', 'Interest')),
                    ),
                    ButtonSegment(
                      value: 'principal',
                      label: Text(_tr('முதல்தொகை', 'Principal')),
                    ),
                    ButtonSegment(
                      value: 'emi',
                      label: Text(_tr('EMI', 'EMI')),
                    ),
                    ButtonSegment(
                      value: 'settlement',
                      label: Text(_tr('மீட்பு', 'Settlement')),
                    ),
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
                    'தேர்ந்தபட்ட வடிப்பானில் பதிவுகள் இல்லை.',
                    'No records match the selected filter.',
                  ),
                )
              else
                _SurfaceCard(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    children: [
                      for (var index = 0; index < entries.length; index++) ...[
                        _DashboardActivityTile(
                          entry: entries[index],
                          isTamil: widget.isTamil,
                          onTap: () => widget.onTap(entries[index]),
                        ),
                        if (index < entries.length - 1)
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

class _DashboardPaymentTarget {
  const _DashboardPaymentTarget({
    required this.kind,
    required this.id,
  });

  final DashboardAccountKind kind;
  final String id;
}

Future<void> _pickDashboardAccountForPayment(
  BuildContext context, {
  required List<Loan> loans,
  required List<EmiLoan> emiLoans,
  required List<CollectionLoan> collectionLoans,
  required bool isTamil,
  required ValueChanged<Loan> onLoanPayment,
  required ValueChanged<EmiLoan> onEmiPayment,
  required ValueChanged<CollectionLoan> onCollectionPayment,
}) async {
  final target = await showModalBottomSheet<_DashboardPaymentTarget>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isTamil ? 'கணக்கைத் தேர்ந்தெடுக்கவும்' : 'Choose an account',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  if (loans.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 6, bottom: 4),
                      child: Text(
                        isTamil ? 'சாதாரண கடன்கள்' : 'Regular loans',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  for (final item in loans)
                    ListTile(
                      leading: CircleAvatar(
                        child: Text(_initial(item.person)),
                      ),
                      title: Text(item.person),
                      subtitle: Text(_money(context, item.outstanding)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.pop(
                        sheetContext,
                        _DashboardPaymentTarget(
                          kind: DashboardAccountKind.loan,
                          id: item.id,
                        ),
                      ),
                    ),
                  if (emiLoans.isNotEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 10, bottom: 4),
                      child: Text(
                        'EMI',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  for (final item in emiLoans)
                    ListTile(
                      leading: CircleAvatar(
                        child: Text(_initial(item.person)),
                      ),
                      title: Text(item.person),
                      subtitle: Text(_money(context, item.outstandingBalance)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.pop(
                        sheetContext,
                        _DashboardPaymentTarget(
                          kind: DashboardAccountKind.emi,
                          id: item.id,
                        ),
                      ),
                    ),
                  if (collectionLoans.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 10, bottom: 4),
                      child: Text(
                        isTamil
                            ? 'வார/மாத வசூல்'
                            : 'Weekly / monthly collection',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  for (final item in collectionLoans)
                    ListTile(
                      leading: CircleAvatar(
                        child: Text(_initial(item.person)),
                      ),
                      title: Text(item.person),
                      subtitle: Text(_money(context, item.outstandingBalance)),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.pop(
                        sheetContext,
                        _DashboardPaymentTarget(
                          kind: DashboardAccountKind.collection,
                          id: item.id,
                        ),
                      ),
                    ),
                  if (loans.isEmpty &&
                      emiLoans.isEmpty &&
                      collectionLoans.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                      child: Text(
                        isTamil
                            ? 'முதலில் ஒரு கணக்கைச் சேர்க்கவும்.'
                            : 'Add an account first.',
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
  if (target == null) return;
  if (target.kind == DashboardAccountKind.loan) {
    for (final item in loans) {
      if (item.id == target.id) {
        onLoanPayment(item);
        return;
      }
    }
    return;
  }
  if (target.kind == DashboardAccountKind.emi) {
    for (final item in emiLoans) {
      if (item.id == target.id) {
        onEmiPayment(item);
        return;
      }
    }
    return;
  }
  for (final item in collectionLoans) {
    if (item.id == target.id) {
      onCollectionPayment(item);
      return;
    }
  }
}

Future<void> _showDashboardNotifications(
  BuildContext context,
  DashboardSnapshot snapshot,
  bool isTamil,
) async {
  final overdue = snapshot.dueItems.where((item) => item.isOverdue).toList();
  final upcoming = snapshot.dueItems
      .where((item) => !item.isOverdue)
      .where(
        (item) => item.dueDate.difference(snapshot.asOf).inDays <= 7,
      )
      .toList();
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SectionSheetHeader(
              title: isTamil ? 'அறிவிப்புகள்' : 'Notifications',
              subtitle: isTamil
                  ? 'நிலுவை மற்றும் வரவிருக்கும் தேதிகள்'
                  : 'Overdue and upcoming dues',
            ),
            const SizedBox(height: 10),
            if (overdue.isEmpty && upcoming.isEmpty)
              _PremiumEmptyState(
                title:
                    isTamil ? 'புதிய அறிவிப்பு இல்லை' : 'You are all caught up',
                subtitle: isTamil
                    ? 'தற்போது நிலுவை அல்லது அடுத்த 7 நாள் நினைவூட்டல் இல்லை.'
                    : 'No overdue or next-7-day reminders.',
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final item in overdue)
                      _DashboardNotificationTile(
                        item: item,
                        isTamil: isTamil,
                        overdue: true,
                      ),
                    for (final item in upcoming)
                      _DashboardNotificationTile(
                        item: item,
                        isTamil: isTamil,
                        overdue: false,
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _DashboardNotificationTile extends StatelessWidget {
  const _DashboardNotificationTile({
    required this.item,
    required this.isTamil,
    required this.overdue,
  });

  final DashboardDueItem item;
  final bool isTamil;
  final bool overdue;

  @override
  Widget build(BuildContext context) => ListTile(
        leading: CircleAvatar(
          backgroundColor: overdue ? const Color(0xFFFFE8E8) : _softAccent(context),
          child: Icon(
            overdue ? Icons.warning_amber_rounded : Icons.event_outlined,
            color: overdue ? const Color(0xFFDC3C3C) : _accent(context),
          ),
        ),
        title: Text(
          item.person,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${_dashboardAccountKindText(item.kind, isTamil)} • '
          '${_dashboardDueDateText(item.dueDate, isTamil)}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 110),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              _money(context, item.amount),
              maxLines: 1,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ),
      );
}
