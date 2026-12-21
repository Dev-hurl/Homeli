import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:homeli/core/features/lister%20role/models/listing_step_two_model.dart';
import 'package:homeli/core/features/lister%20role/presentation/screens/listing_draft.dart';
import 'package:homeli/core/features/lister%20role/presentation/widgets/listing_flow_widgets.dart';
import 'package:homeli/core/widgets/custom_text_form_field.dart';

class ListingSpecCard extends StatelessWidget {
  final String label;
  final IconData icon;
  final num value;
  final String caption;
  final VoidCallback onMinus;
  final VoidCallback onPlus;

  const ListingSpecCard({
    super.key,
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
              _ListingStepperButton(icon: Icons.remove, onTap: onMinus),
              Text(
                display,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              _ListingStepperButton(icon: Icons.add, onTap: onPlus),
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

class _ListingStepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _ListingStepperButton({required this.icon, required this.onTap});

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

class ListingFeeRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? badge;
  final Widget trailing;

  const ListingFeeRow({
    super.key,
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

class ListingSpecsGrid extends StatelessWidget {
  final ListingDraft draft;

  const ListingSpecsGrid({super.key, required this.draft});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: ListingSpecCard(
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
              child: ListingSpecCard(
                label: 'BATHROOMS',
                icon: Icons.shower_outlined,
                value: draft.bathrooms,
                caption: 'Fitted + guest WC',
                onMinus: () => draft.update(
                  () => draft.bathrooms = draft.bathrooms >= 0.5
                      ? draft.bathrooms - 0.5
                      : 0,
                ),
                onPlus: () => draft.update(() => draft.bathrooms += 0.5),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: ListingSpecCard(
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
              child: ListingSpecCard(
                label: 'PARKING',
                icon: Icons.directions_car_outlined,
                value: draft.parking,
                caption: 'Paved compound',
                onMinus: () => draft.update(
                  () =>
                      draft.parking = draft.parking > 0 ? draft.parking - 1 : 0,
                ),
                onPlus: () => draft.update(() => draft.parking++),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class ListingAmenitiesSection extends StatelessWidget {
  final ListingDraft draft;
  final TextEditingController customController;
  final VoidCallback onAdd;

  const ListingAmenitiesSection({
    super.key,
    required this.draft,
    required this.customController,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
        ...ListingStepTwoData.amenities.map((option) {
          final selected = draft.amenities.contains(option.title);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: GestureDetector(
              onTap: () => draft.update(
                () => selected
                    ? draft.amenities.remove(option.title)
                    : draft.amenities.add(option.title),
              ),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: colorScheme.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: selected ? colorScheme.primary : Colors.transparent,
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
                            option.title,
                            style: textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            option.description,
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
                    Icon(option.icon, size: 20, color: colorScheme.secondary),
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
                    child: CustomTextFormField(
                      controller: customController,
                      hintText: 'e.g. Swimming Pool, Gazebo, Maid\'s Quarters',
                      onSubmitted: (_) => onAdd(),
                      decoration: listingFieldDecoration(context),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: onAdd,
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
                          label: Text(name, style: textTheme.labelMedium),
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
      ],
    );
  }
}

class ListingPriceSection extends StatelessWidget {
  final ListingDraft draft;
  final TextEditingController priceController;
  final bool editingPrice;
  final VoidCallback onToggleEditing;

  const ListingPriceSection({
    super.key,
    required this.draft,
    required this.priceController,
    required this.editingPrice,
    required this.onToggleEditing,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final sym = currencySymbol(draft.currency);
    String money(int value) => '$sym${formatMoney(value)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FlowSectionTitle(
          title: 'Pricing & Financial Breakdown',
          subtitle: 'Define primary rent and all statutory/agency charges for total tenant transparency.',
          trailing: ListingCurrencySelector(draft: draft),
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
                    onTap: onToggleEditing,
                    child: Row(
                      children: [
                        Icon(
                          editingPrice ? Icons.check : Icons.edit_outlined,
                          size: 14,
                          color: colorScheme.secondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          editingPrice ? 'Done' : 'Edit',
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
              if (editingPrice)
                CustomTextFormField(
                  controller: priceController,
                  hintText: '0',
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
                  onChanged: (value) => draft.update(
                    () => draft.basePrice = int.tryParse(value) ?? 0,
                  ),
                  onSubmitted: (_) => onToggleEditing(),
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
                children: ListingStepTwoData.paymentTerms.map((term) {
                  final selected = draft.paymentTerm == term;
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: term == ListingStepTwoData.paymentTerms.last
                            ? 0
                            : 8,
                      ),
                      child: GestureDetector(
                        onTap: () =>
                            draft.update(() => draft.paymentTerm = term),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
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
      ],
    );
  }
}

class ListingCurrencySelector extends StatelessWidget {
  final ListingDraft draft;

  const ListingCurrencySelector({super.key, required this.draft});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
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
              onTap: () => draft.update(() => draft.currency = code),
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
    );
  }
}

class ListingFeeSummary extends StatelessWidget {
  final ListingDraft draft;
  final TextEditingController serviceController;

  const ListingFeeSummary({
    super.key,
    required this.draft,
    required this.serviceController,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final sym = currencySymbol(draft.currency);
    String money(int value) => '$sym${formatMoney(value)}';

    return Container(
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
          ListingFeeRow(
            title: 'Base Annual Rent',
            trailing: Text(
              money(draft.basePrice),
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ListingFeeRow(
            title: 'Caution Fee (10% Security Deposit)',
            subtitle: 'Refundable via Homeli Escrow vault',
            trailing: Text(
              money(draft.cautionFee),
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ListingFeeRow(
            title: 'Service Charge Fee',
            subtitle: 'Estate security, communal power & waste',
            trailing: SizedBox(
              width: 130,
              child: CustomTextFormField(
                controller: serviceController,
                hintText: '0',
                textAlign: TextAlign.end,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: InputDecoration(
                  isDense: true,
                  prefixText: sym,
                  hintText: '0',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onChanged: (value) => draft.update(
                  () => draft.serviceCharge = int.tryParse(value) ?? 0,
                ),
              ),
            ),
          ),
          ListingFeeRow(
            title: 'Agent Legal & Documentation (10%)',
            subtitle: 'Tenancy deed stamp duty & registration',
            trailing: Text(
              money(draft.agentFee),
              style: textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          ListingFeeRow(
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
    );
  }
}

class ListingInspectionSection extends StatelessWidget {
  final ListingDraft draft;

  const ListingInspectionSection({super.key, required this.draft});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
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
                onChanged: (value) =>
                    draft.update(() => draft.openForInspection = value),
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
              children: ListingStepTwoData.viewingDays.map((day) {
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
              children: ListingStepTwoData.viewingWindows.map((window) {
                final selected = draft.viewingWindows.contains(window.title);
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: window == ListingStepTwoData.viewingWindows.last
                          ? 0
                          : 8,
                    ),
                    child: GestureDetector(
                      onTap: () => draft.update(
                        () => selected
                            ? draft.viewingWindows.remove(window.title)
                            : draft.viewingWindows.add(window.title),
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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    window.title,
                                    style: textTheme.labelMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    window.hours,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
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
    );
  }
}
