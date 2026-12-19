import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:homeli/core/features/auth/service/listing_service.dart';
import 'package:homeli/core/features/lister%20role/presentation/screens/listing_draft.dart';
import 'package:homeli/core/features/lister%20role/presentation/widgets/listing_flow_widgets.dart';
import 'package:homeli/core/features/lister%20role/presentation/widgets/listing_step_two_widgets.dart';
import 'package:provider/provider.dart';

class ListingStepTwoScreen extends StatefulWidget {
  final VoidCallback onBack;

  const ListingStepTwoScreen({super.key, required this.onBack});

  @override
  State<ListingStepTwoScreen> createState() => _ListingStepTwoScreenState();
}

class _ListingStepTwoScreenState extends State<ListingStepTwoScreen> {
  final _customAmenityController = TextEditingController();
  final _priceController = TextEditingController();
  final _serviceController = TextEditingController();
  bool _editingPrice = true;
  bool _isPublishing = false;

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

  Future<void> _publish() async {
    if (_isPublishing) return;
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
    setState(() => _isPublishing = true);
    try {
      await ListingService().save(d, publish: true);
      if (!mounted) return;
      _snack('Listing published.');
      context.pop();
    } catch (e) {
      debugPrint('Publish failed: $e');
      if (mounted) _snack(listingErrorMessage(e));
    } finally {
      if (mounted) setState(() => _isPublishing = false);
    }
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
    final savedLabel = _savedLabel(draft.lastSavedAt);
    final activeUnits = [
      draft.bedrooms,
      draft.bathrooms,
      draft.kitchens,
      draft.parking,
    ].where((value) => value > 0).length;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                children: [
                  _ListingStepTwoHeader(
                    savedLabel: savedLabel,
                    colorScheme: colorScheme,
                    textTheme: textTheme,
                  ),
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
                  ListingSpecsGrid(draft: draft),
                  const SizedBox(height: 28),
                  ListingAmenitiesSection(
                    draft: draft,
                    customController: _customAmenityController,
                    onAdd: _addCustomAmenity,
                  ),
                  const SizedBox(height: 28),
                  ListingPriceSection(
                    draft: draft,
                    priceController: _priceController,
                    editingPrice: _editingPrice,
                    onToggleEditing: () =>
                        setState(() => _editingPrice = !_editingPrice),
                  ),
                  const SizedBox(height: 12),
                  ListingFeeSummary(
                    draft: draft,
                    serviceController: _serviceController,
                  ),
                  const SizedBox(height: 12),
                  ListingInspectionSection(draft: draft),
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
                          onPressed: _isPublishing ? null : _publish,
                          style: FilledButton.styleFrom(
                            backgroundColor: colorScheme.primary,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: _isPublishing
                              ? Text(
                                  'Publish Listing',
                                  style: textTheme.labelLarge?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                )
                              : CircularProgressIndicator(
                                  color: colorScheme.surfaceBright,
                                  strokeWidth: 2,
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

class _ListingStepTwoHeader extends StatelessWidget {
  final String? savedLabel;
  final ColorScheme colorScheme;
  final TextTheme textTheme;

  const _ListingStepTwoHeader({
    required this.savedLabel,
    required this.colorScheme,
    required this.textTheme,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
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
                    savedLabel!,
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
      ],
    );
  }
}
