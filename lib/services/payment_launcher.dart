import 'package:url_launcher/url_launcher.dart';

/// InstaMed / external checkout handoff (injectable in tests).
abstract class PaymentLauncher {
  Future<bool> openPaymentPage(String paymentPageUrl);
}

class UrlLauncherPaymentLauncher implements PaymentLauncher {
  @override
  Future<bool> openPaymentPage(String paymentPageUrl) {
    return launchUrl(Uri.parse(paymentPageUrl), mode: LaunchMode.externalApplication);
  }
}