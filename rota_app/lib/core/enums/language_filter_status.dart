enum LanguageFilterStatus {
  pending,
  validEnglish,
  invalidNonEnglish,
  insufficientText;

  bool get isAllowedToPublish => this == LanguageFilterStatus.validEnglish;
  bool get isBlocked =>
      this == LanguageFilterStatus.invalidNonEnglish ||
      this == LanguageFilterStatus.insufficientText;

  String get key => name;

  static LanguageFilterStatus fromKey(String key) {
    return LanguageFilterStatus.values.firstWhere(
      (LanguageFilterStatus status) => status.name == key,
      orElse: () => LanguageFilterStatus.pending,
    );
  }
}
