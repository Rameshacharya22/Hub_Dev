import 'package:material_ui/material_ui.dart';

import '../format.dart';
import '../theme/hub_theme.dart';

class HubTextField extends StatelessWidget {
  const HubTextField({
    required this.label,
    this.controller,
    this.initialValue,
    this.onChanged,
    this.error,
    this.helper,
    this.maxLines = 1,
    this.keyboardType,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final String? initialValue;
  final ValueChanged<String>? onChanged;
  final String? error;
  final String? helper;
  final int maxLines;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: TextFormField(
        controller: controller,
        initialValue: initialValue,
        onChanged: onChanged,
        minLines: maxLines,
        maxLines: maxLines,
        keyboardType:
            keyboardType ??
            (maxLines > 1 ? TextInputType.multiline : TextInputType.text),
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: label,
          alignLabelWithHint: true,
          errorText: error,
          helperText: helper,
        ),
      ),
    );
  }
}

class HubSelect<T extends Object> extends StatelessWidget {
  const HubSelect({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.labelOf,
    this.error,
    super.key,
  });

  final String label;
  final T? value;
  final List<T> options;
  final ValueChanged<T> onChanged;
  final String Function(T)? labelOf;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: DropdownButtonFormField<T>(
        // The field keeps its own state, so rebuild it when the value changes.
        key: ValueKey(value),
        initialValue: value,
        isExpanded: true,
        dropdownColor: context.hub.surface,
        style: context.text.bodyLarge,
        decoration: InputDecoration(labelText: label, errorText: error),
        items: [
          for (final option in options)
            DropdownMenuItem(
              value: option,
              child: Text(
                labelOf?.call(option) ?? '$option',
                overflow: TextOverflow.ellipsis,
              ),
            ),
        ],
        onChanged: (next) {
          if (next != null) onChanged(next);
        },
      ),
    );
  }
}

class HubDateField extends StatelessWidget {
  const HubDateField({
    required this.label,
    required this.value,
    required this.first,
    required this.last,
    required this.onChanged,
    this.error,
    super.key,
  });

  final String label;
  final DateTime value;
  final DateTime first;
  final DateTime last;
  final ValueChanged<DateTime> onChanged;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return _PickerField(
      label: label,
      text: formatDate(value),
      error: error,
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: value,
          firstDate: first,
          lastDate: last,
        );
        if (picked != null) onChanged(picked);
      },
    );
  }
}

class HubTimeField extends StatelessWidget {
  const HubTimeField({
    required this.label,
    required this.value,
    required this.onChanged,
    this.error,
    super.key,
  });

  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return _PickerField(
      label: label,
      text: formatTime(value),
      error: error,
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: TimeOfDay.fromDateTime(value),
        );
        if (picked != null) {
          onChanged(
            DateTime(
              value.year,
              value.month,
              value.day,
              picked.hour,
              picked.minute,
            ),
          );
        }
      },
    );
  }
}

class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.text,
    required this.onTap,
    this.error,
  });

  final String label;
  final String text;
  final VoidCallback onTap;
  final String? error;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: InputDecorator(
            decoration: InputDecoration(labelText: label, errorText: error),
            child: Text(text, style: context.text.bodyLarge),
          ),
        ),
      ),
    );
  }
}

/// Checkbox row with a full-width touch target.
class HubCheckRow extends StatelessWidget {
  const HubCheckRow({
    required this.label,
    required this.value,
    required this.onChanged,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        controlAffinity: ListTileControlAffinity.leading,
        horizontalTitleGap: 4,
        title: Text(label, style: context.text.bodyMedium),
        value: value,
        onChanged: onChanged == null ? null : (next) => onChanged!(next!),
      ),
    );
  }
}
