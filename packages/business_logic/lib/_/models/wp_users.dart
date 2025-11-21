class WPUser {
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

  WPUser({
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
  });

  factory WPUser.fromJson(Map<String, dynamic> json) {
    return WPUser(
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
    };
  }
}
