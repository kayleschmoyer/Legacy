import 'dart:ui';
import 'package:material_ui/material_ui.dart';
import 'package:legacy_native_prototype/screens/field_screen.dart';
import 'package:legacy_native_prototype/screens/game_day_screen.dart';
import 'package:legacy_native_prototype/screens/preferences_sheet.dart';
import 'package:legacy_native_prototype/screens/vault_screen.dart';
import 'package:legacy_native_prototype/screens/war_room_screen.dart';
import 'package:legacy_native_prototype/state/app_controller.dart';
import 'package:legacy_native_prototype/theme/legacy_tokens.dart';
import 'package:legacy_native_prototype/widgets/dynamic_live_island.dart';

class LegacyAppShell extends StatelessWidget {
  const LegacyAppShell({required this.controller, super.key});

  final AppController controller;

  void _showToast(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(20, 0, 20, 92),
          backgroundColor: const Color(0xFF16223A),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: LegacyBrand.gold.withAlpha(150)),
          ),
          content: Text(
            message,
            style: const TextStyle(
              color: LegacyBrand.onAccent,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final palette = context.palette;
        final unread = controller.unreadAlertCount;

        final pages = [
          GameDayScreen(
            key: const ValueKey('screen_game_day'),
            controller: controller,
            onJumpToField: () => controller.setNavIndex(1),
            onJumpToWarRoom: () => controller.setNavIndex(2),
            onShowMessage: (m) => _showToast(context, m),
          ),
          FieldScreen(
            key: const ValueKey('screen_field'),
            controller: controller,
            onShowMessage: (m) => _showToast(context, m),
          ),
          WarRoomScreen(
            key: const ValueKey('screen_war_room'),
            controller: controller,
            onShowMessage: (m) => _showToast(context, m),
          ),
          VaultScreen(
            key: const ValueKey('screen_vault'),
            controller: controller,
            onShowMessage: (m) => _showToast(context, m),
          ),
        ];

        return Scaffold(
          backgroundColor: palette.bg,
          body: SafeArea(
            bottom: false,
            child: Stack(
              children: [
                Column(
                  children: [
                    // Minimal Native Top Bar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 6, 18, 4),
                      child: Row(
                        children: [
                          Container(
                            width: 32,
                            height: 32,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: LegacyBrand.navy,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: LegacyBrand.gold.withAlpha(140),
                              ),
                            ),
                            child: Text(
                              'LS',
                              style: LegacyTypography.display(
                                13,
                                color: LegacyBrand.goldLight,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'LEGACY SPORTS',
                                style: LegacyTypography.display(
                                  15,
                                  color: palette.fgStrong,
                                  letterSpacing: 1.4,
                                ),
                              ),
                              Text(
                                'NATIVE EDITION',
                                style: LegacyTypography.display(
                                  9.5,
                                  color: palette.goldText,
                                  letterSpacing: 1.6,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          // Alerts Bell
                          Stack(
                            clipBehavior: Clip.none,
                            children: [
                              IconButton(
                                tooltip: 'Alerts',
                                onPressed: () => showProfileAndAlertsSheet(
                                  context,
                                  controller: controller,
                                  startOnAlerts: true,
                                ),
                                style: IconButton.styleFrom(
                                  backgroundColor: palette.surfacePanel,
                                  foregroundColor: palette.fg2,
                                ),
                                icon: const Icon(
                                  Icons.notifications_none_rounded,
                                  size: 20,
                                ),
                              ),
                              if (unread > 0)
                                Positioned(
                                  right: 4,
                                  top: 4,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 5,
                                      vertical: 1,
                                    ),
                                    decoration: BoxDecoration(
                                      color: LegacyBrand.seamRed,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '$unread',
                                      style: LegacyTypography.stat(
                                        10,
                                        color: LegacyBrand.onAccent,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(width: 6),
                          // Profile Avatar Button
                          GestureDetector(
                            onTap: () => showProfileAndAlertsSheet(
                              context,
                              controller: controller,
                            ),
                            child: Container(
                              width: 38,
                              height: 38,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: LegacyBrand.navy,
                                border: Border.all(
                                  color: LegacyBrand.gold.withAlpha(150),
                                  width: 1.4,
                                ),
                              ),
                              child: Text(
                                'KM',
                                style: LegacyTypography.display(
                                  12,
                                  color: LegacyBrand.onAccent,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Expandable Dynamic Live Island
                    DynamicLiveIsland(
                      controller: controller,
                      onJumpToWarRoom: () => controller.setNavIndex(2),
                      onQuickDraftMessage: (msg) => _showToast(context, msg),
                    ),

                    // Active Native Screen
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: Duration(
                          milliseconds: controller.reduceMotion ? 100 : 200,
                        ),
                        child: pages[controller.selectedNavIndex],
                      ),
                    ),
                  ],
                ),

                // Floating Frosted-Glass Bottom Navigation Pill
                Positioned(
                  left: 18,
                  right: 18,
                  bottom: 18,
                  child: SafeArea(
                    top: false,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: palette.glassBg,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: palette.border,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withAlpha(90),
                                blurRadius: 24,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _NavPillItem(
                                icon: Icons.stadium_rounded,
                                label: 'Game Day',
                                active: controller.selectedNavIndex == 0,
                                onTap: () => controller.setNavIndex(0),
                              ),
                              _NavPillItem(
                                icon: Icons.sports_baseball_rounded,
                                label: 'Field',
                                active: controller.selectedNavIndex == 1,
                                onTap: () => controller.setNavIndex(1),
                              ),
                              _NavPillItem(
                                icon: Icons.bolt_rounded,
                                label: 'War Room',
                                active: controller.selectedNavIndex == 2,
                                liveDot: controller.isOnTheClock,
                                onTap: () => controller.setNavIndex(2),
                              ),
                              _NavPillItem(
                                icon: Icons.auto_graph_rounded,
                                label: 'Vault',
                                active: controller.selectedNavIndex == 3,
                                onTap: () => controller.setNavIndex(3),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NavPillItem extends StatelessWidget {
  const _NavPillItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
    this.liveDot = false,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;
  final bool liveDot;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: active
                ? (liveDot ? LegacyBrand.seamRed : LegacyBrand.navy)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Icon(
                    icon,
                    size: 19,
                    color: active ? LegacyBrand.onAccent : palette.fg3,
                  ),
                  if (liveDot && !active)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: LegacyBrand.seamRedLight,
                        ),
                      ),
                    ),
                ],
              ),
              if (active) ...[
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: LegacyTypography.display(
                      11,
                      color: LegacyBrand.onAccent,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
