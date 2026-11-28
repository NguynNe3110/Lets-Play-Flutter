/// An SSE envelope. Its payload is decoded into a typed DTO by the event mapper.
class ApiRoomEventEnvelope {
  const ApiRoomEventEnvelope({
    required this.type,
    required this.payload,
  });

  final String type;
  final Map<String, dynamic> payload;
}
