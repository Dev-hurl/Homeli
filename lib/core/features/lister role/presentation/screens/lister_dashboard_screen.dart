import 'package:material_ui/material_ui.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:go_router/go_router.dart';
import 'package:homeli/core/features/auth/service/profile_service.dart';
import 'package:homeli/core/features/lister%20role/presentation/widgets/my_listing_section.dart';
import 'package:homeli/core/features/lister%20role/providers/my_listing_provider.dart';
import 'package:homeli/core/routing/app_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';

class ListerDashboardScreen extends StatefulWidget {
  const ListerDashboardScreen({super.key});

  @override
  State<ListerDashboardScreen> createState() => _ListerDashboardScreenState();
}

class _ListerDashboardScreenState extends State<ListerDashboardScreen> {
  //int _selectedTab = 0;
  String _avatarUrl = '';
  //final _tabs = ['All (3)', 'Active (2)', 'Draft / Review (1)', 'Paused (0)'];

  Future<void> _loadAvatar() async {
    try {
      final profile = await ProfileService().fetchProfile();
      if (!mounted) return;
      setState(() {
        _avatarUrl = profile['avatar_url'] ?? '';
      });
    } catch (_) {
      // Ignore avatar load errors and use the fallback icon.
    }
  }

  @override
  void initState() {
    super.initState();
    _loadAvatar();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        actionsPadding: EdgeInsets.only(right: 24),
        leading: Image.asset('assets/icons/Homeli Logo T Inverted.png'),
        actions: [
          IconButton(
            onPressed: () => context.push(AppRouter.notifications),
            icon: HugeIcon(
              icon: HugeIcons.strokeRoundedNotification01,
              size: 22,
              color: colorScheme.secondaryContainer,
              strokeWidth: 2,
            ),
          ),
          SizedBox(height: 8),
          GestureDetector(
            onTap: () {
              context.go(AppRouter.accountSettings);
            },
            child: ClipOval(
              child: SizedBox(
                width: 48,
                height: 48,
                child: _avatarUrl.isNotEmpty
                    ? Image.network(
                        _avatarUrl,
                        fit: BoxFit.cover,
                        width: 48,
                        height: 48,
                        errorBuilder: (_, _, _) => CircleAvatar(
                          backgroundColor: colorScheme.surfaceContainerHigh,
                          child: HugeIcon(
                            icon: HugeIcons.strokeRoundedUser02,
                            size: 20,
                            strokeWidth: 2,
                          ),
                        ),
                      )
                    : CircleAvatar(
                        backgroundColor: colorScheme.surfaceContainerHigh,
                        child: HugeIcon(
                          icon: HugeIcons.strokeRoundedUser02,
                          size: 22,
                          strokeWidth: 2,
                          color: colorScheme.secondaryContainer,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () =>
              context.read<MyListingsProvider>().load(silent: true),
          child: ListView(
            padding: EdgeInsets.all(20),
            children: [
              Text(
                'My Listings',
                style: textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: colorScheme.secondary,
                ),
              ),
              Text(
                'Manage 3 residences and your incoming guest inquiries.',
                style: textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Est. Revenue',
                      value: '\$11,900',
                      trailingChip: '+14%',
                      trailing: _RevenueSparkline(),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'Occupancy',
                      value: '94%',
                      subtitle: 'Target: 90%',
                      trailing: SizedBox(
                        height: 28,
                        width: 28,
                        child: CircularProgressIndicator(
                          value: 0.94,
                          strokeWidth: 3,
                          color: colorScheme.primary,
                          backgroundColor: colorScheme.surfaceContainerHigh,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Inquiries',
                      value: '5 Pending',
                      subtitle: '2 need reply today',
                      trailing: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'Rating',
                      value: '4.98',
                      subtitle: '124 verified reviews',
                      trailing: Icon(
                        Icons.star,
                        size: 18,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              const MyListingsSection(),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'lister-add-listing-fab',
        backgroundColor: colorScheme.primary.withValues(alpha: 0.9),
        shape: RoundedRectangleBorder(borderRadius: .circular(50)),
        onPressed: () async {
          await context.push('/lister/add-listing');
          if (context.mounted) {
            context.read<MyListingsProvider>().load(silent: true);
          }
        },
        child: HugeIcon(
          icon: HugeIcons.strokeRoundedAdd01,
          color: colorScheme.surface,
          size: 20,
          strokeWidth: 2,
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final String? subtitle;
  final String? trailingChip;
  final Widget trailing;

  const _StatCard({
    required this.label,
    required this.value,
    this.subtitle,
    this.trailingChip,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              if (trailingChip != null)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: colorScheme.tertiary.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    trailingChip!,
                    style: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              else
                trailing,
            ],
          ),
          SizedBox(height: 6),
          Text(
            value,
            style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              style: textTheme.labelMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          if (trailingChip != null) SizedBox(height: 24, child: trailing),
        ],
      ),
    );
  }
}

class _RevenueSparkline extends StatelessWidget {
  const _RevenueSparkline();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return LineChart(
      LineChartData(
        gridData: FlGridData(show: false),
        titlesData: FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(enabled: false),
        lineBarsData: [
          LineChartBarData(
            spots: [
              FlSpot(0, 1),
              FlSpot(1, 2),
              FlSpot(2, 1.5),
              FlSpot(3, 3),
              FlSpot(4, 2.5),
              FlSpot(5, 4),
            ],
            isCurved: true,
            color: colorScheme.primary,
            barWidth: 2,
            dotData: FlDotData(show: false),
          ),
        ],
      ),
    );
  }
}
