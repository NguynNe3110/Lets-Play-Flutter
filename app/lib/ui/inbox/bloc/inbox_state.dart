import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../app.dart';

part 'inbox_state.freezed.dart';

@freezed
abstract class InboxState extends BaseBlocState with _$InboxState {
  const InboxState._();

  const factory InboxState({
    @Default(false) bool isLoading,
    @Default(<Conversation>[]) List<Conversation> conversations,
    @Default(<Friend>[]) List<Friend> friends,
    @Default('') String errorMessage,
  }) = _InboxState;
}
