import 'dart:async';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:qatar_teachers/core/utils/app_colors.dart';
import 'package:record/record.dart';
import '../../../../core/utils/chat_media.dart';

class ChatInputBar extends StatefulWidget {
  const ChatInputBar({
    super.key,
    required this.controller,
    required this.sending,
    required this.onSend,
    required this.onAttach,
    required this.onVoice,
    required this.onError,
  });

  final TextEditingController controller;
  final bool sending;
  final VoidCallback onSend;
  final VoidCallback onAttach;
  final void Function(String path, int seconds) onVoice;
  final ValueChanged<String> onError;

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  final _recorder = AudioRecorder();
  Timer? _timer;
  bool _recording = false;
  int _seconds = 0;

  @override
  void dispose() {
    _timer?.cancel();
    _recorder.dispose();
    super.dispose();
  }

  Future<void> _startRecording() async {
    try {
      if (!await _recorder.hasPermission()) {
        widget.onError('Microphone permission denied');
        return;
      }
      final dir = await getTemporaryDirectory();
      final path =
          '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(const RecordConfig(), path: path);
      _seconds = 0;
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _seconds++);
      });
      if (mounted) setState(() => _recording = true);
    } catch (_) {
      widget.onError('Could not start recording. No microphone available.');
    }
  }

  Future<void> _stop({required bool send}) async {
    _timer?.cancel();
    final path = await _recorder.stop();
    final seconds = _seconds;
    if (mounted) setState(() => _recording = false);
    if (send && path != null && seconds >= 1) widget.onVoice(path, seconds);
  }

  OutlineInputBorder _border(Color c) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(22),
    borderSide: BorderSide(color: c),
  );

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 12, 10),
          child: _recording ? _recordingRow() : _inputRow(),
        ),
      ),
    );
  }

  Widget _recordingRow() {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.delete_outline_rounded, color: AppColors.red),
          onPressed: () => _stop(send: false),
        ),
        const Icon(Icons.fiber_manual_record, size: 14, color: AppColors.red),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            formatDuration(_seconds),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        SizedBox(
          width: 48,
          height: 48,
          child: IconButton.filled(
            style: IconButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () => _stop(send: true),
            icon: const Icon(Icons.send_rounded, size: 20, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _inputRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        SizedBox(
          height: 48,
          child: IconButton(
            icon: const Icon(Icons.attach_file_rounded,
                color: AppColors.textSecondary),
            onPressed: widget.sending ? null : widget.onAttach,
          ),
        ),
        Expanded(
          child: TextField(
            controller: widget.controller,
            minLines: 1,
            maxLines: 4,
            keyboardType: TextInputType.multiline,
            textCapitalization: TextCapitalization.sentences,
            style: const TextStyle(fontSize: 15, color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Type a message',
              hintStyle: const TextStyle(color: AppColors.textSecondary),
              filled: true,
              fillColor: AppColors.background,
              contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              border: _border(AppColors.border),
              enabledBorder: _border(AppColors.border),
              focusedBorder: _border(AppColors.primary),
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 48,
          height: 48,
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: widget.controller,
            builder: (_, value, __) {
              final hasText = value.text.trim().isNotEmpty;
              return IconButton.filled(
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  disabledBackgroundColor: AppColors.border,
                ),
                onPressed: widget.sending
                    ? null
                    : (hasText ? widget.onSend : _startRecording),
                icon: widget.sending
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white),
                )
                    : Icon(hasText ? Icons.send_rounded : Icons.mic_rounded,
                    size: 20, color: Colors.white),
              );
            },
          ),
        ),
      ],
    );
  }
}