

import 'package:get/get.dart';

import '../models/settings_model.dart';
import 'api_service.dart';

class SettingsService extends GetxService {
   var settings = Rxn<SettingsModel>(null)  ;
    final ApiService _settingsService = Get.find<ApiService>();

 Future<void> fetchSettings() async {
   settings.value = await _settingsService.getSettings();
 }

}