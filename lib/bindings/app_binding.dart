import 'package:get/get.dart';
import '../controllers/progress_controller.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';

class AppBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<StorageService>(StorageService(), permanent: true);
    Get.put<AudioService>(AudioService(), permanent: true);
    Get.put<ProgressController>(
      ProgressController(Get.find<StorageService>(), Get.find<AudioService>()),
      permanent: true,
    );
  }
}
