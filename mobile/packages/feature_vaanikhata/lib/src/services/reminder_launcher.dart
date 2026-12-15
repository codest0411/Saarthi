import 'package:url_launcher/url_launcher.dart';

/// Builds polite multilingual payment reminders and opens WhatsApp or SMS intents.
class ReminderLauncher {
  static String buildLocalReminder({
    required String personName,
    required double amountDue,
    required String language,
  }) {
    final amt = amountDue.round();
    switch (language) {
      case 'hi':
        return 'Namaste $personName ji, aapke ₹$amt baaki hain. Kripya suvidha anusar bhugtan kar dein. Dhanyavaad!';
      case 'mr':
        return 'Namaskar $personName, tumche ₹$amt baaki aahet. Krupaya velesir jama karavet. Dhanyavaad!';
      case 'kn':
        return 'Namaskara $personName, nimma ₹$amt baaki ide. Dayavittu payment maadi. Dhanyavadagalu!';
      default:
        return 'Hi $personName, a gentle reminder that ₹$amt is pending. Please settle when convenient. Thank you!';
    }
  }

  static Future<bool> openWhatsApp(String message) async {
    final uri = Uri.parse(
      'https://wa.me/?text=${Uri.encodeComponent(message)}',
    );
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<bool> openSms(String message) async {
    final uri = Uri(
      scheme: 'sms',
      queryParameters: {'body': message},
    );
    return launchUrl(uri);
  }
}
