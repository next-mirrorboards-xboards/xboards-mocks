import 'package:flutter/widgets.dart';

import '../theme/mock_icon.dart';
import '../theme/mock_theme.dart';
import 'buttons.dart';

/// Nazwa i wartość, na przykład cena i kwota.
typedef Fact = (String label, String value);

/// Część ekranu z nagłówkiem. Bez treści nie rysuje nic.
class Section extends StatelessWidget {
  const Section(this.title, this.children, {super.key});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Semantics(header: true, child: Text(title, style: context.type.section)),
        ...children,
      ],
    );
  }
}

/// Biała karta z wierszami oddzielonymi cienką linią.
class RowsCard extends StatelessWidget {
  const RowsCard(this.rows, {super.key});

  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => rows.isEmpty ? const SizedBox.shrink() : _card(context);

  Widget _card(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
    decoration: BoxDecoration(
      color: context.palette.card,
      borderRadius: BorderRadius.circular(22),
      boxShadow: context.palette.lift,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, row) in rows.indexed)
          DecoratedBox(
            decoration: BoxDecoration(
              border: index == rows.length - 1 ? null : Border(bottom: BorderSide(color: context.palette.line)),
            ),
            child: row,
          ),
      ],
    ),
  );
}

/// Wiersz, który coś otwiera.
class LinkRow extends StatelessWidget {
  const LinkRow({required this.title, required this.onPressed, this.text, this.tag, this.leading, super.key});

  final String title;
  final String? text;
  final String? tag;
  final Widget? leading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Pressable(
    onPressed: onPressed,
    radius: 14,
    child: Container(
      constraints: const BoxConstraints(minHeight: 60),
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        spacing: 12,
        children: [
          ?leading,
          Expanded(child: _RowText(title, text)),
          if (tag case final tag?) Flexible(flex: 0, child: Tag(tag)),
          MockIcon(MockIcons.next, size: 20, color: context.palette.muted),
        ],
      ),
    ),
  );
}

/// Wiersz, który tylko informuje. Zrobione rzeczy mają znak.
class StatusRow extends StatelessWidget {
  const StatusRow(this.title, this.text, {this.isDone = false, this.value, super.key});

  final String title;
  final String? text;
  final bool isDone;

  /// Kwota albo znak na końcu wiersza.
  final String? value;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      spacing: 12,
      children: [
        if (isDone)
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: context.palette.linen, shape: BoxShape.circle),
            child: const MockIcon(MockIcons.yes, size: 18, stroke: 3),
          ),
        Expanded(child: _RowText(title, text)),
        if (value case final value?) Text(value, style: context.type.value),
      ],
    ),
  );
}

/// Wiersz z małym przyciskiem, na przykład „Usuń”.
class ActionRow extends StatelessWidget {
  const ActionRow(this.title, {required this.action, required this.onPressed, this.text, super.key});

  final String title;
  final String? text;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      spacing: 12,
      children: [
        Expanded(child: _RowText(title, text)),
        Pressable(
          onPressed: onPressed,
          radius: 14,
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(color: context.palette.linen, borderRadius: BorderRadius.circular(14)),
            child: Text(action, style: context.type.strong),
          ),
        ),
      ],
    ),
  );
}

class _RowText extends StatelessWidget {
  const _RowText(this.title, this.text);

  final String title;
  final String? text;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 2,
    children: [
      Text(title, style: context.type.strong),
      if (text case final text?) Text(text, style: context.type.small),
    ],
  );
}

/// Karta z nazwami i wartościami.
class FactsCard extends StatelessWidget {
  const FactsCard(this.facts, {super.key});

  final List<Fact> facts;

  @override
  Widget build(BuildContext context) => RowsCard([
    for (final (label, value) in facts)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          spacing: 14,
          children: [
            Expanded(flex: 2, child: Text(label, style: context.type.muted.copyWith(height: 1.3))),
            Expanded(
              flex: 3,
              child: Text(value, textAlign: TextAlign.end, style: context.type.value),
            ),
          ],
        ),
      ),
  ]);
}

class Tag extends StatelessWidget {
  const Tag(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
    decoration: BoxDecoration(color: context.palette.linen, borderRadius: BorderRadius.circular(8)),
    child: Text(text, style: context.type.tag),
  );
}

/// Jedna pozycja kosztów: nazwa, wyjaśnienie i kwota.
typedef CostLine = ({String name, String text, String sum});

class CostTable extends StatelessWidget {
  const CostTable({required this.lines, required this.total, super.key});

  final List<CostLine> lines;
  final String total;

  @override
  Widget build(BuildContext context) => RowsCard([
    for (final line in lines)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 14,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(line.name, style: context.type.body),
                  Text(line.text, style: context.type.small),
                ],
              ),
            ),
            Text(line.sum, style: context.type.strong),
          ],
        ),
      ),
    Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        spacing: 14,
        children: [
          Expanded(
            child: Text('Razem', style: headFont(20, color: context.palette.ink)),
          ),
          Text(total, style: headFont(20, color: context.palette.ink)),
        ],
      ),
    ),
  ]);
}
