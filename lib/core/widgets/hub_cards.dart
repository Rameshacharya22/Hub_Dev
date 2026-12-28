import 'package:material_ui/material_ui.dart';

import '../theme/hub_theme.dart';
import 'hub_controls.dart';

class HubCard extends StatelessWidget {
  const HubCard({required this.children, this.title, super.key});

  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.hub.surface,
        border: Border.all(color: context.hub.divider),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          if (title != null)
            Semantics(
              header: true,
              child: Text(title!, style: context.text.titleLarge),
            ),
          ...children,
        ],
      ),
    );
  }
}

/// Small label above a value.
class InfoItem extends StatelessWidget {
  const InfoItem(this.label, this.value, {super.key});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(label, style: context.text.bodySmall),
          Text(value, style: context.text.titleSmall),
        ],
      ),
    );
  }
}

/// Two equal columns that keep the same height.
class HubPair extends StatelessWidget {
  const HubPair(this.first, this.second, {super.key});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Expanded(child: first),
          Expanded(child: second),
        ],
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard(this.label, this.value, {this.onTap, super.key});

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return _Tappable(
      onTap: onTap,
      child: MergeSemantics(
        child: HubCard(
          children: [
            Text(label, style: context.text.bodySmall),
            Text(value, style: context.text.headlineMedium),
          ],
        ),
      ),
    );
  }
}

/// List entry with a meta line, status, title and detail.
class RecordCard extends StatelessWidget {
  const RecordCard({
    required this.meta,
    required this.title,
    required this.detail,
    this.status,
    this.tone = ChipTone.neutral,
    this.onTap,
    super.key,
  });

  final String meta;
  final String title;
  final String detail;
  final String? status;
  final ChipTone tone;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final metaText = Text(meta.toUpperCase(), style: context.text.bodySmall);
    final chip = status == null ? null : StatusChip(status!, tone: tone);
    // With large text the status needs its own line.
    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.3;
    return _Tappable(
      onTap: onTap,
      child: HubCard(
        children: [
          if (largeText) ...[
            metaText,
            ?chip,
          ] else
            Row(
              spacing: 8,
              children: [
                Expanded(child: metaText),
                ?chip,
              ],
            ),
          Text(title, style: context.text.titleSmall),
          Text(detail, style: context.text.bodySmall),
        ],
      ),
    );
  }
}

class _Tappable extends StatelessWidget {
  const _Tappable({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    if (onTap == null) return child;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Stack(
          children: [
            child,
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onTap,
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Titled group of navigation rows.
class MenuGroup extends StatelessWidget {
  const MenuGroup({required this.title, required this.items, super.key});

  final String title;
  final Map<String, VoidCallback> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            style: context.text.titleSmall!.copyWith(color: context.hub.muted),
          ),
        ),
        Material(
          color: context.hub.surface,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (final item in items.entries)
                Semantics(
                  button: true,
                  child: InkWell(
                    onTap: item.value,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 52),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.key,
                              style: context.text.titleSmall,
                            ),
                          ),
                          const HubIcon('chevron_right', size: 20),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Camera viewfinder used for site and checkpoint codes.
class ScannerPanel extends StatelessWidget {
  const ScannerPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: const Color(0xFF1C252E),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 16,
        children: [
          const SizedBox.square(
            dimension: 100,
            child: CustomPaint(painter: _ViewfinderPainter()),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Align the site QR code within the frame',
              textAlign: TextAlign.center,
              style: context.text.labelSmall!.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _ViewfinderPainter extends CustomPainter {
  const _ViewfinderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final frame = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    const inset = 5.0;
    const arm = 26.0;
    final w = size.width - inset;
    final h = size.height - inset;
    final corners = Path()
      ..moveTo(inset, inset + arm)
      ..lineTo(inset, inset)
      ..lineTo(inset + arm, inset)
      ..moveTo(w - arm, inset)
      ..lineTo(w, inset)
      ..lineTo(w, inset + arm)
      ..moveTo(w, h - arm)
      ..lineTo(w, h)
      ..lineTo(w - arm, h)
      ..moveTo(inset + arm, h)
      ..lineTo(inset, h)
      ..lineTo(inset, h - arm);
    canvas.drawPath(corners, frame);
    canvas.drawLine(
      Offset(20, size.height / 2),
      Offset(size.width - 20, size.height / 2),
      Paint()
        ..color = const Color(0xFF5BE49B)
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_ViewfinderPainter oldDelegate) => false;
}
