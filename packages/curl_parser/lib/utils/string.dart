import 'package:shlex/shlex.dart' as shlex;

/// Matches an escaped character or a quoted string (group 1), or a standalone
/// '+' outside of them.
final _quotedOrStrayPlus = RegExp(
  r"""(\\.|'[^']*'|"(?:\\.|[^"\\])*")|(?<!\S)\+(?!\S)""",
  dotAll: true,
);

/// Splits a cURL command into tokens suitable for ArgParser.
///
/// - Normalizes backslash-newline continuations and CRLF endings.
/// - Removes stray '+' concatenation artifacts from some shells.
/// - Uses shlex to respect quoted strings.
List<String> splitAsCommandLineArgs(String command) {
  // Normalize common shell continuations: backslash + newline
  var normalized = command
      .replaceAll(RegExp(r"\\\s*\r?\n"), ' ')
      .replaceAll('\r', '')
      .trim();
  // Remove stray '+' line concatenation tokens if present in copied shells.
  // Escaped characters and quoted strings are matched first and kept as is.
  normalized = normalized.replaceAllMapped(
    _quotedOrStrayPlus,
    (match) => match[1] ?? '',
  );
  return shlex.split(normalized);
}

/// Removes surrounding quotes from a url/string token.
String? clean(String? url) {
  return url?.replaceAll('"', '').replaceAll("'", '');
}

/// Provides `firstOrNull` for lists.
extension FirstOrNull<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
