// model/notification_model.dart
class NotificationModel {
  final String id;
  final String judul;
  final String deskripsi;
  final String? url;
  final int targetType;
  final String? targetValue;
  final DateTime timeInput;

  NotificationModel({
    required this.id,
    required this.judul,
    required this.deskripsi,
    this.url,
    required this.targetType,
    this.targetValue,
    required this.timeInput,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'] ?? '',
      judul: json['judul'] ?? '',
      deskripsi: json['deskripsi'] ?? '',
      url: json['url'],
      targetType: json['targetType'] ?? 0,
      targetValue: json['targetValue'],
      timeInput: DateTime.parse(json['timeInput']),
    );
  }
}