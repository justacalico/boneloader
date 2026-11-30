// coverage:ignore-file

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Boneloader';

  @override
  String get navBrowse => 'Обзор';

  @override
  String get navLibrary => 'Библиотека';

  @override
  String get navSubscriptions => 'Подписки';

  @override
  String get navDownloads => 'Загрузки';

  @override
  String get navSettings => 'Настройки';

  @override
  String get signInTitle => 'Вход в mod.io';

  @override
  String get signInSubtitle =>
      'Войдите, чтобы подписываться, оценивать и комментировать моды. Просмотр доступен без аккаунта.';

  @override
  String get signInEmailTab => 'Код по почте';

  @override
  String get signInTokenTab => 'Токен доступа';

  @override
  String get emailLabel => 'Адрес электронной почты';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get sendCode => 'Отправить код входа';

  @override
  String get codeLabel => 'Код безопасности';

  @override
  String get codeHint => 'Код из письма';

  @override
  String get verifyCode => 'Подтвердить и войти';

  @override
  String codeSentTo(String email) {
    return 'Код для входа отправлен на $email.';
  }

  @override
  String get tokenLabel => 'Токен доступа';

  @override
  String get tokenHint => 'Вставьте ваш токен mod.io';

  @override
  String get tokenHelp =>
      'В браузере на mod.io откройте devtools и скопируйте ключ \'access-token\' из localStorage или cookie \'Authorization\'.';

  @override
  String get signIn => 'Войти';

  @override
  String get signOut => 'Выйти';

  @override
  String signedInAs(String name) {
    return 'Вы вошли как $name';
  }

  @override
  String get signInRequired => 'Войдите, чтобы продолжить';

  @override
  String get invalidEmail => 'Введите корректный адрес почты';

  @override
  String get signInFailed =>
      'Не удалось войти. Проверьте данные и попробуйте снова.';

  @override
  String get setupTitle => 'Где находится BONELAB?';

  @override
  String get setupSubtitle =>
      'Boneloader нужна папка Mods вашей BONELAB для установки модов.';

  @override
  String get detectingPath => 'Ищем установку BONELAB…';

  @override
  String get pathFound => 'Папка Mods найдена';

  @override
  String get pathNotFound =>
      'Не удалось найти BONELAB автоматически. Укажите папку Mods вручную.';

  @override
  String get modsFolderLabel => 'Папка Mods';

  @override
  String get browseForFolder => 'Обзор…';

  @override
  String get continueLabel => 'Продолжить';

  @override
  String get searchHint => 'Поиск модов…';

  @override
  String get sortTrending => 'В тренде';

  @override
  String get sortPopular => 'Лучшие по рейтингу';

  @override
  String get sortNewest => 'Новые';

  @override
  String get sortUpdated => 'Недавно обновлённые';

  @override
  String get sortDownloads => 'Самые скачиваемые';

  @override
  String get filters => 'Фильтры';

  @override
  String get clearFilters => 'Сбросить фильтры';

  @override
  String get noResults => 'Моды не найдены';

  @override
  String get loadMore => 'Загрузить ещё';

  @override
  String get loading => 'Загрузка…';

  @override
  String get retry => 'Повторить';

  @override
  String get somethingWrong => 'Что-то пошло не так';

  @override
  String get subscribe => 'Подписаться';

  @override
  String get unsubscribe => 'Отписаться';

  @override
  String get subscribed => 'Подписан';

  @override
  String get download => 'Скачать';

  @override
  String get downloadAll => 'Скачать всё';

  @override
  String get downloading => 'Загрузка…';

  @override
  String get installing => 'Установка…';

  @override
  String get installed => 'Установлено';

  @override
  String get updateAvailable => 'Доступно обновление';

  @override
  String get notInstalled => 'Не установлено';

  @override
  String byAuthor(String author) {
    return 'от $author';
  }

  @override
  String downloadsCount(String count) {
    return '$count загрузок';
  }

  @override
  String subscribersCount(String count) {
    return '$count подписчиков';
  }

  @override
  String fileSize(String size) {
    return '$size';
  }

  @override
  String releasedOn(String date) {
    return 'Выпущено $date';
  }

  @override
  String updatedOn(String date) {
    return 'Обновлено $date';
  }

  @override
  String versionLabel(String version) {
    return 'Версия $version';
  }

  @override
  String get viewOnModio => 'Открыть на mod.io';

  @override
  String get changelog => 'Список изменений';

  @override
  String get descriptionLabel => 'Описание';

  @override
  String get tagsLabel => 'Теги';

  @override
  String get comments => 'Комментарии';

  @override
  String commentsCount(String count) {
    return '$count комментариев';
  }

  @override
  String get addComment => 'Добавить комментарий';

  @override
  String get commentHint => 'Напишите комментарий…';

  @override
  String get postComment => 'Отправить';

  @override
  String get reply => 'Ответить';

  @override
  String replyingTo(String name) {
    return 'Ответ для $name';
  }

  @override
  String get editComment => 'Изменить';

  @override
  String get deleteComment => 'Удалить';

  @override
  String get deleteCommentConfirm => 'Удалить этот комментарий?';

  @override
  String get noComments => 'Комментариев пока нет. Будьте первым!';

  @override
  String get rateThisMod => 'Оценить мод';

  @override
  String get thumbsUp => 'Нравится';

  @override
  String get thumbsDown => 'Не нравится';

  @override
  String ratingSummary(String positive, String total) {
    return '$positive% положительных · $total оценок';
  }

  @override
  String get libraryEmpty => 'Моды ещё не установлены';

  @override
  String get libraryEmptyHint => 'Установленные моды появятся здесь.';

  @override
  String get installedMods => 'Установленные моды';

  @override
  String get scanMods => 'Сканировать снова';

  @override
  String get uninstall => 'Удалить';

  @override
  String uninstallConfirm(String name) {
    return 'Удалить $name из папки Mods?';
  }

  @override
  String get managedByBoneloader => 'Управляется Boneloader';

  @override
  String get externalMod => 'Установлено вне Boneloader';

  @override
  String get downloadAllSubs => 'Синхронизация подписок';

  @override
  String get downloadAllSubsDesc =>
      'Скачать все отсутствующие или устаревшие подписанные моды.';

  @override
  String missingCount(int count) {
    return 'отсутствует: $count';
  }

  @override
  String updatesCount(int count) {
    return 'обновить: $count';
  }

  @override
  String get allUpToDate => 'Всё обновлено';

  @override
  String get syncNow => 'Синхронизировать';

  @override
  String get subscriptionsEmpty => 'Нет подписок';

  @override
  String get subscriptionsEmptyHint =>
      'Войдите и подпишитесь на моды, чтобы увидеть их здесь.';

  @override
  String get syncSubscriptions => 'Обновить';

  @override
  String lastSynced(String date) {
    return 'Синхронизировано $date';
  }

  @override
  String subscribedOn(String date) {
    return 'Подписка от $date';
  }

  @override
  String get downloadsEmpty => 'Нет активных загрузок';

  @override
  String get downloadsEmptyHint => 'Здесь будут показаны загрузки в очереди.';

  @override
  String get clearFinished => 'Очистить завершённые';

  @override
  String get taskQueued => 'В очереди';

  @override
  String get taskDownloading => 'Загрузка';

  @override
  String get taskExtracting => 'Установка';

  @override
  String get taskDone => 'Готово';

  @override
  String get taskFailed => 'Ошибка';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get language => 'Язык';

  @override
  String get systemDefault => 'Системный';

  @override
  String get traditionalEnglish => 'Traditional English';

  @override
  String get appearance => 'Внешний вид';

  @override
  String get themeSystem => 'Системная';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get account => 'Аккаунт';

  @override
  String get bonelabFolder => 'Папка Mods BONELAB';

  @override
  String get changeFolder => 'Изменить…';

  @override
  String get folderSet => 'Папка обновлена';

  @override
  String get updatesSection => 'Обновления';

  @override
  String get checkForUpdates => 'Проверить обновления';

  @override
  String get checkingForUpdates => 'Проверяем обновления…';

  @override
  String get updateCheckFailed => 'Не удалось проверить обновления';

  @override
  String get upToDate => 'Boneloader обновлён до последней версии';

  @override
  String updateAvailableBanner(String version) {
    return 'Доступна версия $version';
  }

  @override
  String currentVersion(String version) {
    return 'Текущая версия $version';
  }

  @override
  String get viewRelease => 'Открыть релиз';

  @override
  String get viewAllReleases => 'Все релизы';

  @override
  String get about => 'О программе';

  @override
  String get aboutBody =>
      'Boneloader скачивает моды BONELAB прямо с mod.io: просмотр, поиск, подписки, оценки, комментарии и установка SDK-модов в игру.';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get cancel => 'Отмена';

  @override
  String get close => 'Закрыть';

  @override
  String get back => 'Назад';

  @override
  String get ok => 'OK';

  @override
  String get offlineError => 'Нет связи с mod.io';

  @override
  String get modsDirMissing =>
      'Сначала укажите папку Mods BONELAB в настройках';

  @override
  String get copied => 'Скопировано в буфер обмена';

  @override
  String get matureContent => 'Контент для взрослых';
}
