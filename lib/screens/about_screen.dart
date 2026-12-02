import 'package:flutter/material.dart';

import '../app/snake_theme.dart';
import '../localization/app_localizations.dart';
import '../services/platform_services.dart';
import '../widgets/secondary_page.dart';
import '../widgets/snake_chrome.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key, required this.platform});

  final PlatformServices platform;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return SecondaryPage(
      title: strings.text('about'),
      children: [
        const Align(
          alignment: AlignmentDirectional.centerStart,
          child: BrandLockup(),
        ),
        const SizedBox(height: 15),
        const Text(
          'Codlivo Snake',
          style: TextStyle(fontSize: 31, fontWeight: FontWeight.w800),
        ),
        Text(
          "${strings.text('version')} 1.0.0",
          style: const TextStyle(color: snakeMuted),
        ),
        const SizedBox(height: 21),
        Text(strings.text('developedBy')),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: () => showLicensePage(
              context: context,
              applicationName: 'Codlivo Snake',
              applicationVersion: '1.0.0',
            ),
            child: Text(strings.text('license')),
          ),
        ),
        const SizedBox(height: 8),
        Text(strings.text('tagline')),
        if (platform.repositoryUrl.isNotEmpty) ...[
          const SizedBox(height: 17),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const ValueKey('repository-button'),
              onPressed: () async {
                final opened = await platform.openRepository();
                if (!opened && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(strings.text('repositoryError'))),
                  );
                }
              },
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: Text(strings.text('repository')),
            ),
          ),
        ],
      ],
    );
  }
}
