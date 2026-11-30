import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

import '../../app.dart';

@RoutePage()
class TimelinePage extends StatelessWidget {
  const TimelinePage({super.key});

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      appBar: CommonAppBar(
        text: 'Thời gian',
        leadingIcon: LeadingIcon.none,
      ),
      body: const SafeArea(
        child: SingleChildScrollView(
          child: AppEmptyState(
            icon: KeoIconType.clock,
            title: 'Những khoảnh khắc đã lưu',
            description: 'Xem lại ảnh và kỷ niệm theo thời gian.',
          ),
        ),
      ),
    );
  }
}