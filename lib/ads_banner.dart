import 'package:flutter/material.dart';

/// Temporarily disabled while diagnosing a startup crash on some Android phones.
/// The widget remains in place so the rest of the app UI does not need to change.
class KrushiMitraBannerAd extends StatelessWidget {
  const KrushiMitraBannerAd({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
