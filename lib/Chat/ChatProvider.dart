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
  String? _lastResponseBody;
  bool _isUpdating = false;

  Future<void> chatMessage(
      String senderId, String receiverId, String businessId) async {
    try {
      isLoading = true;
      notifyListeners();
      final response =
          await SrankBazaar.chatMessageApi(senderId, receiverId, businessId);
      if (response == null || response.statusCode != 200) return;
      _lastResponseBody = response.body;
      final data = jsonDecode(response.body);
      final List messagesJson = data['messages'];
      _messages = messagesJson.map((e) => ChatMessage.fromJson(e)).toList();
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
    if (_isUpdating) return;
    _isUpdating = true;
    try {
      final response =
          await SrankBazaar.chatMessageApi(senderId, receiverId, businessId);
      if (response == null || response.statusCode != 200) return;
      if (response.body == _lastResponseBody) return;
      _lastResponseBody = response.body;
      final data = jsonDecode(response.body);
      final List messagesJson = data['messages'];
      final newMessages =
          messagesJson.map((e) => ChatMessage.fromJson(e)).toList();
      _messages = newMessages;
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print("Error loading chat: $e");
      }
    } finally {
      _isUpdating = false;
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

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }
}
