import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:homeli/core/constants/app_fonts.dart';
import 'package:hugeicons/hugeicons.dart';

class DirectPayoutScreen extends StatefulWidget {
  const DirectPayoutScreen({super.key});

  @override
  State<DirectPayoutScreen> createState() => _DirectPayoutScreenState();
}

class _DirectPayoutScreenState extends State<DirectPayoutScreen> {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: HugeIcon(
            icon: [HugeIcons.strokeRoundedArrowLeft01],
            color: colorScheme.secondary,
            size: 20,
          ),
        ),
        title: Text(
          'Direct Payouts',
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: ListView(
          children: [
            Container(
              padding: EdgeInsetsGeometry.all(24),
              decoration: BoxDecoration(
                color: colorScheme.surfaceBright,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        color: colorScheme.primaryContainer.withValues(
                          alpha: 0.4,
                        ),
                      ),
                      SizedBox(width: 8),
                      Text(
                        'Available Host Payouts',
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Text('\$11,900.00', style: textTheme.displayMedium),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.calendar_today_rounded),
                      Text.rich(
                        TextSpan(
                          text: 'Scheduled for transfer:',
                          style: textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w400,
                          ),
                          children: [
                            TextSpan(
                              text: 'OCT 28',
                              style: textTheme.labelMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 16),
                  Row(
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: colorScheme.secondary,
                          foregroundColor: colorScheme.surfaceBright,
                          minimumSize: Size(double.infinity, 48),
                        ),
                        onPressed: () {
                          //TODO: call withdraw function
                        },
                        child: Text('Withdraw', style: textTheme.bodyMedium),
                      ),
                      Container(
                        height: 48,
                        width: 48,
                        decoration: BoxDecoration(
                          color: colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: IconButton(
                          onPressed: () {
                            //
                          },
                          icon: HugeIcon(
                            icon: HugeIcons.strokeRoundedPreferenceHorizontal,
                            color: colorScheme.surface,
                            strokeWidth: 1.5,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Connected Accounts', style: textTheme.bodyMedium),
                Text('2 Linked', style: textTheme.bodySmall),
              ],
            ),
            SizedBox(height: 16),

            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.secondary.withValues(alpha: 0.05),
                    blurRadius: 16,
                    offset: Offset(0, 4),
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
