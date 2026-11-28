import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../../../base/base_data_mapper.dart';
import '../../model/letplay/api_room_expenses_data.dart';
import 'room_data_mapping.dart';

@Injectable()
class ApiExpenseAuditEntryDataMapper extends BaseDataMapper<ApiExpenseAuditEntryData, ExpenseAuditEntry> {
  @override
  ExpenseAuditEntry mapToEntity(ApiExpenseAuditEntryData? data) {
    return ExpenseAuditEntry(
      id: data?.id ?? ExpenseAuditEntry.defaultId,
      expenseId: data?.expenseId ?? ExpenseAuditEntry.defaultExpenseId,
      actor: data?.actor ?? ExpenseAuditEntry.defaultActor,
      action: data?.action ?? ExpenseAuditEntry.defaultAction,
      description: data?.description ?? ExpenseAuditEntry.defaultDescription,
      createdAt: parseRoomInstant(data?.createdAt) ?? ExpenseAuditEntry.defaultCreatedAt,
    );
  }
}
