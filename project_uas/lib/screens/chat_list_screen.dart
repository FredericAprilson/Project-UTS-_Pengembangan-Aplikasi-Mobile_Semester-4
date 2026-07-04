import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'package:provider/provider.dart';
import '../models/app_state.dart';
import 'chat_screen.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateData>();
    final threads  = appState.chatThreads;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Chat',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
        centerTitle: true,
      ),
      body: threads.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                        child: Text('💬', style: TextStyle(fontSize: 52))),
                  ),
                  const SizedBox(height: 20),
                  const Text('Belum Ada Percakapan',
                      style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textColor)),
                  const SizedBox(height: 10),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 40),
                    child: Text(
                      'Percakapan dengan penjual akan muncul di sini setelah kamu menekan tombol "Chat Penjual" di halaman detail barang.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: AppTheme.mutedColor,
                          fontSize: AppTheme.fontSM,
                          height: 1.5),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.07),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.lightbulb_outline,
                            color: AppTheme.primaryColor, size: 18),
                        SizedBox(width: 8),
                        Text('Cari barang → tap "Chat Penjual"',
                            style: TextStyle(
                                color: AppTheme.primaryColor,
                                fontWeight: FontWeight.w600,
                                fontSize: AppTheme.fontSM)),
                      ],
                    ),
                  ),
                ],
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: threads.length,
              separatorBuilder: (_, _) =>
                  const Divider(height: 1, indent: 76),
              itemBuilder: (ctx, i) {
                final thread = threads[i];
                final lastMsg = thread.messages.isNotEmpty
                    ? thread.messages.last
                    : null;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 6),
                  leading: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Center(
                        child: Text(thread.product.emoji,
                            style: const TextStyle(fontSize: 22))),
                  ),
                  title: Text(thread.sellerName,
                      style: const TextStyle(
                          fontSize: AppTheme.fontMD,
                          fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    lastMsg != null
                        ? (lastMsg.isMe
                            ? 'Kamu: ${lastMsg.text}'
                            : lastMsg.text)
                        : thread.productName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: AppTheme.fontSM, color: AppTheme.mutedColor),
                  ),
                  trailing: Text(_fmtTime(thread.lastMessageAt),
                      style: const TextStyle(
                          fontSize: AppTheme.fontXS,
                          color: AppTheme.mutedColor)),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (_) => ChatScreen(thread: thread)),
                  ),
                );
              },
            ),
    );
  }

  String _fmtTime(DateTime dt) {
    final now = DateTime.now();
    if (dt.year == now.year &&
        dt.month == now.month &&
        dt.day == now.day) {
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    }
    return '${dt.day}/${dt.month}';
  }
}
