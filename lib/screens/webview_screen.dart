import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';
import 'offline_screen.dart';

class WebViewScreen extends StatefulWidget {
  const WebViewScreen({Key? key}) : super(key: key);

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  InAppWebViewController? _webViewController;
  PullToRefreshController? _pullToRefreshController;
  final ValueNotifier<double> _progressNotifier = ValueNotifier<double>(0.0);

  bool _isOffline = false;
  DateTime? _lastBackPressTime;

  @override
  void initState() {
    super.initState();
    _initPullToRefresh();
  }

  @override
  void dispose() {
    _progressNotifier.dispose();
    super.dispose();
  }

  void _initPullToRefresh() {
    _pullToRefreshController = kIsWeb
        ? null
        : PullToRefreshController(
            settings: PullToRefreshSettings(
              color: AppConfig.primaryColor,
              backgroundColor: Colors.white,
            ),
            onRefresh: () async {
              if (defaultTargetPlatform == TargetPlatform.android) {
                _webViewController?.reload();
              } else if (defaultTargetPlatform == TargetPlatform.iOS) {
                _webViewController?.loadUrl(
                  urlRequest: URLRequest(url: await _webViewController?.getUrl()),
                );
              }
            },
          );
  }

  // Handle Android Native Back Button (WebView History vs Exit)
  Future<bool> _handleWillPop() async {
    if (_webViewController != null && await _webViewController!.canGoBack()) {
      _webViewController!.goBack();
      return false; // Do not exit app; navigate back in webview
    }

    // Double tap back to exit application
    final now = DateTime.now();
    if (_lastBackPressTime == null || now.difference(_lastBackPressTime!) > const Duration(seconds: 2)) {
      _lastBackPressTime = now;
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Press back again to exit AstroZiva'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return false;
    }
    return true; // Exit app
  }

  // Launch external deep-links (UPI Apps, WhatsApp, Phone calls)
  Future<bool> _handleExternalNavigation(Uri uri) async {
    final scheme = uri.scheme.toLowerCase();

    // 1. UPI Payment Links (Google Pay, PhonePe, Paytm, BHIM, etc.)
    if (scheme == 'upi') {
      try {
        final launched = await launchUrl(uri, mode: LaunchMode.externalNonBrowserApplication);
        if (!launched) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        }
        return true;
      } catch (e) {
        debugPrint('Error launching UPI URI: $e');
        return false;
      }
    }

    // 2. Android Intent URIs (Razorpay / Chrome App intents)
    if (scheme == 'intent') {
      try {
        final intentUrl = uri.toString();
        if (intentUrl.contains('scheme=upi')) {
          final upiIndex = intentUrl.indexOf('intent://');
          final endIdx = intentUrl.indexOf('#Intent');
          if (upiIndex != -1 && endIdx != -1) {
            final rawUpi = 'upi://' + intentUrl.substring(upiIndex + 9, endIdx);
            final cleanUpiUri = Uri.tryParse(rawUpi);
            if (cleanUpiUri != null) {
              await launchUrl(cleanUpiUri, mode: LaunchMode.externalNonBrowserApplication);
              return true;
            }
          }
        }
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return true;
      } catch (e) {
        debugPrint('Error launching Intent URI: $e');
        return false;
      }
    }

    // 3. Direct WhatsApp Links
    if (scheme == 'whatsapp' || uri.host == 'wa.me' || uri.host == 'api.whatsapp.com') {
      try {
        await launchUrl(uri, mode: LaunchMode.externalNonBrowserApplication);
        return true;
      } catch (e) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return true;
      }
    }

    // 4. Telephone Dialing & SMS
    if (scheme == 'tel' || scheme == 'sms' || scheme == 'mailto') {
      try {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return true;
      } catch (e) {
        debugPrint('Error launching communication URI: $e');
        return false;
      }
    }

    // 5. External third-party domains (YouTube, Social Media)
    if (scheme == 'http' || scheme == 'https') {
      final host = uri.host.toLowerCase();
      // Keep all AstroZiva pages and payment gateways inside the webview
      if (host.contains('astroziva.com') ||
          host.contains('razorpay.com') ||
          host.contains('google.com') ||
          host.contains('cashfree.com')) {
        return false; // Load inside WebView
      }

      // External sites open in default system browser
      await launchUrl(uri, mode: LaunchMode.externalApplication);
      return true;
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (_isOffline) {
      return OfflineScreen(
        onRetry: () {
          setState(() => _isOffline = false);
          _webViewController?.reload();
        },
      );
    }

    return WillPopScope(
      onWillPop: _handleWillPop,
      child: Scaffold(
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: Stack(
            children: [
              // Core WebView Container wrapped in RepaintBoundary so progress/overlay repaints never touch platform view
              RepaintBoundary(
                child: InAppWebView(
                  initialUrlRequest: URLRequest(url: WebUri(AppConfig.initialUrl)),
                  initialSettings: InAppWebViewSettings(
                    useShouldOverrideUrlLoading: true,
                    mediaPlaybackRequiresUserGesture: false,
                    allowsInlineMediaPlayback: true,
                    javaScriptEnabled: true,
                    domStorageEnabled: true,
                    databaseEnabled: true,
                    supportZoom: false,
                    useHybridComposition: true,
                    transparentBackground: false,
                    overScrollMode: OverScrollMode.NEVER,
                    scrollBarStyle: ScrollBarStyle.SCROLLBARS_INSIDE_OVERLAY,
                    applicationNameForUserAgent: AppConfig.customUserAgentSuffix,
                    cacheEnabled: true,
                    safeBrowsingEnabled: true,
                    preferredContentMode: UserPreferredContentMode.MOBILE,
                  ),
                  pullToRefreshController: _pullToRefreshController,
                  onWebViewCreated: (controller) {
                    _webViewController = controller;
                  },
                  onLoadStart: (controller, url) {
                    _progressNotifier.value = 0.08;
                  },
                  onProgressChanged: (controller, progress) {
                    final next = progress / 100.0;
                    _progressNotifier.value = next;
                    if (progress == 100) {
                      _pullToRefreshController?.endRefreshing();
                    }
                  },
                  onLoadStop: (controller, url) {
                    _progressNotifier.value = 1.0;
                    if (_isOffline && mounted) {
                      setState(() => _isOffline = false);
                    }
                    _pullToRefreshController?.endRefreshing();
                  },
                  onReceivedError: (controller, request, error) {
                    _pullToRefreshController?.endRefreshing();
                    if (request.isForMainFrame ?? true) {
                      if (mounted) {
                        setState(() => _isOffline = true);
                      }
                    }
                  },
                  shouldOverrideUrlLoading: (controller, navigationAction) async {
                    final uri = navigationAction.request.url;
                    if (uri == null) return NavigationActionPolicy.ALLOW;

                    final handledExternally = await _handleExternalNavigation(uri);
                    if (handledExternally) {
                      return NavigationActionPolicy.CANCEL;
                    }

                    return NavigationActionPolicy.ALLOW;
                  },
                ),
              ),

              // Isolated Top Loading Progress Bar (never triggers full Scaffold/WebView rebuilds)
              ValueListenableBuilder<double>(
                valueListenable: _progressNotifier,
                builder: (context, progress, _) {
                  if (progress <= 0.0 || progress >= 1.0) {
                    return const SizedBox.shrink();
                  }
                  return Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: LinearProgressIndicator(
                      value: progress,
                      backgroundColor: Colors.transparent,
                      valueColor: const AlwaysStoppedAnimation<Color>(AppConfig.primaryColor),
                      minHeight: 2.5,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
