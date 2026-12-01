import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app.dart';
import '../main/bloc/main_bloc.dart';
import '../main/bloc/main_event.dart';
import 'bloc/inbox_bloc.dart';
import 'bloc/inbox_event.dart';
import 'bloc/inbox_state.dart';

@RoutePage()
class InboxPage extends StatefulWidget {
  const InboxPage({super.key});

  @override
  State<InboxPage> createState() => _InboxPageState();
}

class _InboxPageState extends BasePageState<InboxPage, InboxBloc> {
  @override
  void initState() {
    super.initState();
    bloc.add(const InboxInitiated());
  }

  void _notifyMainUnread(BuildContext context) {
    try {
      context.read<MainBloc>().add(const MainUnreadRefreshRequested());
    } catch (_) {
      // Standalone widget tests may mount InboxPage without MainBloc.
    }
  }

  Future<void> _openConversation(Conversation conv) async {
    await navigator.push(
      AppRouteInfo.chat(
        conversationId: conv.id,
        peerUserId: conv.peer.id,
        peerDisplayName: conv.peer.displayName,
        peerAvatarUrl: conv.peer.avatarUrl,
      ),
    );
    if (!mounted) {
      return;
    }
    bloc.add(const InboxRefreshed());
    _notifyMainUnread(context);
  }

  Future<void> _showNewChatSheet(BuildContext context, InboxState state) {
    final peerIdController = TextEditingController();

    return showKeoBottomSheet<void>(
      context: context,
      title: 'Tin nhắn mới',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.friends.isEmpty) ...[
            const AppEmptyState(
              icon: KeoIconType.users,
              title: 'Chưa có bạn bè',
              description: 'Nhập mã người dùng để bắt đầu cuộc trò chuyện riêng tư.',
            ),
            SizedBox(height: Dimens.d12.responsive()),
            AppTextField(
              controller: peerIdController,
              hintText: 'Nhập mã người nhận...',
            ),
            SizedBox(height: Dimens.d12.responsive()),
            AppButton(
              label: 'Mở cuộc trò chuyện',
              variant: AppButtonVariant.primary,
              isExpanded: true,
              onPressed: () {
                final id = peerIdController.text.trim();
                if (id.isEmpty) {
                  return;
                }
                Navigator.of(context, rootNavigator: true).pop();
                bloc.add(
                  InboxDirectChatOpened(
                    peerUserId: id,
                    peerDisplayName: id,
                  ),
                );
              },
            ),
          ] else ...[
            for (final friend in state.friends)
              AppListRow(
                title: friend.displayName,
                subtitle: friend.email.isEmpty ? 'Bạn bè' : friend.email,
                leading: AppAvatar(
                  name: friend.displayName,
                  imageUrl: friend.avatarUrl,
                  size: AppAvatarSize.medium,
                ),
                showChevron: true,
                onTap: () {
                  Navigator.of(context, rootNavigator: true).pop();
                  bloc.add(
                    InboxDirectChatOpened(
                      peerUserId: friend.accountId,
                      peerDisplayName: friend.displayName,
                      peerAvatarUrl: friend.avatarUrl,
                    ),
                  );
                },
              ),
          ],
        ],
      ),
    );
  }

  @override
  Widget buildPage(BuildContext context) {
    final colors = AppColors.of(context);

    return BlocBuilder<InboxBloc, InboxState>(
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        return CommonScaffold(
          backgroundColor: colors.backgroundColor,
          appBar: const MainTabAppBar(title: 'Tin nhắn'),
          body: SafeArea(
            top: false,
            bottom: false,
            child: Stack(
              children: [
                _buildBody(context, colors, state),
                Positioned(
                  right: Dimens.d20.responsive(),
                  bottom: FloatingBottomNav.fabBottomOffset(context),
                  child: Material(
                    color: colors.primaryColor,
                    shape: const CircleBorder(),
                    elevation: 6,
                    shadowColor: colors.shadowColor,
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => _showNewChatSheet(context, state),
                      child: SizedBox(
                        width: Dimens.d56.responsive(),
                        height: Dimens.d56.responsive(),
                        child: Center(
                          child: KeoIcon(
                            KeoIconType.edit,
                            size: Dimens.d22.responsive(),
                            color: colors.onPrimaryColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppColors colors,
    InboxState state,
  ) {
    if (state.isLoading && state.conversations.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.errorMessage.isNotEmpty && state.conversations.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(Dimens.d24.responsive()),
          child: AppEmptyState(
            icon: KeoIconType.chat,
            title: 'Không tải được tin nhắn',
            description: state.errorMessage,
            action: AppButton(
              label: 'Thử lại',
              variant: AppButtonVariant.primary,
              onPressed: () => bloc.add(const InboxRefreshed()),
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        bloc.add(const InboxRefreshed());
        _notifyMainUnread(context);
      },
      child: state.conversations.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.only(
                bottom: FloatingBottomNav.scrollBottomPadding(
                  context,
                  extra: Dimens.d76.responsive(),
                ),
              ),
              children: [
                AppEmptyState(
                  icon: KeoIconType.chat,
                  title: 'Trò chuyện cùng bạn bè',
                  description: 'Các cuộc trò chuyện riêng tư của bạn sẽ xuất hiện tại đây.',
                  action: AppButton(
                    label: 'Tin nhắn mới',
                    variant: AppButtonVariant.primary,
                    leadingIcon: KeoIconType.edit,
                    onPressed: () => _showNewChatSheet(context, state),
                  ),
                ),
              ],
            )
          : ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                Dimens.d16.responsive(),
                Dimens.d8.responsive(),
                Dimens.d16.responsive(),
                FloatingBottomNav.scrollBottomPadding(
                  context,
                  extra: Dimens.d76.responsive(),
                ),
              ),
              itemCount: state.conversations.length,
              separatorBuilder: (_, _) => Divider(
                height: Dimens.d1.responsive(),
                color: colors.lineColor,
              ),
              itemBuilder: (context, index) {
                final conv = state.conversations[index];
                final hasUnread = conv.unreadCount > 0;
                final timeLabel = _formatRelativeTime(conv.lastMessageAt ?? conv.updatedAt);

                return InkWell(
                  onTap: () => _openConversation(conv),
                  borderRadius: BorderRadius.circular(Dimens.d16.responsive()),
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: Dimens.d8.responsive(),
                      vertical: Dimens.d12.responsive(),
                    ),
                    child: Row(
                      children: [
                        AppAvatar(
                          name: conv.peer.displayName,
                          imageUrl: conv.peer.avatarUrl,
                          size: AppAvatarSize.chatList,
                          hasUnreadRing: hasUnread,
                        ),
                        SizedBox(width: Dimens.d12.responsive()),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      conv.peer.displayName.isEmpty
                                          ? 'Người dùng'
                                          : conv.peer.displayName,
                                      style: hasUnread
                                          ? AppTextStyles.bodyStrong(
                                              color: colors.primaryTextColor,
                                            )
                                          : AppTextStyles.subStrong(
                                              color: colors.primaryTextColor,
                                            ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (timeLabel.isNotEmpty) ...[
                                    SizedBox(width: Dimens.d8.responsive()),
                                    Text(
                                      timeLabel,
                                      style: AppTextStyles.micro(
                                        color: hasUnread
                                            ? colors.primaryColor
                                            : colors.tertiaryTextColor,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              SizedBox(height: Dimens.d4.responsive()),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      conv.lastMessage != null && conv.lastMessage!.isNotEmpty
                                          ? conv.lastMessage!
                                          : 'Bắt đầu cuộc trò chuyện',
                                      style: hasUnread
                                          ? AppTextStyles.subStrong(
                                              color: colors.primaryTextColor,
                                            )
                                          : AppTextStyles.sub(
                                              color: colors.secondaryTextColor,
                                            ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (hasUnread) ...[
                                    SizedBox(width: Dimens.d8.responsive()),
                                    AppBadge(
                                      count: conv.unreadCount,
                                      useAlertColor: true,
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  String _formatRelativeTime(DateTime? dt) {
    if (dt == null) {
      return '';
    }
    final diff = DateTime.now().difference(dt.toLocal());
    if (diff.inMinutes < 1) {
      return 'Vừa xong';
    }
    if (diff.inHours < 1) {
      return '${diff.inMinutes}p';
    }
    if (diff.inDays < 1) {
      return '${diff.inHours}g';
    }

    return '${diff.inDays}ng';
  }
}
