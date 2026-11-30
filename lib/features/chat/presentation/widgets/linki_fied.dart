import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Matches http://, https:// and www. links.
final _urlRegex = RegExp(
  r'(?:https?://|www\.)[^\s<>"]+',
  caseSensitive: false,
);

/// Punctuation that usually ends a sentence, not the link
/// ("see https://example.com." should not include the dot).
const _trailingPunctuation = '.,;:!?)]}\'"،؟؛';

/// Chat text where links look different (use [linkStyle]) and open in the
/// browser when tapped. Everything else is drawn with [style].
///
/// Usage inside a chat bubble:
/// ```dart
/// LinkifiedText(
///   text: message.text,
///   style: textStyle,
///   linkStyle: textStyle.copyWith(
///     color: isMine ? Colors.white : AppColors.primary,
///     decoration: TextDecoration.underline,
///     decorationColor: isMine ? Colors.white : AppColors.primary,
///     fontWeight: FontWeight.w600,
///   ),
///   onOpenFailed: () => AppSnackBar.error('Could not open the link'),
/// )
/// ```
class LinkifiedText extends StatefulWidget {
  const LinkifiedText({
    super.key,
    required this.text,
    required this.style,
    required this.linkStyle,
    this.onOpenFailed,
  });

  final String text;
  final TextStyle style;
  final TextStyle linkStyle;

  /// Called when the phone could not open the link (no browser, bad URL).
  final VoidCallback? onOpenFailed;

  @override
  State<LinkifiedText> createState() => _LinkifiedTextState();
}

class _LinkifiedTextState extends State<LinkifiedText> {
  // Tap recognizers must be disposed, so they are created only when the
  // text or styles change, not on every build.
  final List<TapGestureRecognizer> _recognizers = [];
  late List<InlineSpan> _spans;

  @override
  void initState() {
    super.initState();
    _spans = _buildSpans();
  }

  @override
  void didUpdateWidget(covariant LinkifiedText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text ||
        oldWidget.style != widget.style ||
        oldWidget.linkStyle != widget.linkStyle) {
      _disposeRecognizers();
      _spans = _buildSpans();
    }
  }

  @override
  void dispose() {
    _disposeRecognizers();
    super.dispose();
  }

  void _disposeRecognizers() {
    for (final r in _recognizers) {
      r.dispose();
    }
    _recognizers.clear();
  }

  static String _trimTrailingPunctuation(String url) {
    var end = url.length;
    while (end > 0 && _trailingPunctuation.contains(url[end - 1])) {
      end--;
    }
    return url.substring(0, end);
  }

  List<InlineSpan> _buildSpans() {
    final text = widget.text;
    final spans = <InlineSpan>[];
    var last = 0;

    for (final match in _urlRegex.allMatches(text)) {
      final url = _trimTrailingPunctuation(match.group(0)!);

      // "www." followed only by punctuation is not a link.
      if (!_urlRegex.hasMatch(url)) continue;

      final start = match.start;
      final end = start + url.length;

      if (start > last) {
        spans.add(TextSpan(text: text.substring(last, start)));
      }

      final recognizer = TapGestureRecognizer()..onTap = () => _open(url);
      _recognizers.add(recognizer);

      spans.add(
        TextSpan(
          text: url,
          style: widget.linkStyle,
          recognizer: recognizer,
        ),
      );

      last = end;
    }

    if (last < text.length) {
      spans.add(TextSpan(text: text.substring(last)));
    }

    return spans;
  }

  Future<void> _open(String url) async {
    final withScheme =
    url.toLowerCase().startsWith('http') ? url : 'https://$url';
    final uri = Uri.tryParse(withScheme);

    var opened = false;
    if (uri != null) {
      try {
        opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        opened = false;
      }
    }

    if (!opened && mounted) widget.onOpenFailed?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(style: widget.style, children: _spans),
    );
  }
}