import 'package:flutter/material.dart';
import 'package:muhjaaa/utils/app_colors.dart';

class CustomChatInputBar extends StatefulWidget {
  final Function(String) onSend;
  final String hintText;

  const CustomChatInputBar({
    super.key,
    required this.onSend,
    this.hintText = 'اكتب رسالتك هنا',
  });

  @override
  State<CustomChatInputBar> createState() => _CustomChatInputBarState();
}

class _CustomChatInputBarState extends State<CustomChatInputBar> {
  final _controller = TextEditingController();

  void _handleSend() {
    if (_controller.text.trim().isNotEmpty) {
      widget.onSend(_controller.text.trim());
      _controller.clear();
      FocusScope.of(context).unfocus();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      // ✨ --- MODIFICATION: Increased horizontal padding to decrease width --- ✨
      padding: EdgeInsets.fromLTRB(
        45, // Increased from 16
        15,
        45, // Increased from 16
        15 + MediaQuery.of(context).padding.bottom,
      ),
      child: Material(
        // ✨ --- MODIFICATION: Added Material widget for elevation --- ✨
        elevation: 6.0, // Adjust this value for more or less shadow
        shadowColor: Colors.black.withOpacity(0.4),
        borderRadius: BorderRadius.circular(16.0),
        child: Container(
          decoration: BoxDecoration(
            color: AppColors.searchBarBg,
            borderRadius: BorderRadius.circular(16.0),
          ),
          child: Row(
            children: [
              const SizedBox(width: 8),
              // Send Button
              InkWell(
                onTap: _handleSend,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: AppColors.primaryRed,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 20,
                    textDirection: TextDirection.ltr,
                  ),
                ),
              ),
              const SizedBox(width: 4),

              // Attachment Icons
              IconButton(
                icon: const Icon(
                  Icons.attach_file,
                  color: AppColors.darkGreyText70,
                ),
                onPressed: () {
                  /* TODO: Implement file attachment logic */
                },
              ),
              IconButton(
                icon: const Icon(
                  Icons.camera_alt_outlined,
                  color: AppColors.darkGreyText70,
                ),
                onPressed: () {
                  /* TODO: Implement camera logic */
                },
              ),

              // Text Field
              Expanded(
                child: TextField(
                  controller: _controller,
                  textAlign: TextAlign.right,
                  minLines: 1,
                  maxLines: 5,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _handleSend(),
                  decoration: InputDecoration(
                    hintText: widget.hintText,
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}
