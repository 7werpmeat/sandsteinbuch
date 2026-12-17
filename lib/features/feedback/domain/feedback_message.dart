/// Recipient for feedback drafts. Empty until Alexander names an address
/// (Masterplan P06); while empty the page only copies the text.
const String feedbackRecipient = '';

enum FeedbackCategory { idea, bug, praise, other }

/// What the user typed on the feedback page. Nothing is sent automatically.
class FeedbackMessage {
  const FeedbackMessage({
    required this.category,
    required this.message,
    this.rating,
    this.deviceInfo,
  });

  final FeedbackCategory category;
  final String message;

  /// 1..5 stars, or null when not rated.
  final int? rating;

  /// Only set when the user switched device info on (P06-A2).
  final String? deviceInfo;

  bool get canSend => message.trim().isNotEmpty;

  /// Plain-text body; [ratingLine] and [deviceLine] are localized by the UI.
  String body({
    required String Function(int) ratingLine,
    required String Function(String) deviceLine,
  }) {
    return [
      message.trim(),
      if (rating != null || deviceInfo != null) '',
      if (rating case final stars?) ratingLine(stars),
      if (deviceInfo case final info?) deviceLine(info),
    ].join('\n');
  }

  /// `mailto:` link, or null when no recipient is configured.
  Uri? mailto({
    required String subject,
    required String body,
    String recipient = feedbackRecipient,
  }) {
    if (recipient.isEmpty) return null;
    // Uri.encodeQueryComponent would turn spaces into '+', which mail apps
    // show literally; encode as %20 instead.
    String enc(String v) => Uri.encodeComponent(v);
    return Uri.parse(
      'mailto:$recipient?subject=${enc(subject)}&body=${enc(body)}',
    );
  }
}
