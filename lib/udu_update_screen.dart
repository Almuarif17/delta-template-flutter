// UDU "Check for updates" screen (Flutter) — pre-wired in template, Path A.
// Talks to delta-android engine via delta-flutter MethodChannel. No edits needed:
// DeltaDeck fills __GITHUB_REPO__ at repo creation.
import 'package:flutter/material.dart';
import 'package:delta_flutter/delta_flutter.dart';

class UduUpdateScreen extends StatefulWidget {
  const UduUpdateScreen({super.key});
  @override
  State<UduUpdateScreen> createState() => _UduUpdateScreenState();
}

class _UduUpdateScreenState extends State<UduUpdateScreen> {
  String _status = 'Tap Check to look for a small update.';
  double _progress = 0;

  Future<void> _check() async {
    setState(() => _status = 'Checking… (uses ~1 KB)');
    final r = await DeltaFlutter.check(repo: '__GITHUB_REPO__');
    if (r is UpToDate) {
      setState(() => _status = 'You are on the latest version ✅');
    } else if (r is UpdateAvailable) {
      setState(() => _status =
          'v${r.versionName} available: ${r.patchMb} MB patch instead of ${r.fullMb} MB (${r.savedPct}% smaller). Downloading…');
      final done = await DeltaFlutter.downloadAndApply(
        onProgress: (a, b) => setState(() => _progress = a / b),
      );
      setState(() => _status = done is ReadyToInstall
          ? 'Ready — tap Install (Android will confirm).'
          : 'Download had a problem, will retry with full APK.');
      if (done is ReadyToInstall) await DeltaFlutter.install();
    } else {
      setState(() => _status = 'Could not check now — try again later.');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Updates (small & cheap)')),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(children: [
            Text(_status),
            const SizedBox(height: 16),
            LinearProgressIndicator(value: _progress),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _check, child: const Text('Check for updates')),
          ]),
        ),
      );
}
