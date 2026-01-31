import 'package:mixpanel_flutter/mixpanel_flutter.dart';

class MixpanelPlatform {
  Mixpanel? _mixpanel;

  Future<void> init(String token) async {
    _mixpanel = await Mixpanel.init(
      token,
      optOutTrackingDefault: false,
      trackAutomaticEvents: true,
    );
  }

  void track(String eventName, {Map<String, dynamic>? properties}) {
    _mixpanel?.track(eventName, properties: properties);
  }

  void identify(String distinctId) {
    _mixpanel?.identify(distinctId);
  }

  void setUserProperties(Map<String, dynamic> properties) {
    final people = _mixpanel?.getPeople();
    if (people == null) return;

    properties.forEach((key, value) {
      people.set(key, value);
    });
  }
}
