// coverage:ignore-file

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Boneloader';

  @override
  String get navBrowse => 'Browse';

  @override
  String get navLibrary => 'Library';

  @override
  String get navSubscriptions => 'Subscriptions';

  @override
  String get navDownloads => 'Downloads';

  @override
  String get navSettings => 'Settings';

  @override
  String get signInTitle => 'Sign in to mod.io';

  @override
  String get signInSubtitle =>
      'Sign in to subscribe, rate and comment on mods. Browsing works without an account.';

  @override
  String get signInEmailTab => 'Email code';

  @override
  String get signInTokenTab => 'Access token';

  @override
  String get emailLabel => 'Email address';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get sendCode => 'Send sign-in code';

  @override
  String get codeLabel => 'Security code';

  @override
  String get codeHint => 'The code emailed to you';

  @override
  String get verifyCode => 'Verify and sign in';

  @override
  String codeSentTo(String email) {
    return 'A sign-in code was sent to $email.';
  }

  @override
  String get tokenLabel => 'Access token';

  @override
  String get tokenHint => 'Paste your mod.io access token';

  @override
  String get tokenHelp =>
      'In your browser on mod.io, open devtools and copy localStorage key \'access-token\', or your \'Authorization\' cookie.';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String signedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get signInRequired => 'Sign in to do this';

  @override
  String get invalidEmail => 'Enter a valid email address';

  @override
  String get signInFailed => 'Sign-in failed. Check the details and try again.';

  @override
  String get setupTitle => 'Where is BONELAB?';

  @override
  String get setupSubtitle =>
      'Boneloader needs your BONELAB Mods folder to install downloaded mods into.';

  @override
  String get detectingPath => 'Searching for your BONELAB install…';

  @override
  String get pathFound => 'Found your Mods folder';

  @override
  String get pathNotFound =>
      'Could not find BONELAB automatically. Pick your Mods folder manually.';

  @override
  String get modsFolderLabel => 'Mods folder';

  @override
  String get browseForFolder => 'Browse…';

  @override
  String get continueLabel => 'Continue';

  @override
  String get searchHint => 'Search mods…';

  @override
  String get sortTrending => 'Trending';

  @override
  String get sortPopular => 'Top rated';

  @override
  String get sortNewest => 'Newest';

  @override
  String get sortUpdated => 'Recently updated';

  @override
  String get sortDownloads => 'Most downloaded';

  @override
  String get filters => 'Filters';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get noResults => 'No mods found';

  @override
  String get loadMore => 'Load more';

  @override
  String get loading => 'Loading…';

  @override
  String get retry => 'Retry';

  @override
  String get somethingWrong => 'Something went wrong';

  @override
  String get subscribe => 'Subscribe';

  @override
  String get unsubscribe => 'Unsubscribe';

  @override
  String get subscribed => 'Subscribed';

  @override
  String get download => 'Download';

  @override
  String get downloadAll => 'Download all';

  @override
  String get downloading => 'Downloading…';

  @override
  String get installing => 'Installing…';

  @override
  String get installed => 'Installed';

  @override
  String get updateAvailable => 'Update available';

  @override
  String get notInstalled => 'Not installed';

  @override
  String byAuthor(String author) {
    return 'by $author';
  }

  @override
  String downloadsCount(String count) {
    return '$count downloads';
  }

  @override
  String subscribersCount(String count) {
    return '$count subscribers';
  }

  @override
  String fileSize(String size) {
    return '$size';
  }

  @override
  String releasedOn(String date) {
    return 'Released $date';
  }

  @override
  String updatedOn(String date) {
    return 'Updated $date';
  }

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get viewOnModio => 'View on mod.io';

  @override
  String get changelog => 'Changelog';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get tagsLabel => 'Tags';

  @override
  String get comments => 'Comments';

  @override
  String commentsCount(String count) {
    return '$count comments';
  }

  @override
  String get addComment => 'Add a comment';

  @override
  String get commentHint => 'Write a comment…';

  @override
  String get postComment => 'Post';

  @override
  String get reply => 'Reply';

  @override
  String replyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get editComment => 'Edit';

  @override
  String get deleteComment => 'Delete';

  @override
  String get deleteCommentConfirm => 'Delete this comment?';

  @override
  String get noComments => 'No comments yet. Be the first!';

  @override
  String get rateThisMod => 'Rate this mod';

  @override
  String get thumbsUp => 'Thumbs up';

  @override
  String get thumbsDown => 'Thumbs down';

  @override
  String ratingSummary(String positive, String total) {
    return '$positive% positive · $total ratings';
  }

  @override
  String get libraryEmpty => 'No mods installed yet';

  @override
  String get libraryEmptyHint => 'Mods you install show up here.';

  @override
  String get installedMods => 'Installed mods';

  @override
  String get scanMods => 'Rescan';

  @override
  String get uninstall => 'Uninstall';

  @override
  String uninstallConfirm(String name) {
    return 'Remove $name from your Mods folder?';
  }

  @override
  String get managedByBoneloader => 'Managed by Boneloader';

  @override
  String get externalMod => 'Installed outside Boneloader';

  @override
  String get downloadAllSubs => 'Sync subscriptions';

  @override
  String get downloadAllSubsDesc =>
      'Download every subscribed mod that is missing or out of date.';

  @override
  String missingCount(int count) {
    return '$count missing';
  }

  @override
  String updatesCount(int count) {
    return '$count to update';
  }

  @override
  String get allUpToDate => 'Everything is up to date';

  @override
  String get syncNow => 'Sync now';

  @override
  String get subscriptionsEmpty => 'No subscriptions';

  @override
  String get subscriptionsEmptyHint =>
      'Sign in and subscribe to mods to see them here.';

  @override
  String get syncSubscriptions => 'Refresh';

  @override
  String lastSynced(String date) {
    return 'Last synced $date';
  }

  @override
  String subscribedOn(String date) {
    return 'Subscribed $date';
  }

  @override
  String get downloadsEmpty => 'Nothing downloading';

  @override
  String get downloadsEmptyHint => 'Queued downloads show up here.';

  @override
  String get clearFinished => 'Clear finished';

  @override
  String get taskQueued => 'Queued';

  @override
  String get taskDownloading => 'Downloading';

  @override
  String get taskExtracting => 'Installing';

  @override
  String get taskDone => 'Done';

  @override
  String get taskFailed => 'Failed';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get systemDefault => 'System';

  @override
  String get traditionalEnglish => 'Traditional English';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get account => 'Account';

  @override
  String get bonelabFolder => 'BONELAB Mods folder';

  @override
  String get changeFolder => 'Change…';

  @override
  String get folderSet => 'Folder updated';

  @override
  String get updatesSection => 'Updates';

  @override
  String get checkForUpdates => 'Check for updates';

  @override
  String get checkingForUpdates => 'Checking for updates…';

  @override
  String get updateCheckFailed => 'Could not check for updates';

  @override
  String get upToDate => 'Boneloader is up to date';

  @override
  String updateAvailableBanner(String version) {
    return 'Version $version is available';
  }

  @override
  String currentVersion(String version) {
    return 'Current version $version';
  }

  @override
  String get viewRelease => 'View release';

  @override
  String get viewAllReleases => 'All releases';

  @override
  String get about => 'About';

  @override
  String get aboutBody =>
      'Boneloader downloads BONELAB mods straight from mod.io: browse, search, subscribe, rate, comment and install SDK mods into your game.';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get ok => 'OK';

  @override
  String get offlineError => 'Could not reach mod.io';

  @override
  String get modsDirMissing => 'Set your BONELAB Mods folder in Settings first';

  @override
  String get copied => 'Copied to clipboard';

  @override
  String get matureContent => 'Mature content';
}

/// The translations for English, as used in the United Kingdom (`en_GB`).
class AppLocalizationsEnGb extends AppLocalizationsEn {
  AppLocalizationsEnGb() : super('en_GB');

  @override
  String get appTitle => 'Boneloader';

  @override
  String get navBrowse => 'Browse';

  @override
  String get navLibrary => 'Library';

  @override
  String get navSubscriptions => 'Subscriptions';

  @override
  String get navDownloads => 'Downloads';

  @override
  String get navSettings => 'Settings';

  @override
  String get signInTitle => 'Sign in to mod.io';

  @override
  String get signInSubtitle =>
      'Sign in to subscribe, rate and comment on mods. Browsing works without an account.';

  @override
  String get signInEmailTab => 'Email code';

  @override
  String get signInTokenTab => 'Access token';

  @override
  String get emailLabel => 'Email address';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get sendCode => 'Send sign-in code';

  @override
  String get codeLabel => 'Security code';

  @override
  String get codeHint => 'The code emailed to you';

  @override
  String get verifyCode => 'Verify and sign in';

  @override
  String codeSentTo(String email) {
    return 'A sign-in code was sent to $email.';
  }

  @override
  String get tokenLabel => 'Access token';

  @override
  String get tokenHint => 'Paste your mod.io access token';

  @override
  String get tokenHelp =>
      'In your browser on mod.io, open devtools and copy localStorage key \'access-token\', or your \'Authorization\' cookie.';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String signedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get signInRequired => 'Sign in to do this';

  @override
  String get invalidEmail => 'Enter a valid email address';

  @override
  String get signInFailed => 'Sign-in failed. Check the details and try again.';

  @override
  String get setupTitle => 'Where is BONELAB?';

  @override
  String get setupSubtitle =>
      'Boneloader needs your BONELAB Mods folder to install downloaded mods into.';

  @override
  String get detectingPath => 'Searching for your BONELAB install…';

  @override
  String get pathFound => 'Found your Mods folder';

  @override
  String get pathNotFound =>
      'Could not find BONELAB automatically. Pick your Mods folder manually.';

  @override
  String get modsFolderLabel => 'Mods folder';

  @override
  String get browseForFolder => 'Browse…';

  @override
  String get continueLabel => 'Continue';

  @override
  String get searchHint => 'Search mods…';

  @override
  String get sortTrending => 'Trending';

  @override
  String get sortPopular => 'Top rated';

  @override
  String get sortNewest => 'Newest';

  @override
  String get sortUpdated => 'Recently updated';

  @override
  String get sortDownloads => 'Most downloaded';

  @override
  String get filters => 'Filters';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get noResults => 'No mods found';

  @override
  String get loadMore => 'Load more';

  @override
  String get loading => 'Loading…';

  @override
  String get retry => 'Retry';

  @override
  String get somethingWrong => 'Something went wrong';

  @override
  String get subscribe => 'Subscribe';

  @override
  String get unsubscribe => 'Unsubscribe';

  @override
  String get subscribed => 'Subscribed';

  @override
  String get download => 'Download';

  @override
  String get downloadAll => 'Download all';

  @override
  String get downloading => 'Downloading…';

  @override
  String get installing => 'Installing…';

  @override
  String get installed => 'Installed';

  @override
  String get updateAvailable => 'Update available';

  @override
  String get notInstalled => 'Not installed';

  @override
  String byAuthor(String author) {
    return 'by $author';
  }

  @override
  String downloadsCount(String count) {
    return '$count downloads';
  }

  @override
  String subscribersCount(String count) {
    return '$count subscribers';
  }

  @override
  String fileSize(String size) {
    return '$size';
  }

  @override
  String releasedOn(String date) {
    return 'Released $date';
  }

  @override
  String updatedOn(String date) {
    return 'Updated $date';
  }

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get viewOnModio => 'View on mod.io';

  @override
  String get changelog => 'Changelog';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get tagsLabel => 'Tags';

  @override
  String get comments => 'Comments';

  @override
  String commentsCount(String count) {
    return '$count comments';
  }

  @override
  String get addComment => 'Add a comment';

  @override
  String get commentHint => 'Write a comment…';

  @override
  String get postComment => 'Post';

  @override
  String get reply => 'Reply';

  @override
  String replyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get editComment => 'Edit';

  @override
  String get deleteComment => 'Delete';

  @override
  String get deleteCommentConfirm => 'Delete this comment?';

  @override
  String get noComments => 'No comments yet. Be the first!';

  @override
  String get rateThisMod => 'Rate this mod';

  @override
  String get thumbsUp => 'Thumbs up';

  @override
  String get thumbsDown => 'Thumbs down';

  @override
  String ratingSummary(String positive, String total) {
    return '$positive% positive · $total ratings';
  }

  @override
  String get libraryEmpty => 'No mods installed yet';

  @override
  String get libraryEmptyHint => 'Mods you install show up here.';

  @override
  String get installedMods => 'Installed mods';

  @override
  String get scanMods => 'Rescan';

  @override
  String get uninstall => 'Uninstall';

  @override
  String uninstallConfirm(String name) {
    return 'Remove $name from your Mods folder?';
  }

  @override
  String get managedByBoneloader => 'Managed by Boneloader';

  @override
  String get externalMod => 'Installed outside Boneloader';

  @override
  String get downloadAllSubs => 'Sync subscriptions';

  @override
  String get downloadAllSubsDesc =>
      'Download every subscribed mod that is missing or out of date.';

  @override
  String missingCount(int count) {
    return '$count missing';
  }

  @override
  String updatesCount(int count) {
    return '$count to update';
  }

  @override
  String get allUpToDate => 'Everything is up to date';

  @override
  String get syncNow => 'Sync now';

  @override
  String get subscriptionsEmpty => 'No subscriptions';

  @override
  String get subscriptionsEmptyHint =>
      'Sign in and subscribe to mods to see them here.';

  @override
  String get syncSubscriptions => 'Refresh';

  @override
  String lastSynced(String date) {
    return 'Last synced $date';
  }

  @override
  String subscribedOn(String date) {
    return 'Subscribed $date';
  }

  @override
  String get downloadsEmpty => 'Nothing downloading';

  @override
  String get downloadsEmptyHint => 'Queued downloads show up here.';

  @override
  String get clearFinished => 'Clear finished';

  @override
  String get taskQueued => 'Queued';

  @override
  String get taskDownloading => 'Downloading';

  @override
  String get taskExtracting => 'Installing';

  @override
  String get taskDone => 'Done';

  @override
  String get taskFailed => 'Failed';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get systemDefault => 'System';

  @override
  String get traditionalEnglish => 'Traditional English';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get account => 'Account';

  @override
  String get bonelabFolder => 'BONELAB Mods folder';

  @override
  String get changeFolder => 'Change…';

  @override
  String get folderSet => 'Folder updated';

  @override
  String get updatesSection => 'Updates';

  @override
  String get checkForUpdates => 'Check for updates';

  @override
  String get checkingForUpdates => 'Checking for updates…';

  @override
  String get updateCheckFailed => 'Could not check for updates';

  @override
  String get upToDate => 'Boneloader is up to date';

  @override
  String updateAvailableBanner(String version) {
    return 'Version $version is available';
  }

  @override
  String currentVersion(String version) {
    return 'Current version $version';
  }

  @override
  String get viewRelease => 'View release';

  @override
  String get viewAllReleases => 'All releases';

  @override
  String get about => 'About';

  @override
  String get aboutBody =>
      'Boneloader downloads BONELAB mods straight from mod.io: browse, search, subscribe, rate, comment and install SDK mods into your game.';

  @override
  String get confirm => 'Confirm';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get back => 'Back';

  @override
  String get ok => 'OK';

  @override
  String get offlineError => 'Could not reach mod.io';

  @override
  String get modsDirMissing => 'Set your BONELAB Mods folder in Settings first';

  @override
  String get copied => 'Copied to clipboard';

  @override
  String get matureContent => 'Mature content';
}
