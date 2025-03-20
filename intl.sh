flutter pub pub run intl_generator:extract_to_arb --output-dir=i10n-arb lib/i10n/localization_intl.dart
flutter pub pub run intl_generator:generate_from_arb --output-dir=lib/i10n --no-use-deferred-loading lib/i10n/localization_intl.dart i10n-arb/intl_*.arb
flutter pub pub run intl_generator:generate_from_arb --output-dir=lib/i10n --no-use-deferred-loading lib/i10n/localization_intl.dart i10n-arb/intl_messages.arb i10n-arb/intl_en-US.arb i10n-arb/intl_zh-HK.arb i10n-arb/intl_ja-JP.arb i10n-arb/intl_ko-KR.arb

