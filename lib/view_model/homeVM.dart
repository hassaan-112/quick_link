import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../repository/homeRepo.dart';

class ChatViewModel extends GetxController{
  final _repo=ChatRepo();
  String uid="";
  String roomId="";
  String receiverId="";

  // message field
  TextEditingController messageController = TextEditingController();
  final focusNode = FocusNode();
  RxBool isEditing = false.obs;
  String selectedMessage = "";


  Stream<QuerySnapshot?> getUsers() {
    return _repo.getUsers();
  }
  //get receiver name and lastlogin
  Stream<DocumentSnapshot?> getUser() {
    return _repo.getUser(receiverId);
  }


  void openChatScreen(String rid){
    receiverId=rid;
    List<String> roomid = [uid,rid]..sort();
    roomId = roomid.join("_");
    Get.toNamed('/chatScreen');
  }
  void sendMessage(){
    if(messageController.text.isNotEmpty){
      _repo.sendMessage(messageController.text, roomId, uid);
    }
    focusNode.unfocus();
    messageController.clear();
    isEditing.value=false;
  }
  Stream<QuerySnapshot?> getMessages(){
    return _repo.getMessages(roomId,uid);
  }
  void deleteMessage(String messageId,[bool is_deleted_from_everyone=false]){
    _repo.deleteMessage(messageId, roomId, uid,is_deleted_from_everyone:is_deleted_from_everyone);
  }
  void updateMessage(String messageId){
    if(messageController.text.isNotEmpty){
    _repo.updateMessage(messageId, roomId, messageController.text);}
    focusNode.unfocus();
    messageController.clear();
    isEditing.value=false;
  }

  void sendAcknoledgment()async{
         _repo.sendAcknoledgment(uid);
    }

    void switchStatus(bool status){
      _repo.changeStatus(uid, status);
    }


}