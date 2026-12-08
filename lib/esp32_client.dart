import 'dart:async';

import 'package:http/http.dart' as http;

/// Kliyente para sa ESP32 robot.
///
/// Galing ito sa Android app mo:
///   GET {base}/ping
///   GET {base}/command?dir=FORWARD&servo=90
///   GET {base}/command?dir=PLAY&track=1
class Esp32Client {
  Esp32Client(this._baseUrl);

  String _baseUrl;
  final http.Client _client = http.Client();

  String get baseUrl => _baseUrl;

  set baseUrl(String value) {
    _baseUrl = value.trim();
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = _baseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.parse('$base$path');
    if (query == null || query.isEmpty) {
      return uri;
    }
    return uri.replace(queryParameters: query);
  }

  /// `true` kung sumagot ang ESP32 sa `/ping`.
  Future<bool> ping() async {
    try {
      final res = await _client
          .get(_uri('/ping'))
          .timeout(const Duration(seconds: 2));
      return res.statusCode >= 200 && res.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  /// Magpadala ng utos. Returns ang response body (o `null` kung failed).
  Future<String?> command(
    String dir, {
    int? servo,
    int? track,
    int? ms,
  }) async {
    final query = <String, String>{'dir': dir};
    if (servo != null) query['servo'] = '$servo';
    if (track != null) query['track'] = '$track';
    if (ms != null) query['ms'] = '$ms';

    try {
      final res = await _client
          .get(_uri('/command', query))
          .timeout(const Duration(seconds: 2));
      return res.body;
    } catch (_) {
      return null;
    }
  }
}
