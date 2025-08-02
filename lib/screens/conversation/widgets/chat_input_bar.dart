import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class ChatInputBar extends StatefulWidget {
  final Function(String) onSend;

  const ChatInputBar({super.key, required this.onSend});

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  final _controller = TextEditingController();

  void _handleSend() {
    if (_controller.text.trim().isNotEmpty) {
      widget.onSend(_controller.text.trim());
      _controller.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      // The padding here gives space around the input bar
      padding: EdgeInsets.fromLTRB(
        45, // Reduced horizontal padding
        20, // Reduced vertical padding
        45,
        20 + MediaQuery.of(context).padding.bottom,
      ),
      color: AppColors.white,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.white, // Changed to white for a cleaner shadow
          // ✅ --- تم تعديل دائرية الحواف هنا --- ✅
          borderRadius: BorderRadius.circular(20.0), // Less circular
          // ✅ --- تم إضافة الظل هنا --- ✅
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          textDirection: TextDirection.rtl,
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                textAlign: TextAlign.right,
                decoration: const InputDecoration(
                  hintText: '...اكتب رسالتك',
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 10,
                  ),
                ),
                onSubmitted: (_) => _handleSend(),
                textInputAction: TextInputAction.send,
                maxLines: 5,
                minLines: 1,
              ),
            ),
            IconButton(
              icon: SvgPicture.asset(
                'assets/icons/Insert_Image.svg',
                width: 24,
                height: 24,
                colorFilter: const ColorFilter.mode(
                  AppColors.darkGreyText,
                  BlendMode.srcIn,
                ),
              ),
              onPressed: () {
                /* TODO: Implement Camera Action */
              },
            ),
            IconButton(
              icon: SvgPicture.asset(
                'assets/icons/Insert_File.svg',
                width: 24,
                height: 24,
                colorFilter: const ColorFilter.mode(
                  AppColors.darkGreyText,
                  BlendMode.srcIn,
                ),
              ),
              onPressed: () {
                /* TODO: Implement Attach Action */
              },
            ),

            InkWell(
              onTap: _handleSend,
              borderRadius: BorderRadius.circular(25),
              child: SvgPicture.asset(
                'assets/icons/Send_message.svg',
                width: 45,
                height: 45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
