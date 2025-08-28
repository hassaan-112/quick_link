import 'package:get/get.dart';
import '../view_model/homeVM.dart';

class ChatBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(ChatViewModel(), permanent: true);

  }
}
