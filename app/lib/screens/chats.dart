import 'dart:async';

import 'package:flutter/material.dart';

import '../api.dart';
import '../l10n.dart';
import '../motion.dart';
import '../models.dart';
import '../store.dart';
import '../theme.dart';
import '../widgets.dart';

String _clock(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

String _when(DateTime d) {
  final n = DateTime.now();
  final today = d.year == n.year && d.month == n.month && d.day == n.day;
  return today ? _clock(d) : fmtDate(d);
}

/// Кнопка-значок «чат» с точкой, если есть непрочитанные. Ставится в шапку главных экранов.
class ChatButton extends StatelessWidget {
  const ChatButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => GestureDetector(
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const ChatsScreen())),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.line),
              ),
              child: const Icon(Icons.chat_bubble_outline_rounded,
                  color: AppColors.ink, size: 24),
            ),
            if (store.chatUnread > 0)
              Positioned(
                right: -2,
                top: -2,
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: AppColors.orange,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

void openChat(BuildContext context, Chat c) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => ChatScreen(c)));
}

class ChatsScreen extends StatefulWidget {
  const ChatsScreen({super.key});

  @override
  State<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends State<ChatsScreen> {
  @override
  void initState() {
    super.initState();
    store.refreshChats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) {
            final items = store.chats;
            return RefreshIndicator(
              onRefresh: store.refreshChats,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(22, 22, 22, 24),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SquareBtn(
                        onTap: () => Navigator.pop(context),
                        child: const Icon(Icons.chevron_left_rounded,
                            size: 28, color: AppColors.ink),
                      ),
                      Text(tr('Чат'), style: ts(17, w: FontWeight.w700)),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 22),
                  if (items.isEmpty)
                    Empty(
                        icon: Icons.chat_bubble_outline_rounded,
                        text: tr('Азырынча кабарлар жок'),
                        hint: tr('Ээсине аянтчанын баракчасынан жазыңыз'))
                  else
                    for (final (i, c) in items.indexed) ...[
                      FadeSlideIn(index: i, child: _ChatTile(c, onTap: () => openChat(context, c))),
                      const SizedBox(height: 12),
                    ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ChatTile extends StatelessWidget {
  final Chat c;
  final VoidCallback onTap;
  const _ChatTile(this.c, {required this.onTap});

  @override
  Widget build(BuildContext context) {
    final m = sportMeta[c.sport]!;
    return OutCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          IconTile(m, size: 50),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(c.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ts(15, w: FontWeight.w700)),
                const SizedBox(height: 3),
                Text('${c.lastMine ? tr('Сиз: ') : ''}${c.lastText}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ts(13,
                        c: c.unread > 0 ? AppColors.ink : AppColors.ink2,
                        w: c.unread > 0 ? FontWeight.w600 : FontWeight.w400)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(_when(c.lastAt), style: ts(12, c: AppColors.ink2)),
              const SizedBox(height: 6),
              if (c.unread > 0)
                Container(
                  constraints: const BoxConstraints(minWidth: 22),
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.orange,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text('${c.unread}',
                      textAlign: TextAlign.center,
                      style: ts(12, w: FontWeight.w800, c: Colors.white)),
                )
              else
                const SizedBox(height: 22),
            ],
          ),
        ],
      ),
    );
  }
}

/// Переписка. Новые сообщения подтягиваются опросом раз в 3 секунды, пока экран открыт.
class ChatScreen extends StatefulWidget {
  final Chat chat;
  const ChatScreen(this.chat, {super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final input = TextEditingController();
  final scroll = ScrollController();
  final List<ChatMessage> messages = [];
  Timer? timer;
  bool loaded = false, sending = false, polling = false;
  String? error;

  int get lastId => messages.isEmpty ? 0 : messages.last.id;

  @override
  void initState() {
    super.initState();
    _poll();
    timer = Timer.periodic(const Duration(seconds: 3), (_) => _poll());
  }

  @override
  void dispose() {
    timer?.cancel();
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  Future<void> _poll() async {
    if (polling) return;
    polling = true;
    try {
      final fresh = await store.fetchMessages(widget.chat.id, after: lastId);
      if (!mounted) return;
      final isNew = fresh.isNotEmpty;
      setState(() {
        loaded = true;
        error = null;
        messages.addAll(fresh.where((m) => !messages.any((x) => x.id == m.id)));
      });
      if (isNew) {
        _toEnd();
        store.refreshChats();
      }
    } on ApiException catch (e) {
      if (mounted) setState(() => error = e.message);
    } finally {
      polling = false;
    }
  }

  void _toEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scroll.hasClients) scroll.jumpTo(scroll.position.maxScrollExtent);
    });
  }

  Future<void> _send() async {
    final text = input.text.trim();
    if (text.isEmpty || sending) return;
    setState(() => sending = true);
    final (msg, err) = await store.sendMessage(widget.chat.id, text);
    if (!mounted) return;
    setState(() {
      sending = false;
      if (msg != null && !messages.any((x) => x.id == msg.id)) messages.add(msg);
    });
    if (msg != null) {
      input.clear();
      _toEnd();
    } else {
      toast(context, err ?? tr('Серверге байланыш жок. Интернетти текшериңиз'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.chat;
    final m = sportMeta[c.sport]!;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 22, 22, 12),
              child: Row(
                children: [
                  SquareBtn(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(Icons.chevron_left_rounded,
                        size: 28, color: AppColors.ink),
                  ),
                  const SizedBox(width: 14),
                  IconTile(m, size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(c.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: ts(16, w: FontWeight.w700)),
                        if (c.subtitle.isNotEmpty)
                          Text(c.subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: ts(12, c: AppColors.ink2)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: AppColors.line),
            Expanded(
              child: !loaded
                  ? const Center(child: CircularProgressIndicator(color: AppColors.pri))
                  : messages.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.chat_bubble_outline_rounded,
                                  size: 44, color: AppColors.ink3),
                              const SizedBox(height: 12),
                              Text(tr('Биринчи кабарды жазыңыз'),
                                  style: ts(15, c: AppColors.ink2)),
                            ],
                          ),
                        )
                      : ListView.builder(
                          controller: scroll,
                          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                          itemCount: messages.length,
                          itemBuilder: (_, i) => _Bubble(messages[i], m),
                        ),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(error!, style: ts(12, c: AppColors.danger)),
              ),
            _inputBar(m),
          ],
        ),
      ),
    );
  }

  Widget _inputBar(SportMeta m) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.soft,
                borderRadius: BorderRadius.circular(22),
              ),
              child: TextField(
                controller: input,
                minLines: 1,
                maxLines: 4,
                maxLength: 1000,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => _send(),
                cursorColor: AppColors.pri,
                style: ts(15, w: FontWeight.w500),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  counterText: '',
                  hintText: tr('Кабар'),
                  hintStyle: ts(15, c: AppColors.ink3),
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: _send,
            child: Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: m.g,
                borderRadius: BorderRadius.circular(18),
              ),
              child: sending
                  ? const Padding(
                      padding: EdgeInsets.all(15),
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                    )
                  : const Icon(Icons.send_rounded, color: Colors.white, size: 22),
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final ChatMessage msg;
  final SportMeta m;
  const _Bubble(this.msg, this.m);

  @override
  Widget build(BuildContext context) {
    final mine = msg.mine;
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.75),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
        decoration: BoxDecoration(
          gradient: mine ? m.g : null,
          color: mine ? null : AppColors.soft,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(20),
            topRight: const Radius.circular(20),
            bottomLeft: Radius.circular(mine ? 20 : 6),
            bottomRight: Radius.circular(mine ? 6 : 20),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(msg.text,
                style: ts(15, c: mine ? Colors.white : AppColors.ink, h: 1.4)),
            const SizedBox(height: 4),
            Text(_clock(msg.at),
                style: ts(12, c: mine ? Colors.white.withValues(alpha: 0.85) : AppColors.ink2)),
          ],
        ),
      ),
    );
  }
}
