import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_room_expenses_data.freezed.dart';
part 'api_room_expenses_data.g.dart';

@freezed
abstract class ApiRoomExpensesData with _$ApiRoomExpensesData {
  const ApiRoomExpensesData._();

  const factory ApiRoomExpensesData({
    @JsonKey(name: 'expenses') List<ApiExpenseData>? expenses,
    @JsonKey(name: 'audit') List<ApiExpenseAuditEntryData>? audit,
    @JsonKey(name: 'balances') ApiExpenseBalancesData? balances,
  }) = _ApiRoomExpensesData;

  factory ApiRoomExpensesData.fromJson(Map<String, dynamic> json) =>
      _$ApiRoomExpensesDataFromJson(json);
}

@freezed
abstract class ApiMyExpensesData with _$ApiMyExpensesData {
  const ApiMyExpensesData._();

  const factory ApiMyExpensesData({
    @JsonKey(name: 'expenses') List<ApiExpenseData>? expenses,
    @JsonKey(name: 'myBalance') ApiMemberBalanceData? myBalance,
    @JsonKey(name: 'settlements') List<ApiSettlementData>? settlements,
  }) = _ApiMyExpensesData;

  factory ApiMyExpensesData.fromJson(Map<String, dynamic> json) =>
      _$ApiMyExpensesDataFromJson(json);
}

@freezed
abstract class ApiExpenseData with _$ApiExpenseData {
  const ApiExpenseData._();

  const factory ApiExpenseData({
    @JsonKey(name: 'id') String? id,
    @JsonKey(name: 'title') String? title,
    @JsonKey(name: 'totalAmount') int? totalAmount,
    @JsonKey(name: 'note') String? note,
    @JsonKey(name: 'createdAt') String? createdAt,
    @JsonKey(name: 'updatedAt') String? updatedAt,
    @JsonKey(name: 'payers') List<ApiExpenseAllocationData>? payers,
    @JsonKey(name: 'shares') List<ApiExpenseAllocationData>? shares,
  }) = _ApiExpenseData;

  factory ApiExpenseData.fromJson(Map<String, dynamic> json) =>
      _$ApiExpenseDataFromJson(json);
}

@freezed
abstract class ApiExpenseAllocationData with _$ApiExpenseAllocationData {
  const ApiExpenseAllocationData._();

  const factory ApiExpenseAllocationData({
    @JsonKey(name: 'membershipId') String? membershipId,
    @JsonKey(name: 'displayName') String? displayName,
    @JsonKey(name: 'amount') int? amount,
  }) = _ApiExpenseAllocationData;

  factory ApiExpenseAllocationData.fromJson(Map<String, dynamic> json) =>
      _$ApiExpenseAllocationDataFromJson(json);
}

@freezed
abstract class ApiExpenseAuditEntryData with _$ApiExpenseAuditEntryData {
  const ApiExpenseAuditEntryData._();

  const factory ApiExpenseAuditEntryData({
    @JsonKey(name: 'id') String? id,
    @JsonKey(name: 'expenseId') String? expenseId,
    @JsonKey(name: 'actor') String? actor,
    @JsonKey(name: 'action') String? action,
    @JsonKey(name: 'description') String? description,
    @JsonKey(name: 'createdAt') String? createdAt,
  }) = _ApiExpenseAuditEntryData;

  factory ApiExpenseAuditEntryData.fromJson(Map<String, dynamic> json) =>
      _$ApiExpenseAuditEntryDataFromJson(json);
}

@freezed
abstract class ApiExpenseBalancesData with _$ApiExpenseBalancesData {
  const ApiExpenseBalancesData._();

  const factory ApiExpenseBalancesData({
    @JsonKey(name: 'members') List<ApiMemberBalanceData>? members,
    @JsonKey(name: 'suggestedTransfers') List<ApiSuggestedTransferData>? suggestedTransfers,
    @JsonKey(name: 'settlements') List<ApiSettlementData>? settlements,
  }) = _ApiExpenseBalancesData;

  factory ApiExpenseBalancesData.fromJson(Map<String, dynamic> json) =>
      _$ApiExpenseBalancesDataFromJson(json);
}

@freezed
abstract class ApiMemberBalanceData with _$ApiMemberBalanceData {
  const ApiMemberBalanceData._();

  const factory ApiMemberBalanceData({
    @JsonKey(name: 'membershipId') String? membershipId,
    @JsonKey(name: 'displayName') String? displayName,
    @JsonKey(name: 'netAmount') int? netAmount,
  }) = _ApiMemberBalanceData;

  factory ApiMemberBalanceData.fromJson(Map<String, dynamic> json) =>
      _$ApiMemberBalanceDataFromJson(json);
}

@freezed
abstract class ApiSuggestedTransferData with _$ApiSuggestedTransferData {
  const ApiSuggestedTransferData._();

  const factory ApiSuggestedTransferData({
    @JsonKey(name: 'fromMembershipId') String? fromMembershipId,
    @JsonKey(name: 'from') String? from,
    @JsonKey(name: 'toMembershipId') String? toMembershipId,
    @JsonKey(name: 'to') String? to,
    @JsonKey(name: 'amount') int? amount,
  }) = _ApiSuggestedTransferData;

  factory ApiSuggestedTransferData.fromJson(Map<String, dynamic> json) =>
      _$ApiSuggestedTransferDataFromJson(json);
}

@freezed
abstract class ApiSettlementData with _$ApiSettlementData {
  const ApiSettlementData._();

  const factory ApiSettlementData({
    @JsonKey(name: 'id') String? id,
    @JsonKey(name: 'fromMembershipId') String? fromMembershipId,
    @JsonKey(name: 'from') String? from,
    @JsonKey(name: 'toMembershipId') String? toMembershipId,
    @JsonKey(name: 'to') String? to,
    @JsonKey(name: 'amount') int? amount,
    @JsonKey(name: 'status') String? status,
  }) = _ApiSettlementData;

  factory ApiSettlementData.fromJson(Map<String, dynamic> json) =>
      _$ApiSettlementDataFromJson(json);
}
