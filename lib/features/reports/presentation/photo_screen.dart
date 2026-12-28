import '../../../core/ui.dart';
import '../domain/report.dart';

/// Returns the attached file name, or null when skipped.
class PhotoScreen extends StatefulWidget {
  const PhotoScreen(this.kind, {super.key});

  final ReportKind kind;

  @override
  State<PhotoScreen> createState() => _PhotoScreenState();
}

class _PhotoScreenState extends State<PhotoScreen> {
  bool _selected = false;

  @override
  Widget build(BuildContext context) {
    final kind = widget.kind;
    final name = '${kind.noun}-photo.jpg';
    return HubPage(
      header: '${kind.title} photo',
      title: '${kind.title} photo',
      subtitle: 'Optional evidence',
      children: [
        HubCard(
          title: _selected ? name : 'Add a photo',
          children: [
            if (_selected) ...[
              ReportPhoto(name),
              Text(
                'Check the preview before attaching.',
                style: context.text.bodySmall,
              ),
            ] else
              Text(
                kind == ReportKind.incident
                    ? 'Select a clear image of the incident area. Avoid '
                          'personal details where possible.'
                    : 'Select a clear image showing the hazard and its '
                          'surroundings.',
              ),
          ],
        ),
        if (_selected) ...[
          PrimaryButton(
            'Attach photo',
            onPressed: () => Navigator.of(context).pop(name),
          ),
          SecondaryButton(
            'Choose again',
            onPressed: () => setState(() => _selected = false),
          ),
        ] else ...[
          PrimaryButton(
            'Use sample photo',
            onPressed: () => setState(() => _selected = true),
          ),
          SecondaryButton('Skip', onPressed: () => Navigator.of(context).pop()),
        ],
      ],
    );
  }
}

/// Placeholder for sample evidence. The demo has no camera or storage.
class ReportPhoto extends StatelessWidget {
  const ReportPhoto(this.name, {super.key});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Sample image, $name',
      image: true,
      excludeSemantics: true,
      child: Container(
        height: 160,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.hub.canvas,
          border: Border.all(color: context.hub.divider),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Icon(Icons.image_outlined, size: 40, color: context.hub.muted),
            Text('Sample image', style: context.text.bodySmall),
          ],
        ),
      ),
    );
  }
}
