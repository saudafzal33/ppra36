import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';

import '../state/library_manager.dart';
import '../state/bookmarks_store.dart';
import '../state/insights_store.dart';
import '../app/settings_controller.dart';
import '../data/models.dart';
import 'components/brand_header.dart';
import 'components/brand_footer.dart';
import 'components/soft_card.dart';

class RuleDetailScreen extends StatefulWidget {
  final String ruleId;
  final String highlight;
  const RuleDetailScreen({super.key, required this.ruleId, this.highlight = ''});

  @override
  State<RuleDetailScreen> createState() => _RuleDetailScreenState();
}

class _RuleDetailScreenState extends State<RuleDetailScreen> with SingleTickerProviderStateMixin {
  late final TabController _tab;
  final _scroll = ScrollController();
  int _hitIndex = 0;
  bool _recorded = false;

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<LibraryManager>();
    final bookmarks = context.watch<BookmarksStore>();
    final rule = store.byId(widget.ruleId);

    if (rule == null) {
      return const Scaffold(body: Center(child: Text('Rule not found.')));
    }

    if (!_recorded) {
      _recorded = true;
      final key = '${store.currentLibraryId.toUpperCase()} • Rule ${rule.ruleNumber}';
      // Local-only insights.
      context.read<InsightsStore>().recordOpen(key);
    }


    final saved = bookmarks.isSaved(rule.id);

    final shareText = '''
${rule.ruleNumber} • ${rule.title}

Summary:
${rule.summary}

Official text:
${rule.fullText}

Source:
${rule.officialSourceUrl}
PDF:
${rule.sourcePdf}
''';

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 78),
              child: Column(
        children: [
          BrandHeader(
            title: rule.ruleNumber,
            subtitle: rule.title,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Bookmark',
                  icon: Icon(saved ? Icons.bookmark : Icons.bookmark_outline, color: Colors.white),
                  onPressed: () => bookmarks.toggle(rule.id),
                ),
                IconButton(
                  tooltip: 'Share',
                  icon: const Icon(Icons.share, color: Colors.white),
                  onPressed: () => Share.share(shareText),
                ),
                IconButton(
                  tooltip: 'Close',
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Navigator.maybePop(context),
                ),
              ],
            ),
          ),
          TabBar(
            controller: _tab,
            tabs: const [
              Tab(text: 'Summary'),
              Tab(text: 'Official text'),
              Tab(text: 'Sources'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tab,
              children: [
                _SummaryTab(rule: rule),
                _TextTab(rule: rule, highlight: widget.highlight, store: store, scroll: _scroll, onNextHit: _nextHit),
                _SourcesTab(rule: rule),
              ],
            ),
          ),
        ],
      ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 10,
              child: BrandFooter(),
            ),
          ],
        ),
      ),
    );
  }

  void _nextHit(List<int> hits) {
    if (hits.isEmpty) return;
    _hitIndex = (_hitIndex + 1) % hits.length;

    final pos = hits[_hitIndex];
    final approxPixels = (pos / 3).clamp(0, 200000).toDouble();
    _scroll.animateTo(
      approxPixels,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOut,
    );
  }
}

class _SummaryTab extends StatelessWidget {
  final PPRARule rule;
  const _SummaryTab({required this.rule});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final cs = Theme.of(context).colorScheme;
    final bg = settings.readerBackgroundColor == 0
        ? Colors.transparent
        : Color(settings.readerBackgroundColor);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SoftCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.lightbulb_outline),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Plain-English meaning', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: bg == Colors.transparent ? cs.surfaceContainerHighest.withOpacity(0.35) : bg,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: cs.outlineVariant.withOpacity(0.25)),
                      ),
                      child: SelectableText(
                        rule.summary,
                        style: ruleReaderTextStyle(context, settings),
                        enableInteractiveSelection: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SoftCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.tag),
              const SizedBox(width: 10),
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final t in rule.tags.take(12)) Chip(label: Text(t)),
                    if (rule.tags.isEmpty) Text('No tags yet.', style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TextTab extends StatelessWidget {
  final PPRARule rule;
  final String highlight;
  final LibraryManager store;
  final ScrollController scroll;
  final void Function(List<int> hits) onNextHit;

  const _TextTab({required this.rule, required this.highlight, required this.store, required this.scroll, required this.onNextHit});

  @override
  Widget build(BuildContext context) {
    final q = highlight.trim();
    final hits = store.matchOffsets(rule.fullText, q);
    final settings = context.watch<SettingsController>();
    final cs = Theme.of(context).colorScheme;
    final bg = settings.readerBackgroundColor == 0 ? null : Color(settings.readerBackgroundColor);

    return ListView(
      controller: scroll,
      padding: const EdgeInsets.all(16),
      children: [
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('Official text', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                  const Spacer(),
                  if (hits.isNotEmpty)
                    OutlinedButton.icon(
                      icon: const Icon(Icons.south),
                      label: Text('Next hit (${hits.length})'),
                      onPressed: () => onNextHit(hits),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              // Pinch-to-zoom without murdering text selection:
              // InteractiveViewer only grabs the gesture on multi-touch.
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: bg ?? cs.surfaceContainerHighest.withOpacity(0.35),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: cs.outlineVariant.withOpacity(0.25)),
                ),
                child: _PinchReader(child: _HighlightedText(text: rule.fullText, query: q)),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.copy),
                    label: const Text('Copy'),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: rule.fullText));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Copied')));
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Enables pinch-to-zoom (multi-touch) without blocking long-press text selection.
///
/// Implementation trick: InteractiveViewer only enters the gesture arena for
/// multi-touch interactions, so single-finger long-press selection still works.
class _PinchReader extends StatefulWidget {
  final Widget child;
  const _PinchReader({required this.child});

  @override
  State<_PinchReader> createState() => _PinchReaderState();
}

class _PinchReaderState extends State<_PinchReader> {
  late final TransformationController _tc;
  double _baseScale = 1.0;
  int _pointers = 0;

  @override
  void initState() {
    super.initState();
    _tc = TransformationController();
  }

  @override
  void dispose() {
    _tc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();

    // Keep the controller in sync if the user changes size via sliders.
    _baseScale = settings.readerScale;

    // Key idea: don't steal single-finger gestures (selection, scrolling).
    // We only enable pinch handling when 2+ pointers are down.
    final content = Listener(
      onPointerDown: (_) => setState(() => _pointers += 1),
      onPointerUp: (_) => setState(() => _pointers = (_pointers - 1).clamp(0, 10)),
      onPointerCancel: (_) => setState(() => _pointers = (_pointers - 1).clamp(0, 10)),
      child: widget.child,
    );

    if (_pointers < 2) return content;

    return InteractiveViewer(
      transformationController: _tc,
      panEnabled: false,
      scaleEnabled: true,
      minScale: 0.85,
      maxScale: 2.20,
      clipBehavior: Clip.none,
      child: content,
      onInteractionStart: (_) => _baseScale = settings.readerScale,
      onInteractionUpdate: (_) {
        final pinch = _tc.value.getMaxScaleOnAxis();
        final next = (_baseScale * pinch).clamp(0.85, 2.20);
        context.read<SettingsController>().setReaderScaleLive(next);
      },
      onInteractionEnd: (_) async {
        final pinch = _tc.value.getMaxScaleOnAxis();
        final next = (_baseScale * pinch).clamp(0.85, 2.20);
        await context.read<SettingsController>().setReaderScale(next);
        _tc.value = Matrix4.identity();
      },
    );
  }
}

class _SourcesTab extends StatelessWidget {
  final PPRARule rule;
  const _SourcesTab({required this.rule});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SoftCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.link),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Official source links', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 10),
                    if (rule.officialSourceUrl.trim().isNotEmpty)
                      FilledButton.icon(
                        icon: const Icon(Icons.public),
                        label: const Text('Open official page'),
                        onPressed: () async {
                          final uri = Uri.parse(rule.officialSourceUrl);
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri, mode: LaunchMode.externalApplication);
                          }
                        },
                      ),
                    const SizedBox(height: 10),
                    if (rule.sourcePdf.trim().isNotEmpty)
                      FilledButton.icon(
                        icon: const Icon(Icons.picture_as_pdf),
                        label: const Text('Open source PDF'),
                        onPressed: () async {
                          final uri = Uri.parse(rule.sourcePdf);
                          if (await canLaunchUrl(uri)) {
                            await launchUrl(uri, mode: LaunchMode.externalApplication);
                          }
                        },
                      ),
                    if (rule.officialSourceUrl.trim().isEmpty && rule.sourcePdf.trim().isEmpty)
                      Text('No links attached for this rule yet.', style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HighlightedText extends StatelessWidget {
  final String text;
  final String query;
  const _HighlightedText({required this.text, required this.query});

  @override
  Widget build(BuildContext context) {
    if (query.isEmpty || query.length < 2) {
      return SelectableText(
        text,
        style: ruleReaderTextStyle(context, context.read<SettingsController>()),
        enableInteractiveSelection: true,
      );
    }

    final lower = text.toLowerCase();
    final q = query.toLowerCase();

    final spans = <TextSpan>[];
    int start = 0;

    while (true) {
      final idx = lower.indexOf(q, start);
      if (idx < 0) {
        spans.add(TextSpan(text: text.substring(start)));
        break;
      }
      if (idx > start) spans.add(TextSpan(text: text.substring(start, idx)));
      spans.add(TextSpan(
        text: text.substring(idx, idx + q.length),
        style: TextStyle(
          backgroundColor: Theme.of(context).colorScheme.tertiaryContainer.withOpacity(0.95),
          fontWeight: FontWeight.w900,
        ),
      ));
      start = idx + q.length;
      if (start >= text.length) break;
    }

    return SelectableText.rich(
      TextSpan(style: ruleReaderTextStyle(context, context.read<SettingsController>()), children: spans),
      enableInteractiveSelection: true,
    );
  }
}

/// Shared reader typography so Summary + Official text stay consistent.
TextStyle ruleReaderTextStyle(BuildContext context, SettingsController settings) {
  // Use a fixed baseline so the global UI font slider doesn't double-scale legal text.
  final size = 16.0 * settings.readerScale;
  final cs = Theme.of(context).colorScheme;
  final color = settings.readerTextColorMode == 0 ? cs.onSurface : Color(settings.readerTextColorArgb);

  TextStyle font;
  switch (settings.readerFontFamily) {
    case 'mono':
      font = GoogleFonts.jetBrainsMono();
      break;
    case 'sans':
      font = GoogleFonts.inter();
      break;
    case 'slab':
      font = GoogleFonts.robotoSlab();
      break;
    case 'rounded':
      font = GoogleFonts.nunito();
      break;
    case 'serif':
    default:
      font = GoogleFonts.merriweather();
      break;
  }

  return font.copyWith(
    fontSize: size,
    height: settings.readerLineHeight,
    color: color,
  );
}
