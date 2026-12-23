import 'dart:math';

import 'package:flutter/widgets.dart';

import 'board_switch.dart';
import 'components/buttons.dart';
import 'person_bar.dart';
import 'session/mock_page.dart';
import 'session/mock_session.dart';
import 'session_clock.dart';
import 'theme/drawing.dart';
import 'theme/mock_icon.dart';
import 'theme/mock_theme.dart';

/// Trzy układy tych samych ekranów. Szerokość liczymy dla okna, a nie dla urządzenia.
enum FrameLayout {
  /// Jeden ekran, zakładki na dole.
  phone,

  /// Jeden ekran, zakładki z boku.
  tablet,

  /// Lista i otwarta pozycja obok siebie, zakładki z boku.
  desktop;

  static FrameLayout of(double width) => switch (width) {
    < 700 => phone,
    < 1100 => tablet,
    _ => desktop,
  };
}

/// Ramka makiety: pasek osób, zakładki i ekrany.
class MockFrame extends StatelessWidget {
  const MockFrame({required this.session, required this.onClose, required this.onRestart, super.key});

  final MockSession session;

  /// Powrót do rejestru.
  final VoidCallback onClose;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) => MockScope(
    session: session,
    child: SessionClock(
      session: session,
      child: Builder(builder: _build),
    ),
  );

  Widget _build(BuildContext context) {
    final session = MockScope.of(context);
    final layout = FrameLayout.of(MediaQuery.sizeOf(context).width);

    return PopScope(
      canPop: session.isAtStart,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          session.run(session.back);
        }
      },
      child: ColoredBox(
        color: context.palette.background,
        child: Column(
          children: [
            PersonBar(layout: layout, onClose: onClose, onRestart: onRestart),
            if (layout == FrameLayout.phone) BoardSwitch(layout),
            Expanded(child: MockScreens(layout: layout)),
          ],
        ),
      ),
    );
  }
}

/// Zakładki i ekrany w układzie dobranym do okna.
class MockScreens extends StatelessWidget {
  const MockScreens({required this.layout, super.key});

  final FrameLayout layout;

  static const _listWidth = 430.0;

  @override
  Widget build(BuildContext context) {
    final session = MockScope.of(context);
    final opened = session.openScreen;
    // Osoba z jednym ekranem, na przykład z linkiem w SMS-ie, nie potrzebuje zakładek.
    final hasTabs = session.person.tabs.length > 1;

    if (layout == FrameLayout.phone) {
      return Column(
        children: [
          Expanded(child: _PageView(opened ?? session.rootScreen)),
          if (opened == null && hasTabs) const _BottomTabs(),
        ],
      );
    }

    final hint = session.rootScreen.build().detailHint;
    final hasTwoPanes = layout == FrameLayout.desktop && (hint != null || opened != null);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hasTabs) _SideTabs(isWide: layout == FrameLayout.desktop),
        if (hasTwoPanes) ...[
          SizedBox(
            width: _listWidth,
            child: ListPane(child: _PageView(session.rootScreen)),
          ),
          Container(width: 1, color: context.palette.line),
          Expanded(child: opened == null ? _EmptyDetail(hint!) : _PageView(opened)),
        ] else
          Expanded(child: _PageView(opened ?? session.rootScreen)),
      ],
    );
  }
}

/// Miejsce na otwartą pozycję, zanim ktoś ją wybierze.
class _EmptyDetail extends StatelessWidget {
  const _EmptyDetail(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Text(text, textAlign: TextAlign.center, style: context.type.lead),
    ),
  );
}

/// Jeden ekran: nagłówek, treść, która się przewija, i przyciski na dole.
class _PageView extends StatelessWidget {
  const _PageView(this.screen);

  final MockScreen screen;

  static const _contentWidth = 680.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final session = MockScope.of(context);
    final page = screen.build();
    final isRoot = identical(screen, session.rootScreen);

    final body = CustomScrollView(
      key: ValueKey((session.person.id, session.depth, screen)),
      primary: false,
      slivers: [
        if (page.isMessage)
          SliverFillRemaining(hasScrollBody: false, child: _centered(_MessageBody(page)))
        else
          SliverToBoxAdapter(
            child: _RegularBody(page, isRoot: isRoot, width: _contentWidth),
          ),
      ],
    );

    return DecoratedBox(
      decoration: page.isMessage ? sunDecoration(palette.sun, palette.sunLight) : const BoxDecoration(),
      child: LayoutBuilder(
        builder: (context, space) => Column(
          children: [
            Expanded(
              child: _Entrance(key: ValueKey((session.person.id, session.depth, screen)), child: body),
            ),
            if (page.footer.isNotEmpty) _Footer(page.footer, isOnSun: page.isMessage, maxHeight: space.maxHeight / 2),
          ],
        ),
      ),
    );
  }

  static Widget _centered(Widget child) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _contentWidth),
      child: child,
    ),
  );
}

BoxDecoration sunDecoration(Color sun, Color light) => BoxDecoration(
  gradient: RadialGradient(center: Alignment.topRight, radius: 1.3, stops: const [0, 0.62], colors: [light, sun]),
);

class _RegularBody extends StatelessWidget {
  const _RegularBody(this.page, {required this.isRoot, required this.width});

  final MockPage page;
  final bool isRoot;
  final double width;

  @override
  Widget build(BuildContext context) {
    final hasHero = page.drawing != null;
    final content = Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width),
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, hasHero ? 22 : 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [if (!hasHero) _Heading(page), ...page.children],
          ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isRoot) const _BackButton(),
        if (hasHero) _Hero(page, width: width),
        if (hasHero)
          // Treść to jasna kartka, która zachodzi na żółte tło.
          Transform.translate(
            offset: const Offset(0, -26),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: context.palette.background,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              ),
              child: content,
            ),
          )
        else
          content,
      ],
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.page);

  final MockPage page;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 4,
    children: [
      Semantics(header: true, child: Text(page.title, style: context.type.title)),
      if (page.lead case final lead?) Text(lead, style: context.type.lead),
    ],
  );
}

class _Hero extends StatelessWidget {
  const _Hero(this.page, {required this.width});

  final MockPage page;
  final double width;

  // Ziemia z rysunku (16) i miejsce, na które zachodzi kartka z treścią (26).
  static const _ground = 42.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return DecoratedBox(
      decoration: sunDecoration(palette.sun, palette.sunLight),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: _ground,
            child: ColoredBox(color: palette.sunDeep),
          ),
          Column(
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: width),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 12,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 4,
                            children: [
                              Semantics(header: true, child: Text(page.title, style: context.type.title)),
                              if (page.lead case final lead?)
                                Text(lead, style: bodyFont(18, color: palette.ink, height: 1.35)),
                            ],
                          ),
                        ),
                        if (page.initial case final initial?)
                          ExcludeSemantics(
                            child: Container(
                              width: 48,
                              height: 48,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: palette.card,
                                shape: BoxShape.circle,
                                boxShadow: palette.lift,
                              ),
                              child: Text(initial, style: headFont(20, color: palette.ink)),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: width),
                child: DrawingView(page.drawing!, height: 148, fit: BoxFit.contain),
              ),
              const SizedBox(height: 26),
            ],
          ),
        ],
      ),
    );
  }
}

class _MessageBody extends StatelessWidget {
  const _MessageBody(this.page);

  final MockPage page;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        DrawingView(page.drawing!, height: 210, fit: BoxFit.contain),
        Semantics(
          header: true,
          liveRegion: true,
          child: Text(page.title, style: headFont(36, color: context.palette.ink, height: 1.1)),
        ),
        ...page.children,
      ],
    ),
  );
}

class _Footer extends StatelessWidget {
  const _Footer(this.buttons, {required this.isOnSun, required this.maxHeight});

  final List<Widget> buttons;
  final bool isOnSun;

  /// Przy bardzo dużych literach przyciski przewijają się, zamiast wypchnąć treść.
  final double maxHeight;

  @override
  Widget build(BuildContext context) {
    final color = isOnSun ? context.palette.sun : context.palette.background;
    final bottom = max(14.0, MediaQuery.paddingOf(context).bottom);

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxHeight: maxHeight),
      color: isOnSun ? null : color,
      child: SingleChildScrollView(
        primary: false,
        padding: EdgeInsets.fromLTRB(16, 8, 16, bottom),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _PageView._contentWidth - 32),
            child: Column(spacing: 8, children: buttons),
          ),
        ),
      ),
    );
  }
}

class _BackButton extends StatelessWidget {
  const _BackButton();

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      child: Pressable(
        onPressed: MockScope.of(context).back,
        radius: 24,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              const MockIcon(MockIcons.back),
              Text('Wróć', style: context.type.strong),
            ],
          ),
        ),
      ),
    ),
  );
}

class _BottomTabs extends StatelessWidget {
  const _BottomTabs();

  @override
  Widget build(BuildContext context) {
    final session = MockScope.of(context);
    final palette = context.palette;

    return Container(
      decoration: BoxDecoration(color: palette.card, boxShadow: palette.lift),
      padding: EdgeInsets.fromLTRB(8, 4, 8, max(8, MediaQuery.paddingOf(context).bottom)),
      child: Row(
        children: [
          for (final (index, tab) in session.person.tabs.indexed)
            Expanded(
              child: Pressable(
                onPressed: () => session.openTab(index),
                isSelected: index == session.tabIndex,
                radius: 14,
                child: _TabFace(label: tab.label, icon: tab.icon, isSelected: index == session.tabIndex),
              ),
            ),
        ],
      ),
    );
  }
}

class _TabFace extends StatelessWidget {
  const _TabFace({required this.label, required this.icon, required this.isSelected});

  final String label;
  final MockIcons icon;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? context.palette.go : context.palette.muted;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        spacing: 3,
        children: [
          Container(
            width: 58,
            height: 30,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected ? context.palette.linen : null,
              borderRadius: BorderRadius.circular(15),
            ),
            child: MockIcon(icon, color: color),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: bodyFont(14, weight: FontWeight.w600, color: color, height: 1.25),
          ),
        ],
      ),
    );
  }
}

class _SideTabs extends StatelessWidget {
  const _SideTabs({required this.isWide});

  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final session = MockScope.of(context);
    final palette = context.palette;

    return Container(
      width: isWide ? 220 : 104,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.card,
        border: Border(right: BorderSide(color: palette.line)),
      ),
      child: SingleChildScrollView(
        primary: false,
        child: Column(
          spacing: 6,
          children: [
            BoardSwitch(isWide ? FrameLayout.desktop : FrameLayout.tablet),
            for (final (index, tab) in session.person.tabs.indexed)
              Pressable(
                onPressed: () => session.openTab(index),
                isSelected: index == session.tabIndex,
                radius: 16,
                child: isWide
                    ? _wideTab(context, tab.label, tab.icon, isSelected: index == session.tabIndex)
                    : _TabFace(label: tab.label, icon: tab.icon, isSelected: index == session.tabIndex),
              ),
          ],
        ),
      ),
    );
  }

  Widget _wideTab(BuildContext context, String label, MockIcons icon, {required bool isSelected}) {
    final color = isSelected ? context.palette.go : context.palette.muted;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        color: isSelected ? context.palette.linen : null,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        spacing: 14,
        children: [
          MockIcon(icon, color: color),
          Expanded(
            child: Text(
              label,
              style: bodyFont(17, weight: FontWeight.w600, color: color, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}

/// Nowy ekran lekko wjeżdża od dołu, chyba że ktoś wyłączył ruch w systemie.
class _Entrance extends StatelessWidget {
  const _Entrance({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return child;
    }

    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      builder: (_, progress, child) => Opacity(
        opacity: 0.4 + 0.6 * progress,
        child: Transform.translate(offset: Offset(0, 10 * (1 - progress)), child: child),
      ),
      child: child,
    );
  }
}
