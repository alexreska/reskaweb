import 'package:equatable/equatable.dart';

class WpUserResponseEntity extends Equatable {
  final int id;
  final String username;
  final String name;
  final String firstName;
  final String lastName;
  final String email;
  final String url;
  final String description;
  final String link;
  final String locale;
  final String nickname;
  final String slug;
  final List<String> roles;
  final DateTime registeredDate;
  final Map<String, bool> capabilities;
  final Map<String, bool> extraCapabilities;
  final Map<String, dynamic> meta;
  final List<dynamic> acf;
  final Map<String, dynamic> links;
  final String avatar;

  const WpUserResponseEntity({
    required this.id,
    required this.username,
    required this.name,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.url,
    required this.description,
    required this.link,
    required this.locale,
    required this.nickname,
    required this.slug,
    required this.roles,
    required this.registeredDate,
    required this.capabilities,
    required this.extraCapabilities,
    required this.meta,
    required this.acf,
    required this.links,
    required this.avatar,
  });

  @override
  List<Object?> get props => [
    id,
    username,
    name,
    firstName,
    lastName,
    email,
    url,
    description,
    link,
    locale,
    nickname,
    slug,
    roles,
    registeredDate,
    capabilities,
    extraCapabilities,
    meta,
    acf,
    links,
    avatar,
  ];
}
