import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// IDs de teste oficiais do Google. Trocar pelos IDs reais do AdMob
/// somente no build final de release, depois que a conta AdMob estiver ativa.
class AdService extends ChangeNotifier {
  static const testBannerAdUnitId = 'ca-app-pub-3940256099942544/6300978111';
  static const testInterstitialAdUnitId =
      'ca-app-pub-3940256099942544/1033173712';

  bool _canRequestAds = false;
  bool get canRequestAds => _canRequestAds;

  InterstitialAd? _interstitialAd;

  Future<void> initialize() async {
    final completer = _ConsentCompleter();

    ConsentInformation.instance.requestConsentInfoUpdate(
      ConsentRequestParameters(),
      () => ConsentForm.loadAndShowConsentFormIfRequired(
        (_) => completer.complete(),
      ),
      (_) => completer.complete(),
    );

    await completer.future;

    _canRequestAds = await ConsentInformation.instance.canRequestAds();
    if (_canRequestAds) {
      await MobileAds.instance.initialize();
      _loadInterstitialAd();
    }
    notifyListeners();
  }

  void _loadInterstitialAd() {
    InterstitialAd.load(
      adUnitId: testInterstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (_) => _interstitialAd = null,
      ),
    );
  }

  void showInterstitialIfReady() {
    if (!_canRequestAds) return;
    final ad = _interstitialAd;
    if (ad == null) return;

    _interstitialAd = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _loadInterstitialAd();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _loadInterstitialAd();
      },
    );
    ad.show();
  }
}

class _ConsentCompleter {
  final _completer = Completer<void>();
  Future<void> get future => _completer.future;
  void complete() {
    if (!_completer.isCompleted) _completer.complete();
  }
}
