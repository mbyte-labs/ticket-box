import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ticketbox/service/screen_size_util.dart';
import 'package:ticketbox/ui/adaptive_layout_builder.dart';
import 'package:ticketbox/ui/common/link_opener.dart';
import 'package:ticketbox/ui/pages/details/common/details_section.dart';
import 'package:ticketbox/ui/routes.dart';

/// No `hl` locale pin, so the Play Store opens in the user's own language.
const _sofalogPlayUrl = 'https://play.google.com/store/apps/details?id=ro.sofalog';

/// Explains that Ticket Box is no longer maintained and that Sofalog continues it, and how to
/// carry the library over (a backup made here is imported there). Reached from the up-next
/// notice and from the About page.
class SofalogPage extends StatelessWidget {
  const SofalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const AdaptiveLayoutBuilder.single(child: _SofalogMobilePage());
  }
}

class _SofalogMobilePage extends StatelessWidget {
  const _SofalogMobilePage();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Moving to Sofalog')),
      // Top inset comes from the AppBar, which extends behind the status bar.
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const DetailsSection(
                title: 'Ticket Box is no longer maintained',
                child: DetailsCard(
                  child: Text(
                    'Ticket Box will not get new features, updates or fixes from now on. The app keeps working as it is, and '
                    'your watch history, ratings and watchlist stay on this device.',
                    style: TextStyle(height: 1.5),
                  ),
                ),
              ),
              const DetailsSection(
                title: 'Sofalog continues it',
                child: DetailsCard(
                  child: Text(
                    'Sofalog is the continuation of Ticket Box. It has the same functionality and the same mindset, and it is '
                    'fully open source. It is available on Google Play, and it is where all future work happens, so please '
                    'move to Sofalog.',
                    style: TextStyle(height: 1.5),
                  ),
                ),
              ),
              DetailsSection(
                title: 'Take your data with you',
                child: DetailsCard(
                  child: Column(
                    children: [
                      const _Step(number: 1, text: 'Here in Ticket Box, open Settings, tap "Backup account" and save the backup file.'),
                      SizedBox(height: ScreenSizeUtil.calculateSize(12)),
                      const _Step(number: 2, text: 'Install Sofalog from Google Play.'),
                      SizedBox(height: ScreenSizeUtil.calculateSize(12)),
                      const _Step(
                        number: 3,
                        text:
                            'In Sofalog, import that backup file. Importing a Ticket Box backup is supported, so your history, '
                            'ratings and watchlist come along.',
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: ScreenSizeUtil.fromLTRB(12, 20, 12, 0),
                child: ElevatedButton.icon(
                  onPressed: () => unawaited(openExternalLink(context, _sofalogPlayUrl)),
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text('Get Sofalog on Google Play'),
                ),
              ),
              Padding(
                padding: ScreenSizeUtil.fromLTRB(12, 8, 12, 24),
                child: OutlinedButton.icon(
                  onPressed: () => unawaited(context.pushNamed(Routes.settings)),
                  icon: const Icon(Icons.backup_outlined, size: 18),
                  label: const Text('Open Settings to back up'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One numbered step of the move.
class _Step extends StatelessWidget {
  final int number;
  final String text;

  const _Step({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final size = ScreenSizeUtil.calculateSize(24);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, color: colorScheme.primary.withValues(alpha: 0.18)),
          child: Text(
            '$number',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: colorScheme.primary),
          ),
        ),
        SizedBox(width: ScreenSizeUtil.calculateSize(12)),
        Expanded(child: Text(text, style: const TextStyle(height: 1.4))),
      ],
    );
  }
}
