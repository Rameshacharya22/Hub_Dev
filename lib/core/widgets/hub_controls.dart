import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/hub_theme.dart';

class HubIcon extends StatelessWidget {
  const HubIcon(this.name, {this.size = 24, this.color, super.key});

  final String name;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/icons/$name.svg',
      width: size,
      height: size,
      excludeFromSemantics: true,
      colorFilter: ColorFilter.mode(
        color ?? context.hub.muted,
        BlendMode.srcIn,
      ),
    );
  }
}

/// Main action on a screen.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton(this.label, {required this.onPressed, super.key});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => ElevatedButton(
    onPressed: onPressed,
    child: Text(label, textAlign: TextAlign.center),
  );
}

/// Alternative or cancel action.
class SecondaryButton extends StatelessWidget {
  const SecondaryButton(this.label, {required this.onPressed, super.key});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onPressed,
    child: Text(label, textAlign: TextAlign.center),
  );
}

/// SOS and destructive actions.
class EmergencyButton extends StatelessWidget {
  const EmergencyButton(this.label, {required this.onPressed, super.key});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => ElevatedButton(
    style: ElevatedButton.styleFrom(
      backgroundColor: context.hub.emergency,
      foregroundColor: Colors.white,
    ),
    onPressed: onPressed,
    child: Text(label, textAlign: TextAlign.center),
  );
}

enum ChipTone { active, success, pending, danger, neutral }

/// Status always carries a text label, never colour alone.
class StatusChip extends StatelessWidget {
  const StatusChip(this.label, {this.tone = ChipTone.neutral, super.key});

  final String label;
  final ChipTone tone;

  @override
  Widget build(BuildContext context) {
    final hub = context.hub;
    final (fill, color) = switch (tone) {
      ChipTone.active => (const Color(0x2900A76F), hub.activeText),
      ChipTone.success => (const Color(0x2922C55E), hub.successText),
      ChipTone.pending => (const Color(0x29FFAB00), hub.pendingText),
      ChipTone.danger => (const Color(0x29FF5630), hub.dangerText),
      ChipTone.neutral => (const Color(0x29919EAB), hub.ink),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: context.text.labelSmall!.copyWith(color: color),
      ),
    );
  }
}

/// Outlined drop-down used to filter a list.
class FilterMenu<T> extends StatelessWidget {
  const FilterMenu({
    required this.value,
    required this.options,
    required this.labelOf,
    required this.onSelected,
    required this.tooltip,
    super.key,
  });

  final T value;
  final List<T> options;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelected;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      tooltip: tooltip,
      initialValue: value,
      onSelected: onSelected,
      itemBuilder: (_) => [
        for (final option in options)
          PopupMenuItem(value: option, child: Text(labelOf(option))),
      ],
      child: Container(
        constraints: const BoxConstraints(minHeight: 48),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: context.hub.outline),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                labelOf(value),
                overflow: TextOverflow.ellipsis,
                style: context.text.titleSmall,
              ),
            ),
            const SizedBox(width: 12),
            HubIcon('chevron_down', size: 16, color: context.hub.ink),
          ],
        ),
      ),
    );
  }
}

/// Underlined text tabs used above a list.
class FilterTabs<T> extends StatelessWidget {
  const FilterTabs({
    required this.value,
    required this.options,
    required this.labelOf,
    required this.onSelected,
    super.key,
  });

  final T value;
  final List<T> options;
  final String Function(T) labelOf;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        spacing: 16,
        children: [
          for (final option in options)
            Semantics(
              button: true,
              selected: option == value,
              child: InkWell(
                onTap: () => onSelected(option),
                child: Container(
                  constraints: const BoxConstraints(
                    minWidth: 56,
                    minHeight: 48,
                  ),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        width: 2,
                        color: option == value
                            ? context.hub.ink
                            : Colors.transparent,
                      ),
                    ),
                  ),
                  child: Text(
                    labelOf(option),
                    style: context.text.titleSmall!.copyWith(
                      color: option == value
                          ? context.hub.ink
                          : context.hub.muted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
