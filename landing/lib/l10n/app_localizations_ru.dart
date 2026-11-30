// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class LandingLocalizationsRu extends LandingLocalizations {
  LandingLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get tagline =>
      'Просматривайте и скачивайте моды для Bonelab с mod.io прямо в вашу установку.';

  @override
  String get download => 'Скачать';

  @override
  String get openApp => 'О приложении';

  @override
  String get features => 'Почему Boneloader';

  @override
  String get featureBrowse => 'Обзор mod.io';

  @override
  String get featureBrowseText =>
      'Поиск, сортировка и фильтры по всем модам Bonelab на mod.io, с комментариями и оценками.';

  @override
  String get featureInstall => 'Установка в один клик';

  @override
  String get featureInstallText =>
      'Моды автоматически распаковываются в папку BONELAB Mods, ничего вручную.';

  @override
  String get featureSubs => 'Ваши подписки';

  @override
  String get featureSubsText =>
      'Войдите и увидите все подписки mod.io в одном месте со статусом установки.';

  @override
  String get featureSync => 'Скачать недостающие';

  @override
  String get featureSyncText =>
      'Одна кнопка скачивает все подписанные моды, которых ещё нет на диске.';

  @override
  String get screenshots => 'Скриншоты';

  @override
  String get appSectionTitle => 'Приложение';

  @override
  String get appSectionText =>
      'Boneloader — настольное приложение для Linux и Windows.';

  @override
  String get downloads => 'Загрузки';

  @override
  String get downloadsHint =>
      'Возьмите последний релиз для вашей платформы прямо с GitLab.';

  @override
  String get downloadsEmpty => 'Релизов пока нет, загляните позже.';

  @override
  String get viewOnGitLab => 'Релизы на GitLab';

  @override
  String get flatpakInstall => 'Установить Flatpak';

  @override
  String get loadReleasesFailed => 'Не удалось загрузить релизы';

  @override
  String get retry => 'Повторить';

  @override
  String get releasedOn => 'Выпущено';

  @override
  String get themeSystem => 'Системная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeOled => 'OLED';

  @override
  String get languageSystem => 'Системный';

  @override
  String get sourceCode => 'Исходный код';
}
