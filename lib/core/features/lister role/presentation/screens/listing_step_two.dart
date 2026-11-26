import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:homeli/core/features/lister%20role/presentation/screens/listing_draft.dart';
import 'package:homeli/core/features/lister%20role/presentation/widgets/listing_flow_widgets.dart';
import 'package:provider/provider.dart';

class ListingStepTwoScreen extends StatefulWidget {
  final VoidCallback onBack;
  const ListingStepTwoScreen({super.key, required this.onBack});

  @override
  State<ListingStepTwoScreen> createState() => _ListingStepTwoScreenState();
}

class _ListingStepTwoScreenState extends State<ListingStepTwoScreen> {
  static const _amenityOptions = [
    (
      'High-grade POP Ceiling with Ambient LED Cove',
      'Architectural layered ceiling, perimeter wall lighting and dimmable ambient cove.',
      Icons.lightbulb_outline,
    ),
    (
      'Automated Motorized Security Gate + Intercom',
      'Remote sensors, two-way audio gate station and keypad override.',
      Icons.meeting_room_outlined,
    ),
    (
      'Fitted Italian Cabinetry & Quartz Pantry',
      'Soft-close joinery, high-capacity dry pantry and quartz worktops.',
      Icons.kitchen_outlined,
    ),
    (
      'Full Architectural POP Wall Moulding & Niches',
      'Bespoke wall accents and integrated gallery lighting.',
      Icons.photo_library_outlined,
    ),
    (
      'Water Treatment Plant / Reverse Osmosis',
      'Multi-stage borehole purification & sediment filtration.',
      Icons.water_drop_outlined,
    ),
    (
      'Inverter / Solar Backup Pre-wiring Conduit',
      'Dedicated battery trunking and ATS panel for seamless switchover.',
      Icons.solar_power_outlined,
    ),
    (
      'Dedicated Transformer (500kVA)',
      'Independent feeder line minimizing local grid outages.',
      Icons.bolt,
    ),
  ];

  static const _paymentTerms = ['Annually', 'Bi-annually', 'Monthly'];
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _windows = [
    ('Morning Slot', '10:00am - 1:00pm'),
    ('Afternoon Slot', '2:00pm - 5:00pm'),
  ];

  final _customAmenityController = TextEditingController();
  final _priceController = TextEditingController();
  final _serviceController = TextEditingController();
  bool _editingPrice = true;

  ListingDraft get _draft => context.read<ListingDraft>();

  @override
  void dispose() {
    _customAmenityController.dispose();
    _priceController.dispose();
    _serviceController.dispose();
    super.dispose();
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _addCustomAmenity() {
    final text = _customAmenityController.text.trim();
    final draft = _draft;
    if (text.isEmpty || draft.customAmenities.contains(text)) return;
    draft.update(() => draft.customAmenities.add(text));
    _customAmenityController.clear();
  }

  void _publish() {
    final d = _draft;
    final problems = <String>[
      if (d.basePrice <= 0) 'a base price',
      if (d.openForInspection && d.viewingDays.isEmpty)
        'at least one viewing day',
      if (d.openForInspection && d.viewingWindows.isEmpty)
        'at least one viewing window',
    ];
    if (problems.isNotEmpty) {
      _snack('Still needed: ${problems.join(', ')}.');
      return;
    }
    // TODO: upload photos to storage, insert the listing, set status = 'active'
    _snack('Publishing is not wired to Supabase yet.');
  }

  String? _savedLabel(DateTime? savedAt) {
    if (savedAt == null) return null;
    final minutes = DateTime.now().difference(savedAt).inMinutes;
    return minutes < 1 ? 'Draft saved just now' : 'Draft saved ${minutes}m ago';
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final draft = context.watch<ListingDraft>();
    final sym = currencySymbol(draft.currency);
    String money(int v) => '$sym${formatMoney(v)}';
    final savedLabel = _savedLabel(draft.lastSavedAt);
    final activeUnits = [
      draft.bedrooms,
      draft.bathrooms,
      draft.kitchens,
      draft.parking,
    ].where((v) => v > 0).length;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'STEP 2 OF 2: SPECS, CUSTOM AMENITIES & PRICING',
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.secondary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (savedLabel != null)
                        Row(
                          children: [
                            Icon(
                              Icons.check_circle_outline,
                              size: 14,
                              color: colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              savedLabel,
                              style: textTheme.labelSmall?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const StepProgressBar(filled: 1, total: 1),
                  const SizedBox(height: 20),
                  Text(
                    'Specs, Amenities & Pricing',
                    style: textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Configure verified architectural proportions, luxury bespoke inclusions, and total seeker move-in breakdown.',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 24),
                  FlowSectionTitle(
                    title: 'Core Space Specifications',
                    trailing: Text(
                      '$activeUnits UNITS ACTIVE',
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.secondary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _SpecCard(
                          label: 'BEDROOMS',
                          icon: Icons.bed_outlined,
                          value: draft.bedrooms,
                          caption: 'Ensuite rooms',
                          onMinus: () => draft.update(
                            () => draft.bedrooms = draft.bedrooms > 0
                                ? draft.bedrooms - 1
                                : 0,
                          ),
                          onPlus: () => draft.update(() => draft.bedrooms++),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SpecCard(
                          label: 'BATHROOMS',
                          icon: Icons.shower_outlined,
                          value: draft.bathrooms,
                          caption: 'Fitted + guest WC',
                          onMinus: () => draft.update(
                            () => draft.bathrooms = draft.bathrooms >= 0.5
                                ? draft.bathrooms - 0.5
                                : 0,
                          ),
                          onPlus: () =>
                              draft.update(() => draft.bathrooms += 0.5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _SpecCard(
                          label: 'KITCHEN',
                          icon: Icons.kitchen_outlined,
                          value: draft.kitchens,
                          caption: 'Heat extractor',
                          onMinus: () => draft.update(
                            () => draft.kitchens = draft.kitchens > 0
                                ? draft.kitchens - 1
                                : 0,
                          ),
                          onPlus: () => draft.update(() => draft.kitchens++),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SpecCard(
                          label: 'PARKING',
                          icon: Icons.directions_car_outlined,
                          value: draft.parking,
                          caption: 'Paved compound',
                          onMinus: () => draft.update(
                            () => draft.parking = draft.parking > 0
                                ? draft.parking - 1
                                : 0,
                          ),
                          onPlus: () => draft.update(() => draft.parking++),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  FlowSectionTitle(
                    title: 'Custom Amenities & Fittings',
                    subtitle: 'Select pre-verified mechanical, electrical, and structural finishing elements:',
                    trailing: Text(
                      'Architectural Grade',
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._amenityOptions.map((option) {
                    final (title, description, icon) = option;
                    final selected = draft.amenities.contains(title);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GestureDetector(
                        onTap: () => draft.update(
                          () => selected
                              ? draft.amenities.remove(title)
                              : draft.amenities.add(title),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: colorScheme.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: selected
                                  ? colorScheme.primary
                                  : Colors.transparent,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                selected
                                    ? Icons.check_box
                                    : Icons.check_box_outline_blank,
                                color: selected
                                    ? colorScheme.primary
                                    : colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      style: textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      description,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.labelSmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                icon,
                                size: 20,
                                color: colorScheme.secondary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.add_circle_outline,
                              size: 20,
                              color: colorScheme.secondary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Add Custom Amenity / Specification',
                              style: textTheme.labelLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: TextField(
                                controller: _customAmenityController,
                                onSubmitted: (_) => _addCustomAmenity(),
                                decoration: listingFieldDecoration(
                                  context,
                                  hint: 'e.g. Swimming Pool, Gazebo, Maid\'s Quarters',
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            FilledButton(
                              onPressed: _addCustomAmenity,
                              style: FilledButton.styleFrom(
                                backgroundColor: colorScheme.primary,
                                foregroundColor: Colors.black,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              child: const Text('Add'),
                            ),
                          ],
                        ),
                        if (draft.customAmenities.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: draft.customAmenities
                                .map(
                                  (name) => InputChip(
                                    label: Text(
                                      name,
                                      style: textTheme.labelMedium,
                                    ),
                                    onDeleted: () => draft.update(
                                      () => draft.customAmenities.remove(name),
                                    ),
                                    backgroundColor: colorScheme.surface,
                                    side: BorderSide.none,
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  FlowSectionTitle(
                    title: 'Pricing & Financial Breakdown',
                    trailing: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (final (code, label) in const [
                            ('NGN', '₦ NGN'),
                            ('USD', '\$ USD'),
                          ])
                            GestureDetector(
                              onTap: () =>
                                  draft.update(() => draft.currency = code),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: draft.currency == code
                                      ? colorScheme.surface
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  label,
                                  style: textTheme.labelSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    subtitle: 'Define primary rent and all statutory/agency charges for total tenant transparency.',
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'BASE ANNUAL LISTING PRICE',
                                style: textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => setState(
                                () => _editingPrice = !_editingPrice,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _editingPrice
                                        ? Icons.check
                                        : Icons.edit_outlined,
                                    size: 14,
                                    color: colorScheme.secondary,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    _editingPrice ? 'Done' : 'Edit',
                                    style: textTheme.labelMedium?.copyWith(
                                      color: colorScheme.secondary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        if (_editingPrice)
                          TextField(
                            controller: _priceController,
                            autofocus: true,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            style: textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                            decoration: InputDecoration(
                              prefixText: sym,
                              hintText: '0',
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                            onChanged: (v) => draft.update(
                              () => draft.basePrice = int.tryParse(v) ?? 0,
                            ),
                            onSubmitted: (_) =>
                                setState(() => _editingPrice = false),
                          )
                        else
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Flexible(
                                child: Text(
                                  money(draft.basePrice),
                                  overflow: TextOverflow.ellipsis,
                                  style: textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  '/ year',
                                  style: textTheme.labelMedium?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        const SizedBox(height: 6),
                        Text(
                          'Breakdown: ${money(draft.monthlyEquivalent)} / mo equivalent',
                          style: textTheme.labelMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'ACCEPTED PAYMENT TERM',
                          style: textTheme.labelSmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: _paymentTerms.map((term) {
                            final selected = draft.paymentTerm == term;
                            return Expanded(
                              child: Padding(
                                padding: EdgeInsets.only(
                                  right: term == _paymentTerms.last ? 0 : 8,
                                ),
                                child: GestureDetector(
                                  onTap: () => draft.update(
                                    () => draft.paymentTerm = term,
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 12,
                                    ),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: selected
                                          ? colorScheme.secondary
                                          : colorScheme.surfaceContainerHigh,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      term,
                                      style: textTheme.labelMedium?.copyWith(
                                        color: selected
                                            ? colorScheme.onSecondary
                                            : colorScheme.onSurface,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Statutory & Move-in Fee Structure',
                                style: textTheme.bodyLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Text(
                              'TRANSPARENT\nESCROW',
                              textAlign: TextAlign.end,
                              style: textTheme.labelSmall?.copyWith(
                                color: colorScheme.secondary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _FeeRow(
                          title: 'Base Annual Rent',
                          trailing: Text(
                            money(draft.basePrice),
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        _FeeRow(
                          title: 'Caution Fee (10% Security Deposit)',
                          subtitle: 'Refundable via Homeli Escrow vault',
                          trailing: Text(
                            money(draft.cautionFee),
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        _FeeRow(
                          title: 'Service Charge Fee',
                          subtitle: 'Estate security, communal power & waste',
                          trailing: SizedBox(
                            width: 130,
                            child: TextField(
                              controller: _serviceController,
                              textAlign: TextAlign.end,
                              keyboardType: TextInputType.number,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              decoration: InputDecoration(
                                isDense: true,
                                prefixText: sym,
                                hintText: '0',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              onChanged: (v) => draft.update(
                                () =>
                                    draft.serviceCharge = int.tryParse(v) ?? 0,
                              ),
                            ),
                          ),
                        ),
                        _FeeRow(
                          title: 'Agent Legal & Documentation (10%)',
                          subtitle: 'Tenancy deed stamp duty & registration',
                          trailing: Text(
                            money(draft.agentFee),
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        _FeeRow(
                          title: 'Homeli Escrow & Dispute Shield',
                          badge: 'FREE',
                          trailing: Text(
                            '${sym}0.00',
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Divider(height: 28),
                        Row(
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      'Total Move-in Package',
                                      style: textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Icon(
                                    Icons.verified_user_outlined,
                                    size: 16,
                                    color: colorScheme.secondary,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              money(draft.totalMoveIn),
                              style: textTheme.titleMedium?.copyWith(
                                color: colorScheme.secondary,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Total outlay payable by qualified tenant at lease commencement.',
                            style: textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerLow,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'LISTER EXPECTED PAYOUT',
                                      style: textTheme.labelSmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    Text(
                                      'Rent + Caution disbursed post keys handoff',
                                      style: textTheme.labelSmall?.copyWith(
                                        color: colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                money(draft.listerPayout),
                                style: textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.event_available_outlined,
                              color: colorScheme.secondary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Open for Physical Inspection',
                                    style: textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    'Allow vetted seekers to book viewing visits',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch(
                              value: draft.openForInspection,
                              activeThumbColor: colorScheme.primary,
                              onChanged: (v) => draft.update(
                                () => draft.openForInspection = v,
                              ),
                            ),
                          ],
                        ),
                        if (draft.openForInspection) ...[
                          const SizedBox(height: 14),
                          Text(
                            'AVAILABLE VIEWING DAYS',
                            style: textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _days.map((day) {
                              final selected = draft.viewingDays.contains(day);
                              return GestureDetector(
                                onTap: () => draft.update(
                                  () => selected
                                      ? draft.viewingDays.remove(day)
                                      : draft.viewingDays.add(day),
                                ),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? colorScheme.secondary
                                        : colorScheme.surfaceContainerHigh,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    day,
                                    style: textTheme.labelMedium?.copyWith(
                                      color: selected
                                          ? colorScheme.onSecondary
                                          : colorScheme.onSurface,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'PERMITTED WINDOWS',
                            style: textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: _windows.map((window) {
                              final (name, time) = window;
                              final selected = draft.viewingWindows.contains(
                                name,
                              );
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    right: name == _windows.last.$1 ? 0 : 8,
                                  ),
                                  child: GestureDetector(
                                    onTap: () => draft.update(
                                      () => selected
                                          ? draft.viewingWindows.remove(name)
                                          : draft.viewingWindows.add(name),
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: colorScheme.surfaceContainerLow,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: selected
                                              ? colorScheme.primary
                                              : Colors.transparent,
                                          width: 1.5,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            selected
                                                ? Icons.check_box
                                                : Icons.check_box_outline_blank,
                                            size: 20,
                                            color: selected
                                                ? colorScheme.primary
                                                : colorScheme.onSurfaceVariant,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  name,
                                                  style: textTheme.labelMedium
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w700,
                                                      ),
                                                ),
                                                Text(
                                                  time,
                                                  style: textTheme.labelSmall
                                                      ?.copyWith(
                                                        color: colorScheme
                                                            .onSurfaceVariant,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            FlowFooter(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      GestureDetector(
                        onTap: widget.onBack,
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: colorScheme.surfaceContainerHigh,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.arrow_back, size: 20),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: FilledButton(
                          onPressed: _publish,
                          style: FilledButton.styleFrom(
                            backgroundColor: colorScheme.primary,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: Text(
                            'Publish Listing',
                            style: textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.verified_user,
                        size: 12,
                        color: colorScheme.secondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Backed by Homeli \$50k Damage Shield & Escrow Vault',
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SpecCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final num value;
  final String caption;
  final VoidCallback onMinus;
  final VoidCallback onPlus;
  const _SpecCard({
    required this.label,
    required this.icon,
    required this.value,
    required this.caption,
    required this.onMinus,
    required this.onPlus,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final display = value % 1 == 0
        ? value.toInt().toString()
        : value.toString();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Icon(icon, size: 18, color: colorScheme.secondary),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _StepperButton(icon: Icons.remove, onTap: onMinus),
              Text(
                display,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              _StepperButton(icon: Icons.add, onTap: onPlus),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            caption,
            style: textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _StepperButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHigh,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18),
      ),
    );
  }
}

class _FeeRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? badge;
  final Widget trailing;
  const _FeeRow({
    required this.title,
    this.subtitle,
    this.badge,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(child: Text(title, style: textTheme.bodyMedium)),
                    if (badge != null) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.primaryContainer,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          badge!,
                          style: textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          trailing,
        ],
      ),
    );
  }
}
