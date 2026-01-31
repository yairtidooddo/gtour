import 'mixpanel_mobile.dart'
if (dart.library.html) 'mixpanel_web.dart';

abstract class MixpanelService {
  static final MixpanelPlatform instance = MixpanelPlatform();

}