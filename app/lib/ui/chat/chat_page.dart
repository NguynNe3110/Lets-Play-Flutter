import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app.dart';
import 'bloc/chat_bloc.dart';
import 'bloc/chat_event.dart';
import 'bloc/chat_state.dart';

@RoutePage()
class ChatPage extends StatefulWidget {
  const ChatPage({
    this.conversationId,
    this.peerUserId,
    this.peerDisplayName = '',
    this.peerAvatarUrl,
    this.referencePlacement,
    super.key,
  });

  final String? conversationId;
  final String? peerUserId;
  final String peerDisplayName;
  final String? peerAvatarUrl;
  final PhotoPlacement? referencePlacement;

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends BasePageState<ChatPage, ChatBloc> {
  final TextEditingController _composerController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    bloc.add(
      ChatInitiated(
        conversationId: widget.conversationId,
        peerUserId: widget.peerUserId,
        peerDisplayName: widget.peerDisplayName,
        peerAvatarUrl: widget.peerAvatarUrl,
        referencePlacement: widget.referencePlacement,
      ),
    );
  }

  @override
  void dispose() {
    _composerController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendCurrentMessage() {
    final text = _composerController.text;
    bloc.add(ChatMessageSent(text: text));
    _composerController.clear();
  }

  Future<void> _showActionsSheet(BuildContext context, ChatState state) {
    return showKeoBottomSheet<void>(
      context: context,
      title: state.peerDisplayName.isEmpty ? 'Tùy chọn' : state.peerDisplayName,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.peerUserId != null &&
              state.peerUserId!.isNotEmpty &&
              !state.isPeerFriend) ...[
            AppButton(
              label: 'Kết bạn',
              variant: AppButtonVariant.soft,
              leadingIcon: KeoIconType.users,
              isExpanded: true,
              onPressed: () {
                Navigator.of(context, rootNavigator: true).pop();
                bloc.add(const ChatFriendRequestSent());
              },
            ),
            SizedBox(height: Dimens.d8.responsive()),
          ],
          if (state.peerUserId != null && state.peerUserId!.isNotEmpty) ...[
            AppButton(
              label: state.isPeerBlocked ? 'Bỏ chặn người dùng' : 'Chặn người dùng',
              variant: state.isPeerBlocked
                  ? AppButtonVariant.outline
                  : AppButtonVariant.danger,
              leadingIcon: KeoIconType.lock,
              isExpanded: true,
              onPressed: () {
                Navigator.of(context, rootNavigator: true).pop();
                bloc.add(const ChatPeerBlockToggled());
              },
            ),
            SizedBox(height: Dimens.d8.responsive()),
          ],
          AppButton(
            label: 'Làm mới tin nhắn',
            variant: AppButtonVariant.outline,
            leadingIcon: KeoIconType.refresh,
            isExpanded: true,
            onPressed: () {
              Navigator.of(context, rootNavigator: true).pop();
              bloc.add(const ChatRefreshed());
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget buildPageListeners({required Widget child}) {
    return MultiBlocListener(
      listeners: [
        BlocListener<ChatBloc, ChatState>(
          listenWhen: (previous, current) =>
              previous.toastMessage != current.toastMessage && current.toastMessage.isNotEmpty,
          listener: (context, state) {
            KeoToast.show(context, state.toastMessage);
          },
        ),
        BlocListener<ChatBloc, ChatState>(
          listenWhen: (previous, current) =>
              previous.errorMessage != current.errorMessage && current.errorMessage.isNotEmpty,
          listener: (context, state) {
            KeoToast.show(context, state.errorMessage);
          },
        ),
      ],
      child: child,
    );
  }

  @override
  Widget buildPage(BuildContext context) {
    final colors = AppColors.of(context);

    return BlocBuilder<ChatBloc, ChatState>(
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        return CommonScaffold(
          backgroundColor: colors.backgroundColor,
          body: Column(
            children: [
              _buildHeader(context, colors, state),
              Expanded(
                child: _buildMessageList(context, colors, state),
              ),
              if (state.pendingReference != null)
                _buildPendingReferenceBar(colors, state.pendingReference!),
              _buildComposerBar(colors, state),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader(
    BuildContext context,
    AppColors colors,
    ChatState state,
  ) {
    final peerName = state.peerDisplayName.isEmpty ? 'Trò chuyện' : state.peerDisplayName;

    return SafeArea(
      bottom: false,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          Dimens.d12.responsive(),
          Dimens.d8.responsive(),
          Dimens.d12.responsive(),
          Dimens.d10.responsive(),
        ),
        decoration: BoxDecoration(
          color: colors.backgroundColor,
          border: Border(
            bottom: BorderSide(
              color: colors.lineColor,
              width: Dimens.d1.responsive(),
            ),
          ),
        ),
        child: Row(
          children: [
            AppIconButton(
              icon: KeoIconType.back,
              variant: AppIconButtonVariant.surface,
              size: Dimens.d40.responsive(),
              tooltip: 'Quay lại',
              onPressed: () => navigator.pop(),
            ),
            SizedBox(width: Dimens.d10.responsive()),
            AppAvatar(
              name: peerName,
              imageUrl: state.peerAvatarUrl,
              size: AppAvatarSize.medium,
            ),
            SizedBox(width: Dimens.d10.responsive()),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    peerName,
                    style: AppTextStyles.subStrong(color: colors.primaryTextColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    'Chỉ hai bạn đọc được · chủ phòng không xem',
                    style: AppTextStyles.micro(color: colors.tertiaryTextColor),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            AppIconButton(
              icon: KeoIconType.more,
              variant: AppIconButtonVariant.ghost,
              size: Dimens.d40.responsive(),
              tooltip: 'Tùy chọn',
              onPressed: () => _showActionsSheet(context, state),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageList(
    BuildContext context,
    AppColors colors,
    ChatState state,
  ) {
    if (state.isLoading && state.messages.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.messages.isEmpty) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(Dimens.d24.responsive()),
          child: const AppEmptyState(
            icon: KeoIconType.chat,
            title: 'Chưa có tin nhắn nào',
            description: 'Hãy gửi lời chào hoặc trả lời khoảnh khắc của bạn bè.',
          ),
        ),
      );
    }

    return ListView.builder(
      controller: _scrollController,
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.d16.responsive(),
        vertical: Dimens.d14.responsive(),
      ),
      itemCount: state.messages.length,
      itemBuilder: (context, index) {
        final msg = state.messages[index];
        final isMine = bloc.isMine(msg);
        final isRecalled = msg.state == MessageState.recalled;
        final refPlacement = msg.referencePlacementId != null
            ? state.placementMap[msg.referencePlacementId!]
            : null;

        return Padding(
          padding: EdgeInsets.only(bottom: Dimens.d10.responsive()),
          child: Align(
            alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: Dimens.d280.responsive(),
              ),
              child: Column(
                crossAxisAlignment:
                    isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: Dimens.d14.responsive(),
                      vertical: Dimens.d10.responsive(),
                    ),
                    decoration: BoxDecoration(
                      color: isRecalled
                          ? colors.surfaceWhite
                          : (isMine ? colors.primaryColor : colors.surfaceWhite),
                      borderRadius: BorderRadius.circular(Dimens.d18.responsive()),
                      border: isMine && !isRecalled
                          ? null
                          : Border.all(
                              color: colors.lineColor,
                              width: Dimens.d1.responsive(),
                            ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (!isRecalled &&
                            msg.referencePlacementId != null &&
                            msg.referencePlacementId!.isNotEmpty) ...[
                          _buildReferenceCard(
                            colors: colors,
                            isMine: isMine,
                            placement: refPlacement,
                          ),
                          SizedBox(height: Dimens.d8.responsive()),
                        ],
                        Text(
                          isRecalled ? 'Tin nhắn đã được thu hồi' : msg.text,
                          style: isRecalled
                              ? AppTextStyles.tiny(color: colors.tertiaryTextColor).copyWith(
                                  fontStyle: FontStyle.italic,
                                )
                              : AppTextStyles.body(
                                  color: isMine
                                      ? colors.onPrimaryColor
                                      : colors.primaryTextColor,
                                ),
                        ),
                      ],
                    ),
                  ),
                  if (isMine && msg.state == MessageState.sent && msg.id.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(top: Dimens.d4.responsive()),
                      child: GestureDetector(
                        onTap: () => bloc.add(ChatMessageRecalled(messageId: msg.id)),
                        child: Text(
                          'Thu hồi',
                          style: AppTextStyles.micro(color: colors.tertiaryTextColor),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildReferenceCard({
    required AppColors colors,
    required bool isMine,
    required PhotoPlacement? placement,
  }) {
    if (placement == null) {
      return AppPill(
        label: 'Ảnh đính kèm · không còn hiển thị',
        tone: isMine ? AppPillTone.darkOverlay : AppPillTone.neutral,
        leadingIcon: KeoIconType.gallery,
      );
    }

    return Container(
      padding: EdgeInsets.all(Dimens.d6.responsive()),
      decoration: BoxDecoration(
        color: isMine
            ? colors.onPrimaryColor.withValues(alpha: 0.16)
            : colors.paleGreenColor,
        borderRadius: BorderRadius.circular(Dimens.d12.responsive()),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(Dimens.d8.responsive()),
            child: SizedBox(
              width: Dimens.d44.responsive(),
              height: Dimens.d44.responsive(),
              child: Image.network(
                placement.thumbnailUrl ?? placement.url,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Center(
                  child: KeoIcon(
                    KeoIconType.gallery,
                    size: Dimens.d18.responsive(),
                    color: isMine ? colors.onPrimaryColor : colors.primaryDarkColor,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: Dimens.d8.responsive()),
          Flexible(
            child: Text(
              placement.caption != null && placement.caption!.isNotEmpty
                  ? placement.caption!
                  : 'Ảnh của ${placement.author.displayName}',
              style: AppTextStyles.tinyStrong(
                color: isMine ? colors.onPrimaryColor : colors.primaryTextColor,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingReferenceBar(
    AppColors colors,
    PhotoPlacement ref,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: Dimens.d16.responsive(),
        vertical: Dimens.d8.responsive(),
      ),
      decoration: BoxDecoration(
        color: colors.paleGreenColor,
        border: Border(
          top: BorderSide(
            color: colors.lineColor,
            width: Dimens.d1.responsive(),
          ),
        ),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(Dimens.d8.responsive()),
            child: SizedBox(
              width: Dimens.d36.responsive(),
              height: Dimens.d36.responsive(),
              child: Image.network(
                ref.thumbnailUrl ?? ref.url,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Center(
                  child: KeoIcon(
                    KeoIconType.gallery,
                    size: Dimens.d16.responsive(),
                    color: colors.primaryDarkColor,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: Dimens.d10.responsive()),
          Expanded(
            child: Text(
              'Đang trả lời ảnh của ${ref.author.displayName}',
              style: AppTextStyles.tinyStrong(color: colors.primaryDarkColor),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          AppIconButton(
            icon: KeoIconType.close,
            variant: AppIconButtonVariant.ghost,
            size: Dimens.d32.responsive(),
            tooltip: 'Bỏ đính kèm',
            onPressed: () => bloc.add(const ChatReferenceCleared()),
          ),
        ],
      ),
    );
  }

  Widget _buildComposerBar(
    AppColors colors,
    ChatState state,
  ) {
    return SafeArea(
      top: false,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          Dimens.d16.responsive(),
          Dimens.d8.responsive(),
          Dimens.d16.responsive(),
          Dimens.d12.responsive(),
        ),
        decoration: BoxDecoration(
          color: colors.backgroundColor,
          border: Border(
            top: BorderSide(
              color: colors.lineColor,
              width: Dimens.d1.responsive(),
            ),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: Dimens.d16.responsive(),
                  vertical: Dimens.d4.responsive(),
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceWhite,
                  borderRadius: BorderRadius.circular(Dimens.d24.responsive()),
                  border: Border.all(
                    color: colors.inputBorderColor,
                    width: Dimens.d1.responsive(),
                  ),
                ),
                child: TextField(
                  controller: _composerController,
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendCurrentMessage(),
                  style: AppTextStyles.body(color: colors.primaryTextColor),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Nhắn tin riêng tư...',
                    hintStyle: AppTextStyles.sub(color: colors.secondaryTextColor),
                  ),
                ),
              ),
            ),
            SizedBox(width: Dimens.d10.responsive()),
            Material(
              color: state.isSending ? colors.tertiaryTextColor : colors.primaryColor,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: state.isSending ? null : _sendCurrentMessage,
                child: SizedBox(
                  width: Dimens.d48.responsive(),
                  height: Dimens.d48.responsive(),
                  child: Center(
                    child: state.isSending
                        ? SizedBox(
                            width: Dimens.d18.responsive(),
                            height: Dimens.d18.responsive(),
                            child: CircularProgressIndicator(
                              strokeWidth: Dimens.d2.responsive(),
                              color: colors.onPrimaryColor,
                            ),
                          )
                        : KeoIcon(
                            KeoIconType.send,
                            size: Dimens.d18.responsive(),
                            color: colors.onPrimaryColor,
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
