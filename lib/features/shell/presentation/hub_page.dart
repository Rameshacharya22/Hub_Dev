import '../../../app_state.dart';
import '../../../core/ui.dart';
import '../../account/presentation/help_screen.dart';
import '../../auth/presentation/widgets/auth_ui.dart';
import '../../communication/presentation/notifications_screen.dart';

enum HeaderAction { help, notifications, accessHelp, none }

/// Standard screen: white header, scrolling body on the neutral canvas.
class HubPage extends StatelessWidget {
  const HubPage({
    required this.header,
    required this.children,
    this.title,
    this.subtitle,
    this.subtitleIsError = false,
    this.action = HeaderAction.help,
    this.showBack = true,
    this.scrollController,
    super.key,
  });

  final String header;
  final String? title;
  final String? subtitle;
  final bool subtitleIsError;
  final HeaderAction action;
  final bool showBack;
  final ScrollController? scrollController;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final hub = context.hub;
    return Scaffold(
      body: Column(
        children: [
          Material(
            color: hub.surface,
            child: SafeArea(
              bottom: false,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Row(
                  children: [
                    if (showBack && Navigator.of(context).canPop())
                      IconButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        tooltip: 'Back',
                        icon: HubIcon('back', color: hub.accent),
                      )
                    else
                      const SizedBox(width: 16),
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(header, style: context.text.titleLarge),
                      ),
                    ),
                    _HeaderActionButton(action),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 16,
                      children: [
                        if (title != null)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 8,
                            children: [
                              Text(title!, style: context.text.headlineSmall),
                              if (subtitle != null)
                                Text(
                                  subtitle!,
                                  style: context.text.bodySmall!.copyWith(
                                    color: subtitleIsError ? hub.error : null,
                                  ),
                                ),
                            ],
                          ),
                        ...children,
                      ],
                    ),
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

class _HeaderActionButton extends StatelessWidget {
  const _HeaderActionButton(this.action);

  final HeaderAction action;

  @override
  Widget build(BuildContext context) {
    final hub = context.hub;
    switch (action) {
      case HeaderAction.none:
        return const SizedBox.shrink();
      case HeaderAction.help:
        return IconButton(
          tooltip: 'Help',
          onPressed: () => push(context, const HelpScreen()),
          icon: HubIcon('help', color: hub.ink),
        );
      case HeaderAction.accessHelp:
        return IconButton(
          tooltip: 'Help',
          onPressed: () => showAccessHelp(context),
          icon: HubIcon('help', color: hub.ink),
        );
      case HeaderAction.notifications:
        final unread = AppScope.of(context).messages.unreadNotifications;
        return IconButton(
          tooltip: unread == 0
              ? 'Notifications'
              : 'Notifications, $unread unread',
          onPressed: () => push(context, const NotificationsScreen()),
          icon: Badge(
            isLabelVisible: unread > 0,
            smallSize: 8,
            backgroundColor: hub.error,
            child: HubIcon('bell', color: hub.accent),
          ),
        );
    }
  }
}

/// Result of a finished action, with its reference number.
class ReceiptPage extends StatelessWidget {
  const ReceiptPage({
    required this.title,
    required this.subtitle,
    required this.cardTitle,
    required this.cardBody,
    required this.actions,
    this.status,
    this.tone = ChipTone.success,
    this.isError = false,
    super.key,
  });

  final String title;
  final String subtitle;
  final String cardTitle;
  final String cardBody;
  final String? status;
  final ChipTone tone;
  final bool isError;
  final List<Widget> Function(BuildContext) actions;

  @override
  Widget build(BuildContext context) {
    return HubPage(
      header: title,
      title: title,
      subtitle: subtitle,
      subtitleIsError: isError,
      action: HeaderAction.notifications,
      children: [
        HubCard(
          title: cardTitle,
          children: [
            Text(
              cardBody,
              style: context.text.bodyMedium!.copyWith(
                color: context.hub.muted,
              ),
            ),
            if (status != null) StatusChip(status!, tone: tone),
          ],
        ),
        ...actions(context),
      ],
    );
  }
}
