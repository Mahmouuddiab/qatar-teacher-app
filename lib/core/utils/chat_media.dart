const _host = 'https://dev-qatar-teachers.runasp.net'; // move to ApiConstants

/// `mediaUrl` may be a relative path; make it absolute.
String resolveMediaUrl(String url) {
  if (url.startsWith('http')) return url;
  return '$_host${url.startsWith('/') ? '' : '/'}$url';
}

String formatDuration(int seconds) {
  final m = (seconds ~/ 60).toString().padLeft(2, '0');
  final s = (seconds % 60).toString().padLeft(2, '0');
  return '$m:$s';
}