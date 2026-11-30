import 'package:app/app.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

Widget _wrapWithApp(Widget child) {
  return ScreenUtilInit(
    designSize: const Size(
      DeviceConstants.designDeviceWidth,
      DeviceConstants.designDeviceHeight,
    ),
    builder: (context, _) {
      return MaterialApp(
        theme: lightTheme,
        home: Builder(
          builder: (innerContext) {
            AppDimen.of(innerContext);
            AppColors.of(innerContext);

            return Scaffold(body: SingleChildScrollView(child: child));
          },
        ),
      );
    },
  );
}

Future<void> _pumpWrapped(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(_wrapWithApp(child));
  await tester.pump();
}

void main() {
  group('Core Primitives', () {
    testWidgets('KeoIcon renders all icon types including link and settings', (tester) async {
      await tester.pumpWidget(
        _wrapWithApp(
          Wrap(
            children: KeoIconType.values
                .map((type) => KeoIcon(type))
                .toList(growable: false),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(KeoIcon), findsNWidgets(KeoIconType.values.length));
    });

    testWidgets('AppButton renders variants, loading state, and handles taps', (tester) async {
      var tapped = false;

      await _pumpWrapped(
        tester,
        Column(
          children: [
            AppButton(
              label: 'Chụp ảnh',
              variant: AppButtonVariant.primary,
              leadingIcon: KeoIconType.camera,
              onPressed: () => tapped = true,
            ),
            const AppButton(
              label: 'Đang tải',
              variant: AppButtonVariant.soft,
              isLoading: true,
            ),
            const AppButton(
              label: 'Xóa',
              variant: AppButtonVariant.danger,
              size: AppButtonSize.small,
            ),
          ],
        ),
      );

      expect(find.text('Chụp ảnh'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(find.text('Chụp ảnh'));
      expect(tapped, isTrue);
    });

    testWidgets('AppIconButton renders badge and handles tap', (tester) async {
      var tapped = false;

      await _pumpWrapped(
        tester,
        AppIconButton(
          icon: KeoIconType.bell,
          tooltip: 'Thông báo',
          badgeCount: 3,
          variant: AppIconButtonVariant.pale,
          onPressed: () => tapped = true,
        ),
      );

      expect(find.text('3'), findsOneWidget);
      await tester.tap(find.byType(AppIconButton));
      expect(tapped, isTrue);
    });

    testWidgets('AppPill and AppBadge render correctly', (tester) async {
      await _pumpWrapped(
        tester,
        const Row(
          children: [
            AppPill(
              label: 'Đang lên kèo',
              tone: AppPillTone.green,
              showDot: true,
            ),
            AppBadge(count: 120, useAlertColor: true),
          ],
        ),
      );

      expect(find.text('Đang lên kèo'), findsOneWidget);
      expect(find.text('99+'), findsOneWidget);
    });

    testWidgets('AppAvatar and AppAvatarStack render initials and overflow count', (tester) async {
      await _pumpWrapped(
        tester,
        const Column(
          children: [
            AppAvatar(name: 'An', hasUnreadRing: true),
            AppAvatarStack(
              maxVisible: 2,
              items: [
                AppAvatarItem(id: '1', name: 'An'),
                AppAvatarItem(id: '2', name: 'Bình'),
                AppAvatarItem(id: '3', name: 'Cường'),
                AppAvatarItem(id: '4', name: 'Dung'),
              ],
            ),
          ],
        ),
      );

      expect(find.text('A'), findsNWidgets(2));
      expect(find.text('B'), findsOneWidget);
      expect(find.text('+2'), findsOneWidget);
    });
  });

  group('Surfaces & Inputs', () {
    testWidgets('AppCard, AppCallout, AppEmptyState, AppSectionHeader, AppListRow, AppStatCard render',
        (tester) async {
      await _pumpWrapped(
        tester,
        const Column(
          children: [
            AppSectionHeader(
              title: 'Kèo của mình',
              subtitle: 'Một chiếc hẹn, nhiều kỷ niệm.',
              isPageTitle: true,
            ),
            AppCallout(
              title: 'Lưu ý',
              message: 'Album đang mở đóng góp.',
              tone: AppCalloutTone.infoGreen,
              icon: KeoIconType.gallery,
            ),
            AppStatCard(
              label: 'Cả nhóm đã chi',
              value: '350.000đ',
              caption: '2 khoản đã xác nhận',
              isAccent: true,
            ),
            AppCard(
              child: AppListRow(
                title: 'Cà phê sáng',
                subtitle: 'An đã ứng · 3 người',
                amountText: '+120.000đ',
                isAmountPositive: true,
                showChevron: true,
              ),
            ),
            AppEmptyState(
              title: 'Chưa có ảnh',
              description: 'Chụp tấm đầu tiên để mở album.',
            ),
          ],
        ),
      );

      expect(find.text('Kèo của mình'), findsOneWidget);
      expect(find.text('Album đang mở đóng góp.'), findsOneWidget);
      expect(find.text('350.000đ'), findsOneWidget);
      expect(find.text('+120.000đ'), findsOneWidget);
      expect(find.text('Chưa có ảnh'), findsOneWidget);
    });

    testWidgets('AppTextField, AppChoiceTile, AppSegmentedControl, AppFilterChips work',
        (tester) async {
      var textValue = '';
      var choiceSelected = false;
      var segmentValue = 'a';
      var filterValue = 'ACTIVE';

      await _pumpWrapped(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            return Column(
              children: [
                AppTextField(
                  title: 'Mã mời',
                  hintText: 'Nhập mã mời',
                  errorText: 'Mã không hợp lệ',
                  onChanged: (v) => textValue = v,
                ),
                AppChoiceTile(
                  title: 'Đăng ẩn danh',
                  subtitle: 'Không hiện tên trong lưu ý',
                  selected: choiceSelected,
                  onChanged: (v) => setState(() => choiceSelected = v),
                ),
                AppSegmentedControl<String>(
                  items: const [
                    AppSegmentItem(value: 'a', label: 'Trục X'),
                    AppSegmentItem(value: 'b', label: 'Trục Y'),
                  ],
                  selectedValue: segmentValue,
                  onChanged: (v) => setState(() => segmentValue = v),
                ),
                AppFilterChips<String>(
                  items: const [
                    AppFilterChipItem(value: 'ACTIVE', label: 'Hiện tại'),
                    AppFilterChipItem(value: 'ENDED', label: 'Đã kết thúc'),
                  ],
                  selectedValue: filterValue,
                  onSelected: (v) => setState(() => filterValue = v),
                ),
              ],
            );
          },
        ),
      );

      await tester.enterText(find.byType(TextField), 'DALAT123');
      expect(textValue, 'DALAT123');
      expect(find.text('Mã không hợp lệ'), findsOneWidget);

      await tester.tap(find.text('Đăng ẩn danh'));
      await tester.pump();
      expect(choiceSelected, isTrue);

      await tester.tap(find.text('Trục Y'));
      await tester.pump();
      expect(segmentValue, 'b');

      await tester.tap(find.text('Đã kết thúc'));
      await tester.pump();
      expect(filterValue, 'ENDED');
    });
  });

  group('Shell & Overlays', () {
    testWidgets('KeoAppHeader, KeoFriendsPill, KeoBottomNavBar, and showKeoBottomSheet work',
        (tester) async {
      var navIndex = 0;

      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(
            DeviceConstants.designDeviceWidth,
            DeviceConstants.designDeviceHeight,
          ),
          builder: (context, _) {
            return MaterialApp(
              theme: lightTheme,
              home: Builder(
                builder: (innerContext) {
                  AppDimen.of(innerContext);
                  AppColors.of(innerContext);

                  return StatefulBuilder(
                    builder: (sbContext, setState) {
                      return CommonScaffold(
                        showOfflineBanner: true,
                        appBar: KeoAppHeader(
                          centerWidget: KeoFriendsPill(
                            label: '4 bạn bè',
                            onPressed: () {
                              showKeoBottomSheet<void>(
                                context: sbContext,
                                title: 'Bạn bè',
                                child: const Text('Danh sách bạn bè'),
                              );
                            },
                          ),
                          profileName: 'An',
                          showLeadingNotificationDot: true,
                        ),
                        body: const Center(child: Text('Nội dung')),
                        bottomNavigationBar: KeoBottomNavBar(
                          currentIndex: navIndex,
                          onTap: (i) => setState(() => navIndex = i),
                          items: const [
                            KeoNavItemData(label: 'Home', icon: KeoIconType.home),
                            KeoNavItemData(label: 'Kèo', icon: KeoIconType.rooms),
                            KeoNavItemData(
                              label: 'Tin nhắn',
                              icon: KeoIconType.chat,
                              badgeCount: 2,
                            ),
                            KeoNavItemData(label: 'Thời gian', icon: KeoIconType.clock),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            );
          },
        ),
      );

      await tester.pump();
      expect(find.text('Đang offline · thay đổi chưa được gửi'), findsOneWidget);
      expect(find.text('4 bạn bè'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);

      await tester.tap(find.text('Tin nhắn'));
      await tester.pump();
      expect(navIndex, 2);

      await tester.tap(find.text('4 bạn bè'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Danh sách bạn bè'), findsOneWidget);
    });
  });

  group('Domain Shared Cards', () {
    testWidgets('ReactionBar, HistoryReplyBar, PhotoTile, RoomCard, CommentItem render',
        (tester) async {
      PhotoReaction? selectedReaction;

      await _pumpWrapped(
        tester,
        Column(
          children: [
            ReactionBar(
              counts: const {PhotoReaction.heart: 2},
              myReaction: PhotoReaction.heart,
              onReactionTap: (r) => selectedReaction = r,
            ),
            const SizedBox(height: 8),
            const HistoryReplyBar(
              counts: {PhotoReaction.fire: 1},
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: 120,
              child: PhotoTile.fromPlacement(
                placement: const PhotoPlacement(
                  placementId: 'p1',
                  momentId: 'm1',
                  author: SocialUser(id: 'u1', displayName: 'Bình'),
                ),
                dateLabel: '12/10',
              ),
            ),
            const SizedBox(height: 8),
            RoomCard.fromRoomPreview(
              preview: const RoomPreview(
                id: 'r1',
                name: 'Đà Lạt cuối tuần',
                inviteCode: 'DL2026',
                status: RoomStatus.open,
                phase: RoomPhase.voting,
                memberCount: 5,
                region: 'Đà Lạt',
                eventDate: '2026-12-05',
              ),
            ),
            const SizedBox(height: 8),
            CommentItem.fromPhotoComment(
              comment: const PhotoComment(
                id: 'c1',
                author: SocialUser(id: 'u2', displayName: 'Linh'),
                text: 'Đẹp quá!',
                writtenByMe: true,
              ),
              timeLabel: '5 phút',
              onDelete: () {},
            ),
            const CommentComposerBar(onSend: null),
          ],
        ),
      );

      expect(find.text('Đà Lạt cuối tuần'), findsOneWidget);
      expect(find.text('Đang bình chọn'), findsOneWidget);
      expect(find.text('Mã DL2026'), findsOneWidget);
      expect(find.text('Đẹp quá!'), findsOneWidget);

      await tester.tap(find.text('🔥').first);
      expect(selectedReaction, PhotoReaction.fire);
    });
  });
}
