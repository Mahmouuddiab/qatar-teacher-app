import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qatar_teachers/core/cache/cache_helper.dart'; // adjust to your real path
import 'package:qatar_teachers/core/error/app_exception.dart';
import 'package:qatar_teachers/core/error/failure.dart';
import 'package:qatar_teachers/core/params/send_message_params.dart';
import '../../data/data source/chat_ds.dart';
import '../../data/repository/chat_repository_impl.dart';
import '../../domain/entities/chat_conversation_entity.dart';
import '../../domain/entities/chat_message_entity.dart';
import '../../domain/repository/chat_repository.dart';
import '../../domain/usecases/get_conversations_usecase.dart';
import '../../domain/usecases/get_last_seen_usecase.dart';
import '../../domain/usecases/get_messages_usecase.dart';
import '../../domain/usecases/mark_read_usecase.dart';
import '../../domain/usecases/send_message_usecase.dart';

final chatDsProvider = Provider<ChatDs>((ref) => ChatDsImpl());

final chatRepositoryProvider = Provider<ChatRepository>(
      (ref) => ChatRepositoryImpl(ref.watch(chatDsProvider)),
);

final sendMessageUseCaseProvider = Provider<SendMessageUseCase>(
      (ref) => SendMessageUseCase(ref.watch(chatRepositoryProvider)),
);

final getMessagesUseCaseProvider = Provider<GetMessagesUseCase>(
      (ref) => GetMessagesUseCase(ref.watch(chatRepositoryProvider)),
);

final getConversationsUseCaseProvider = Provider<GetConversationsUseCase>(
      (ref) => GetConversationsUseCase(ref.watch(chatRepositoryProvider)),
);

final markReadUseCaseProvider = Provider<MarkReadUseCase>(
      (ref) => MarkReadUseCase(ref.watch(chatRepositoryProvider)),
);

final getLastSeenUseCaseProvider = Provider<GetLastSeenUseCase>(
      (ref) => GetLastSeenUseCase(ref.watch(chatRepositoryProvider)),
);

/// State = "sending in progress".
class SendMessageNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  Future<({ChatMessageEntity? message, String? error})> send(
      SendMessageParams params,
      ) async {
    if (state) return (message: null, error: null);
    state = true;
    try {
      final msg = await ref.read(sendMessageUseCaseProvider)(params);
      return (message: msg, error: null);
    } on AppException catch (e) {
      return (message: null, error: e.message);
    } on Failure catch (f) {
      return (message: null, error: f.message);
    } catch (_) {
      return (message: null, error: 'Failed to send message');
    } finally {
      state = false;
    }
  }
}

final sendMessageProvider = NotifierProvider<SendMessageNotifier, bool>(
  SendMessageNotifier.new,
);

// ───────────────────────── Conversation ─────────────────────────

class ChatState {
  final List<ChatMessageEntity> messages; // oldest first
  final bool loading;
  final String? error;

  /// Highest of my messages the other person has seen (0 = none).
  final int lastSeenId;

  const ChatState({
    this.messages = const [],
    this.loading = false,
    this.error,
    this.lastSeenId = 0,
  });

  ChatState copyWith({
    List<ChatMessageEntity>? messages,
    bool? loading,
    String? error,
    int? lastSeenId,
    bool clearError = false,
  }) => ChatState(
    messages: messages ?? this.messages,
    loading: loading ?? this.loading,
    error: clearError ? null : (error ?? this.error),
    lastSeenId: lastSeenId ?? this.lastSeenId,
  );
}

/// One conversation per other-user id. Loads history on open, refreshes
/// quietly every few seconds to pick up replies, marks the other person's
/// messages as read, tracks which of my messages were seen, and stops when
/// the screen closes (autoDispose).
class ChatNotifier extends Notifier<ChatState> {
  ChatNotifier(this.otherUserId);

  final int otherUserId;

  static const _pollEvery = Duration(seconds: 5);
  Timer? _timer;
  bool _disposed = false;
  bool _marking = false;

  @override
  ChatState build() {
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
      _timer?.cancel();
    });

    Future.microtask(() => load());
    _timer = Timer.periodic(_pollEvery, (_) => load(silent: true));
    return const ChatState(loading: true);
  }

  /// [silent] = background refresh: no spinner, and errors are ignored
  /// when messages are already on screen.
  Future<void> load({bool silent = false}) async {
    if (_disposed) return;
    if (!silent) state = state.copyWith(loading: true, clearError: true);

    try {
      final fetched = await ref.read(getMessagesUseCaseProvider)(otherUserId);
      if (_disposed) return;

      // Keep messages sent in the meantime that the server list lacks.
      final byId = {for (final m in state.messages) m.id: m};
      for (final m in fetched) {
        byId[m.id] = m;
      }
      final merged = byId.values.toList()
        ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

      // Keep lastSeenId: a plain ChatState(...) would reset it to 0.
      state = ChatState(messages: merged, lastSeenId: state.lastSeenId);

      // Only call when the other person has messages I haven't read, so the
      // 5-second polling doesn't hit the server needlessly.
      if (fetched.any((m) => !m.isMine && !m.isRead)) {
        await _markRead();
      }
      await _refreshSeen(merged);
    } on AppException catch (e) {
      _fail(e.message, silent);
    } on Failure catch (f) {
      _fail(f.message, silent);
    } catch (_) {
      _fail('Failed to load messages', silent);
    }
  }

  /// Best effort: failing to mark as read must never break the chat.
  Future<void> _markRead() async {
    if (_marking || _disposed) return;
    _marking = true;
    try {
      await ref.read(markReadUseCaseProvider)(otherUserId);
      if (_disposed) return;
      ref.invalidate(chatUnreadCountProvider);
      ref.invalidate(conversationsProvider);
    } catch (_) {
      // ignored on purpose
    } finally {
      _marking = false;
    }
  }

  /// Best effort. Only asks the server while some of my messages are not
  /// yet known to be seen, so polling doesn't send needless requests.
  Future<void> _refreshSeen(List<ChatMessageEntity> messages) async {
    if (_disposed) return;
    final pending = messages.any((m) => m.isMine && m.id > state.lastSeenId);
    if (!pending) return;
    try {
      final id = await ref.read(getLastSeenUseCaseProvider)(otherUserId);
      if (_disposed || id == state.lastSeenId) return;
      state = state.copyWith(lastSeenId: id);
    } catch (_) {
      // ignored on purpose
    }
  }

  void _fail(String message, bool silent) {
    if (_disposed) return;
    if (silent && state.messages.isNotEmpty) return;
    state = state.copyWith(loading: false, error: message);
  }

  /// Adds a message that was just sent, without waiting for the next poll.
  void add(ChatMessageEntity message) {
    if (state.messages.any((m) => m.id == message.id)) return;
    state = state.copyWith(messages: [...state.messages, message]);
  }
}

final chatProvider = NotifierProvider.autoDispose
    .family<ChatNotifier, ChatState, int>(ChatNotifier.new);

// ───────────────────────── Conversations list ─────────────────────────

/// autoDispose: reloads every time the Chats screen opens.
final conversationsProvider =
FutureProvider.autoDispose<List<ChatConversationEntity>>((ref) async {
  final list = await ref.read(getConversationsUseCaseProvider)();
  return [...list]..sort(
        (a, b) => (b.lastAt ?? DateTime(0)).compareTo(a.lastAt ?? DateTime(0)),
  );
});

/// Total unread messages across all conversations, for the home chat badge.
/// Re-fetches itself every 15 seconds while something watches it, and never
/// calls the API when logged out.
final chatUnreadCountProvider = FutureProvider.autoDispose<int>((ref) async {
  final timer = Timer(const Duration(seconds: 15), ref.invalidateSelf);
  ref.onDispose(timer.cancel);

  if (!await CacheHelper.isLoggedIn()) return 0;

  final list = await ref.read(getConversationsUseCaseProvider)();
  return list.fold<int>(0, (sum, c) => sum + c.unreadCount);
});