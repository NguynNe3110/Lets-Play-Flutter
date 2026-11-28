import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../source/api/mapper/letplay/api_expense_data_mapper.dart';
import '../source/api/mapper/letplay/api_my_expenses_data_mapper.dart';
import '../source/api/mapper/letplay/api_room_expenses_data_mapper.dart';
import 'room_repository_context.dart';

@LazySingleton(as: RoomExpenseRepository)
class RoomExpenseRepositoryImpl implements RoomExpenseRepository {
  const RoomExpenseRepositoryImpl(
    this._context,
    this._roomExpensesDataMapper,
    this._myExpensesDataMapper,
    this._expenseDataMapper,
  );

  final RoomRepositoryContext _context;
  final ApiRoomExpensesDataMapper _roomExpensesDataMapper;
  final ApiMyExpensesDataMapper _myExpensesDataMapper;
  final ApiExpenseDataMapper _expenseDataMapper;

  @override
  Future<RoomExpenses> getRoomExpenses({
    required String roomId,
  }) async {
    final data = await _context.service.getRoomExpenses(
      roomId: roomId,
      accessToken: await _context.roomToken(roomId),
    );
    return _roomExpensesDataMapper.mapToEntity(data);
  }

  @override
  Future<MyExpenses> getMyExpenses({
    required String roomId,
  }) async {
    final data = await _context.service.getMyExpenses(
      roomId: roomId,
      accessToken: await _context.roomToken(roomId),
    );
    return _myExpensesDataMapper.mapToEntity(data);
  }

  @override
  Future<Expense> createExpense({
    required String roomId,
    required String title,
    required int totalAmount,
    required List<ExpenseAllocation> payers,
    required List<ExpenseAllocation> shares,
    String? note,
  }) async {
    final data = await _context.service.createExpense(
      roomId: roomId,
      title: title,
      totalAmount: totalAmount,
      payers: payers.map(_allocation).toList(),
      shares: shares.map(_allocation).toList(),
      note: note,
      accessToken: await _context.roomToken(roomId),
    );
    _context.requireId(data.id);
    return _expenseDataMapper.mapToEntity(data);
  }

  @override
  Future<Expense> updateExpense({
    required String roomId,
    required String expenseId,
    required String title,
    required int totalAmount,
    required List<ExpenseAllocation> payers,
    required List<ExpenseAllocation> shares,
    String? note,
  }) async {
    final data = await _context.service.updateExpense(
      roomId: roomId,
      expenseId: expenseId,
      title: title,
      totalAmount: totalAmount,
      payers: payers.map(_allocation).toList(),
      shares: shares.map(_allocation).toList(),
      note: note,
      accessToken: await _context.roomToken(roomId),
    );
    _context.requireId(data.id);
    return _expenseDataMapper.mapToEntity(data);
  }

  @override
  Future<void> deleteExpense({
    required String roomId,
    required String expenseId,
  }) async {
    await _context.service.deleteExpense(
      roomId: roomId,
      expenseId: expenseId,
      accessToken: await _context.roomToken(roomId),
    );
  }

  @override
  Future<RoomExpenses> createSettlement({
    required String roomId,
    required String fromMembershipId,
    required String toMembershipId,
    required int amount,
  }) async {
    final data = await _context.service.createSettlement(
      roomId: roomId,
      fromMembershipId: fromMembershipId,
      toMembershipId: toMembershipId,
      amount: amount,
      accessToken: await _context.roomToken(roomId),
    );
    return _roomExpensesDataMapper.mapToEntity(data);
  }

  @override
  Future<RoomExpenses> updateSettlementStatus({
    required String roomId,
    required String settlementId,
    required SettlementStatus status,
  }) async {
    if (status == SettlementStatus.unknown) {
      throw ArgumentError.value(status, 'status', 'Cannot submit unknown status');
    }
    final data = await _context.service.updateSettlementStatus(
      roomId: roomId,
      settlementId: settlementId,
      status: status.serverValue,
      accessToken: await _context.roomToken(roomId),
    );
    return _roomExpensesDataMapper.mapToEntity(data);
  }

  Map<String, dynamic> _allocation(ExpenseAllocation value) => {
    'membershipId': value.membershipId,
    'amount': value.amount,
  };
}
