import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../session/mock_session.dart';
import '../theme/mock_theme.dart';

/// Wszystko, co można nacisnąć: palcem, myszą, klawiaturą i z czytnikiem ekranu.
/// Wewnątrz makiety działanie idzie przez [MockSession.run], więc inne osoby dowiadują się o zmianie.
class Pressable extends StatefulWidget {
  const Pressable({required this.onPressed, required this.child, this.isSelected, this.radius = 22, super.key});

  final VoidCallback? onPressed;
  final Widget child;
  final bool? isSelected;
  final double radius;

  @override
  State<Pressable> createState() => PressableState();
}

/// Publiczny, bo palec w demie naciska te same przyciski co człowiek.
class PressableState extends State<Pressable> {
  bool _isDown = false;
  bool _isFocused = false;

  void press() {
    final onPressed = widget.onPressed;
    if (onPressed == null) {
      return;
    }

    final session = MockScope.maybeOf(context);
    if (session == null) {
      onPressed();
    } else if (ListPane.contains(context)) {
      session.runFromList(onPressed);
    } else {
      session.run(onPressed);
    }
  }

  void showDown(bool isDown) => setState(() => _isDown = isDown);

  @override
  Widget build(BuildContext context) {
    final isEnabled = widget.onPressed != null;
    final hasMotion = !MediaQuery.disableAnimationsOf(context);

    return Semantics(
      button: true,
      enabled: isEnabled,
      selected: widget.isSelected,
      onTap: isEnabled ? press : null,
      child: FocusableActionDetector(
        enabled: isEnabled,
        mouseCursor: isEnabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
        onShowFocusHighlight: (isFocused) => setState(() => _isFocused = isFocused),
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.enter): ActivateIntent(),
          SingleActivator(LogicalKeyboardKey.space): ActivateIntent(),
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              press();
              return null;
            },
          ),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: isEnabled ? press : null,
          onTapDown: isEnabled ? (_) => showDown(true) : null,
          onTapUp: isEnabled ? (_) => showDown(false) : null,
          onTapCancel: isEnabled ? () => showDown(false) : null,
          child: AnimatedScale(
            scale: _isDown && hasMotion ? 0.98 : 1,
            duration: const Duration(milliseconds: 140),
            curve: Curves.easeOutCubic,
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(widget.radius),
                border: _isFocused ? Border.all(color: context.palette.go, width: 3) : null,
              ),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

enum ButtonKind { main, second, plain }

/// Przycisk na całą szerokość. Bez działania jest wyszarzony, a jego napis mówi, czego brakuje.
class MockButton extends StatelessWidget {
  const MockButton(this.label, this.onPressed, {this.kind = ButtonKind.main, super.key});

  final String label;
  final VoidCallback? onPressed;
  final ButtonKind kind;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isMain = kind == ButtonKind.main;
    final isOff = onPressed == null;

    final ink = switch (kind) {
      _ when isOff => palette.muted,
      ButtonKind.main => palette.goInk,
      _ => palette.ink,
    };
    final style = headFont(kind == ButtonKind.plain ? 17 : 19, color: ink, height: 1.15);

    return Pressable(
      onPressed: onPressed,
      radius: 20,
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(minHeight: kind == ButtonKind.plain ? 48 : 58),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        alignment: Alignment.center,
        decoration: kind == ButtonKind.plain
            ? null
            : BoxDecoration(
                color: isOff ? palette.off : (isMain ? palette.go : palette.linen),
                borderRadius: BorderRadius.circular(20),
                gradient: isMain && !isOff
                    ? LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color.lerp(palette.go, const Color(0xffffffff), 0.13)!, palette.go],
                      )
                    : null,
                boxShadow: isMain && !isOff
                    ? [BoxShadow(color: palette.go, blurRadius: 20, spreadRadius: -12, offset: const Offset(0, 12))]
                    : null,
              ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: kind == ButtonKind.plain
              ? style.copyWith(decoration: TextDecoration.underline, decorationColor: ink)
              : style,
        ),
      ),
    );
  }
}

/// Mniejsze przyciski obok siebie.
class ButtonPair extends StatelessWidget {
  const ButtonPair(this.buttons, {super.key});

  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) =>
      Row(spacing: 10, children: [for (final button in buttons) Expanded(child: button)]);
}

/// Zdanie w komunikacie po działaniu.
class MessageLine extends StatelessWidget {
  const MessageLine(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: bodyFont(18, color: context.palette.ink));
}
