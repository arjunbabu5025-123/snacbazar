import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:srankbazaar/SrankBazaar.dart';

import 'dart:convert';
// ignore: duplicate_import
import 'package:flutter/material.dart';

import 'Model/ChatMessage.dart';

class ChatProvider extends ChangeNotifier {
  final TextEditingController messageController = TextEditingController();

  List<ChatMessage> _messages = [];
  List<ChatMessage> get messages => _messages;

  bool isLoading = false;

  Future<void> chatMessage(
      String senderId, String receiverId, String businessId) async {
    try {
      isLoading = true;
      notifyListeners();
      final response =
          await SrankBazaar.chatMessageApi(senderId, receiverId, businessId);
      final data = jsonDecode(response!.body);
      final List messagesJson = data['messages'];
      _messages = messagesJson.map((e) => ChatMessage.fromJson(e)).toList();
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print("Error loading chat: $e");
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> chatMessageUpdate(
      String senderId, String receiverId, String businessId) async {
    try {
      final response =
          await SrankBazaar.chatMessageApi(senderId, receiverId, businessId);
      final data = jsonDecode(response!.body);
      final List messagesJson = data['messages'];
      final previousLength = _messages.length;
      final newMessages =
          messagesJson.map((e) => ChatMessage.fromJson(e)).toList();
      if (newMessages.length != previousLength) {
        _messages = newMessages;
        notifyListeners();
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error loading chat: $e");
      }
    }
  }

  final ScrollController scrollController = ScrollController();

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }
}
