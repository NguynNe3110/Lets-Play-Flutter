import '../../../domain.dart';

/// Room Expense Repository.
abstract class RoomExpenseRepository {
  /// GET /api/rooms/{roomId}/expenses
  Future<RoomExpenses> getRoomExpenses({
    required String roomId,
  });

  /// GET /api/rooms/{roomId}/my-expenses
  Future<MyExpenses> getMyExpenses({
    required String roomId,
  });

  /// POST /api/rooms/{roomId}/expenses
  Future<Expense> createExpense({
    required String roomId,
    required String title,
    required int totalAmount,
    required List<ExpenseAllocation> payers,
    required List<ExpenseAllocation> shares,
    String? note,
  });

  /// PUT /api/rooms/{roomId}/expenses/{expenseId}
  Future<Expense> updateExpense({
    required String roomId,
    required String expenseId,
    required String title,
    required int totalAmount,
    required List<ExpenseAllocation> payers,
    required List<ExpenseAllocation> shares,
    String? note,
  });

  /// DELETE /api/rooms/{roomId}/expenses/{expenseId}
  Future<void> deleteExpense({
    required String roomId,
    required String expenseId,
  });

  /// POST /api/rooms/{roomId}/settlements
  Future<RoomExpenses> createSettlement({
    required String roomId,
    required String fromMembershipId,
    required String toMembershipId,
    required int amount,
  });

  /// PUT /api/rooms/{roomId}/settlements/{settlementId}
  Future<RoomExpenses> updateSettlementStatus({
    required String roomId,
    required String settlementId,
    required SettlementStatus status,
  });
}
