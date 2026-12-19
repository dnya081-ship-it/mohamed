/// Incoming / assignable task payload shaped for a Laravel REST response.
///
/// Example envelope:
/// `{ "status": true, "data": { "id": 1, "title": "...", ... } }`
class TaskModel {
  const TaskModel({
    required this.id,
    required this.title,
    required this.description,
    required this.assignedBy,
    required this.priority,
    required this.dueDate,
    required this.status,
    this.senderAvatar,
    this.assignedByTitle,
    this.rejectionReason,
    this.branchTag,
    this.estimateLabel,
    this.kpiPoints,
    this.verified = true,
  });

  final int id;
  final String title;
  final String description;
  final String assignedBy;
  final String? senderAvatar;
  final String? assignedByTitle;
  final String priority;
  final DateTime dueDate;
  final String status;
  final String? rejectionReason;
  final String? branchTag;
  final String? estimateLabel;
  final int? kpiPoints;
  final bool verified;

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    final rawDue = json['due_date'] ?? json['dueDate'];
    return TaskModel(
      id: _asInt(json['id']),
      title: (json['title'] as String?)?.trim() ?? '',
      description: (json['description'] as String?)?.trim() ?? '',
      assignedBy: (json['assigned_by'] as String?)?.trim() ??
          (json['assignedBy'] as String?)?.trim() ??
          '',
      senderAvatar: (json['sender_avatar'] as String?) ??
          (json['senderAvatar'] as String?),
      assignedByTitle: (json['assigned_by_title'] as String?) ??
          (json['assignedByTitle'] as String?),
      priority: (json['priority'] as String?)?.trim().toLowerCase() ?? 'medium',
      dueDate: rawDue is String
          ? DateTime.tryParse(rawDue) ?? DateTime.now()
          : (rawDue is DateTime ? rawDue : DateTime.now()),
      status: (json['status'] as String?)?.trim() ?? 'pending',
      rejectionReason: (json['rejection_reason'] as String?) ??
          (json['rejectionReason'] as String?),
      branchTag: (json['branch_tag'] as String?) ?? (json['branchTag'] as String?),
      estimateLabel: (json['estimate_label'] as String?) ??
          (json['estimateLabel'] as String?),
      kpiPoints: json['kpi_points'] is num
          ? (json['kpi_points'] as num).toInt()
          : (json['kpiPoints'] is num ? (json['kpiPoints'] as num).toInt() : null),
      verified: json['verified'] is bool ? json['verified'] as bool : true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'assigned_by': assignedBy,
        'sender_avatar': senderAvatar,
        'assigned_by_title': assignedByTitle,
        'priority': priority,
        'due_date': dueDate.toIso8601String(),
        'status': status,
        'rejection_reason': rejectionReason,
        'branch_tag': branchTag,
        'estimate_label': estimateLabel,
        'kpi_points': kpiPoints,
        'verified': verified,
      };

  TaskModel copyWith({
    String? status,
    String? rejectionReason,
  }) {
    return TaskModel(
      id: id,
      title: title,
      description: description,
      assignedBy: assignedBy,
      senderAvatar: senderAvatar,
      assignedByTitle: assignedByTitle,
      priority: priority,
      dueDate: dueDate,
      status: status ?? this.status,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      branchTag: branchTag,
      estimateLabel: estimateLabel,
      kpiPoints: kpiPoints,
      verified: verified,
    );
  }

  static int _asInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse('$value') ?? 0;
  }
}
