import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

/// Date / time formatting shared by every screen.
class AppFormat {
  AppFormat._();

  static final DateFormat _date = DateFormat('dd MMM yyyy');
  static final DateFormat _time = DateFormat('hh:mm a');
  static final DateFormat _dateTime = DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat _month = DateFormat('MMM');

  static String date(DateTime d) => _date.format(d);
  static String time(DateTime d) => _time.format(d);
  static String dateTime(DateTime d) => _dateTime.format(d);
  static String monthShort(DateTime d) => _month.format(d);

  static DateTime dayStart(DateTime d) => DateTime(d.year, d.month, d.day);

  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// "Today", "Tomorrow", "Yesterday" or a date.
  static String friendlyDate(DateTime d, {DateTime? now}) {
    final today = dayStart(now ?? DateTime.now());
    final diff = dayStart(d).difference(today).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';
    return date(d);
  }

  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    if (parts.isEmpty) return '?';
    final list = parts.toList();
    if (list.length == 1) return list.first[0].toUpperCase();
    return (list.first[0] + list.last[0]).toUpperCase();
  }
}

/// Result of an attempt to hand something over to the operating system.
class LaunchResult {
  const LaunchResult(this.success, [this.message]);
  final bool success;
  final String? message;
}

/// Opens the device dialer / mail client. Never pretends it worked: if the
/// platform has no handler the caller gets `success == false`.
class AppLauncher {
  AppLauncher._();

  /// Keeps digits and a single leading `+` so `+91 98765 43210` becomes
  /// `+919876543210`.
  static String sanitizePhone(String raw) {
    final trimmed = raw.trim();
    final digits = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    return trimmed.startsWith('+') ? '+$digits' : digits;
  }

  static Future<LaunchResult> call(String phone) async {
    final number = sanitizePhone(phone);
    if (number.isEmpty) {
      return const LaunchResult(false, 'This lead has no contact number.');
    }
    return _launch(
      Uri(scheme: 'tel', path: number),
      'No dialer app is available on this device.',
    );
  }

  static Future<LaunchResult> email(String address) async {
    if (address.trim().isEmpty) {
      return const LaunchResult(false, 'This lead has no email address.');
    }
    return _launch(
      Uri(scheme: 'mailto', path: address.trim()),
      'No email app is available on this device.',
    );
  }

  /// WhatsApp chat via the public `wa.me` link (needs the country code).
  static Future<LaunchResult> whatsapp(String phone) async {
    final digits = sanitizePhone(phone).replaceAll('+', '');
    if (digits.isEmpty) {
      return const LaunchResult(false, 'This lead has no contact number.');
    }
    return _launch(
      Uri.parse('https://wa.me/$digits'),
      'WhatsApp could not be opened on this device.',
    );
  }

  static Future<LaunchResult> sms(String phone) async {
    final number = sanitizePhone(phone);
    if (number.isEmpty) {
      return const LaunchResult(false, 'This lead has no contact number.');
    }
    return _launch(
      Uri(scheme: 'sms', path: number),
      'No messaging app is available on this device.',
    );
  }

  static Future<LaunchResult> _launch(Uri uri, String failure) async {
    try {
      final ok = await launchUrl(uri);
      return ok ? const LaunchResult(true) : LaunchResult(false, failure);
    } catch (_) {
      return LaunchResult(false, failure);
    }
  }
}

/// Basic field validators used by the lead forms.
class Validators {
  Validators._();

  static String? required(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? '$label is required' : null;

  static String? email(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required';
    final ok = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(v.trim());
    return ok ? null : 'Enter a valid email address';
  }

  static String? phone(String? v) {
    if (v == null || v.trim().isEmpty) return 'Contact number is required';
    final digits = v.replaceAll(RegExp(r'[^0-9]'), '');
    return (digits.length >= 10 && digits.length <= 15)
        ? null
        : 'Enter a valid contact number';
  }

  static String? positiveInt(String? v, String label) {
    if (v == null || v.trim().isEmpty) return '$label is required';
    final n = int.tryParse(v.trim());
    return (n == null || n <= 0) ? 'Enter a number greater than 0' : null;
  }
}
