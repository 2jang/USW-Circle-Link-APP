import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:logger/logger.dart';

final logger = Logger();

// 사용 통계(Firebase Analytics). 데모 빌드(--dart-define=ANALYTICS_ENABLED=false)에서는 보내지 않는다.
// 그때는 아무것도 하지 않는 객체를 넘겨, 부르는 쪽(logEvent, logLogin 등)은 고치지 않아도 된다.
const _analyticsEnabled = bool.fromEnvironment('ANALYTICS_ENABLED', defaultValue: true);

final dynamic analytics = _analyticsEnabled ? FirebaseAnalytics.instance : const _NoAnalytics();

class _NoAnalytics {
  const _NoAnalytics();

  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}
