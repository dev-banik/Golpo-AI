import 'package:intl/intl.dart';

import '../../core/localization/strings.dart';

/// Formats a date in the UI language, with Bangla digits when in Bangla.
String formatDate(S s, DateTime d, {bool withTime = false}) {
  final locale = s.isBangla ? 'bn' : 'en';
  String out;
  try {
    out = DateFormat(withTime ? 'd MMMM y, h:mm a' : 'd MMMM y', locale).format(d);
  } catch (_) {
    out = DateFormat(withTime ? 'd MMM y, HH:mm' : 'd MMM y').format(d);
  }
  return s.localizeDigits(out);
}
