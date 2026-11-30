// coverage:ignore-file

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Boneloader';

  @override
  String get navBrowse => '浏览';

  @override
  String get navLibrary => '模组库';

  @override
  String get navSubscriptions => '订阅';

  @override
  String get navDownloads => '下载';

  @override
  String get navSettings => '设置';

  @override
  String get signInTitle => '登录 mod.io';

  @override
  String get signInSubtitle => '登录后可订阅、评分和评论模组。不登录也能浏览。';

  @override
  String get signInEmailTab => '邮箱验证码';

  @override
  String get signInTokenTab => '访问令牌';

  @override
  String get emailLabel => '邮箱地址';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get sendCode => '发送登录验证码';

  @override
  String get codeLabel => '安全码';

  @override
  String get codeHint => '发送到邮箱的验证码';

  @override
  String get verifyCode => '验证并登录';

  @override
  String codeSentTo(String email) {
    return '登录验证码已发送至 $email。';
  }

  @override
  String get tokenLabel => '访问令牌';

  @override
  String get tokenHint => '粘贴你的 mod.io 访问令牌';

  @override
  String get tokenHelp =>
      '在浏览器中打开 mod.io，在开发者工具里复制 localStorage 中的 \'access-token\'，或 \'Authorization\' Cookie。';

  @override
  String get signIn => '登录';

  @override
  String get signOut => '退出登录';

  @override
  String signedInAs(String name) {
    return '已登录为 $name';
  }

  @override
  String get signInRequired => '请先登录';

  @override
  String get invalidEmail => '请输入有效的邮箱地址';

  @override
  String get signInFailed => '登录失败，请检查信息后重试。';

  @override
  String get setupTitle => 'BONELAB 在哪里？';

  @override
  String get setupSubtitle => 'Boneloader 需要你的 BONELAB Mods 文件夹来安装下载的模组。';

  @override
  String get detectingPath => '正在查找你的 BONELAB 安装…';

  @override
  String get pathFound => '已找到你的 Mods 文件夹';

  @override
  String get pathNotFound => '无法自动找到 BONELAB，请手动选择 Mods 文件夹。';

  @override
  String get modsFolderLabel => 'Mods 文件夹';

  @override
  String get browseForFolder => '浏览…';

  @override
  String get continueLabel => '继续';

  @override
  String get searchHint => '搜索模组…';

  @override
  String get sortTrending => '热门趋势';

  @override
  String get sortPopular => '评分最高';

  @override
  String get sortNewest => '最新发布';

  @override
  String get sortUpdated => '最近更新';

  @override
  String get sortDownloads => '下载最多';

  @override
  String get filters => '筛选';

  @override
  String get clearFilters => '清除筛选';

  @override
  String get noResults => '没有找到模组';

  @override
  String get loadMore => '加载更多';

  @override
  String get loading => '加载中…';

  @override
  String get retry => '重试';

  @override
  String get somethingWrong => '出错了';

  @override
  String get subscribe => '订阅';

  @override
  String get unsubscribe => '取消订阅';

  @override
  String get subscribed => '已订阅';

  @override
  String get download => '下载';

  @override
  String get downloadAll => '全部下载';

  @override
  String get downloading => '下载中…';

  @override
  String get installing => '安装中…';

  @override
  String get installed => '已安装';

  @override
  String get updateAvailable => '有更新';

  @override
  String get notInstalled => '未安装';

  @override
  String byAuthor(String author) {
    return '作者 $author';
  }

  @override
  String downloadsCount(String count) {
    return '$count 次下载';
  }

  @override
  String subscribersCount(String count) {
    return '$count 人订阅';
  }

  @override
  String fileSize(String size) {
    return '$size';
  }

  @override
  String releasedOn(String date) {
    return '发布于 $date';
  }

  @override
  String updatedOn(String date) {
    return '更新于 $date';
  }

  @override
  String versionLabel(String version) {
    return '版本 $version';
  }

  @override
  String get viewOnModio => '在 mod.io 上查看';

  @override
  String get changelog => '更新日志';

  @override
  String get descriptionLabel => '简介';

  @override
  String get tagsLabel => '标签';

  @override
  String get comments => '评论';

  @override
  String commentsCount(String count) {
    return '$count 条评论';
  }

  @override
  String get addComment => '发表评论';

  @override
  String get commentHint => '写下你的评论…';

  @override
  String get postComment => '发布';

  @override
  String get reply => '回复';

  @override
  String replyingTo(String name) {
    return '回复 $name';
  }

  @override
  String get editComment => '编辑';

  @override
  String get deleteComment => '删除';

  @override
  String get deleteCommentConfirm => '删除这条评论？';

  @override
  String get noComments => '还没有评论，来抢沙发！';

  @override
  String get rateThisMod => '为这个模组评分';

  @override
  String get thumbsUp => '好评';

  @override
  String get thumbsDown => '差评';

  @override
  String ratingSummary(String positive, String total) {
    return '$positive% 好评 · 共 $total 条评分';
  }

  @override
  String get libraryEmpty => '还没有安装模组';

  @override
  String get libraryEmptyHint => '你安装的模组会显示在这里。';

  @override
  String get installedMods => '已安装的模组';

  @override
  String get scanMods => '重新扫描';

  @override
  String get uninstall => '卸载';

  @override
  String uninstallConfirm(String name) {
    return '从 Mods 文件夹中移除 $name？';
  }

  @override
  String get managedByBoneloader => '由 Boneloader 管理';

  @override
  String get externalMod => '在 Boneloader 之外安装';

  @override
  String get downloadAllSubs => '同步订阅';

  @override
  String get downloadAllSubsDesc => '下载所有缺失或需要更新的已订阅模组。';

  @override
  String missingCount(int count) {
    return '$count 个缺失';
  }

  @override
  String updatesCount(int count) {
    return '$count 个待更新';
  }

  @override
  String get allUpToDate => '全部已是最新';

  @override
  String get syncNow => '立即同步';

  @override
  String get subscriptionsEmpty => '没有订阅';

  @override
  String get subscriptionsEmptyHint => '登录并订阅模组后会显示在这里。';

  @override
  String get syncSubscriptions => '刷新';

  @override
  String lastSynced(String date) {
    return '上次同步 $date';
  }

  @override
  String subscribedOn(String date) {
    return '订阅于 $date';
  }

  @override
  String get downloadsEmpty => '没有正在下载的任务';

  @override
  String get downloadsEmptyHint => '排队的下载会显示在这里。';

  @override
  String get clearFinished => '清除已完成';

  @override
  String get taskQueued => '排队中';

  @override
  String get taskDownloading => '下载中';

  @override
  String get taskExtracting => '安装中';

  @override
  String get taskDone => '完成';

  @override
  String get taskFailed => '失败';

  @override
  String get settingsTitle => '设置';

  @override
  String get language => '语言';

  @override
  String get systemDefault => '跟随系统';

  @override
  String get traditionalEnglish => 'Traditional English';

  @override
  String get appearance => '外观';

  @override
  String get themeSystem => '跟随系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get account => '账户';

  @override
  String get bonelabFolder => 'BONELAB Mods 文件夹';

  @override
  String get changeFolder => '更改…';

  @override
  String get folderSet => '文件夹已更新';

  @override
  String get updatesSection => '更新';

  @override
  String get checkForUpdates => '检查更新';

  @override
  String get checkingForUpdates => '正在检查更新…';

  @override
  String get updateCheckFailed => '无法检查更新';

  @override
  String get upToDate => 'Boneloader 已是最新版本';

  @override
  String updateAvailableBanner(String version) {
    return '新版本 $version 可用';
  }

  @override
  String currentVersion(String version) {
    return '当前版本 $version';
  }

  @override
  String get viewRelease => '查看该版本';

  @override
  String get viewAllReleases => '全部版本';

  @override
  String get about => '关于';

  @override
  String get aboutBody =>
      'Boneloader 直接从 mod.io 下载 BONELAB 模组：浏览、搜索、订阅、评分、评论，并把 SDK 模组装进你的游戏。';

  @override
  String get confirm => '确认';

  @override
  String get cancel => '取消';

  @override
  String get close => '关闭';

  @override
  String get back => '返回';

  @override
  String get ok => '好';

  @override
  String get offlineError => '无法连接 mod.io';

  @override
  String get modsDirMissing => '请先在设置中配置 BONELAB Mods 文件夹';

  @override
  String get copied => '已复制到剪贴板';

  @override
  String get matureContent => '成人内容';
}

/// The translations for Chinese, using the Han script (`zh_Hans`).
class AppLocalizationsZhHans extends AppLocalizationsZh {
  AppLocalizationsZhHans() : super('zh_Hans');

  @override
  String get appTitle => 'Boneloader';

  @override
  String get navBrowse => '浏览';

  @override
  String get navLibrary => '模组库';

  @override
  String get navSubscriptions => '订阅';

  @override
  String get navDownloads => '下载';

  @override
  String get navSettings => '设置';

  @override
  String get signInTitle => '登录 mod.io';

  @override
  String get signInSubtitle => '登录后可订阅、评分和评论模组。不登录也能浏览。';

  @override
  String get signInEmailTab => '邮箱验证码';

  @override
  String get signInTokenTab => '访问令牌';

  @override
  String get emailLabel => '邮箱地址';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get sendCode => '发送登录验证码';

  @override
  String get codeLabel => '安全码';

  @override
  String get codeHint => '发送到邮箱的验证码';

  @override
  String get verifyCode => '验证并登录';

  @override
  String codeSentTo(String email) {
    return '登录验证码已发送至 $email。';
  }

  @override
  String get tokenLabel => '访问令牌';

  @override
  String get tokenHint => '粘贴你的 mod.io 访问令牌';

  @override
  String get tokenHelp =>
      '在浏览器中打开 mod.io，在开发者工具里复制 localStorage 中的 \'access-token\'，或 \'Authorization\' Cookie。';

  @override
  String get signIn => '登录';

  @override
  String get signOut => '退出登录';

  @override
  String signedInAs(String name) {
    return '已登录为 $name';
  }

  @override
  String get signInRequired => '请先登录';

  @override
  String get invalidEmail => '请输入有效的邮箱地址';

  @override
  String get signInFailed => '登录失败，请检查信息后重试。';

  @override
  String get setupTitle => 'BONELAB 在哪里？';

  @override
  String get setupSubtitle => 'Boneloader 需要你的 BONELAB Mods 文件夹来安装下载的模组。';

  @override
  String get detectingPath => '正在查找你的 BONELAB 安装…';

  @override
  String get pathFound => '已找到你的 Mods 文件夹';

  @override
  String get pathNotFound => '无法自动找到 BONELAB，请手动选择 Mods 文件夹。';

  @override
  String get modsFolderLabel => 'Mods 文件夹';

  @override
  String get browseForFolder => '浏览…';

  @override
  String get continueLabel => '继续';

  @override
  String get searchHint => '搜索模组…';

  @override
  String get sortTrending => '热门趋势';

  @override
  String get sortPopular => '评分最高';

  @override
  String get sortNewest => '最新发布';

  @override
  String get sortUpdated => '最近更新';

  @override
  String get sortDownloads => '下载最多';

  @override
  String get filters => '筛选';

  @override
  String get clearFilters => '清除筛选';

  @override
  String get noResults => '没有找到模组';

  @override
  String get loadMore => '加载更多';

  @override
  String get loading => '加载中…';

  @override
  String get retry => '重试';

  @override
  String get somethingWrong => '出错了';

  @override
  String get subscribe => '订阅';

  @override
  String get unsubscribe => '取消订阅';

  @override
  String get subscribed => '已订阅';

  @override
  String get download => '下载';

  @override
  String get downloadAll => '全部下载';

  @override
  String get downloading => '下载中…';

  @override
  String get installing => '安装中…';

  @override
  String get installed => '已安装';

  @override
  String get updateAvailable => '有更新';

  @override
  String get notInstalled => '未安装';

  @override
  String byAuthor(String author) {
    return '作者 $author';
  }

  @override
  String downloadsCount(String count) {
    return '$count 次下载';
  }

  @override
  String subscribersCount(String count) {
    return '$count 人订阅';
  }

  @override
  String fileSize(String size) {
    return '$size';
  }

  @override
  String releasedOn(String date) {
    return '发布于 $date';
  }

  @override
  String updatedOn(String date) {
    return '更新于 $date';
  }

  @override
  String versionLabel(String version) {
    return '版本 $version';
  }

  @override
  String get viewOnModio => '在 mod.io 上查看';

  @override
  String get changelog => '更新日志';

  @override
  String get descriptionLabel => '简介';

  @override
  String get tagsLabel => '标签';

  @override
  String get comments => '评论';

  @override
  String commentsCount(String count) {
    return '$count 条评论';
  }

  @override
  String get addComment => '发表评论';

  @override
  String get commentHint => '写下你的评论…';

  @override
  String get postComment => '发布';

  @override
  String get reply => '回复';

  @override
  String replyingTo(String name) {
    return '回复 $name';
  }

  @override
  String get editComment => '编辑';

  @override
  String get deleteComment => '删除';

  @override
  String get deleteCommentConfirm => '删除这条评论？';

  @override
  String get noComments => '还没有评论，来抢沙发！';

  @override
  String get rateThisMod => '为这个模组评分';

  @override
  String get thumbsUp => '好评';

  @override
  String get thumbsDown => '差评';

  @override
  String ratingSummary(String positive, String total) {
    return '$positive% 好评 · 共 $total 条评分';
  }

  @override
  String get libraryEmpty => '还没有安装模组';

  @override
  String get libraryEmptyHint => '你安装的模组会显示在这里。';

  @override
  String get installedMods => '已安装的模组';

  @override
  String get scanMods => '重新扫描';

  @override
  String get uninstall => '卸载';

  @override
  String uninstallConfirm(String name) {
    return '从 Mods 文件夹中移除 $name？';
  }

  @override
  String get managedByBoneloader => '由 Boneloader 管理';

  @override
  String get externalMod => '在 Boneloader 之外安装';

  @override
  String get downloadAllSubs => '同步订阅';

  @override
  String get downloadAllSubsDesc => '下载所有缺失或需要更新的已订阅模组。';

  @override
  String missingCount(int count) {
    return '$count 个缺失';
  }

  @override
  String updatesCount(int count) {
    return '$count 个待更新';
  }

  @override
  String get allUpToDate => '全部已是最新';

  @override
  String get syncNow => '立即同步';

  @override
  String get subscriptionsEmpty => '没有订阅';

  @override
  String get subscriptionsEmptyHint => '登录并订阅模组后会显示在这里。';

  @override
  String get syncSubscriptions => '刷新';

  @override
  String lastSynced(String date) {
    return '上次同步 $date';
  }

  @override
  String subscribedOn(String date) {
    return '订阅于 $date';
  }

  @override
  String get downloadsEmpty => '没有正在下载的任务';

  @override
  String get downloadsEmptyHint => '排队的下载会显示在这里。';

  @override
  String get clearFinished => '清除已完成';

  @override
  String get taskQueued => '排队中';

  @override
  String get taskDownloading => '下载中';

  @override
  String get taskExtracting => '安装中';

  @override
  String get taskDone => '完成';

  @override
  String get taskFailed => '失败';

  @override
  String get settingsTitle => '设置';

  @override
  String get language => '语言';

  @override
  String get systemDefault => '跟随系统';

  @override
  String get traditionalEnglish => 'Traditional English';

  @override
  String get appearance => '外观';

  @override
  String get themeSystem => '跟随系统';

  @override
  String get themeLight => '浅色';

  @override
  String get themeDark => '深色';

  @override
  String get account => '账户';

  @override
  String get bonelabFolder => 'BONELAB Mods 文件夹';

  @override
  String get changeFolder => '更改…';

  @override
  String get folderSet => '文件夹已更新';

  @override
  String get updatesSection => '更新';

  @override
  String get checkForUpdates => '检查更新';

  @override
  String get checkingForUpdates => '正在检查更新…';

  @override
  String get updateCheckFailed => '无法检查更新';

  @override
  String get upToDate => 'Boneloader 已是最新版本';

  @override
  String updateAvailableBanner(String version) {
    return '新版本 $version 可用';
  }

  @override
  String currentVersion(String version) {
    return '当前版本 $version';
  }

  @override
  String get viewRelease => '查看该版本';

  @override
  String get viewAllReleases => '全部版本';

  @override
  String get about => '关于';

  @override
  String get aboutBody =>
      'Boneloader 直接从 mod.io 下载 BONELAB 模组：浏览、搜索、订阅、评分、评论，并把 SDK 模组装进你的游戏。';

  @override
  String get confirm => '确认';

  @override
  String get cancel => '取消';

  @override
  String get close => '关闭';

  @override
  String get back => '返回';

  @override
  String get ok => '好';

  @override
  String get offlineError => '无法连接 mod.io';

  @override
  String get modsDirMissing => '请先在设置中配置 BONELAB Mods 文件夹';

  @override
  String get copied => '已复制到剪贴板';

  @override
  String get matureContent => '成人内容';
}
