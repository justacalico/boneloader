import 'dart:convert';

import 'package:boneloader/models/modio_comment.dart';
import 'package:boneloader/models/modio_mod.dart';
import 'package:boneloader/models/modio_user.dart';
import 'package:boneloader/services/modio_api.dart';
import 'package:boneloader/services/modio_client.dart';
import 'package:boneloader/services/window_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class CallLog {
  final calls = <String>[];
}

class FakeWindowController implements WindowController {
  FakeWindowController({this.maximized = false});

  final log = <String>[];
  bool maximized;

  @override
  Future<void> close() async => log.add('close');
  @override
  Future<void> minimize() async => log.add('minimize');
  @override
  Future<void> maximize() async {
    log.add('maximize');
    maximized = true;
  }

  @override
  Future<void> restore() async {
    log.add('restore');
    maximized = false;
  }

  @override
  Future<bool> isMaximized() async => maximized;
  @override
  Future<void> startDragging() async => log.add('drag');
}

void mockMethodChannel(String name, Object? Function(MethodCall call) handler) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(MethodChannel(name),
          (call) async => handler(call));
}

void mockPackageInfo({String version = '1.0.0'}) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
          const MethodChannel('dev.fluttercommunity.plus/package_info'),
          (call) async => {
                'appName': 'Boneloader',
                'packageName': 'gitlab.httpanimations.boneloader',
                'version': version,
                'buildNumber': '1',
              });
}

void mockUrlLauncher() {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/url_launcher'),
          (call) async => true);
}

Map<String, dynamic> userJson({int id = 42, String username = 'tester'}) => {
      'id': id,
      'username': username,
      'name_id': username,
      'display_name': 'Test User',
      'profile_url': 'https://mod.io/u/$username',
      'avatar': {
        'original': 'https://img.mod.io/avatar.png',
        'thumb_50x50': 'https://img.mod.io/avatar50.png',
      },
      'date_joined': 1700000000,
      'date_online': 1700000100,
    };

Map<String, dynamic> modJson({
  int id = 101,
  String name = 'Cool Map',
  String username = 'author1',
  int maturity = 0,
  bool withFile = true,
  List<Map<String, String>>? tags,
}) =>
    {
      'id': id,
      'game_id': 3809,
      'name': name,
      'name_id': name.toLowerCase().replaceAll(' ', '-'),
      'summary': 'A summary of $name',
      'description': 'Long **markdown** description',
      'description_plaintext': 'Long markdown description',
      'profile_url': 'https://mod.io/g/bonelab/m/$id',
      'homepage_url': 'https://example.com',
      'status': 1,
      'visible': 1,
      'maturity_option': maturity,
      'submitted_by': userJson(id: 7, username: username),
      'date_added': 1700000000,
      'date_updated': 1700000500,
      'date_live': 1700000200,
      'logo': {
        'original': 'https://img.mod.io/logo.png',
        'thumb_320x180': 'https://img.mod.io/logo320.png',
        'thumb_640x360': 'https://img.mod.io/logo640.png',
        'thumb_1280x720': 'https://img.mod.io/logo1280.png',
      },
      'media': {
        'images': [
          {
            'filename': 'shot1.png',
            'original': 'https://img.mod.io/shot1.png',
            'thumb_320x180': 'https://img.mod.io/shot1_320.png',
            'thumb_1280x720': 'https://img.mod.io/shot1_1280.png',
          }
        ],
        'youtube': ['https://youtube.com/watch?v=x'],
      },
      'tags': tags ??
          [
            {'name': 'Map'},
            {'name': 'Fun'},
          ],
      'stats': {
        'downloads_total': 1234,
        'downloads_today': 56,
        'subscribers_total': 890,
        'ratings_total': 100,
        'ratings_positive': 80,
        'ratings_negative': 20,
        'ratings_weighted_aggregate': 0.75,
      },
      'modfile': withFile
          ? {
              'id': 555,
              'version': '1.2.0',
              'filesize': 2048,
              'filename': 'coolmap.zip',
              'changelog': 'initial release',
              'metadata_md5': 'abc123',
              'download': {
                'binary_url': 'https://files.mod.io/coolmap.zip',
                'date_expires': 1899999999,
              },
              'platforms': [
                {'platform': 'windows'},
                {'platform': 'linux'},
              ],
              'virus_scan_status': 1,
              'date_added': 1700000000,
            }
          : null,
    };

Map<String, dynamic> commentJson({int id = 1, int userId = 42}) => {
      'id': id,
      'mod_id': 101,
      'user': userJson(id: userId),
      'date_added': 1700000000,
      'reply_id': 0,
      'thread_position': '01',
      'karma': 3,
      'karma_guest': 1,
      'content': 'Great mod!',
    };

ModioMod makeMod({int id = 101, String name = 'Cool Map'}) =>
    ModioMod.fromJson(modJson(id: id, name: name));



ModioApi apiResponding(Map<String, Future<http.Response> Function(http.Request)> routes) =>
    ModioApi(ModioClient(httpClient: MockClient((req) async {
      for (final e in routes.entries) {
        if (req.url.path.contains(e.key)) return e.value(req);
      }
      return http.Response(jsonEncode({'error': {'message': 'not found', 'error_ref': 1}}), 404);
    })));

http.Response jsonResponse(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status);

ModioComment makeComment({int id = 1}) =>
    ModioComment.fromJson(commentJson(id: id));

ModioUser makeUser() => ModioUser.fromJson(userJson());
