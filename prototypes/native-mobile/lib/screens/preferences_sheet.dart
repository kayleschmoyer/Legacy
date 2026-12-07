import 'package:material_ui/material_ui.dart';
import 'package:legacy_native_prototype/state/app_controller.dart';
import 'package:legacy_native_prototype/theme/legacy_tokens.dart';

/// Native bottom sheet for Alerts Inbox, Theme Mode, Reduce Motion,
/// Push Preferences, and Legacy Pro entitlements.
Future<void> showProfileAndAlertsSheet(
  BuildContext context, {
  required AppController controller,
  bool startOnAlerts = false,
}) async {
  var showAlerts = startOnAlerts;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetCtx) {
      return AnimatedBuilder(
        animation: controller,
        builder: (ctx, _) {
          final palette = ctx.palette;
          return StatefulBuilder(
            builder: (innerCtx, setSheetState) {
              return Material(
                color: palette.surfacePanel,
                shape: RoundedRectangleBorder(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                  side: BorderSide(color: palette.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(innerCtx).size.height * 0.84,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: palette.border,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: SegmentedButton<bool>(
                            segments: [
                              ButtonSegment(
                                value: true,
                                label: Text(
                                  'Alerts (${controller.unreadAlertCount})',
                                ),
                              ),
                              const ButtonSegment(
                                value: false,
                                label: Text('Profile & Theme'),
                              ),
                            ],
                            selected: {showAlerts},
                            showSelectedIcon: false,
                            onSelectionChanged: (s) =>
                                setSheetState(() => showAlerts = s.first),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Flexible(
                      child: SingleChildScrollView(
                        child: showAlerts
                            ? _buildAlertsTab(innerCtx, controller)
                            : _buildProfileTab(innerCtx, controller),
                      ),
                    ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      );
    },
  );
}

Widget _buildAlertsTab(BuildContext context, AppController controller) {
  final palette = context.palette;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (controller.unreadAlertCount > 0)
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: controller.markAllAlertsRead,
            child: Text(
              'Mark all read',
              style: TextStyle(color: palette.goldText),
            ),
          ),
        ),
      for (final alert in controller.alerts)
        GestureDetector(
          onTap: () => controller.markAlertRead(alert.id),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: alert.unread ? palette.surfaceCard : palette.surfaceSubtle,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: alert.unread
                    ? LegacyBrand.gold.withAlpha(110)
                    : palette.border,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 5),
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: alert.unread
                        ? LegacyBrand.seamRedLight
                        : palette.border,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              alert.title,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: palette.fgStrong,
                              ),
                            ),
                          ),
                          Text(
                            alert.timeAgo,
                            style: TextStyle(fontSize: 11, color: palette.fg4),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        alert.body,
                        style: TextStyle(fontSize: 12.5, color: palette.fg3),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  );
}

Widget _buildProfileTab(BuildContext context, AppController controller) {
  final palette = context.palette;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: palette.surfaceCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: palette.border),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: LegacyBrand.navy,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: LegacyBrand.gold.withAlpha(140)),
              ),
              child: Text(
                'KM',
                style: LegacyTypography.display(
                  18,
                  color: LegacyBrand.goldLight,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'KAYLEM',
                    style:
                        LegacyTypography.display(20, color: palette.fgStrong),
                  ),
                  Text(
                    'Commissioner · Legacy Pro Active',
                    style: TextStyle(fontSize: 12, color: palette.fg3),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 14),
      Text(
        'APPEARANCE',
        style: LegacyTypography.display(
          11,
          color: palette.fg4,
          letterSpacing: 1.2,
        ),
      ),
      const SizedBox(height: 8),
      SegmentedButton<ThemeMode>(
        segments: const [
          ButtonSegment(value: ThemeMode.dark, label: Text('Dark (Signature)')),
          ButtonSegment(value: ThemeMode.light, label: Text('Light Mode')),
        ],
        selected: {controller.themeMode},
        showSelectedIcon: false,
        onSelectionChanged: (s) => controller.setThemeMode(s.first),
      ),
      const SizedBox(height: 12),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text('Reduce Motion', style: TextStyle(color: palette.fg1)),
        subtitle: Text(
          'Honor crossfades-only navigation',
          style: TextStyle(fontSize: 12, color: palette.fg4),
        ),
        value: controller.reduceMotion,
        onChanged: (_) => controller.toggleReduceMotion(),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text('Draft Turn Push', style: TextStyle(color: palette.fg1)),
        subtitle: Text(
          'Live Activity + instant pick alerts',
          style: TextStyle(fontSize: 12, color: palette.fg4),
        ),
        value: controller.pushDraftAlerts,
        onChanged: (_) => controller.togglePushPref('draft'),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(
          'Close Matchup Alerts',
          style: TextStyle(color: palette.fg1),
        ),
        value: controller.pushCloseMatchups,
        onChanged: (_) => controller.togglePushPref('matchup'),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: Text('Trade Proposals', style: TextStyle(color: palette.fg1)),
        value: controller.pushTradeOffers,
        onChanged: (_) => controller.togglePushPref('trade'),
      ),
    ],
  );
}
