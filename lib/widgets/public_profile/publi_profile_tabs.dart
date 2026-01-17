
import 'package:flutter/material.dart';


class PublicProfileTabs extends StatelessWidget {
  final TabController controller;
  const PublicProfileTabs({required this.controller});

  @override
  Widget build(BuildContext context) {
    return TabBar(
      controller: controller,
      tabs: const [
        Tab(icon: Icon(Icons.grid_view), text: 'POSTS'),
        Tab(icon: Icon(Icons.work), text: 'EXPERIENCE'),
        Tab(icon: Icon(Icons.code), text: 'PROJECTS'),
        Tab(icon: Icon(Icons.school), text: 'EDUCATION'),
      ],
    );
  }
}
