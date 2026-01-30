import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/library_manager.dart';
import 'components/brand_header.dart';
import 'components/soft_card.dart';
import 'browse_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lm = context.watch<LibraryManager>();

    return SafeArea(
      child: Column(
        children: [
          BrandHeader(
            title: 'PPRA Rules',
            subtitle: 'Federal + Provincial rule libraries. Offline-first.',
            trailing: IconButton(
              tooltip: 'Preferences',
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
              icon: const Icon(Icons.tune, color: Colors.white),
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Rule sets',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),

                GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  childAspectRatio: 1.15,
                  children: [
                    for (final opt in LibraryManager.kLibraries)
                      _LibraryButton(
                        title: opt.title,
                        badge: opt.badge,
                        selected: lm.currentLibraryId == opt.id,
                        onTap: () async {
                          await lm.switchLibrary(opt.id);
                          // Take user straight to rules list.
                          // (BrowseScreen already reads the active library from LibraryManager.)
                          // ignore: use_build_context_synchronously
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const BrowseScreen()));
                        },
                      ),
                  ],
                ),

                const SizedBox(height: 18),
                SoftCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const Icon(Icons.offline_bolt, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Offline-first library. Always verify compliance-critical decisions with official PPRA notifications.',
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
}

class _LibraryButton extends StatelessWidget {
  final String title;
  final String badge;
  final bool selected;
  final VoidCallback onTap;

  const _LibraryButton({
    required this.title,
    required this.badge,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          color: selected ? cs.primaryContainer : cs.surfaceContainerHighest.withOpacity(0.35),
          border: Border.all(color: selected ? cs.primary : cs.outlineVariant.withOpacity(0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                color: selected ? cs.primary : cs.surface,
                border: Border.all(color: cs.outlineVariant.withOpacity(0.35)),
              ),
              child: Text(
                badge,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: selected ? Colors.white : cs.onSurface,
                      letterSpacing: 0.8,
                    ),
              ),
            ),
            const Spacer(),
            Text(
              title,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
          ],
        ),
      ),
    );
  }
}
