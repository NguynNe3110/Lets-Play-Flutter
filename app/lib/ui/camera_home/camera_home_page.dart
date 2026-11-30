import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../../app.dart';

@RoutePage()
class CameraHomePage extends StatelessWidget {
  const CameraHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      appBar: CommonAppBar(
        text: 'Home',
        leadingIcon: LeadingIcon.none,
      ),
      body: const SafeArea(
        child: SingleChildScrollView(
          child: AppEmptyState(
            icon: KeoIconType.camera,
            title: 'Khoảnh khắc của bạn',
            description: 'Lưu lại những khoảnh khắc cùng bạn bè.',
          ),
        ),
      ),
    );
  }
}