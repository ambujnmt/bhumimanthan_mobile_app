class AgentNumberModel {
  LeadModel? lead;
  AgentNumberDetailsModel? agent;

  AgentNumberModel({this.lead, this.agent});

  factory AgentNumberModel.fromJson(Map<String, dynamic> json) {
    return AgentNumberModel(
      lead: json['lead'] != null ? LeadModel.fromJson(json['lead']) : null,
      agent: json['agent'] != null
          ? AgentNumberDetailsModel.fromJson(json['agent'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {'lead': lead?.toJson(), 'agent': agent?.toJson()};
  }
}

class LeadModel {
  String? leadType;
  String? source;
  int? propertyId;
  int? projectId;
  int? agentId;
  String? agentName;
  int? userId;
  String? name;
  String? email;
  String? phone;
  String? message;
  String? status;
  DateTime? updatedAt;
  DateTime? createdAt;
  int? id;

  LeadModel({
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

  factory LeadModel.fromJson(Map<String, dynamic> json) {
    return LeadModel(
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

  Map<String, dynamic> toJson() {
    return {
      'lead_type': leadType,
      'source': source,
      'property_id': propertyId,
      'project_id': projectId,
      'agent_id': agentId,
      'agent_name': agentName,
      'user_id': userId,
      'name': name,
      'email': email,
      'phone': phone,
      'message': message,
      'status': status,
      'updated_at': updatedAt?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'id': id,
    };
  }
}

class AgentNumberDetailsModel {
  String? name;
  String? type;
  String? role;
  String? phone;
  String? experience;
  bool? verified;
  String? contactOf;

  AgentNumberDetailsModel({
    this.name,
    this.type,
    this.role,
    this.phone,
    this.experience,
    this.verified,
    this.contactOf,
  });

  factory AgentNumberDetailsModel.fromJson(Map<String, dynamic> json) {
    return AgentNumberDetailsModel(
      name: json['name'],
      type: json['type'],
      role: json['role'],
      phone: json['phone'],
      experience: json['experience'],
      verified: json['verified'],
      contactOf: json['contact_of'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type,
      'role': role,
      'phone': phone,
      'experience': experience,
      'verified': verified,
      'contact_of': contactOf,
    };
  }
}
