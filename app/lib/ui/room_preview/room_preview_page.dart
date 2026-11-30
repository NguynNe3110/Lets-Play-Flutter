import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../app.dart';
import 'bloc/room_preview_bloc.dart';
import 'bloc/room_preview_event.dart';
import 'bloc/room_preview_state.dart';

@RoutePage()
class RoomPreviewPage extends StatefulWidget {
  const RoomPreviewPage({
    this.initialInviteCode,
    super.key,
  });

  final String? initialInviteCode;

  @override
  State<RoomPreviewPage> createState() {
    return _RoomPreviewPageState();
  }
}

class _RoomPreviewPageState extends BasePageState<RoomPreviewPage, RoomPreviewBloc> {
  late final TextEditingController _inviteController;
  late final TextEditingController _displayNameController;

  @override
  void initState() {
    super.initState();
    _inviteController = TextEditingController(text: widget.initialInviteCode ?? '');
    _displayNameController = TextEditingController(text: RoomPreviewState.defaultDisplayName);
    bloc.add(RoomPreviewInitiated(initialInviteCode: widget.initialInviteCode));
  }

  @override
  void dispose() {
    _inviteController.dispose();
    _displayNameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (bloc.state.isSubmitting || bloc.state.isJoining) {
      return;
    }

    FocusScope.of(context).unfocus();

    bloc.add(const RoomPreviewButtonPressed());
  }

  @override
  Widget buildPageListeners({required Widget child}) {
    return BlocListener<RoomPreviewBloc, RoomPreviewState>(
      listenWhen: (previous, current) => previous.displayName != current.displayName,
      listener: (context, state) {
        if (_displayNameController.text != state.displayName) {
          _displayNameController.text = state.displayName;
        }
      },
      child: child,
    );
  }

  @override
  Widget buildPage(BuildContext context) {
    return CommonScaffold(
      hideKeyboardWhenTouchOutside: true,
      appBar: CommonAppBar(
        text: 'Xem trước phòng',
        leadingIcon: navigator.canPopSelfOrChildren ? LeadingIcon.back : LeadingIcon.none,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(Dimens.d20.responsive()),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: Dimens.d480.responsive()),
              child: BlocBuilder<RoomPreviewBloc, RoomPreviewState>(
                buildWhen: (previous, current) =>
                    previous.isSubmitting != current.isSubmitting ||
                    previous.isJoining != current.isJoining ||
                    previous.inviteCode != current.inviteCode ||
                    previous.displayName != current.displayName ||
                    previous.onPageError != current.onPageError ||
                    previous.roomPreview != current.roomPreview,
                builder: (context, state) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const AppSectionHeader(
                        title: 'Bạn có mã mời?',
                        subtitle: 'Nhập mã để xem thông tin phòng trước khi tham gia.',
                        isPageTitle: true,
                      ),
                      SizedBox(height: Dimens.d20.responsive()),
                      AppTextField(
                        title: 'Mã mời',
                        hintText: 'Nhập mã mời của phòng',
                        controller: _inviteController,
                        prefixKeoIcon: KeoIconType.link,
                        readOnly: state.isSubmitting || state.isJoining,
                        autocorrect: false,
                        enableSuggestions: false,
                        textInputAction: TextInputAction.done,
                        onChanged: (value) {
                          bloc.add(
                            RoomInviteCodeChanged(inviteCode: value),
                          );
                        },
                        onSubmitted: (_) => _submit(),
                      ),
                      SizedBox(height: Dimens.d16.responsive()),
                      AppButton(
                        label: state.isSubmitting ? 'Đang tìm phòng…' : 'Xem trước phòng',
                        variant: AppButtonVariant.primary,
                        isExpanded: true,
                        isLoading: state.isSubmitting,
                        onPressed:
                            state.isSubmitting || state.isJoining || state.inviteCode.trim().isEmpty
                                ? null
                                : _submit,
                      ),
                      if (state.onPageError.isNotEmpty) ...[
                        SizedBox(height: Dimens.d16.responsive()),
                        Semantics(
                          liveRegion: true,
                          child: AppCallout(
                            message: state.onPageError,
                            tone: AppCalloutTone.warningPeach,
                            icon: KeoIconType.info,
                          ),
                        ),
                      ],
                      if (state.roomPreview != null) ...[
                        SizedBox(height: Dimens.d24.responsive()),
                        _RoomPreviewDetails(
                          room: state.roomPreview!,
                          displayNameController: _displayNameController,
                          isJoining: state.isJoining,
                          canJoin: state.displayName.trim().isNotEmpty,
                          onDisplayNameChanged: (value) {
                            bloc.add(RoomJoinDisplayNameChanged(displayName: value));
                          },
                          onJoinPressed: () {
                            FocusScope.of(context).unfocus();
                            bloc.add(const RoomJoinButtonPressed());
                          },
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RoomPreviewDetails extends StatelessWidget {
  const _RoomPreviewDetails({
    required this.room,
    required this.displayNameController,
    required this.isJoining,
    required this.canJoin,
    required this.onDisplayNameChanged,
    required this.onJoinPressed,
  });

  final RoomPreview room;
  final TextEditingController displayNameController;
  final bool isJoining;
  final bool canJoin;
  final ValueChanged<String> onDisplayNameChanged;
  final VoidCallback onJoinPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      liveRegion: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AppSectionHeader(title: 'Thông tin phòng'),
          SizedBox(height: Dimens.d12.responsive()),
          RoomCard.fromRoomPreview(preview: room),
          SizedBox(height: Dimens.d16.responsive()),
          AppTextField(
            title: 'Tên hiển thị của bạn',
            hintText: 'Ví dụ: Minh Anh',
            controller: displayNameController,
            readOnly: isJoining,
            onChanged: onDisplayNameChanged,
          ),
          SizedBox(height: Dimens.d14.responsive()),
          AppButton(
            label: isJoining ? 'Đang tham gia…' : 'Tham gia kèo',
            leadingIcon: KeoIconType.users,
            variant: AppButtonVariant.primary,
            isExpanded: true,
            isLoading: isJoining,
            onPressed: isJoining || !canJoin ? null : onJoinPressed,
          ),
        ],
      ),
    );
  }
}
