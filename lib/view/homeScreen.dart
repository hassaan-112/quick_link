import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:quick_link/utils/Utils.dart';
import '../view_model/authVM.dart';
import '../view_model/homeVM.dart';
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _authVM=Get.find<AuthViewModel>();
  final _homeVM=Get.find<ChatViewModel>();

  @override
  void initState() {
    super.initState();
    _homeVM.uid=_authVM.uid!;
    // _homeVM.sendAcknoledgment();
    _homeVM.switchStatus(true);

  }
  @override
  void dispose() {
    super.dispose();
    _homeVM.sendAcknoledgment();
    _homeVM.switchStatus(false);

  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Color(0xffdfdfdf),
        appBar: AppBar(
          backgroundColor: Color(0xfff5f5f5),

          title: Text("Quick Link",style: Theme.of(context).textTheme.titleLarge!.copyWith(color: Color(0xff212121))),
        centerTitle: true,
        actions: [
          IconButton(onPressed: (){
            _authVM.logout();
          }, icon: Icon(Icons.logout,color: Color(0xff212121)))
        ],
      ),
      body: SizedBox(
        height: 500.h,
        child: StreamBuilder(stream: _homeVM.getUsers(), builder: (context, snapshot) {
          if(snapshot.connectionState==ConnectionState.waiting){
            return Center(child: CircularProgressIndicator());
          }
          if(snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }
          if(!snapshot.hasData){
            return Center(child: Text("No Data"));
          }
          return ListView.builder(
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
            return InkWell(
              onTap: (){
                _homeVM.openChatScreen(snapshot.data!.docs[index]['uid'].toString());
              },
              child: Column(
                children: [
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Color(0xff638591),
                      radius: 20,
                      child: Text(snapshot.data!.docs[index]['name']![0].toUpperCase(),style: Theme.of(context).textTheme.displayMedium!.copyWith(color: Color(0xff212121),),),
                    ),
                    title: Text("${snapshot.data!.docs[index]['name'].toString()}${snapshot.data!.docs[index]['uid']==_homeVM.uid?" (you)":""}"),
                    subtitle: Text(snapshot.data!.docs[index]['email'].toString()),
                    // trailing: Text(snapshot.data!.docs[index]['uid']!=_homeVM.uid?"last login: ${Utils.timeToAmPm(snapshot.data!.docs[index]['last_login'].toDate())} ":""),
                  ),
                  Container(height: 1,color: Colors.grey.withOpacity(.6),)
                ],
              ),
            );
          });
        }),
      )
    );
  }
}

