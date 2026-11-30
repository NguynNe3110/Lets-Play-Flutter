import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../app.dart';

part 'inbox_event.freezed.dart';

abstract class InboxEvent extends BaseBlocEvent {
  const InboxEvent();
}

@freezed
abstract class InboxInitiated extends InboxEvent with _$InboxInitiated {
  const InboxInitiated._();

  const factory InboxInitiated() = _InboxInitiated;
}

@freezed
abstract class InboxRefreshed extends InboxEvent with _$InboxRefreshed {
  const InboxRefreshed._();

  const factory InboxRefreshed() = _InboxRefreshed;
}

@freezed
abstract class InboxDirectChatOpened extends InboxEvent with _$InboxDirectChatOpened {
  const InboxDirectChatOpened._();

  const factory InboxDirectChatOpened({
    required String peerUserId,
    required String peerDisplayName,
    String? peerAvatarUrl,
  }) = _InboxDirectChatOpened;
}
