import 'package:go_router/go_router.dart';
import 'package:homeli/core/features/lister%20role/presentation/widgets/listing_flow_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:homeli/core/features/auth/service/listing_service.dart';
import 'package:homeli/core/features/lister%20role/models/lister_listing_model.dart';
import 'package:homeli/core/features/lister%20role/presentation/widgets/active_listing_card.dart';
import 'package:homeli/core/features/lister%20role/presentation/widgets/draft_listing_card.dart';
import 'package:homeli/core/features/lister%20role/providers/my_listing_provider.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';

class MyListingsSection extends StatefulWidget {
  const MyListingsSection({super.key});

  @override
  State<MyListingsSection> createState() => _MyListingsSectionState();
}

class _MyListingsSectionState extends State<MyListingsSection> {
  static const _tabs = <(String, String?)>[
    ('All', null),
    ('Active', 'active'),
    ('Drafts', 'draft'),
    ('Paused', 'paused'),
  ];

  final _service = ListingService();
  int _selectedTab = 0;
  bool _areDraftsExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MyListingsProvider>().ensureLoaded();
    });
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _toggle(MyListingsProvider p, ListerListing l, bool on) async {
    try {
      await p.setStatus(l.id, on ? 'active' : 'paused');
    } catch (e) {
      if (mounted) _snack(listingErrorMessage(e));
    }
  }

  Future<void> _edit(ListerListing l) async {
    await context.push('/lister/edit-listing/${l.id}');
    if (mounted) context.read<MyListingsProvider>().load(silent: true);
  }

  Future<void> _confirmRemove(MyListingsProvider p, ListerListing l) async {
    final isDraft = l.status == 'draft';
    if (!await confirmRemoveListing(context, isDraft: isDraft)) return;
    try {
      await p.remove(l);
      if (mounted) _snack(isDraft ? 'Draft deleted.' : 'Listing archived.');
    } catch (e) {
      if (mounted) _snack(listingErrorMessage(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final p = context.watch<MyListingsProvider>();

    int count(String? status) => status == null
        ? p.listings.length
        : p.listings.where((l) => l.status == status).length;
    final selectedStatus = _tabs[_selectedTab].$2;
    final visible = selectedStatus == null
        ? p.listings
        : p.listings.where((l) => l.status == selectedStatus).toList();
    final drafts = visible.where((l) => l.status == 'draft').toList();
    final otherListings = visible.where((l) => l.status != 'draft').toList();
    final showDraftFolder = selectedStatus == null || selectedStatus == 'draft';

    Widget draftsFolder() => Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () =>
                setState(() => _areDraftsExpanded = !_areDraftsExpanded),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.folder_outlined, color: colorScheme.secondary),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Drafts',
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '${count('draft')}',
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _areDraftsExpanded ? Icons.expand_less : Icons.expand_more,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
          if (_areDraftsExpanded)
            for (final l in drafts)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: DraftListingCard(
                  listing: l,
                  imageUrl: l.imagePaths.isEmpty
                      ? null
                      : _service.imageUrl(l.imagePaths.first),
                  onEdit: () => _edit(l),
                  onRemove: () => _confirmRemove(p, l),
                ),
              ),
          if (_areDraftsExpanded && drafts.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'No drafts yet',
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    Widget body;
    if (!p.hasLoaded && p.error == null) {
      body = Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (!p.hasLoaded && p.error != null) {
      body = Padding(
        padding: EdgeInsets.symmetric(vertical: 32),
        child: Column(
          children: [
            HugeIcon(
              icon: HugeIcons.strokeRoundedCloudOff,
              size: 36,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 8),
            Text(
              p.error!,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => p.load(),
              child: const Text('Try again'),
            ),
          ],
        ),
      );
    } else if (visible.isEmpty) {
      body = Padding(
        padding: EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            if (showDraftFolder) draftsFolder(),
            SizedBox(height: 16),
            Icon(
              Icons.home_work_outlined,
              size: 40,
              color: colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 8),
            Text(
              p.listings.isEmpty ? 'No listings yet' : 'Nothing here yet',
              style: textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (p.listings.isEmpty)
              Text(
                'Tap + to create your first listing.',
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      );
    } else {
      body = Column(
        children: [
          if (showDraftFolder) draftsFolder(),
          if (showDraftFolder && otherListings.isNotEmpty)
            const SizedBox(height: 16),
          for (final l in otherListings)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: ActiveListingCard(
                listing: l,
                imageUrl: l.imagePaths.isEmpty
                    ? null
                    : _service.imageUrl(l.imagePaths.first),
                onToggle: (on) => _toggle(p, l, on),
                onEdit: () => _edit(l),
                onRemove: () => _confirmRemove(p, l),
              ),
            ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 36,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _tabs.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final (label, status) = _tabs[index];
              final selected = index == _selectedTab;
              return GestureDetector(
                onTap: () => setState(() => _selectedTab = index),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? colorScheme.secondary
                        : colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Text(
                    '$label (${count(status)})',
                    style: textTheme.labelMedium?.copyWith(
                      color: selected
                          ? colorScheme.surface
                          : colorScheme.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (p.hasLoaded && p.error != null) ...[
          const SizedBox(height: 10),
          Text(
            'Couldn\'t refresh. Pull down to try again.',
            style: textTheme.labelSmall?.copyWith(color: colorScheme.error),
          ),
        ],
        const SizedBox(height: 16),
        body,
      ],
    );
  }
}
