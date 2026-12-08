/// Display formatting for people's names.
abstract final class NameFormatter {
  static const _arabicArticle = 'ال';

  /// Capitalized first letter of the name, for a one-letter avatar.
  /// `khalid` → `K`, `  Sara` → `S`, `` → ``.
  static String firstLetter(String name) {
    final trimmed = name.trim();
    return trimmed.isEmpty
        ? ''
        : String.fromCharCode(trimmed.runes.first).toUpperCase();
  }

  /// Name with the first letter of each word capitalized; the other letters
  /// are kept as typed. `waqas ahmed` → `Waqas Ahmed`, `  sara ` → `Sara`.
  static String capitalized(String name) => name
      .trim()
      .split(' ')
      .where((word) => word.isNotEmpty)
      .map((word) {
        final first = String.fromCharCode(word.runes.first);
        return '${first.toUpperCase()}${word.substring(first.length)}';
      })
      .join(' ');

  /// First letter of the first two words, spaced like the design. The
  /// Arabic article "ال" is skipped, so `خالد العتيبي` → `خ ع` (not `خ ا`).
  /// `Khalid Alotaibi` → `K A`, `Khalid` → `K`.
  static String initials(String name) => name
      .trim()
      .split(' ')
      .where((word) => word.isNotEmpty)
      .take(2)
      .map((word) {
        final letters =
            word.startsWith(_arabicArticle) &&
                word.length > _arabicArticle.length
            ? word.substring(_arabicArticle.length)
            : word;
        return String.fromCharCode(letters.runes.first).toUpperCase();
      })
      .join(' ');
}
