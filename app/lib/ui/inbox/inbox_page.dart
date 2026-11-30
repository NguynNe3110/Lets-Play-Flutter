import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../../app.dart';

@RoutePage()
class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      appBar: CommonAppBar(
        text: 'Tin nhắn',
        leadingIcon: LeadingIcon.none,
      ),
      body: const SafeArea(
        child: SingleChildScrollView(
          child: AppEmptyState(
            icon: KeoIconType.chat,
            title: 'Trò chuyện cùng bạn bè',
            description: 'Các cuộc trò chuyện của bạn sẽ xuất hiện tại đây.',
          ),
        ),
      ),
    );
  }
}