class Country {
  const Country({
    required this.code,
    required this.name,
    required this.nativeName,
    required this.defaultLanguageCode,
    required this.supportedLanguageCodes,
  });

  factory Country.fromJson(Map<String, dynamic> json) {
    return Country(
      code: json['code'] as String? ?? '',
      name: json['name'] as String? ?? '',
      nativeName: json['nativeName'] as String? ?? '',
      defaultLanguageCode: json['defaultLanguageCode'] as String? ?? '',
      supportedLanguageCodes:
          (json['supportedLanguageCodes'] as List<dynamic>? ?? <dynamic>[])
              .whereType<String>()
              .toList(growable: false),
    );
  }

  final String code;
  final String name;
  final String nativeName;
  final String defaultLanguageCode;
  final List<String> supportedLanguageCodes;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'code': code,
    'name': name,
    'nativeName': nativeName,
    'defaultLanguageCode': defaultLanguageCode,
    'supportedLanguageCodes': supportedLanguageCodes,
  };
}
