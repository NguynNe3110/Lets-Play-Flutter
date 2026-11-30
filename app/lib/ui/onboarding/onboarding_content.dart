import 'package:flutter/material.dart';

import '../../app.dart';
import '../../shared_view/brand/keo_brand.dart';
import 'onboarding_preview.dart';

class OnboardingContent extends StatefulWidget {
  const OnboardingContent({required this.onComplete, this.busy = false, this.error, super.key});
  final VoidCallback onComplete;
  final bool busy;
  final String? error;

  @override
  State<OnboardingContent> createState() => _OnboardingContentState();
}

class _OnboardingContentState extends State<OnboardingContent> {
  final _controller = PageController();
  int _index = 0;
  static const _pages = [
    (title: 'Rủ nhau đi,\nđừng chỉ hẹn.', body: 'Tạo một chiếc kèo, gửi mã mời và kéo hội bạn vào chung một chỗ.'),
    (title: 'Cùng chọn lịch.\nCùng chia vui.', body: 'Góp ý tưởng, chọn giờ hợp cả nhóm và chia tiền rõ ràng sau mỗi cuộc vui.'),
    (title: 'Kèo qua rồi,\nkỷ niệm ở lại.', body: 'Lưu ảnh vào album chung, giữ khoảnh khắc riêng và xem lại theo từng tháng.'),
  ];

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  void _goTo(int index) {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpToPage(index);
    } else {
      _controller.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    AppDimen.of(context);
    final colors = AppColors.of(context);
    return PopScope<Object?>(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _index > 0) _goTo(_index - 1);
      },
      child: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 12, 0),
                  child: Row(
                    children: [
                      const KeoBrandMark(size: 38),
                      const SizedBox(width: 10),
                      Text(AppBrand.name, style: AppTextStyles.h2(color: colors.primaryColor)),
                      const Spacer(),
                      TextButton(
                        key: const Key('skip-onboarding'),
                        onPressed: widget.busy ? null : widget.onComplete,
                        child: Text('Bỏ qua', style: AppTextStyles.sub(color: colors.secondaryTextColor)),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) => PageView.builder(
                      controller: _controller,
                      onPageChanged: (value) => setState(() => _index = value),
                      itemCount: _pages.length,
                      itemBuilder: (context, index) {
                        final page = _pages[index];
                        return SingleChildScrollView(
                          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SizedBox(
                                height: (constraints.maxHeight * 0.54).clamp(180.0, 300.0),
                                child: ExcludeSemantics(child: OnboardingPreview(index: index)),
                              ),
                              const SizedBox(height: 24),
                              Text(page.title, style: AppTextStyles.h1(color: colors.primaryTextColor)),
                              const SizedBox(height: 14),
                              Text(page.body, style: AppTextStyles.body(color: colors.secondaryTextColor)),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 12, 28, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        label: 'Trang ${_index + 1} trên ${_pages.length}',
                        child: ExcludeSemantics(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(_pages.length, (index) => AnimatedContainer(
                              duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 180),
                              width: index == _index ? 24 : 7,
                              height: 7,
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              decoration: BoxDecoration(color: index == _index ? colors.primaryColor : colors.inputBorderColor, borderRadius: BorderRadius.circular(8)),
                            )),
                          ),
                        ),
                      ),
                      if (widget.error != null) ...[
                        const SizedBox(height: 12),
                        Semantics(liveRegion: true, child: Text(widget.error!, textAlign: TextAlign.center, style: AppTextStyles.sub(color: colors.primaryTextColor))),
                      ],
                      const SizedBox(height: 24),
                      AppButton(
                        key: const Key('next-onboarding'),
                        label: _index == _pages.length - 1 ? 'Bắt đầu thôi' : 'Tiếp theo',
                        variant: AppButtonVariant.primary,
                        trailingIcon: KeoIconType.arrow,
                        isExpanded: true,
                        isLoading: widget.busy,
                        onPressed: widget.busy ? null : () {
                          if (_index == _pages.length - 1) { widget.onComplete(); } else { _goTo(_index + 1); }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
