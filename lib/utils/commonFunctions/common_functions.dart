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

  /// "Just now", "5 min ago", "3 h ago", "2 days ago", then a date.
  static String timeAgo(DateTime d, {DateTime? now}) {
    final diff = (now ?? DateTime.now()).difference(d);
    if (diff.isNegative || diff.inMinutes < 1) return 'Just now';
    if (diff.inHours < 1) return '${diff.inMinutes} min ago';
    if (diff.inDays < 1) return '${diff.inHours} h ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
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

  /// Opens the place in the maps app (Google Maps in the browser as fallback).
  static Future<LaunchResult> maps(String place) => _launch(
    Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': place}),
    'No maps app is available on this device.',
  );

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

  /// Login id: a valid email, or a 10-digit mobile number (optionally with
  /// +91 / 0 in front).
  static String? emailOrPhone(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return 'Enter your email or phone number';
    if (value.contains('@') || RegExp(r'[A-Za-z]').hasMatch(value)) {
      return email(value) == null ? null : 'Enter a valid email address';
    }
    if (!RegExp(r'^[0-9+\-\s()]+$').hasMatch(value)) {
      return 'Enter a valid email or phone number';
    }
    var digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length == 12 && digits.startsWith('91')) {
      digits = digits.substring(2);
    } else if (digits.length == 11 && digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    return digits.length == 10 ? null : 'Enter a valid 10-digit phone number';
  }

  /// Same rule as the web app: 8+ characters with a lower-case letter, an
  /// upper-case letter, a number and one of `@ $ ! % * ? & . ,`; no other
  /// characters.
  static String? newPassword(String? v) {
    final value = v ?? '';
    if (value.isEmpty) return 'Enter a new password';
    if (value.length < 8) return 'Use at least 8 characters';
    if (!RegExp(r'^[A-Za-z\d@$!%*?&.,]+$').hasMatch(value)) {
      return 'Use only letters, numbers and @ \$ ! % * ? & . ,';
    }
    if (!RegExp(r'[a-z]').hasMatch(value) ||
        !RegExp(r'[A-Z]').hasMatch(value) ||
        !RegExp(r'\d').hasMatch(value) ||
        !RegExp(r'[@$!%*?&.,]').hasMatch(value)) {
      return 'Add upper and lower case, a number and a symbol (@ \$ ! % * ? & . ,)';
    }
    return null;
  }

  static String? positiveInt(String? v, String label) {
    if (v == null || v.trim().isEmpty) return '$label is required';
    final n = int.tryParse(v.trim());
    return (n == null || n <= 0) ? 'Enter a number greater than 0' : null;
  }
}
