// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that looks up messages for specific locales by
// delegating to the appropriate library.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:implementation_imports, file_names
// ignore_for_file:unnecessary_brace_in_string_interps, directives_ordering
// ignore_for_file:argument_type_not_assignable, invalid_assignment
// ignore_for_file:prefer_single_quotes, prefer_generic_function_type_aliases
// ignore_for_file:comment_references
// ignore_for_file:avoid_catches_without_on_clauses

import 'dart:async';

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';
import 'package:intl/src/intl_helpers.dart';

import 'messages_en-US.dart' as messages_en_us;
import 'messages_fr-FR.dart' as messages_fr_fr;
import 'messages_id-ID.dart' as messages_id_id;
import 'messages_ja-JP.dart' as messages_ja_jp;
import 'messages_ko-KR.dart' as messages_ko_kr;
import 'messages_messages.dart' as messages_messages;
import 'messages_ms-MY.dart' as messages_ms_my;
import 'messages_nl-NL.dart' as messages_nl_nl;
import 'messages_vi-VN.dart' as messages_vi_vn;
import 'messages_zh-HK.dart' as messages_zh_hk;

typedef Future<dynamic> LibraryLoader();
Map<String, LibraryLoader> _deferredLibraries = {
  'en_US': () => Future.value(null),
  'fr_FR': () => Future.value(null),
  'id_ID': () => Future.value(null),
  'ja_JP': () => Future.value(null),
  'ko_KR': () => Future.value(null),
  'messages': () => Future.value(null),
  'ms_MY': () => Future.value(null),
  'nl_NL': () => Future.value(null),
  'vi_VN': () => Future.value(null),
  'zh_HK': () => Future.value(null),
};

MessageLookupByLibrary? _findExact(String localeName) {
  switch (localeName) {
    case 'en_US':
      return messages_en_us.messages;
    case 'fr_FR':
      return messages_fr_fr.messages;
    case 'id_ID':
      return messages_id_id.messages;
    case 'ja_JP':
      return messages_ja_jp.messages;
    case 'ko_KR':
      return messages_ko_kr.messages;
    case 'messages':
      return messages_messages.messages;
    case 'ms_MY':
      return messages_ms_my.messages;
    case 'nl_NL':
      return messages_nl_nl.messages;
    case 'vi_VN':
      return messages_vi_vn.messages;
    case 'zh_HK':
      return messages_zh_hk.messages;
    default:
      return null;
  }
}

/// User programs should call this before using [localeName] for messages.
Future<bool> initializeMessages(String localeName) async {
  final availableLocale = Intl.verifiedLocale(
    localeName,
    (locale) => _deferredLibraries[locale] != null,
    onFailure: (_) => null);
  if (availableLocale == null) {
    return Future.value(false);
  }
  final lib = _deferredLibraries[availableLocale];
  await (lib == null ? Future.value(false) : lib());
  initializeInternalMessageLookup(() => CompositeMessageLookup());
  messageLookup.addLocale(availableLocale, _findGeneratedMessagesFor);
  return Future.value(true);
}

bool _messagesExistFor(String locale) {
  try {
    return _findExact(locale) != null;
  } catch (e) {
    return false;
  }
}

MessageLookupByLibrary? _findGeneratedMessagesFor(String locale) {
  final actualLocale = Intl.verifiedLocale(locale, _messagesExistFor,
      onFailure: (_) => null);
  if (actualLocale == null) return null;
  return _findExact(actualLocale);
}
