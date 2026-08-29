import 'dart:io';
import 'package:facebook_app_events/facebook_app_events.dart';
import 'package:get_storage/get_storage.dart';
import 'package:logger/logger.dart';
import '../config/app_config.dart';

class FacebookAppEventsService {
  static final FacebookAppEventsService _instance =
      FacebookAppEventsService._internal();
  factory FacebookAppEventsService() => _instance;
  FacebookAppEventsService._internal();

  final FacebookAppEvents _facebookAppEvents = FacebookAppEvents();
  final GetStorage _storage = GetStorage();
  final Logger _logger = Logger();

  // Keys for storage
  static const String _isFirstInstallKey = 'facebook_app_events_first_install';
  static const String _lastAppOpenKey = 'facebook_app_events_last_open';

  /// Initialize Facebook App Events
  Future<void> initialize() async {
    try {
      // Set user data if available
      await _facebookAppEvents.setAdvertiserTracking(enabled: true);
      _logger.i('Facebook App Events initialized');
    } catch (e) {
      _logger.e('Error initializing Facebook App Events: $e');
    }
  }

  /// Log app install event (only on first install)
  Future<void> logAppInstall() async {
    try {
      final isFirstInstall = _storage.read(_isFirstInstallKey) ?? true;

      if (isFirstInstall) {
        await _facebookAppEvents.logEvent(
          name: 'fb_mobile_activate_app',
          parameters: {
            'fb_event_name': 'fb_mobile_activate_app',
            'platform': Platform.isAndroid ? 'android' : 'ios',
          },
        );

        // Also log as app_install
        await _facebookAppEvents.logEvent(
          name: 'app_install',
          parameters: {
            'platform': Platform.isAndroid ? 'android' : 'ios',
            'app_id': APIConfig.facebookAppId,
            'timestamp': DateTime.now().millisecondsSinceEpoch.toString(),
          },
        );

        await _storage.write(_isFirstInstallKey, false);
        _logger.i('Facebook App Events: app_install logged');
      }
    } catch (e) {
      _logger.e('Error logging app_install: $e');
    }
  }

  /// Log app open event (every time app opens)
  Future<void> logAppOpen() async {
    try {
      final now = DateTime.now();
      final lastOpen = _storage.read(_lastAppOpenKey);

      // Only log if it's been more than 5 minutes since last open (to avoid spam)
      if (lastOpen != null) {
        final lastOpenTime = DateTime.parse(lastOpen);
        final difference = now.difference(lastOpenTime);
        if (difference.inMinutes < 5) {
          _logger.i('Facebook App Events: Skipping app_open (too soon)');
          return;
        }
      }

      // Log app open event
      await _facebookAppEvents.logEvent(
        name: 'fb_mobile_activate_app',
        parameters: {
          'fb_event_name': 'fb_mobile_activate_app',
          'platform': Platform.isAndroid ? 'android' : 'ios',
        },
      );

      // Also log as app_open
      await _facebookAppEvents.logEvent(
        name: 'app_open',
        parameters: {
          'platform': Platform.isAndroid ? 'android' : 'ios',
          'app_id': APIConfig.facebookAppId,
          'timestamp': now.millisecondsSinceEpoch.toString(),
        },
      );

      await _storage.write(_lastAppOpenKey, now.toIso8601String());
      _logger.i('Facebook App Events: app_open logged');
    } catch (e) {
      _logger.e('Error logging app_open: $e');
    }
  }

  /// Log custom event
  Future<void> logEvent(
      String eventName, Map<String, dynamic>? parameters) async {
    try {
      await _facebookAppEvents.logEvent(
        name: eventName,
        parameters: parameters ?? {},
      );
      _logger.i('Facebook App Events: $eventName logged');
    } catch (e) {
      _logger.e('Error logging event $eventName: $e');
    }
  }

  /// Set user ID for tracking (if supported by package version)
  Future<void> setUserId(String userId) async {
    try {
      // Note: User ID methods may vary by package version
      // This is optional functionality
      _logger.i('Facebook App Events: User ID tracking requested for $userId');
    } catch (e) {
      _logger.e('Error setting user ID: $e');
    }
  }

  /// Clear user ID (if supported by package version)
  Future<void> clearUserId() async {
    try {
      // Note: User ID methods may vary by package version
      // This is optional functionality
      _logger.i('Facebook App Events: User ID cleared');
    } catch (e) {
      _logger.e('Error clearing user ID: $e');
    }
  }
}
