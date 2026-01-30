import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'components/brand_header.dart';
import 'components/soft_card.dart';

class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key});

  static const _url = 'https://strucarchpakistan.com';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            BrandHeader(
              title: 'Credits',
              subtitle: 'Who built this and why it exists.',
              trailing: IconButton(
                onPressed: () => Navigator.maybePop(context),
                icon: const Icon(Icons.close, color: Colors.white),
              ),
            ),
            Expanded(
              child: ListView(
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.all(16),
                children: [
                  SoftCard(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Crafted for Compliance', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
                        const SizedBox(height: 8),
                        Text.rich(
                          TextSpan(
                            children: [
                              const TextSpan(text: 'Built by '),
                              TextSpan(
                                text: 'Struc-Arch',
                                style: TextStyle(color: const Color(0xFF8B0000), fontWeight: FontWeight.w900),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = () async {
                                    final uri = Uri.parse(_url);
                                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                                  },
                              ),
                              const TextSpan(text: ' for fast, offline-first PPRA rule access.'),
                            ],
                          ),
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.4),
                        ),
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: cs.surfaceContainerHighest.withOpacity(0.35),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: cs.outlineVariant.withOpacity(0.25)),
                          ),
                          child: Text(
                            'Disclaimer: Always verify compliance-critical decisions with official PPRA notifications/publications.',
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
      ),
    );
  }
}
