import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../utils/app_imports.dart';

import 'package:timeago/timeago.dart' as timeago;

void closeKeyboard() {
  FocusManager.instance.primaryFocus?.unfocus();
}

Future<void> waitForSec(int sec) async {
  return await Future.delayed(Duration(seconds: sec));
}

Future<void> waitForMilliSec(int milliSec) async {
  return await Future.delayed(Duration(milliseconds: milliSec));
}

Color fromHex(String hexCode, {double? opacity}) {
  // print('ccc: ' + hexCode);
  if (hexCode.isEmpty) return transparent;
  hexCode = hexCode.replaceAll('#', '');
  if (hexCode.length == 6) {
    hexCode = 'FF$hexCode'; // add alpha value if missing
  }
  return Color(int.parse('0x$hexCode')).withValues(alpha: opacity ?? 1);
}

String formatPrice(dynamic value, {int decimalDigits = 2}) {
  if (value == null) return '0';

  final number = num.tryParse(value.toString()) ?? 0;

  final formatter = NumberFormat.currency(
    locale: 'en_US',
    symbol: '',
    decimalDigits: decimalDigits,
  );

  return '₹${formatter.format(number).trim()}';
}

/// Property price in lakh and crore: "₹15,000", "₹42 L", "₹1.05 Cr".
String formatShortPrice(dynamic value) {
  final price = num.tryParse('$value') ?? 0;
  final decimals = NumberFormat('#,##,##0.##', 'en_IN');
  // Compares the rounded amounts, so that 99,99,999 is "₹1 Cr", not "₹100 L".
  final lakhs = (price / 1000).round() / 100;
  if (lakhs >= 100) return '₹${decimals.format(price / 10000000)} Cr';
  if (price.round() >= 100000) return '₹${decimals.format(lakhs)} L';
  return '₹${NumberFormat('#,##,##0', 'en_IN').format(price)}';
}

const priceOnRequest = 'Price on Request';

/// Short price of a project, or "Price on Request" when it is not set.
String formatProjectPrice(dynamic value) {
  final price = num.tryParse('$value') ?? 0;
  return price > 0 ? formatShortPrice(price) : priceOnRequest;
}

/// Colour of the launch status of a project.
Color projectStatusColor(String status) {
  final value = status.toLowerCase();
  if (value.contains('ready')) return Colors.green.shade700;
  if (value.contains('pre')) return Colors.deepPurple;
  if (value.contains('construction')) return Colors.amber.shade800;
  if (value.contains('new')) return Colors.teal.shade700;
  return AppColors.secondary;
}

String formatNumber(dynamic value, {int decimalDigits = 2}) {
  if (value == null) return '0';

  final number = num.tryParse(value.toString()) ?? 0;

  final formatter = NumberFormat.currency(
    locale: 'en_US',
    symbol: '',
    decimalDigits: decimalDigits,
  );

  return formatter.format(number).trim();
}

String firstCap(String text) {
  if (text.isEmpty) return text;
  return text[0].toUpperCase() + text.substring(1);
}

String formatDate(DateTime dateTime) {
  return DateFormat('MMM dd, yyyy').format(dateTime);
}

String getTimeFromDateTime(String dateTime) {
  try {
    final date = DateTime.parse(dateTime);
    return DateFormat('hh:mm a').format(date);
  } catch (e) {
    return '';
  }
}

String formatDateTime(String? value) {
  if (value == null) {
    return '';
  }
  try {
    final parsedDate = DateTime.parse(value);

    final time = DateFormat('h:mma').format(parsedDate); // 1:13PM
    final date = DateFormat('d MMM yyyy').format(parsedDate); // 23 Mar 2026

    return '$time • $date';
  } catch (e) {
    return '';
  }
}

double scrollProgressOpacity(
  ScrollController controller, {
  double maxOffset = 20,
}) {
  if (!controller.hasClients) return 0;

  final offset = controller.positions
      .map((position) => position.pixels)
      .fold<double>(0, (max, value) => value > max ? value : max);

  return (offset / maxOffset).clamp(0.0, 1.0);
}

T? findController<T>({String? tag}) {
  if (Get.isRegistered<T>(tag: tag)) {
    return Get.find<T>(tag: tag);
  }
  debugPrint('controller not registered.');
  return null;
}

String getErrorMessageFromRes(dynamic response) {
  try {
    if (response == null) {
      return 'Something went wrong. Please try again.';
    }

    // Handle JSON string responses
    final Map<String, dynamic> data = response is String
        ? jsonDecode(response) as Map<String, dynamic>
        : response as Map<String, dynamic>;

    final message = data['message'];

    if (message is String && message.trim().isNotEmpty) {
      return message;
    }

    return 'Something went wrong. Please try again.';
  } catch (e) {
    return 'Something went wrong. Please try again.';
  }
}

String timeAgo(String? date) {
  if (date == null || date.isEmpty) {
    return 'Publication date unavailable';
  }

  try {
    final publishedDate = DateTime.parse(date).toLocal();
    return timeago.format(publishedDate);
  } catch (_) {
    return 'Publication date unavailable';
  }
}

Future<void> copyToClipboard(dynamic text, {String? message}) async {
  if (text == null) {
    AppToast.error('Can\'t copy');
    return;
  }
  try {
    await Clipboard.setData(ClipboardData(text: text.toString()));
    AppToast.success(message ?? 'Copied to clipboard.');
  } catch (e) {
    AppToast.error('Can\'t copy');
  }
}

String maskPhone(String? phone) {
  if (phone == null) return '';
  if (phone.length <= 4) return phone;

  return '${'*' * (phone.length - 4)}${phone.substring(phone.length - 4)}';
}

Future<void> makePhoneCall(String? phoneNumber) async {
  try {
    final Uri phoneUri = Uri(scheme: 'tel', path: phoneNumber!.trim());

    final launched = await launchUrl(phoneUri);

    if (!launched) {
      debugPrint('Could not open the phone dialer.');
    }
  } catch (e) {
    debugPrint('Error making phone call: $e');
    AppToast.error('Can\'t make phone call');
  }
}

String formatDateDMY(DateTime date) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  return '${date.day} ${months[date.month - 1]} ${date.year}';
}
