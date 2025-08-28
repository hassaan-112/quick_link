import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/Utils.dart';

class ChatRepo{
  CollectionReference firestoreU=FirebaseFirestore.instance.collection("users");
  CollectionReference firestoreC=FirebaseFirestore.instance.collection("chats");



  Stream<QuerySnapshot> getUsers(){
    try {
      return firestoreU.orderBy('created_at', descending: false).snapshots();
    } catch (e) {
      Utils.handleException(e);
      rethrow;
  }
  }

  Stream<DocumentSnapshot> getUser(String id){
    try {
      return firestoreU.doc(id).snapshots();
    } catch (e) {
      Utils.handleException(e);
      rethrow;
    }
  }
  // change status
  Future<void> changeStatus(String id, bool status) async {
    try {
      await firestoreU.doc(id).update({
        'status': status,
      });
    } catch (e) {
      Utils.handleException(e);
      rethrow;
    }
  }


  Future<void> sendAcknoledgment(String senderId) async {
    try {
      await firestoreU.doc(senderId).update({
        'last_login': DateTime.now(),
      });
    }catch(e){
      Utils.handleException(e);
    }

  }
  Future<void> sendMessage(String message, String roomId,String senderId) async {
    String id = DateTime.now().millisecondsSinceEpoch.toString();
    try {
      await firestoreC.doc(roomId).collection("messages").doc(id).set({
        'id': id,
        'message': message,
        'created_at': DateTime.now(),
        'sender_id': senderId,
        'updated':false,
        'deleted_by':[],
        'deleted_from_everyone':false,
        'content_type':'text',
        'status':'sent',
      });
      } catch (e) {
      Utils.handleException(e);
      rethrow;
    }
  }
  Stream<QuerySnapshot> getMessages(String roomId,String fetcherId){
    try {
      //returning messages where fetcher id is not in deleted_by array

      return firestoreC.doc(roomId).collection("messages").orderBy('created_at', descending: true).snapshots();
    } catch (e) {
      Utils.handleException(e);
      rethrow;
    }
  }
  Future<void> deleteMessage(String messageId, String roomId,String deletedBy,{bool is_deleted_from_everyone=false}) async {
    try {
      if(is_deleted_from_everyone){
        await firestoreC.doc(roomId).collection("messages").doc(messageId).update({
          'deleted_from_everyone':true,
        });
      }
      else{
      await firestoreC.doc(roomId).collection("messages").doc(messageId).update({
        'deleted_by': FieldValue.arrayUnion([deletedBy]),
      });}
    } catch (e) {
      Utils.handleException(e);
      rethrow;
    }
  }

  Future<void>updateMessage(String messageId, String roomId,String message) async {
    try {
      await firestoreC.doc(roomId).collection("messages").doc(messageId).update({
        'message': message,
        'updated':true
      });
    } catch (e) {
      Utils.handleException(e);
      rethrow;
    }
  }

}