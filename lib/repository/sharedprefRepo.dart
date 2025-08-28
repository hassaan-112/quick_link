import 'package:quick_link/utils/Utils.dart';
import 'package:shared_preferences/shared_preferences.dart';


class SharedPrefRepo{


  void saveuid(String uid){
    SharedPreferences.getInstance().then((value) {
      value.setString("uid", uid);
    }).catchError((error) {
      Utils.handleException(error);
    });
  }
  Future<String?> getuid() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString("uid");

  }
  Future<void> logout() async {
    SharedPreferences.getInstance().then((value) {
      value.remove("uid");
    }).catchError((error) {
      Utils.handleException(error);
    });
  }
}