import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../../app.dart';

@RoutePage()
class RoomsPage extends StatelessWidget {
  const RoomsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      appBar: CommonAppBar(
        text: 'Kèo của mình',
        leadingIcon: LeadingIcon.none,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: AppEmptyState(
            icon: KeoIconType.rooms,
            title: 'Bạn có lời mời?',
            description: 'Nhập mã mời để xem thông tin kèo.',
            action: AppButton(
              label: 'Nhập mã mời',
              leadingIcon: KeoIconType.link,
              variant: AppButtonVariant.primary,
              onPressed: () {
                context.router.root.push(
                  const RoomPreviewRoute(),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}