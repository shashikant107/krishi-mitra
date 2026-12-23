import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class KrushiMitraBannerAd extends StatefulWidget {
  const KrushiMitraBannerAd({super.key});

  @override
  State<KrushiMitraBannerAd> createState() => _KrushiMitraBannerAdState();
}

class _KrushiMitraBannerAdState extends State<KrushiMitraBannerAd> {
  BannerAd? _bannerAd;
  bool _loaded = false;

  // Google test banner is used in debug builds. The real unit is used only in release.
  static const String _testBannerId = 'ca-app-pub-3940256099942544/6300978111';
  static const String _releaseBannerId = 'ca-app-pub-9101625990788376/3739060608';

  @override
  void initState() {
    super.initState();
    _loadBanner();
  }

  void _loadBanner() {
    final ad = BannerAd(
      adUnitId: kDebugMode ? _testBannerId : _releaseBannerId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (ad) {
          if (!mounted) {
            ad.dispose();
            return;
          }
          setState(() => _loaded = true);
        },
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          if (mounted) setState(() => _loaded = false);
        },
      ),
    );
    _bannerAd = ad;
    ad.load();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _bannerAd;
    if (!_loaded || ad == null) return const SizedBox.shrink();
    return SizedBox(
      width: ad.size.width.toDouble(),
      height: ad.size.height.toDouble(),
      child: AdWidget(ad: ad),
    );
  }
}
