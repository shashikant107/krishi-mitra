import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Loads a banner only after the farmer has reached the home screen.
/// Ad initialization or load failures never block the rest of the app.
class KrushiMitraBannerAd extends StatefulWidget {
  const KrushiMitraBannerAd({super.key});

  @override
  State<KrushiMitraBannerAd> createState() => _KrushiMitraBannerAdState();
}

class _KrushiMitraBannerAdState extends State<KrushiMitraBannerAd> {
  BannerAd? _bannerAd;
  bool _ready = false;

  static const String _adUnitId =
      'ca-app-pub-9101625990788376/6586986734';

  @override
  void initState() {
    super.initState();
    _initializeAndLoad();
  }

  Future<void> _initializeAndLoad() async {
    try {
      await MobileAds.instance.initialize();
      if (!mounted) return;

      final ad = BannerAd(
        adUnitId: _adUnitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (!mounted) {
              ad.dispose();
              return;
            }
            setState(() {
              _bannerAd = ad as BannerAd;
              _ready = true;
            });
          },
          onAdFailedToLoad: (ad, error) {
            debugPrint('Krushi Mitra banner failed to load: $error');
            ad.dispose();
            if (mounted) {
              setState(() {
                _bannerAd = null;
                _ready = false;
              });
            }
          },
        ),
      );

      _bannerAd = ad;
      await ad.load();
    } catch (error, stackTrace) {
      debugPrint('Krushi Mitra AdMob unavailable: $error');
      debugPrintStack(stackTrace: stackTrace);
      _bannerAd?.dispose();
      _bannerAd = null;
      if (mounted) setState(() => _ready = false);
    }
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _bannerAd;
    if (!_ready || ad == null) return const SizedBox.shrink();

    return SizedBox(
      width: ad.size.width.toDouble(),
      height: ad.size.height.toDouble(),
      child: AdWidget(ad: ad),
    );
  }
}
