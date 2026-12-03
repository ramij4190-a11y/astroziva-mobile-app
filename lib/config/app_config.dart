import 'package:flutter/material.dart';

class AppConfig {
  // Main Website URL that the WebView loads
  static const String initialUrl = 'https://www.astroziva.com/app/';

  // Fallback domain allowed for navigation
  static const String domain = 'astroziva.com';

  // App Identity
  static const String appName = 'AstroZiva™';
  static const String appTagline = 'Sacred Vedic Pujas & Online Astrology';

  // Support Contacts
  static const String supportWhatsApp = '+919830777277';
  static const String supportEmail = 'care@astroziva.com';

  // Sacred Brand Theme Colors
  static const Color primaryColor = Color(0xFFEA580C);      // Saffron Orange
  static const Color primaryDark = Color(0xFFC2410C);       // Deep Vermilion
  static const Color accentGold = Color(0xFFD97706);        // Sacred Temple Gold
  static const Color backgroundLight = Color(0xFFFAFAFA);   // Off-white
  static const Color darkText = Color(0xFF0F172A);          // Slate Dark

  // Custom User Agent identifier so your website knows traffic comes from the official App
  static const String customUserAgentSuffix = ' AstroZivaApp/1.0.0 (Android/iOS)';
}
