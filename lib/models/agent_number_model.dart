class AgentNumerModel {
  final String? leadType;
  final String? source;
  final int? propertyId;
  final int? projectId;
  final int? agentId;
  final String? agentName;
  final int? userId;
  final String? name;
  final String? email;
  final String? phone;
  final String? message;
  final String? status;
  final DateTime? updatedAt;
  final DateTime? createdAt;
  final int? id;

  AgentNumerModel({
    this.leadType,
    this.source,
    this.propertyId,
    this.projectId,
    this.agentId,
    this.agentName,
    this.userId,
    this.name,
    this.email,
    this.phone,
    this.message,
    this.status,
    this.updatedAt,
    this.createdAt,
    this.id,
  });

  factory AgentNumerModel.fromJson(Map<String, dynamic> json) {
    return AgentNumerModel(
      leadType: json['lead_type'],
      source: json['source'],
      propertyId: json['property_id'],
      projectId: json['project_id'],
      agentId: json['agent_id'],
      agentName: json['agent_name'],
      userId: json['user_id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      message: json['message'],
      status: json['status'],
      updatedAt: DateTime.tryParse(json['updated_at'] ?? ''),
      createdAt: DateTime.tryParse(json['created_at'] ?? ''),
      id: json['id'],
    );
  }
}
