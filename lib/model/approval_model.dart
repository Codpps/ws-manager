class ApprovalResponse {
  final bool success;
  final String message;
  final ApprovalData? data;

  ApprovalResponse({
    required this.success,
    required this.message,
    this.data,
  });

  factory ApprovalResponse.fromJson(Map<String, dynamic> json) {
    return ApprovalResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? ApprovalData.fromJson(json['data']) : null,
    );
  }
}

class ApprovalData {
  final int total;
  final List<ApprovalItem> items;

  ApprovalData({
    required this.total,
    required this.items,
  });

  factory ApprovalData.fromJson(Map<String, dynamic> json) {
    return ApprovalData(
      total: json['total'] ?? 0,
      items: (json['items'] as List)
          .map((item) => ApprovalItem.fromJson(item))
          .toList(),
    );
  }
}

class ApprovalItem {
  final String category;
  final String label;
  final String id;
  final String no;
  final DateTime createdAt;
  final String status;

  ApprovalItem({
    required this.category,
    required this.label,
    required this.id,
    required this.no,
    required this.createdAt,
    required this.status,
  });

  factory ApprovalItem.fromJson(Map<String, dynamic> json) {
    return ApprovalItem(
      category: json['category'] ?? '',
      label: json['label'] ?? '',
      id: json['id'] ?? '',
      no: json['no'] ?? '',
      createdAt: DateTime.parse(json['createdAt']),
      status: json['status'] ?? '',
    );
  }
}
