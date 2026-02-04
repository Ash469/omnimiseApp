import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:omnimise/widgets/common/custom_app_bar.dart';
import '../utils/colors.dart';

class ChatScreen extends StatefulWidget {
  final String receiverId;

  const ChatScreen({
    super.key,
    required this.receiverId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageCtrl = TextEditingController();
  final List<String> messages = [];

  void _sendMessage() {
    if (_messageCtrl.text.trim().isEmpty) return;

    setState(() {
      messages.add(_messageCtrl.text.trim());
    });

    _messageCtrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(
      title: 'CHAT',
      showBackButton: true,
    ),
      body: Column(
        children: [
          // Messages
          Expanded(
            child: messages.isEmpty
                ? Center(
              child: Text(
                'Start chatting',
                style: GoogleFonts.inter(
                  color: AppColors.textTertiary,
                ),
              ),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                return Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      messages[index],
                      style: GoogleFonts.inter(
                          color: Colors.white, fontSize: 14),
                    ),
                  ),
                );
              },
            ),
          ),

          // Input box
          Container(
            padding: const EdgeInsets.all(12),
            color: AppColors.background,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageCtrl,
                    style: const TextStyle(color: Colors.black),
                    decoration: InputDecoration(
                      hintText: 'Type a message...',
                      hintStyle:
                      TextStyle(color: AppColors.textTertiary),
                      filled: true,
                      fillColor: AppColors.textPrimary,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                GestureDetector(
                  onTap: _sendMessage,
                  child: CircleAvatar(
                    radius: 22,
                    backgroundColor: AppColors.accent,
                    child:
                    const Icon(Icons.send_outlined, color: Colors.black, size: 20),
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
}






// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
//
// import '../utils/colors.dart';
//
// // Simple Chat Screen
// class ChatScreen extends StatelessWidget {
//   final String receiverId;
//   final String receiverName;
//
//   const ChatScreen({
//     Key? key,
//     required this.receiverId,
//     required this.receiverName,
//   }) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       appBar: AppBar(
//         backgroundColor: AppColors.cardBackground,
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
//           onPressed: () => Navigator.pop(context),
//         ),
//         title: Row(
//           children: [
//             CircleAvatar(
//               radius: 18,
//               backgroundColor: AppColors.accent.withOpacity(0.2),
//               child: Text(
//                 receiverName.isNotEmpty ? receiverName[0].toUpperCase() : '?',
//                 style: GoogleFonts.inter(
//                   fontSize: 16,
//                   fontWeight: FontWeight.w600,
//                   color: Colors.white,
//                 ),
//               ),
//             ),
//             const SizedBox(width: 12),
//             Text(
//               receiverName,
//               style: GoogleFonts.inter(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.textPrimary,
//               ),
//             ),
//           ],
//         ),
//       ),
//       body: Column(
//         children: [
//           Expanded(
//             child: Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(Icons.chat_bubble_outline,
//                       size: 64, color: AppColors.textTertiary),
//                   const SizedBox(height: 16),
//                   Text('Start a conversation',
//                       style: GoogleFonts.inter(
//                           fontSize: 16, color: AppColors.textSecondary)),
//                 ],
//               ),
//             ),
//           ),
//           Container(
//             padding: const EdgeInsets.all(16),
//             decoration:
//                 BoxDecoration(color: AppColors.cardBackground, boxShadow: [
//               BoxShadow(
//                   color: Colors.black.withOpacity(0.05),
//                   blurRadius: 10,
//                   offset: const Offset(0, -2))
//             ]),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                         horizontal: 16, vertical: 12),
//                     decoration: BoxDecoration(
//                         color: AppColors.background,
//                         borderRadius: BorderRadius.circular(30)),
//                     child: Text('Type a message...',
//                         style:
//                             GoogleFonts.inter(color: AppColors.textTertiary)),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: const BoxDecoration(
//                       color: AppColors.primary, shape: BoxShape.circle),
//                   child: const Icon(Icons.send, color: Colors.white, size: 20),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
