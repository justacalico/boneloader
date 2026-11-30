// coverage:ignore-file

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ga.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('en', 'GB'),
    Locale('ga'),
    Locale('ru'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
  ];

  /// Application name
  ///
  /// In en_GB, this message translates to:
  /// **'Boneloader'**
  String get appTitle;

  /// No description provided for @navBrowse.
  ///
  /// In en_GB, this message translates to:
  /// **'Browse'**
  String get navBrowse;

  /// No description provided for @navLibrary.
  ///
  /// In en_GB, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @navSubscriptions.
  ///
  /// In en_GB, this message translates to:
  /// **'Subscriptions'**
  String get navSubscriptions;

  /// No description provided for @navDownloads.
  ///
  /// In en_GB, this message translates to:
  /// **'Downloads'**
  String get navDownloads;

  /// No description provided for @navSettings.
  ///
  /// In en_GB, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @signInTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Sign in to mod.io'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Sign in to subscribe, rate and comment on mods. Browsing works without an account.'**
  String get signInSubtitle;

  /// No description provided for @signInEmailTab.
  ///
  /// In en_GB, this message translates to:
  /// **'Email code'**
  String get signInEmailTab;

  /// No description provided for @signInTokenTab.
  ///
  /// In en_GB, this message translates to:
  /// **'Access token'**
  String get signInTokenTab;

  /// No description provided for @emailLabel.
  ///
  /// In en_GB, this message translates to:
  /// **'Email address'**
  String get emailLabel;

  /// No description provided for @emailHint.
  ///
  /// In en_GB, this message translates to:
  /// **'you@example.com'**
  String get emailHint;

  /// No description provided for @sendCode.
  ///
  /// In en_GB, this message translates to:
  /// **'Send sign-in code'**
  String get sendCode;

  /// No description provided for @codeLabel.
  ///
  /// In en_GB, this message translates to:
  /// **'Security code'**
  String get codeLabel;

  /// No description provided for @codeHint.
  ///
  /// In en_GB, this message translates to:
  /// **'The code emailed to you'**
  String get codeHint;

  /// No description provided for @verifyCode.
  ///
  /// In en_GB, this message translates to:
  /// **'Verify and sign in'**
  String get verifyCode;

  /// No description provided for @codeSentTo.
  ///
  /// In en_GB, this message translates to:
  /// **'A sign-in code was sent to {email}.'**
  String codeSentTo(String email);

  /// No description provided for @tokenLabel.
  ///
  /// In en_GB, this message translates to:
  /// **'Access token'**
  String get tokenLabel;

  /// No description provided for @tokenHint.
  ///
  /// In en_GB, this message translates to:
  /// **'Paste your mod.io access token'**
  String get tokenHint;

  /// No description provided for @tokenHelp.
  ///
  /// In en_GB, this message translates to:
  /// **'In your browser on mod.io, open devtools and copy localStorage key \'access-token\', or your \'Authorization\' cookie.'**
  String get tokenHelp;

  /// No description provided for @signIn.
  ///
  /// In en_GB, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en_GB, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signedInAs.
  ///
  /// In en_GB, this message translates to:
  /// **'Signed in as {name}'**
  String signedInAs(String name);

  /// No description provided for @signInRequired.
  ///
  /// In en_GB, this message translates to:
  /// **'Sign in to do this'**
  String get signInRequired;

  /// No description provided for @invalidEmail.
  ///
  /// In en_GB, this message translates to:
  /// **'Enter a valid email address'**
  String get invalidEmail;

  /// No description provided for @signInFailed.
  ///
  /// In en_GB, this message translates to:
  /// **'Sign-in failed. Check the details and try again.'**
  String get signInFailed;

  /// No description provided for @setupTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Where is BONELAB?'**
  String get setupTitle;

  /// No description provided for @setupSubtitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Boneloader needs your BONELAB Mods folder to install downloaded mods into.'**
  String get setupSubtitle;

  /// No description provided for @detectingPath.
  ///
  /// In en_GB, this message translates to:
  /// **'Searching for your BONELAB install…'**
  String get detectingPath;

  /// No description provided for @pathFound.
  ///
  /// In en_GB, this message translates to:
  /// **'Found your Mods folder'**
  String get pathFound;

  /// No description provided for @pathNotFound.
  ///
  /// In en_GB, this message translates to:
  /// **'Could not find BONELAB automatically. Pick your Mods folder manually.'**
  String get pathNotFound;

  /// No description provided for @modsFolderLabel.
  ///
  /// In en_GB, this message translates to:
  /// **'Mods folder'**
  String get modsFolderLabel;

  /// No description provided for @browseForFolder.
  ///
  /// In en_GB, this message translates to:
  /// **'Browse…'**
  String get browseForFolder;

  /// No description provided for @continueLabel.
  ///
  /// In en_GB, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @searchHint.
  ///
  /// In en_GB, this message translates to:
  /// **'Search mods…'**
  String get searchHint;

  /// No description provided for @sortTrending.
  ///
  /// In en_GB, this message translates to:
  /// **'Trending'**
  String get sortTrending;

  /// No description provided for @sortPopular.
  ///
  /// In en_GB, this message translates to:
  /// **'Top rated'**
  String get sortPopular;

  /// No description provided for @sortNewest.
  ///
  /// In en_GB, this message translates to:
  /// **'Newest'**
  String get sortNewest;

  /// No description provided for @sortUpdated.
  ///
  /// In en_GB, this message translates to:
  /// **'Recently updated'**
  String get sortUpdated;

  /// No description provided for @sortDownloads.
  ///
  /// In en_GB, this message translates to:
  /// **'Most downloaded'**
  String get sortDownloads;

  /// No description provided for @filters.
  ///
  /// In en_GB, this message translates to:
  /// **'Filters'**
  String get filters;

  /// No description provided for @clearFilters.
  ///
  /// In en_GB, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @noResults.
  ///
  /// In en_GB, this message translates to:
  /// **'No mods found'**
  String get noResults;

  /// No description provided for @loadMore.
  ///
  /// In en_GB, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @loading.
  ///
  /// In en_GB, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In en_GB, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @somethingWrong.
  ///
  /// In en_GB, this message translates to:
  /// **'Something went wrong'**
  String get somethingWrong;

  /// No description provided for @subscribe.
  ///
  /// In en_GB, this message translates to:
  /// **'Subscribe'**
  String get subscribe;

  /// No description provided for @unsubscribe.
  ///
  /// In en_GB, this message translates to:
  /// **'Unsubscribe'**
  String get unsubscribe;

  /// No description provided for @subscribed.
  ///
  /// In en_GB, this message translates to:
  /// **'Subscribed'**
  String get subscribed;

  /// No description provided for @download.
  ///
  /// In en_GB, this message translates to:
  /// **'Download'**
  String get download;

  /// No description provided for @downloadAll.
  ///
  /// In en_GB, this message translates to:
  /// **'Download all'**
  String get downloadAll;

  /// No description provided for @downloading.
  ///
  /// In en_GB, this message translates to:
  /// **'Downloading…'**
  String get downloading;

  /// No description provided for @installing.
  ///
  /// In en_GB, this message translates to:
  /// **'Installing…'**
  String get installing;

  /// No description provided for @installed.
  ///
  /// In en_GB, this message translates to:
  /// **'Installed'**
  String get installed;

  /// No description provided for @updateAvailable.
  ///
  /// In en_GB, this message translates to:
  /// **'Update available'**
  String get updateAvailable;

  /// No description provided for @notInstalled.
  ///
  /// In en_GB, this message translates to:
  /// **'Not installed'**
  String get notInstalled;

  /// No description provided for @byAuthor.
  ///
  /// In en_GB, this message translates to:
  /// **'by {author}'**
  String byAuthor(String author);

  /// No description provided for @downloadsCount.
  ///
  /// In en_GB, this message translates to:
  /// **'{count} downloads'**
  String downloadsCount(String count);

  /// No description provided for @subscribersCount.
  ///
  /// In en_GB, this message translates to:
  /// **'{count} subscribers'**
  String subscribersCount(String count);

  /// No description provided for @fileSize.
  ///
  /// In en_GB, this message translates to:
  /// **'{size}'**
  String fileSize(String size);

  /// No description provided for @releasedOn.
  ///
  /// In en_GB, this message translates to:
  /// **'Released {date}'**
  String releasedOn(String date);

  /// No description provided for @updatedOn.
  ///
  /// In en_GB, this message translates to:
  /// **'Updated {date}'**
  String updatedOn(String date);

  /// No description provided for @versionLabel.
  ///
  /// In en_GB, this message translates to:
  /// **'Version {version}'**
  String versionLabel(String version);

  /// No description provided for @viewOnModio.
  ///
  /// In en_GB, this message translates to:
  /// **'View on mod.io'**
  String get viewOnModio;

  /// No description provided for @changelog.
  ///
  /// In en_GB, this message translates to:
  /// **'Changelog'**
  String get changelog;

  /// No description provided for @descriptionLabel.
  ///
  /// In en_GB, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @tagsLabel.
  ///
  /// In en_GB, this message translates to:
  /// **'Tags'**
  String get tagsLabel;

  /// No description provided for @comments.
  ///
  /// In en_GB, this message translates to:
  /// **'Comments'**
  String get comments;

  /// No description provided for @commentsCount.
  ///
  /// In en_GB, this message translates to:
  /// **'{count} comments'**
  String commentsCount(String count);

  /// No description provided for @addComment.
  ///
  /// In en_GB, this message translates to:
  /// **'Add a comment'**
  String get addComment;

  /// No description provided for @commentHint.
  ///
  /// In en_GB, this message translates to:
  /// **'Write a comment…'**
  String get commentHint;

  /// No description provided for @postComment.
  ///
  /// In en_GB, this message translates to:
  /// **'Post'**
  String get postComment;

  /// No description provided for @reply.
  ///
  /// In en_GB, this message translates to:
  /// **'Reply'**
  String get reply;

  /// No description provided for @replyingTo.
  ///
  /// In en_GB, this message translates to:
  /// **'Replying to {name}'**
  String replyingTo(String name);

  /// No description provided for @editComment.
  ///
  /// In en_GB, this message translates to:
  /// **'Edit'**
  String get editComment;

  /// No description provided for @deleteComment.
  ///
  /// In en_GB, this message translates to:
  /// **'Delete'**
  String get deleteComment;

  /// No description provided for @deleteCommentConfirm.
  ///
  /// In en_GB, this message translates to:
  /// **'Delete this comment?'**
  String get deleteCommentConfirm;

  /// No description provided for @noComments.
  ///
  /// In en_GB, this message translates to:
  /// **'No comments yet. Be the first!'**
  String get noComments;

  /// No description provided for @rateThisMod.
  ///
  /// In en_GB, this message translates to:
  /// **'Rate this mod'**
  String get rateThisMod;

  /// No description provided for @thumbsUp.
  ///
  /// In en_GB, this message translates to:
  /// **'Thumbs up'**
  String get thumbsUp;

  /// No description provided for @thumbsDown.
  ///
  /// In en_GB, this message translates to:
  /// **'Thumbs down'**
  String get thumbsDown;

  /// No description provided for @ratingSummary.
  ///
  /// In en_GB, this message translates to:
  /// **'{positive}% positive · {total} ratings'**
  String ratingSummary(String positive, String total);

  /// No description provided for @libraryEmpty.
  ///
  /// In en_GB, this message translates to:
  /// **'No mods installed yet'**
  String get libraryEmpty;

  /// No description provided for @libraryEmptyHint.
  ///
  /// In en_GB, this message translates to:
  /// **'Mods you install show up here.'**
  String get libraryEmptyHint;

  /// No description provided for @installedMods.
  ///
  /// In en_GB, this message translates to:
  /// **'Installed mods'**
  String get installedMods;

  /// No description provided for @scanMods.
  ///
  /// In en_GB, this message translates to:
  /// **'Rescan'**
  String get scanMods;

  /// No description provided for @uninstall.
  ///
  /// In en_GB, this message translates to:
  /// **'Uninstall'**
  String get uninstall;

  /// No description provided for @uninstallConfirm.
  ///
  /// In en_GB, this message translates to:
  /// **'Remove {name} from your Mods folder?'**
  String uninstallConfirm(String name);

  /// No description provided for @managedByBoneloader.
  ///
  /// In en_GB, this message translates to:
  /// **'Managed by Boneloader'**
  String get managedByBoneloader;

  /// No description provided for @externalMod.
  ///
  /// In en_GB, this message translates to:
  /// **'Installed outside Boneloader'**
  String get externalMod;

  /// No description provided for @downloadAllSubs.
  ///
  /// In en_GB, this message translates to:
  /// **'Sync subscriptions'**
  String get downloadAllSubs;

  /// No description provided for @downloadAllSubsDesc.
  ///
  /// In en_GB, this message translates to:
  /// **'Download every subscribed mod that is missing or out of date.'**
  String get downloadAllSubsDesc;

  /// No description provided for @missingCount.
  ///
  /// In en_GB, this message translates to:
  /// **'{count} missing'**
  String missingCount(int count);

  /// No description provided for @updatesCount.
  ///
  /// In en_GB, this message translates to:
  /// **'{count} to update'**
  String updatesCount(int count);

  /// No description provided for @allUpToDate.
  ///
  /// In en_GB, this message translates to:
  /// **'Everything is up to date'**
  String get allUpToDate;

  /// No description provided for @syncNow.
  ///
  /// In en_GB, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @subscriptionsEmpty.
  ///
  /// In en_GB, this message translates to:
  /// **'No subscriptions'**
  String get subscriptionsEmpty;

  /// No description provided for @subscriptionsEmptyHint.
  ///
  /// In en_GB, this message translates to:
  /// **'Sign in and subscribe to mods to see them here.'**
  String get subscriptionsEmptyHint;

  /// No description provided for @syncSubscriptions.
  ///
  /// In en_GB, this message translates to:
  /// **'Refresh'**
  String get syncSubscriptions;

  /// No description provided for @lastSynced.
  ///
  /// In en_GB, this message translates to:
  /// **'Last synced {date}'**
  String lastSynced(String date);

  /// No description provided for @subscribedOn.
  ///
  /// In en_GB, this message translates to:
  /// **'Subscribed {date}'**
  String subscribedOn(String date);

  /// No description provided for @downloadsEmpty.
  ///
  /// In en_GB, this message translates to:
  /// **'Nothing downloading'**
  String get downloadsEmpty;

  /// No description provided for @downloadsEmptyHint.
  ///
  /// In en_GB, this message translates to:
  /// **'Queued downloads show up here.'**
  String get downloadsEmptyHint;

  /// No description provided for @clearFinished.
  ///
  /// In en_GB, this message translates to:
  /// **'Clear finished'**
  String get clearFinished;

  /// No description provided for @taskQueued.
  ///
  /// In en_GB, this message translates to:
  /// **'Queued'**
  String get taskQueued;

  /// No description provided for @taskDownloading.
  ///
  /// In en_GB, this message translates to:
  /// **'Downloading'**
  String get taskDownloading;

  /// No description provided for @taskExtracting.
  ///
  /// In en_GB, this message translates to:
  /// **'Installing'**
  String get taskExtracting;

  /// No description provided for @taskDone.
  ///
  /// In en_GB, this message translates to:
  /// **'Done'**
  String get taskDone;

  /// No description provided for @taskFailed.
  ///
  /// In en_GB, this message translates to:
  /// **'Failed'**
  String get taskFailed;

  /// No description provided for @settingsTitle.
  ///
  /// In en_GB, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @language.
  ///
  /// In en_GB, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @systemDefault.
  ///
  /// In en_GB, this message translates to:
  /// **'System'**
  String get systemDefault;

  /// No description provided for @traditionalEnglish.
  ///
  /// In en_GB, this message translates to:
  /// **'Traditional English'**
  String get traditionalEnglish;

  /// No description provided for @appearance.
  ///
  /// In en_GB, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en_GB, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en_GB, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en_GB, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @account.
  ///
  /// In en_GB, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @bonelabFolder.
  ///
  /// In en_GB, this message translates to:
  /// **'BONELAB Mods folder'**
  String get bonelabFolder;

  /// No description provided for @changeFolder.
  ///
  /// In en_GB, this message translates to:
  /// **'Change…'**
  String get changeFolder;

  /// No description provided for @folderSet.
  ///
  /// In en_GB, this message translates to:
  /// **'Folder updated'**
  String get folderSet;

  /// No description provided for @updatesSection.
  ///
  /// In en_GB, this message translates to:
  /// **'Updates'**
  String get updatesSection;

  /// No description provided for @checkForUpdates.
  ///
  /// In en_GB, this message translates to:
  /// **'Check for updates'**
  String get checkForUpdates;

  /// No description provided for @checkingForUpdates.
  ///
  /// In en_GB, this message translates to:
  /// **'Checking for updates…'**
  String get checkingForUpdates;

  /// No description provided for @updateCheckFailed.
  ///
  /// In en_GB, this message translates to:
  /// **'Could not check for updates'**
  String get updateCheckFailed;

  /// No description provided for @upToDate.
  ///
  /// In en_GB, this message translates to:
  /// **'Boneloader is up to date'**
  String get upToDate;

  /// No description provided for @updateAvailableBanner.
  ///
  /// In en_GB, this message translates to:
  /// **'Version {version} is available'**
  String updateAvailableBanner(String version);

  /// No description provided for @currentVersion.
  ///
  /// In en_GB, this message translates to:
  /// **'Current version {version}'**
  String currentVersion(String version);

  /// No description provided for @viewRelease.
  ///
  /// In en_GB, this message translates to:
  /// **'View release'**
  String get viewRelease;

  /// No description provided for @viewAllReleases.
  ///
  /// In en_GB, this message translates to:
  /// **'All releases'**
  String get viewAllReleases;

  /// No description provided for @about.
  ///
  /// In en_GB, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @aboutBody.
  ///
  /// In en_GB, this message translates to:
  /// **'Boneloader downloads BONELAB mods straight from mod.io: browse, search, subscribe, rate, comment and install SDK mods into your game.'**
  String get aboutBody;

  /// No description provided for @confirm.
  ///
  /// In en_GB, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @cancel.
  ///
  /// In en_GB, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en_GB, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @back.
  ///
  /// In en_GB, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @ok.
  ///
  /// In en_GB, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @offlineError.
  ///
  /// In en_GB, this message translates to:
  /// **'Could not reach mod.io'**
  String get offlineError;

  /// No description provided for @modsDirMissing.
  ///
  /// In en_GB, this message translates to:
  /// **'Set your BONELAB Mods folder in Settings first'**
  String get modsDirMissing;

  /// No description provided for @copied.
  ///
  /// In en_GB, this message translates to:
  /// **'Copied to clipboard'**
  String get copied;

  /// No description provided for @matureContent.
  ///
  /// In en_GB, this message translates to:
  /// **'Mature content'**
  String get matureContent;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ga', 'ru', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hans':
            return AppLocalizationsZhHans();
        }
        break;
      }
  }

  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'en':
      {
        switch (locale.countryCode) {
          case 'GB':
            return AppLocalizationsEnGb();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ga':
      return AppLocalizationsGa();
    case 'ru':
      return AppLocalizationsRu();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
