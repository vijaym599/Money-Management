part of 'premium_ui.dart';

class _SavingsPage extends StatefulWidget {
  const _SavingsPage({
    required this.savings,
    required this.isTamil,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
    required this.onUpdateAmount,
  });

  final List<SavingsEntry> savings;
  final bool isTamil;
  final VoidCallback onAdd;
  final ValueChanged<SavingsEntry> onEdit;
  final ValueChanged<SavingsEntry> onDelete;
  final Future<void> Function(SavingsEntry entry, double amount) onUpdateAmount;

  @override
  State<_SavingsPage> createState() => _SavingsPageState();
}

class _SavingsPageState extends State<_SavingsPage> {
  String _query = '';
  String _typeFilter = 'all';
  String _sort = 'recent';

  String _tr(String tamil, String english) => widget.isTamil ? tamil : english;

  Future<void> _updateAmount(BuildContext context, SavingsEntry entry) async {
    final controller = TextEditingController(
      text: entry.amount % 1 == 0
          ? entry.amount.toStringAsFixed(0)
          : entry.amount.toStringAsFixed(2),
    );
    final formKey = GlobalKey<FormState>();
    final result = await showDialog<double>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_tr('தொகையைப் புதுப்பி', 'Update amount')),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: _tr('புதிய தொகை (₹)', 'New amount (₹)'),
              prefixIcon: const Icon(Icons.currency_rupee_rounded),
            ),
            validator: (value) {
              final amount = double.tryParse(value?.trim() ?? '');
              return amount == null || !amount.isFinite || amount < 0
                  ? _tr('சரியான தொகையை உள்ளிடவும்', 'Enter a valid amount')
                  : null;
            },
            onFieldSubmitted: (_) {
              if (formKey.currentState!.validate()) {
                Navigator.pop(
                  dialogContext,
                  double.parse(controller.text.trim()),
                );
              }
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(_tr('ரத்து', 'Cancel')),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(
                  dialogContext,
                  double.parse(controller.text.trim()),
                );
              }
            },
            child: Text(_tr('சேமி', 'Save')),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result == null) return;
    await widget.onUpdateAmount(entry, result);
  }

  @override
  Widget build(BuildContext context) {
    final savings = widget.savings;
    final isTamil = widget.isTamil;
    final onAdd = widget.onAdd;
    final onEdit = widget.onEdit;
    final onDelete = widget.onDelete;
    final total = savings.fold<double>(0, (sum, entry) => sum + entry.amount);
    final targetTotal = savings
        .where((entry) => entry.targetAmount != null)
        .fold<double>(0, (sum, entry) => sum + entry.targetAmount!);
    final targetSaved = savings
        .where((entry) => entry.targetAmount != null)
        .fold<double>(0, (sum, entry) => sum + entry.amount);
    final groups = <String, double>{};
    for (final entry in savings) {
      groups.update(
        entry.type,
        (amount) => amount + entry.amount,
        ifAbsent: () => entry.amount,
      );
    }
    final grouped = groups.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final query = _query.toLowerCase();
    final visible = savings.where((entry) {
      final matchesQuery = query.isEmpty ||
          entry.name.toLowerCase().contains(query) ||
          entry.note.toLowerCase().contains(query);
      final matchesType = _typeFilter == 'all' || entry.type == _typeFilter;
      return matchesQuery && matchesType;
    }).toList();
    if (_sort == 'amount') {
      visible.sort((a, b) => b.amount.compareTo(a.amount));
    } else if (_sort == 'name') {
      visible.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
    } else {
      visible.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    }

    return _PageScroll(
      storageId: 'savings',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _TopHeader(
            title: _tr('சேமிப்புகள்', 'Savings'),
            subtitle: _tr(
              '${savings.length} உள்ளூர் பதிவுகள்',
              '${savings.length} local records',
            ),
            trailing: IconButton.filledTonal(
              tooltip: _tr('சேமிப்பைச் சேர்', 'Add savings'),
              onPressed: onAdd,
              icon: const Icon(Icons.add_rounded),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0F9D84), Color(0xFF087A69)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x3316A085),
                  blurRadius: 24,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tr('மொத்த சேமிப்பு', 'Total savings'),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: .75),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _money(context, total),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (targetTotal > 0) ...[
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _tr('இலக்கு முன்னேற்றம்', 'Goal progress'),
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: .76),
                          ),
                        ),
                      ),
                      Text(
                        '${(targetSaved / targetTotal * 100).clamp(0, 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: (targetSaved / targetTotal).clamp(0, 1),
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(8),
                    backgroundColor: Colors.white.withValues(alpha: .2),
                    valueColor:
                        const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    '${_money(context, targetSaved)} / ${_money(context, targetTotal)}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: .82),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (grouped.isNotEmpty) ...[
            const SizedBox(height: 24),
            _SectionHeading(
              title: _tr('எங்கே சேமிக்கப்பட்டுள்ளது', 'Where it is saved'),
            ),
            const SizedBox(height: 12),
            _ResponsiveSummaryGrid(
              children: [
                for (final group in grouped)
                  _MetricCard(
                    label: _savingsTypeLabel(group.key, isTamil),
                    value: _money(context, group.value),
                    icon: _savingsTypeIcon(group.key),
                    color: _savingsTypeColor(context, group.key),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 26),
          _SectionHeading(
            title: _tr('சேமிப்பு பதிவுகள்', 'Savings records'),
          ),
          if (savings.isNotEmpty) ...[
            const SizedBox(height: 12),
            TextField(
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: InputDecoration(
                hintText: _tr('சேமிப்பைத் தேடுங்கள்', 'Search savings'),
                prefixIcon: const Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _typeFilter,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: _tr('வகை', 'Type'),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'all',
                        child: Text(_tr('அனைத்தும்', 'All')),
                      ),
                      for (final type in savingsEntryTypes)
                        DropdownMenuItem(
                          value: type,
                          child: Text(_savingsTypeLabel(type, isTamil)),
                        ),
                    ],
                    onChanged: (value) =>
                        setState(() => _typeFilter = value ?? 'all'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _sort,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: _tr('வரிசை', 'Sort'),
                    ),
                    items: [
                      DropdownMenuItem(
                        value: 'recent',
                        child: Text(_tr('சமீபத்தியது', 'Recent')),
                      ),
                      DropdownMenuItem(
                        value: 'amount',
                        child: Text(_tr('தொகை', 'Amount')),
                      ),
                      DropdownMenuItem(
                        value: 'name',
                        child: Text(_tr('பெயர்', 'Name')),
                      ),
                    ],
                    onChanged: (value) =>
                        setState(() => _sort = value ?? 'recent'),
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          if (savings.isEmpty)
            _PremiumEmptyState(
              title: _tr(
                  'இன்னும் சேமிப்பு பதிவுகள் இல்லை', 'No savings records yet'),
              subtitle: _tr(
                'உங்கள் பணம் எங்கே, எவ்வளவு உள்ளது என்பதை பாதுகாப்பாக கண்காணிக்க முதல் பதிவைச் சேர்க்கவும்.',
                'Add your first record to safely track where your money is and how much you have.',
              ),
              actionLabel: _tr('சேமிப்பைச் சேர்', 'Add savings'),
              onAction: onAdd,
            )
          else if (visible.isEmpty)
            _PremiumEmptyState(
              title: _tr('பொருந்தும் பதிவுகள் இல்லை', 'No matching records'),
              subtitle: _tr(
                'தேடல் அல்லது வகையை மாற்றி முயற்சிக்கவும்.',
                'Try a different search or type filter.',
              ),
            )
          else
            for (final entry in visible)
              _SavingsEntryCard(
                entry: entry,
                isTamil: isTamil,
                onEdit: () => onEdit(entry),
                onDelete: () => onDelete(entry),
                onUpdateAmount: () => _updateAmount(context, entry),
              ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }
}

class _SavingsEntryCard extends StatelessWidget {
  const _SavingsEntryCard({
    required this.entry,
    required this.isTamil,
    required this.onEdit,
    required this.onDelete,
    required this.onUpdateAmount,
  });

  final SavingsEntry entry;
  final bool isTamil;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onUpdateAmount;

  String _tr(String tamil, String english) => isTamil ? tamil : english;

  @override
  Widget build(BuildContext context) {
    final daysSinceUpdate = DateTime.now().difference(entry.updatedAt).inDays;
    final needsReview = daysSinceUpdate >= 90;
    final color = _savingsTypeColor(context, entry.type);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _SurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(_savingsTypeIcon(entry.type), color: color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entry.name,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(
                        _savingsTypeLabel(entry.type, isTamil),
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: _tr('மேலும்', 'More'),
                  onSelected: (value) {
                    if (value == 'amount') onUpdateAmount();
                    if (value == 'edit') onEdit();
                    if (value == 'delete') onDelete();
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'amount',
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.edit_note_rounded),
                        title: Text(_tr('தொகை புதுப்பி', 'Update amount')),
                      ),
                    ),
                    PopupMenuItem(
                      value: 'edit',
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.edit_outlined),
                        title: Text(_tr('திருத்து', 'Edit')),
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.delete_outline_rounded),
                        title: Text(_tr('நீக்கு', 'Delete')),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Tooltip(
              message: _tr(
                'தொகையைப் புதுப்பிக்க தட்டவும்',
                'Tap the amount to update it',
              ),
              child: InkWell(
                onTap: onUpdateAmount,
                borderRadius: BorderRadius.circular(10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _money(context, entry.amount),
                            maxLines: 1,
                            style: const TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.edit_note_rounded,
                        size: 20,
                        color: color.withValues(alpha: .8),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (entry.targetAmount != null) ...[
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: entry.progress,
                minHeight: 7,
                borderRadius: BorderRadius.circular(8),
                color: color,
                backgroundColor: color.withValues(alpha: .12),
              ),
              const SizedBox(height: 6),
              Text(
                '${_tr('இலக்கு', 'Target')}: ${_money(context, entry.targetAmount!)}  •  ${(entry.progress * 100).toStringAsFixed(0)}%',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            if (entry.note.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(entry.note, style: Theme.of(context).textTheme.bodySmall),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(
                  needsReview
                      ? Icons.warning_amber_rounded
                      : Icons.verified_outlined,
                  size: 16,
                  color: needsReview ? _warning : _success,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    needsReview
                        ? _tr(
                            '90 நாட்களுக்கு மேல் ஆகிவிட்டது — தொகையை சரிபார்க்கவும்',
                            'Over 90 days old — review this balance')
                        : '${_tr('புதுப்பித்தது', 'Updated')}: ${DateFormat('d MMM yyyy', isTamil ? 'ta' : 'en').format(entry.updatedAt)}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: needsReview ? _warning : null,
                          fontWeight: FontWeight.w600,
                        ),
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

String _savingsTypeLabel(String type, bool isTamil) => switch (type) {
      'bank' => isTamil ? 'வங்கி கணக்கு' : 'Bank account',
      'cash' => isTamil ? 'கையிருப்பு பணம்' : 'Cash',
      'fixed_deposit' => isTamil ? 'நிலையான வைப்பு' : 'Fixed deposit',
      'recurring_deposit' => isTamil ? 'தொடர் வைப்பு' : 'Recurring deposit',
      'digital_wallet' => isTamil ? 'டிஜிட்டல் வாலெட்' : 'Digital wallet',
      'gold' => isTamil ? 'தங்கம்' : 'Gold',
      'chit_fund' => isTamil ? 'சிட்டு ஃபண்ட்' : 'Chit fund',
      'post_office' => isTamil ? 'தபால் அலுவலகம்' : 'Post office',
      'mutual_fund' => isTamil ? 'மியூச்சுவல் ஃபண்ட்' : 'Mutual fund',
      'property' => isTamil ? 'சொத்து' : 'Property',
      _ => isTamil ? 'மற்றவை' : 'Other',
    };

IconData _savingsTypeIcon(String type) => switch (type) {
      'bank' => Icons.account_balance_outlined,
      'cash' => Icons.payments_outlined,
      'fixed_deposit' => Icons.lock_clock_outlined,
      'recurring_deposit' => Icons.autorenew_rounded,
      'digital_wallet' => Icons.account_balance_wallet_outlined,
      'gold' => Icons.workspace_premium_outlined,
      'chit_fund' => Icons.diversity_3_outlined,
      'post_office' => Icons.local_post_office_outlined,
      'mutual_fund' => Icons.show_chart_rounded,
      'property' => Icons.home_work_outlined,
      _ => Icons.savings_outlined,
    };

Color _savingsTypeColor(BuildContext context, String type) => switch (type) {
      'bank' => _accent(context),
      'cash' => _success,
      'fixed_deposit' => const Color(0xFF7E57C2),
      'recurring_deposit' => const Color(0xFF00838F),
      'digital_wallet' => _warning,
      'gold' => const Color(0xFFB8860B),
      'chit_fund' => const Color(0xFF8E24AA),
      'post_office' => const Color(0xFFD32F2F),
      'mutual_fund' => const Color(0xFF00897B),
      'property' => const Color(0xFF5D4037),
      _ => const Color(0xFF607D8B),
    };
