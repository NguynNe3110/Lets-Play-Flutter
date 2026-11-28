/// Parse UTC instants without assigning a timezone to local date/time fields.
DateTime? parseRoomInstant(String? value) {
  return value == null ? null : DateTime.tryParse(value);
}
