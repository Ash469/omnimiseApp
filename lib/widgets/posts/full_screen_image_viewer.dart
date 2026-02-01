import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../models/post_model.dart';

// Full Screen Image Viewer
class FullScreenImageViewer extends StatelessWidget {
  final String imageUrl;
  const FullScreenImageViewer({Key? key, required this.imageUrl})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
              child: InteractiveViewer(
                  child: CachedNetworkImage(
            imageUrl: imageUrl,
            fit: BoxFit.contain,
            placeholder: (_, __) =>
                const Center(child: CircularProgressIndicator()),
          ))),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: IconButton(
                  icon: const Icon(Icons.close, color: Colors.white, size: 30),
                  onPressed: () => Navigator.pop(context)),
            ),
          ),
        ],
      ),
    );
  }
}



class FullScreenPostViewer extends StatelessWidget {
  final PostModel post;

  const FullScreenPostViewer({super.key, required this.post});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // 🔹 Image / Media
          PageView.builder(
            itemCount: post.media.isNotEmpty ? post.media.length : 1,
            itemBuilder: (_, index) {
              final imageUrl = post.media.isNotEmpty
                  ? post.media[index]
                  : post.imageUrl;

              return InteractiveViewer(
                child: Center(
                  child: CachedNetworkImage(
                    imageUrl: imageUrl!,
                    fit: BoxFit.contain,
                  ),
                ),
              );
            },
          ),

          // 🔹 Top close button
          Positioned(
            top: 40,
            right: 16,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 28),
              onPressed: () => Navigator.pop(context),
            ),
          ),

          // 🔹 Caption (BOTTOM)
          if (post.content.isNotEmpty)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 30),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.85),
                    ],
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    child: Text(
                      post.content,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}


//
// class FullScreenPostViewer extends StatelessWidget {
//   final PostModel post;
//
//   const FullScreenPostViewer({super.key, required this.post});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: Stack(
//         children: [
//           PageView.builder(
//             itemCount: post.media.isNotEmpty ? post.media.length : 1,
//             itemBuilder: (_, index) {
//               final imageUrl = post.media.isNotEmpty
//                   ? post.media[index]
//                   : post.imageUrl;
//
//               return InteractiveViewer(
//                 child: Center(
//                   child: CachedNetworkImage(
//                     imageUrl: imageUrl!,
//                     fit: BoxFit.contain,
//                   ),
//                 ),
//               );
//             },
//           ),
//
//           Positioned(
//             top: 40,
//             right: 16,
//             child: IconButton(
//               icon: const Icon(Icons.close, color: Colors.white, size: 28),
//               onPressed: () => Navigator.pop(context),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }