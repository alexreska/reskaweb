import 'package:mobile/features/sponsors/domain/entities/sponsor_entity.dart';

class SponsorModel extends SponsorEntity {
  const SponsorModel({
    required super.id,
    required super.date,
    required super.dateGmt,
    required super.guid,
    required super.modified,
    required super.modifiedGmt,
    required super.slug,
    required super.status,
    required super.type,
    required super.link,
    required super.title,
    required super.content,
    required super.featuredMedia,
    required super.template,
    required super.customFields,
  });

  factory SponsorModel.fromJson(Map<String, dynamic> json) {
    return SponsorModel(
      id: json['id'] as int,
      date: DateTime.parse(json['date'] as String),
      dateGmt: DateTime.parse(json['date_gmt'] as String),
      guid: RenderedTypeModel.fromJson(json['guid'] as Map<String, dynamic>),
      modified: DateTime.parse(json['modified'] as String),
      modifiedGmt: DateTime.parse(json['modified_gmt'] as String),
      slug: json['slug'] as String,
      status: json['status'] as String,
      type: json['type'] as String,
      link: json['link'] as String,
      title: RenderedTypeModel.fromJson(json['title'] as Map<String, dynamic>),
      content: RenderedProtectedTypeModel.fromJson(
        json['content'] as Map<String, dynamic>,
      ),
      featuredMedia: json['featured_media'],
      template: json['template'] as String,
      customFields: SponsorCustomFieldsModel.fromJson(
        json['acf'] as Map<String, dynamic>,
      ),
    );
  }
}

class RenderedTypeModel extends RenderedTypeEntity {
  const RenderedTypeModel({
    required super.rendered,
  });

  factory RenderedTypeModel.fromJson(Map<String, dynamic> json) {
    return RenderedTypeModel(
      rendered: json['rendered'] as String,
    );
  }
}

class RenderedProtectedTypeModel extends RenderedProtectedTypeEntity {
  const RenderedProtectedTypeModel({
    required super.rendered,
    required super.protected,
  });

  factory RenderedProtectedTypeModel.fromJson(Map<String, dynamic> json) {
    return RenderedProtectedTypeModel(
      rendered: json['rendered'] as String,
      protected: json['protected'] as bool,
    );
  }
}

class SponsorCustomFieldsModel extends SponsorCustomFieldsEntity {
  const SponsorCustomFieldsModel({
    required super.website,
    required super.address,
    required super.phone,
    required super.latitude,
    required super.longitude,
  });

  factory SponsorCustomFieldsModel.fromJson(Map<String, dynamic> json) {
    return SponsorCustomFieldsModel(
      website: json['website'] ?? '',
      address: json['address'] ?? '',
      phone: json['phone'] ?? '',
      latitude: (json['latitude'] ?? 0).toDouble(),
      longitude: (json['longitude'] ?? 0).toDouble(),
    );
  }
}
