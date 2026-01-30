import 'package:flutter/material.dart';

import 'components/brand_header.dart';
import 'components/soft_card.dart';
import 'saved_screen.dart';
import 'compare_screen.dart';
import 'tender_tracker_screen.dart';
import 'insights_screen.dart';
import 'settings_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const BrandHeader(
            title: 'More',
            subtitle: 'Everything else that makes life easier.',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _tile(context, icon: Icons.bookmark_outline, title: 'Saved', subtitle: 'Bookmarks', page: const SavedScreen()),
                const SizedBox(height: 10),                _tile(context, icon: Icons.compare_arrows, title: 'Compare', subtitle: 'Side-by-side rules', page: const CompareScreen()),
                const SizedBox(height: 10),
                _tile(context, icon: Icons.gavel_outlined, title: 'Tender Tracker', subtitle: 'Save tender links', page: const TenderTrackerScreen()),
                const SizedBox(height: 10),
                _tile(context, icon: Icons.bar_chart_outlined, title: 'Insights', subtitle: 'Usage stats (local, anonymous)', page: const InsightsScreen()),
                const SizedBox(height: 10),
                _tile(context, icon: Icons.tune, title: 'Settings', subtitle: 'Dark mode + font size', page: const SettingsScreen()),
                const SizedBox(height: 14),
                SoftCard(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.verified_outlined),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Offline-first PPRA reference app. Verify compliance-critical decisions against official PPRA notifications/publications.',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, {required IconData icon, required String title, required String subtitle, required Widget page}) {
    return SoftCard(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      child: Row(
        children: [
          Icon(icon),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                const SizedBox(height: 3),
                Text(subtitle),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
