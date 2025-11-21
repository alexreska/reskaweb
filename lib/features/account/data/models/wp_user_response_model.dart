import 'package:mobile/features/account/domain/entities/wp_user_response_entity.dart';

class WpUserResponseModel extends WpUserResponseEntity {
  const WpUserResponseModel({
    required super.id,
    required super.username,
    required super.name,
    required super.firstName,
    required super.lastName,
    required super.email,
    required super.url,
    required super.description,
    required super.link,
    required super.locale,
    required super.nickname,
    required super.slug,
    required super.roles,
    required super.registeredDate,
    required super.capabilities,
    required super.extraCapabilities,
    required super.meta,
    required super.acf,
    required super.links,
    required super.avatar,
  });

  factory WpUserResponseModel.fromJson(Map<String, dynamic> json) {
    return WpUserResponseModel(
      id: json['id'],
      username: json['username'],
      name: json['name'],
      firstName: json['first_name'],
      lastName: json['last_name'],
      email: json['email'],
      url: json['url'],
      description: json['description'],
      link: json['link'],
      locale: json['locale'],
      nickname: json['nickname'],
      slug: json['slug'],
      roles: List<String>.from(json['roles']),
      registeredDate: DateTime.parse(json['registered_date']),
      capabilities: Map<String, bool>.from(json['capabilities']),
      extraCapabilities: Map<String, bool>.from(json['extra_capabilities']),
      meta: Map<String, dynamic>.from(json['meta']),
      acf: List<dynamic>.from(json['acf']),
      links: Map<String, dynamic>.from(json['_links']),
      avatar: json['avatar'] ?? '', // <<<<<<<<<<<<<<<<<<<<<<
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'name': name,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'url': url,
      'description': description,
      'link': link,
      'locale': locale,
      'nickname': nickname,
      'slug': slug,
      'roles': roles,
      'registered_date': registeredDate.toIso8601String(),
      'capabilities': capabilities,
      'extra_capabilities': extraCapabilities,
      'meta': meta,
      'acf': acf,
      '_links': links,
      'avatar': avatar, // <<<<<<<<<<<<<<<<<<<<<<
    };
  }
}
