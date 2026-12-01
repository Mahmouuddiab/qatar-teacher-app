import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:qatar_teachers/core/error/app_exception.dart';
import 'package:qatar_teachers/core/network/api_constant.dart';
import 'package:qatar_teachers/core/network/dio_helper.dart';
import 'package:qatar_teachers/core/network/error_message.dart';
import 'package:qatar_teachers/core/params/send_message_params.dart';
import '../models/chat_conversation_model.dart';
import '../models/chat_message_model.dart';

abstract final class ChatQuery {
  static const otherUser = 'otherUserId';
}

abstract class ChatDs {
  Future<ChatMessageModel> sendMessage(SendMessageParams params);
  Future<List<ChatMessageModel>> getMessages(int otherUserId);
  Future<List<ChatConversationModel>> getConversations({
    int page = 1,
    int pageSize = 20,
  });
  Future<void> markRead(int otherUserId);
  Future<int> getLastSeenMessageId(int otherUserId);
}

class ChatDsImpl implements ChatDs {
  @override
  Future<ChatMessageModel> sendMessage(SendMessageParams params) async {
    try {
      final form = FormData.fromMap({
        'ReceiverId': params.receiverId,
        'Type': params.type,
        if (params.text != null && params.text!.isNotEmpty) 'Text': params.text,
        if (params.latitude != null) 'Latitude': params.latitude,
        if (params.longitude != null) 'Longitude': params.longitude,
        if (params.durationSeconds != null)
          'DurationSeconds': params.durationSeconds,
        if (params.filePath != null)
          'File': await MultipartFile.fromFile(
            params.filePath!,
            filename: params.filePath!.split(RegExp(r'[\\/]')).last,
          ),
      });

      final response = await DioHelper.post(
        path: ApiConstants.chatSend,
        data: form,
        withAuth: true,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data as Map<String, dynamic>;
        final json = data['data'] is Map<String, dynamic>
            ? data['data'] as Map<String, dynamic>
            : data;
        return ChatMessageModel.fromJson(json);
      }
      throw ServerException(messageFromResponse(response));
    } on ServerException {
      rethrow;
    } on DioException catch (e) {
      throw ServerException(messageFromDio(e));
    } catch (e) {
      debugPrint('chat sendMessage error: $e');
      throw ServerException();
    }
  }

  @override
  Future<List<ChatMessageModel>> getMessages(int otherUserId) async {
    try {
      final response = await DioHelper.get(
        path: ApiConstants.chatMessages,
        query: {ChatQuery.otherUser: otherUserId},
        withAuth: true,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final List list = data is List ? data : (data['data'] as List);
        return list
            .map((e) => ChatMessageModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      throw ServerException(messageFromResponse(response));
    } on ServerException {
      rethrow;
    } on DioException catch (e) {
      throw ServerException(messageFromDio(e));
    } catch (e) {
      debugPrint('chat getMessages error: $e');
      throw ServerException();
    }
  }

  @override
  Future<List<ChatConversationModel>> getConversations({
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await DioHelper.get(
        path: ApiConstants.chatConversations,
        query: {'page': page, 'pageSize': pageSize},
        withAuth: true,
      );

      if (response.statusCode == 200) {
        final data = response.data;
        final List list = data is List ? data : (data['data'] as List);
        return list
            .map(
              (e) => ChatConversationModel.fromJson(e as Map<String, dynamic>),
            )
            .toList();
      }
      throw ServerException(messageFromResponse(response));
    } on ServerException {
      rethrow;
    } on DioException catch (e) {
      throw ServerException(messageFromDio(e));
    } catch (e) {
      debugPrint('chat getConversations error: $e');
      throw ServerException();
    }
  }

  @override
  Future<void> markRead(int otherUserId) async {
    try {
      final response = await DioHelper.put(
        path: ApiConstants.chatRead,
        query: {ChatQuery.otherUser: otherUserId},
        withAuth: true,
      );
      if (response.statusCode == 200 || response.statusCode == 204) return;
      throw ServerException(messageFromResponse(response));
    } on ServerException {
      rethrow;
    } on DioException catch (e) {
      throw ServerException(messageFromDio(e));
    } catch (e) {
      debugPrint('chat markRead error: $e');
      throw ServerException();
    }
  }

  @override
  Future<int> getLastSeenMessageId(int otherUserId) async {
    try {
      final response = await DioHelper.get(
        path: ApiConstants.chatSeen,
        query: {ChatQuery.otherUser: otherUserId},
        withAuth: true,
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final json = data['data'] is Map<String, dynamic>
            ? data['data'] as Map<String, dynamic>
            : data;
        return ((json['lastSeenMessageId'] ?? 0) as num).toInt();
      }
      throw ServerException(messageFromResponse(response));
    } on ServerException {
      rethrow;
    } on DioException catch (e) {
      throw ServerException(messageFromDio(e));
    } catch (e) {
      debugPrint('chat getLastSeenMessageId error: $e');
      throw ServerException();
    }
  }
}
