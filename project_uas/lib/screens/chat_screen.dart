import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';

class ChatScreen extends StatefulWidget {
  final ChatThread thread;
  const ChatScreen({super.key, required this.thread});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _msgCtrl    = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _replySent   = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final appState = context.watch<AppStateData>();
    if (widget.thread.messages.isEmpty) {
      appState.addMessageToThread(
        widget.thread.product.id,
        ChatMessage(
          text:
              'Halo, saya tertarik dengan ${widget.thread.productName}. Apakah masih tersedia?',
          isMe: true,
          time: _nowStr(),
        ),
      );
      Future.delayed(const Duration(seconds: 1), () {
        if (!mounted) return;
        appState.addMessageToThread(
          widget.thread.product.id,
          ChatMessage(
            text: 'Halo! Ya, barang masih tersedia 😊 Ada yang ingin ditanyakan?',
            isMe: false,
            time: _nowStr(),
          ),
        );
        _scrollToBottom();
      });
    } else {
      Future.delayed(
          const Duration(milliseconds: 100), () => _scrollToBottom());
    }
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  String _nowStr() {
    final t = DateTime.now();
    return '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  }

  void _sendMessage() {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    final appState = context.watch<AppStateData>();
    appState.addMessageToThread(
      widget.thread.product.id,
      ChatMessage(text: text, isMe: true, time: _nowStr()),
    );
    _msgCtrl.clear();
    _scrollToBottom();

    if (!_replySent) {
      _replySent = true;
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (!mounted) return;
        appState.addMessageToThread(
          widget.thread.product.id,
          ChatMessage(
            text: 'Terima kasih pesannya! Akan saya balas segera 🙏',
            isMe: false,
            time: _nowStr(),
          ),
        );
        _scrollToBottom();
        _replySent = false;
      });
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateData>();
    final thread = appState.chatThreads.firstWhere(
      (t) => t.product.id == widget.thread.product.id,
      orElse: () => widget.thread,
    );
    final messages = thread.messages;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                  child: Text(thread.product.emoji,
                      style: const TextStyle(fontSize: 18))),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(thread.sellerName,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: AppTheme.fontMD,
                          fontWeight: FontWeight.w600)),
                  Text(thread.productName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white70, fontSize: AppTheme.fontXS)),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('💬', style: TextStyle(fontSize: 48)),
                        SizedBox(height: 12),
                        Text('Memulai percakapan...',
                            style: TextStyle(color: AppTheme.mutedColor)),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollCtrl,
                    padding: const EdgeInsets.all(16),
                    itemCount: messages.length,
                    itemBuilder: (ctx, i) => _buildBubble(messages[i], thread),
                  ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 8,
                    offset: const Offset(0, -2))
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgCtrl,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: 'Tulis pesan...',
                      filled: true,
                      fillColor: const Color(0xFFF8FAFC),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _sendMessage,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                        color: AppTheme.primaryColor,
                        borderRadius: BorderRadius.circular(14)),
                    child: const Icon(Icons.send_rounded,
                        color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBubble(ChatMessage msg, ChatThread thread) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment:
            msg.isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!msg.isMe) ...[
            Container(
              width: 30,
              height: 30,
              margin: const EdgeInsets.only(right: 8),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                  child: Text(thread.product.emoji,
                      style: const TextStyle(fontSize: 14))),
            ),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment:
                  msg.isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: msg.isMe ? AppTheme.primaryColor : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(14),
                      topRight: const Radius.circular(14),
                      bottomLeft: Radius.circular(msg.isMe ? 14 : 4),
                      bottomRight: Radius.circular(msg.isMe ? 4 : 14),
                    ),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 4,
                          offset: const Offset(0, 1))
                    ],
                  ),
                  child: Text(msg.text,
                      style: TextStyle(
                          color: msg.isMe ? Colors.white : AppTheme.textColor,
                          fontSize: AppTheme.fontMD)),
                ),
                const SizedBox(height: 3),
                Text(msg.time,
                    style: const TextStyle(
                        fontSize: AppTheme.fontXS,
                        color: AppTheme.mutedColor)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
