import 'package:freezed_annotation/freezed_annotation.dart';

import 'enum/lets_play_enum.dart';

part 'room_expenses.freezed.dart';

@freezed
abstract class RoomExpenses with _$RoomExpenses {
  const factory RoomExpenses({
    @Default(RoomExpenses.defaultExpenses) List<Expense> expenses,
    @Default(RoomExpenses.defaultAudit) List<ExpenseAuditEntry> audit,
    @Default(RoomExpenses.defaultBalances) ExpenseBalances balances,
  }) = _RoomExpenses;

  static const defaultExpenses = <Expense>[];
  static const defaultAudit = <ExpenseAuditEntry>[];
  static const defaultBalances = ExpenseBalances();
}

@freezed
abstract class MyExpenses with _$MyExpenses {
  const factory MyExpenses({
    @Default(MyExpenses.defaultExpenses) List<Expense> expenses,
    @Default(MyExpenses.defaultMyBalance) MemberBalance? myBalance,
    @Default(MyExpenses.defaultSettlements) List<Settlement> settlements,
  }) = _MyExpenses;

  static const defaultExpenses = <Expense>[];
  static const MemberBalance? defaultMyBalance = null;
  static const defaultSettlements = <Settlement>[];
}

/// Expense amounts are integer VND.
@freezed
abstract class Expense with _$Expense {
  const factory Expense({
    @Default(Expense.defaultId) String id,
    @Default(Expense.defaultTitle) String title,
    @Default(Expense.defaultTotalAmount) int totalAmount,
    @Default(Expense.defaultNote) String? note,
    @Default(Expense.defaultCreatedAt) DateTime? createdAt,
    @Default(Expense.defaultUpdatedAt) DateTime? updatedAt,
    @Default(Expense.defaultPayers) List<ExpenseAllocation> payers,
    @Default(Expense.defaultShares) List<ExpenseAllocation> shares,
  }) = _Expense;

  static const defaultId = '';
  static const defaultTitle = '';
  static const defaultTotalAmount = 0;
  static const String? defaultNote = null;
  static const DateTime? defaultCreatedAt = null;
  static const DateTime? defaultUpdatedAt = null;
  static const defaultPayers = <ExpenseAllocation>[];
  static const defaultShares = <ExpenseAllocation>[];
}

@freezed
abstract class ExpenseAllocation with _$ExpenseAllocation {
  const factory ExpenseAllocation({
    @Default(ExpenseAllocation.defaultMembershipId) String membershipId,
    @Default(ExpenseAllocation.defaultDisplayName) String displayName,
    @Default(ExpenseAllocation.defaultAmount) int amount,
  }) = _ExpenseAllocation;

  static const defaultMembershipId = '';
  static const defaultDisplayName = '';
  static const defaultAmount = 0;
}

@freezed
abstract class ExpenseAuditEntry with _$ExpenseAuditEntry {
  const factory ExpenseAuditEntry({
    @Default(ExpenseAuditEntry.defaultId) String id,
    @Default(ExpenseAuditEntry.defaultExpenseId) String expenseId,
    @Default(ExpenseAuditEntry.defaultActor) String actor,
    @Default(ExpenseAuditEntry.defaultAction) String action,
    @Default(ExpenseAuditEntry.defaultDescription) String description,
    @Default(ExpenseAuditEntry.defaultCreatedAt) DateTime? createdAt,
  }) = _ExpenseAuditEntry;

  static const defaultId = '';
  static const defaultExpenseId = '';
  static const defaultActor = '';
  static const defaultAction = '';
  static const defaultDescription = '';
  static const DateTime? defaultCreatedAt = null;
}

@freezed
abstract class ExpenseBalances with _$ExpenseBalances {
  const factory ExpenseBalances({
    @Default(ExpenseBalances.defaultMembers) List<MemberBalance> members,
    @Default(ExpenseBalances.defaultSuggestedTransfers) List<SuggestedTransfer> suggestedTransfers,
    @Default(ExpenseBalances.defaultSettlements) List<Settlement> settlements,
  }) = _ExpenseBalances;

  static const defaultMembers = <MemberBalance>[];
  static const defaultSuggestedTransfers = <SuggestedTransfer>[];
  static const defaultSettlements = <Settlement>[];
}

@freezed
abstract class MemberBalance with _$MemberBalance {
  const factory MemberBalance({
    @Default(MemberBalance.defaultMembershipId) String membershipId,
    @Default(MemberBalance.defaultDisplayName) String displayName,
    @Default(MemberBalance.defaultNetAmount) int netAmount,
  }) = _MemberBalance;

  static const defaultMembershipId = '';
  static const defaultDisplayName = '';
  static const defaultNetAmount = 0;
}

@freezed
abstract class SuggestedTransfer with _$SuggestedTransfer {
  const factory SuggestedTransfer({
    @Default(SuggestedTransfer.defaultFromMembershipId) String fromMembershipId,
    @Default(SuggestedTransfer.defaultFrom) String from,
    @Default(SuggestedTransfer.defaultToMembershipId) String toMembershipId,
    @Default(SuggestedTransfer.defaultTo) String to,
    @Default(SuggestedTransfer.defaultAmount) int amount,
  }) = _SuggestedTransfer;

  static const defaultFromMembershipId = '';
  static const defaultFrom = '';
  static const defaultToMembershipId = '';
  static const defaultTo = '';
  static const defaultAmount = 0;
}

@freezed
abstract class Settlement with _$Settlement {
  const factory Settlement({
    @Default(Settlement.defaultId) String id,
    @Default(Settlement.defaultFromMembershipId) String fromMembershipId,
    @Default(Settlement.defaultFrom) String from,
    @Default(Settlement.defaultToMembershipId) String toMembershipId,
    @Default(Settlement.defaultTo) String to,
    @Default(Settlement.defaultAmount) int amount,
    @Default(Settlement.defaultStatus) SettlementStatus status,
  }) = _Settlement;

  static const defaultId = '';
  static const defaultFromMembershipId = '';
  static const defaultFrom = '';
  static const defaultToMembershipId = '';
  static const defaultTo = '';
  static const defaultAmount = 0;
  static const defaultStatus = SettlementStatus.unknown;
}
