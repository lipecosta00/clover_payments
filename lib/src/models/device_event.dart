enum DeviceEventType { connected, disconnected, ready, error }

class DeviceEvent {
  const DeviceEvent({
    required this.type,
    this.message,
  });

  final DeviceEventType type;
  final String? message;

  factory DeviceEvent.fromMap(Map<String, dynamic> map) {
    return DeviceEvent(
      type: DeviceEventType.values.byName(map['type'] as String),
      message: map['message'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'type': type.name,
        'message': message,
      };

  @override
  String toString() => 'DeviceEvent(type: $type, message: $message)';
}
