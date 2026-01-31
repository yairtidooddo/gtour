import 'dart:convert';
import 'package:http/http.dart' as http;

class MixpanelPlatform {
  String? _token;
  String? _distinctId;

  Future<void> init(String token) async {
    _token = token;
  }

  void track(String eventName, {Map<String, dynamic>? properties}) {
    if (_token == null) return;

    final data = {
      "event": eventName,
      "properties": {
        "token": _token,
        "distinct_id": _distinctId ?? "anon_web",
        ...?properties,
      }
    };

    final encoded = base64.encode(utf8.encode(jsonEncode(data)));

    http.post(
      Uri.parse("https://api.mixpanel.com/track"),
      body: {
        "data": encoded,
      },
    );
  }

  void identify(String distinctId) {
    _distinctId = distinctId;
  }

  void setUserProperties(Map<String, dynamic> properties) {
    if (_token == null) return;

    final data = {
      "\$distinct_id": _distinctId ?? "anon_web",
      "\$set": properties,
      "token": _token,
    };

    final encoded = base64.encode(utf8.encode(jsonEncode(data)));

    http.post(
      Uri.parse("https://api.mixpanel.com/engage"),
      body: {
        "data": encoded,
      },
    );
  }
}
