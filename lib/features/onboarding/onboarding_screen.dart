import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../quest/pip.dart';
import '../quest/quest_rules.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pages = PageController();
  int _page = 0;

  Duration get _duration => MediaQuery.disableAnimationsOf(context)
      ? Duration.zero
      : const Duration(milliseconds: 250);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _show(int page) {
    if (_duration == Duration.zero) return _pages.jumpToPage(page);
    _pages.animateToPage(page, duration: _duration, curve: Curves.easeOutCubic);
  }

  void _setup() => context.push('/setup');

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return PopScope(
      canPop: _page == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _show(_page - 1);
      },
      child: Scaffold(
        appBar: AppBar(
          actions: [TextButton(onPressed: _setup, child: Text(t.skip))],
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: PageView(
                  controller: _pages,
                  onPageChanged: (p) => setState(() => _page = p),
                  children: [
                    _Page(
                      pip: const Pip(),
                      title: t.onboard1Title,
                      body: t.onboard1Body,
                    ),
                    _Page(
                      pip: const Pip(outfit: Outfit.glasses),
                      title: t.onboard2Title,
                      body: t.onboard2Body,
                    ),
                    _Page(
                      pip: const Pip(happy: true, outfit: Outfit.cape),
                      title: t.onboard3Title,
                      body: t.onboard3Body,
                    ),
                  ],
                ),
              ),
              Semantics(
                label: t.onboardPage(_page + 1),
                liveRegion: true,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < 3; i++)
                      AnimatedContainer(
                        duration: _duration,
                        width: i == _page ? 24 : 8,
                        height: 8,
                        margin: const EdgeInsets.all(Space.xs),
                        decoration: BoxDecoration(
                          color: i == _page ? scheme.primary : scheme.outline,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(Space.lg),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _page == 2 ? _setup : () => _show(_page + 1),
                      child: Text(_page == 2 ? t.continueLabel : t.next),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Pip on the same panel as Home and Quest, dressed for what the page says.
class _Page extends StatelessWidget {
  const _Page({required this.pip, required this.title, required this.body});

  final Pip pip;
  final String title, body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = PqColors.of(context);
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: Space.lg),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  height: (box.maxHeight * 0.55).clamp(120, 360),
                  padding: const EdgeInsets.all(Space.xl),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Radii.hero),
                    gradient: LinearGradient(
                      begin: AlignmentDirectional.topStart,
                      end: AlignmentDirectional.bottomEnd,
                      colors: [colors.heroStart, colors.heroEnd],
                    ),
                  ),
                  child: FittedBox(child: HoppingPip(pip: pip)),
                ),
                const SizedBox(height: Space.xl),
                Semantics(
                  header: true,
                  child: Text(title, style: theme.textTheme.headlineSmall),
                ),
                const SizedBox(height: Space.sm),
                Text(body, style: theme.textTheme.bodyLarge),
                const SizedBox(height: Space.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
