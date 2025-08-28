import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:quick_link/res/colors/appColors.dart';
import 'package:quick_link/res/components/textFormFieldComponent.dart';
import 'package:quick_link/utils/Utils.dart';
import '../view_model/homeVM.dart';
class Chatscreen extends StatefulWidget {
  const Chatscreen({super.key});

  @override
  State<Chatscreen> createState() => _ChatscreenState();
}

class _ChatscreenState extends State<Chatscreen> {
  final _chatVM=Get.find<ChatViewModel>();
  @override
  void initState() {
    super.initState();
    _chatVM.switchStatus(true);

  }
  void _onWidgetClosed() {
  _chatVM.sendAcknoledgment();
  _chatVM.switchStatus(false);

  }
  @override
  void dispose() {
    super.dispose();
    _onWidgetClosed();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xffdfdfdf),
        appBar: AppBar(
          backgroundColor: Color(0xfff5f5f5),
          automaticallyImplyLeading: false,
          title: StreamBuilder<DocumentSnapshot?>(
            stream: _chatVM.getUser(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Column(
                  children: [
                    Text("Loading...",style: Theme.of(context).textTheme.bodySmall!.copyWith(color: Color(0xff212121))),
                  ],
                );
              }
              if (!snapshot.hasData || !snapshot.data!.exists) {
                return Text("Unknown User");
              }

              var data = snapshot.data!.data() as Map<String, dynamic>;
              return Row(
                children: [
                  IconButton(onPressed: (){
                    Get.back();
                  }, icon: Icon(Icons.arrow_back,color: Color(0xff212121))),
                  CircleAvatar(backgroundColor: Colors.tealAccent,radius: 20,child: Text(data['name']![0].toUpperCase(),style: Theme.of(context).textTheme.displayMedium!.copyWith(color: Color(0xff212121),),)),
                  10.horizontalSpace,
                  Column(crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data['name'] ?? "No Name",style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: Color(0xff212121)),),
                      Text(data['status']==true?"Online":Utils.getLastSeenStatus(data['last_login'].toDate()),style: Theme.of(context).textTheme.bodySmall,),
                    ],
                  ),
                ],
              );
            },
          ),
        ),

        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                // height: 500.h,
                child: StreamBuilder(stream: _chatVM.getMessages(), builder: (context, snapshot) {
                  if(snapshot.connectionState==ConnectionState.waiting){
                    return Center(child: CircularProgressIndicator());
                  }
                  if(snapshot.hasError) {
                    return Center(child: Text(snapshot.error.toString()));
                  }
                  if(!snapshot.hasData){
                    return Center(child: Text("No Data"));
                  }
    if (!snapshot.hasData) return Container();
    final filteredDocs = snapshot.data!.docs.where((doc) {
    final deletedBy = List.from(doc['deleted_by'] ?? []);
    return !deletedBy.contains(_chatVM.uid);
    }).toList();
                  return ListView.builder(
                      itemCount: filteredDocs.length,
                      reverse: true,
                      itemBuilder: (context, index) {
                        return InkWell(
                          onLongPress: () async {
                            final items = <PopupMenuEntry<String>>[
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text('Delete for me'),
                              ),

                            ];

                            if (filteredDocs[index]['sender_id'] == _chatVM.uid) {
                              items.add(
                                const PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                              );
                              if(filteredDocs[index]['deleted_from_everyone']==false){
                              items.add(
                                const PopupMenuItem(
                                  value: 'delete_from_everyone',
                                  child: Text('Delete for everyone'),
                                ),);}
                            }

                            final selected = await showMenu(
                              context: context,
                              position: const RelativeRect.fromLTRB(100, 100, 0, 0),
                              items: items,
                            );

                            if (selected == "delete") {
                              _chatVM.deleteMessage(filteredDocs[index]['id']);
                            } else if (selected == "edit") {
                              _chatVM.messageController.text = filteredDocs[index]['message'];
                              _chatVM.selectedMessage = filteredDocs[index]['id'];
                              _chatVM.isEditing.value = true;
                            }
                            else if (selected == "delete_from_everyone") {
                              _chatVM.deleteMessage(filteredDocs[index]['id'],true);
                            }
                          },

                          child: Container(
                            alignment:filteredDocs[index]['sender_id']==_chatVM.uid?Alignment.centerRight:Alignment.centerLeft,
                            child: Container(
                              padding: EdgeInsets.symmetric(horizontal: 15.w,vertical: 4.h),
                              margin: EdgeInsets.symmetric(horizontal: 10.w,vertical: 5.h),
                              decoration: BoxDecoration(
                                color: filteredDocs[index]['sender_id']!=_chatVM.uid?Color(0xff4e717d):Color(
                                    0xff57616f),
                                borderRadius: filteredDocs[index]['sender_id']==_chatVM.uid?BorderRadius.only(topLeft: Radius.circular(17),topRight: Radius.circular(17),bottomLeft: Radius.circular(17)):BorderRadius.only(topLeft: Radius.circular(17),topRight: Radius.circular(17),bottomRight: Radius.circular(17)),
                              ),
                              child:Column(
                                crossAxisAlignment: filteredDocs[index]['sender_id']!=_chatVM.uid?CrossAxisAlignment.end:CrossAxisAlignment.start,
                                children: [
                                  Text(filteredDocs[index]['deleted_from_everyone']==false?filteredDocs[index]['message'].toString():"this message has been deleted",style: Theme.of(context).textTheme.bodyLarge!.copyWith(color: filteredDocs[index]['deleted_from_everyone']?AppColors.geryContainer:AppColors.black),),
                                  Text("${filteredDocs[index]['updated']?"(edited)":""}${Utils.timeToAmPm(filteredDocs[index]['created_at'].toDate())}",style: Theme.of(context).textTheme.bodySmall,)
                                ],
                              ),
                            ),
                          )
                        );
                      });
                }),
              ),
              Container(height: 1.h,color: Colors.grey,),
              Row(children: [
                10.w.horizontalSpace,
                SizedBox(width: 348.w, child: TextFormFieldComponent(hintText: "Type message",  controller: _chatVM.messageController, keyboardType: TextInputType.text, focusNode: _chatVM.focusNode, validator:(v){return null;}, onSubmited:(v){_chatVM.isEditing.value?_chatVM.updateMessage(_chatVM.selectedMessage):_chatVM.sendMessage();}, onTapedOutside:(v){_chatVM.focusNode.unfocus();}, enabled: true, autoFocus: false,)),
                IconButton(onPressed: (){
                  print(_chatVM.isEditing.value);
                  _chatVM.isEditing.value==true?_chatVM.updateMessage(_chatVM.selectedMessage):_chatVM.sendMessage();
                }, icon: SvgPicture.asset("icons/Send.svg",color: Color(0xff212121),))
              ],)
            ],
          ),
        )
    );
  }
}
