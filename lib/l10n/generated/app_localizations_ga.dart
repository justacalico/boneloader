// coverage:ignore-file

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Irish (`ga`).
class AppLocalizationsGa extends AppLocalizations {
  AppLocalizationsGa([String locale = 'ga']) : super(locale);

  @override
  String get appTitle => 'Boneloader';

  @override
  String get navBrowse => 'Brabhsáil';

  @override
  String get navLibrary => 'Leabharlann';

  @override
  String get navSubscriptions => 'Síntiúis';

  @override
  String get navDownloads => 'Íoslódálacha';

  @override
  String get navSettings => 'Socruithe';

  @override
  String get signInTitle => 'Logáil isteach ar mod.io';

  @override
  String get signInSubtitle =>
      'Logáil isteach chun síntiús a íoc, rátáil agus trácht a dhéanamh ar mhodanna. Oibríonn brabhsáil gan cuntas.';

  @override
  String get signInEmailTab => 'Cód ríomhphoist';

  @override
  String get signInTokenTab => 'Comhartha rochtana';

  @override
  String get emailLabel => 'Seoladh ríomhphoist';

  @override
  String get emailHint => 'tu@example.com';

  @override
  String get sendCode => 'Seol cód logála';

  @override
  String get codeLabel => 'Cód slándála';

  @override
  String get codeHint => 'An cód a seoladh chugat';

  @override
  String get verifyCode => 'Deimhnigh agus logáil isteach';

  @override
  String codeSentTo(String email) {
    return 'Seoladh cód logála chuig $email.';
  }

  @override
  String get tokenLabel => 'Comhartha rochtana';

  @override
  String get tokenHint => 'Greamaigh do chomhartha mod.io';

  @override
  String get tokenHelp =>
      'Sa bhrabhsálaí ar mod.io, oscail devtools agus cóipeáil an eochair \'access-token\' ó localStorage, nó an fianán \'Authorization\'.';

  @override
  String get signIn => 'Logáil isteach';

  @override
  String get signOut => 'Logáil amach';

  @override
  String signedInAs(String name) {
    return 'Logáilte isteach mar $name';
  }

  @override
  String get signInRequired => 'Logáil isteach chun é seo a dhéanamh';

  @override
  String get invalidEmail => 'Cuir seoladh ríomhphoist bailí isteach';

  @override
  String get signInFailed =>
      'Theip ar an logáil isteach. Seiceáil na sonraí agus bain triail eile as.';

  @override
  String get setupTitle => 'Cá bhfuil BONELAB?';

  @override
  String get setupSubtitle =>
      'Teastaíonn do fhillteán Mods BONELAB ó Boneloader chun modanna a shuiteáil.';

  @override
  String get detectingPath => 'Ag cuardach do shuiteáil BONELAB…';

  @override
  String get pathFound => 'Aimsíodh d\'fhillteán Mods';

  @override
  String get pathNotFound =>
      'Níorbh fhéidir BONELAB a aimsiú go huathoibríoch. Roghnaigh d\'fhillteán Mods de láimh.';

  @override
  String get modsFolderLabel => 'Fillteán Mods';

  @override
  String get browseForFolder => 'Brabhsáil…';

  @override
  String get continueLabel => 'Lean ar aghaidh';

  @override
  String get searchHint => 'Cuardaigh modanna…';

  @override
  String get sortTrending => 'Treochtáil';

  @override
  String get sortPopular => 'Is airde rátáil';

  @override
  String get sortNewest => 'Is déanaí';

  @override
  String get sortUpdated => 'Nuashonraithe le déanaí';

  @override
  String get sortDownloads => 'Is mó íoslódáil';

  @override
  String get filters => 'Scagairí';

  @override
  String get clearFilters => 'Glan scagairí';

  @override
  String get noResults => 'Níor aimsíodh modanna';

  @override
  String get loadMore => 'Lódáil níos mó';

  @override
  String get loading => 'Ag lódáil…';

  @override
  String get retry => 'Bain triail eile';

  @override
  String get somethingWrong => 'Chuaigh rud éigin mícheart';

  @override
  String get subscribe => 'Síntiús';

  @override
  String get unsubscribe => 'Díliostáil';

  @override
  String get subscribed => 'Síntiúsaithe';

  @override
  String get download => 'Íoslódáil';

  @override
  String get downloadAll => 'Íoslódáil go léir';

  @override
  String get downloading => 'Ag íoslódáil…';

  @override
  String get installing => 'Ag suiteáil…';

  @override
  String get installed => 'Suiteáilte';

  @override
  String get updateAvailable => 'Nuashonrú ar fáil';

  @override
  String get notInstalled => 'Gan suiteáil';

  @override
  String byAuthor(String author) {
    return 'le $author';
  }

  @override
  String downloadsCount(String count) {
    return '$count íoslódáil';
  }

  @override
  String subscribersCount(String count) {
    return '$count síntiúsóir';
  }

  @override
  String fileSize(String size) {
    return '$size';
  }

  @override
  String releasedOn(String date) {
    return 'Eisithe $date';
  }

  @override
  String updatedOn(String date) {
    return 'Nuashonraithe $date';
  }

  @override
  String versionLabel(String version) {
    return 'Leagan $version';
  }

  @override
  String get viewOnModio => 'Amharc ar mod.io';

  @override
  String get changelog => 'Loga athruithe';

  @override
  String get descriptionLabel => 'Cur síos';

  @override
  String get tagsLabel => 'Clibeanna';

  @override
  String get comments => 'Tráchtaí';

  @override
  String commentsCount(String count) {
    return '$count trácht';
  }

  @override
  String get addComment => 'Cuir trácht leis';

  @override
  String get commentHint => 'Scríobh trácht…';

  @override
  String get postComment => 'Postáil';

  @override
  String get reply => 'Freagair';

  @override
  String replyingTo(String name) {
    return 'Ag freagairt do $name';
  }

  @override
  String get editComment => 'Cuir in eagar';

  @override
  String get deleteComment => 'Scrios';

  @override
  String get deleteCommentConfirm => 'Scrios an trácht seo?';

  @override
  String get noComments => 'Gan tráchtaí fós. Bí ar an gcéad duine!';

  @override
  String get rateThisMod => 'Rátáil an mod seo';

  @override
  String get thumbsUp => 'Is maith liom';

  @override
  String get thumbsDown => 'Ní maith liom';

  @override
  String ratingSummary(String positive, String total) {
    return '$positive% dearfach · $total rátáil';
  }

  @override
  String get libraryEmpty => 'Níl modanna suiteáilte fós';

  @override
  String get libraryEmptyHint =>
      'Taispeánfar na modanna a shuiteálann tú anseo.';

  @override
  String get installedMods => 'Modanna suiteáilte';

  @override
  String get scanMods => 'Scan arís';

  @override
  String get uninstall => 'Díshuiteáil';

  @override
  String uninstallConfirm(String name) {
    return 'Bain $name as d\'fhillteán Mods?';
  }

  @override
  String get managedByBoneloader => 'Bainistithe ag Boneloader';

  @override
  String get externalMod => 'Suiteáilte lasmuigh de Boneloader';

  @override
  String get downloadAllSubs => 'Sioncrónaigh síntiúis';

  @override
  String get downloadAllSubsDesc =>
      'Íoslódáil gach mod síntiúsaithe atá in easnamh nó as dáta.';

  @override
  String missingCount(int count) {
    return '$count in easnamh';
  }

  @override
  String updatesCount(int count) {
    return '$count le nuashonrú';
  }

  @override
  String get allUpToDate => 'Tá gach rud cothrom le dáta';

  @override
  String get syncNow => 'Sioncrónaigh anois';

  @override
  String get subscriptionsEmpty => 'Gan síntiúis';

  @override
  String get subscriptionsEmptyHint =>
      'Logáil isteach agus déan síntiús ar mhodanna le feiceáil anseo.';

  @override
  String get syncSubscriptions => 'Athnuaigh';

  @override
  String lastSynced(String date) {
    return 'Sioncrónaithe $date';
  }

  @override
  String subscribedOn(String date) {
    return 'Síntiúsaithe $date';
  }

  @override
  String get downloadsEmpty => 'Faic á íoslódáil';

  @override
  String get downloadsEmptyHint => 'Taispeánfar íoslódálacha scuaine anseo.';

  @override
  String get clearFinished => 'Glan críochnaithe';

  @override
  String get taskQueued => 'Sa scuaine';

  @override
  String get taskDownloading => 'Ag íoslódáil';

  @override
  String get taskExtracting => 'Ag suiteáil';

  @override
  String get taskDone => 'Déanta';

  @override
  String get taskFailed => 'Theip';

  @override
  String get settingsTitle => 'Socruithe';

  @override
  String get language => 'Teanga';

  @override
  String get systemDefault => 'Córas';

  @override
  String get traditionalEnglish => 'Traditional English';

  @override
  String get appearance => 'Dealramh';

  @override
  String get themeSystem => 'Córas';

  @override
  String get themeLight => 'Solas';

  @override
  String get themeDark => 'Dorcha';

  @override
  String get account => 'Cuntas';

  @override
  String get bonelabFolder => 'Fillteán Mods BONELAB';

  @override
  String get changeFolder => 'Athraigh…';

  @override
  String get folderSet => 'Fillteán nuashonraithe';

  @override
  String get updatesSection => 'Nuashonruithe';

  @override
  String get checkForUpdates => 'Seiceáil le haghaidh nuashonruithe';

  @override
  String get checkingForUpdates => 'Ag seiceáil nuashonruithe…';

  @override
  String get updateCheckFailed => 'Níorbh fhéidir nuashonruithe a sheiceáil';

  @override
  String get upToDate => 'Tá Boneloader cothrom le dáta';

  @override
  String updateAvailableBanner(String version) {
    return 'Tá leagan $version ar fáil';
  }

  @override
  String currentVersion(String version) {
    return 'Leagan reatha $version';
  }

  @override
  String get viewRelease => 'Amharc ar an eisiúint';

  @override
  String get viewAllReleases => 'Gach eisiúint';

  @override
  String get about => 'Faoi';

  @override
  String get aboutBody =>
      'Íoslódálann Boneloader modanna BONELAB díreach ó mod.io: brabhsáil, cuardaigh, síntiúis, rátáil, trácht agus suiteáil modanna SDK sa chluiche.';

  @override
  String get confirm => 'Deimhnigh';

  @override
  String get cancel => 'Cealaigh';

  @override
  String get close => 'Dún';

  @override
  String get back => 'Ar ais';

  @override
  String get ok => 'OK';

  @override
  String get offlineError => 'Ní féidir mod.io a bhaint amach';

  @override
  String get modsDirMissing =>
      'Socraigh d\'fhillteán Mods BONELAB i Socruithe ar dtús';

  @override
  String get copied => 'Cóipeáilte chuig an ngearrthaisce';

  @override
  String get matureContent => 'Ábhar do dhaoine fásta';
}
