import 'package:flutter/material.dart';

import '../../app.dart';

/// Illustrative UI examples, never actual room or account data.
class OnboardingPreview extends StatelessWidget {
  const OnboardingPreview({required this.index, super.key});
  final int index;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 360,
          child: switch (index) {
          0 => Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: colors.primaryColor, borderRadius: BorderRadius.circular(24)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [KeoIcon(KeoIconType.users, color: colors.onPrimaryColor, size: 22), const SizedBox(width: 10), Text('Một chiếc kèo mẫu', style: AppTextStyles.tiny(color: colors.onPrimaryColor))]),
                const SizedBox(height: 24),
                Text('Tối nay,\nđi đâu?', style: AppTextStyles.h1(color: colors.onPrimaryColor)),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(color: colors.paperColor, borderRadius: BorderRadius.circular(14)),
                  child: Row(children: [Text('KEO123', style: AppTextStyles.h3(color: colors.primaryColor)), const Spacer(), KeoIcon(KeoIconType.link, color: colors.primaryColor, size: 20)]),
                ),
              ],
            ),
          ),
          1 => Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: colors.paleGreenColor, borderRadius: BorderRadius.circular(24)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Cả nhóm cùng chọn', style: AppTextStyles.h3(color: colors.primaryTextColor)),
                const SizedBox(height: 22),
                Row(children: [
                  for (final time in ['18:30', '19:00', '19:30']) ...[
                    if (time != '18:30') const SizedBox(width: 8),
                    Expanded(child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      decoration: BoxDecoration(color: time == '19:00' ? colors.primaryColor : colors.paperColor, borderRadius: BorderRadius.circular(14)),
                      child: Text(time, textAlign: TextAlign.center, style: AppTextStyles.subStrong(color: time == '19:00' ? colors.onPrimaryColor : colors.primaryTextColor)),
                    )),
                  ],
                ]),
                const SizedBox(height: 22),
                Row(children: [KeoIcon(KeoIconType.check, color: colors.primaryColor, size: 20), const SizedBox(width: 10), Expanded(child: Text('Một giờ hẹn, cả hội có mặt.', style: AppTextStyles.sub(color: colors.primaryTextColor)))]),
                const SizedBox(height: 14),
                Row(children: [KeoIcon(KeoIconType.wallet, color: colors.primaryColor, size: 20), const SizedBox(width: 10), Expanded(child: Text('Chia tiền rõ ràng, vui trọn vẹn.', style: AppTextStyles.sub(color: colors.primaryTextColor)))]),
              ],
            ),
          ),
          _ => Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: colors.peachColor, borderRadius: BorderRadius.circular(24)),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(children: [Text('Album tháng này', style: AppTextStyles.h3(color: colors.primaryTextColor)), const Spacer(), KeoIcon(KeoIconType.gallery, color: colors.primaryTextColor, size: 22)]),
                const SizedBox(height: 16),
                for (var row = 0; row < 3; row++)
                  Row(children: List.generate(7, (column) {
                    final day = row * 7 + column + 1;
                    final highlighted = [5, 12, 20].contains(day);
                    return Expanded(child: AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        margin: const EdgeInsets.all(2),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: highlighted ? colors.primaryColor : colors.paperColor, borderRadius: BorderRadius.circular(8)),
                        child: highlighted ? KeoIcon(KeoIconType.camera, size: 16, color: colors.onPrimaryColor) : Text('$day', style: AppTextStyles.tiny(color: colors.primaryTextColor)),
                      ),
                    ));
                  })),
                const SizedBox(height: 14),
                Text('Những ngày có nhau, luôn ở đây.', style: AppTextStyles.sub(color: colors.primaryTextColor)),
              ],
            ),
          ),
          },
        ),
      ),
    );
  }
}
