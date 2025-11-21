import 'package:equatable/equatable.dart';

class SponsorEntity extends Equatable {
  final int id;
  final DateTime date;
  final DateTime dateGmt;
  final RenderedTypeEntity guid;
  final DateTime modified;
  final DateTime modifiedGmt;
  final String slug;
  final String status;
  final String type;
  final String link;
  final RenderedTypeEntity title;
  final RenderedProtectedTypeEntity content;
  final int featuredMedia;
  final String template;
  final SponsorCustomFieldsEntity customFields;

  const SponsorEntity({
    required this.id,
    required this.date,
    required this.dateGmt,
    required this.guid,
    required this.modified,
    required this.modifiedGmt,
    required this.slug,
    required this.status,
    required this.type,
    required this.link,
    required this.title,
    required this.content,
    required this.featuredMedia,
    required this.template,
    required this.customFields,
  });

  @override
  List<Object?> get props => [id];
}

class RenderedTypeEntity extends Equatable {
  final String rendered;

  const RenderedTypeEntity({
    required this.rendered,
  });

  @override
  List<Object?> get props => [rendered];
}

class RenderedProtectedTypeEntity extends Equatable {
  final String rendered;
  final bool protected;

  const RenderedProtectedTypeEntity({
    required this.rendered,
    required this.protected,
  });

  @override
  List<Object?> get props => [rendered];
}

class SponsorCustomFieldsEntity extends Equatable {
  final String website;
  final String address;
  final String phone;
  final double latitude;
  final double longitude;

  const SponsorCustomFieldsEntity({
    required this.website,
    required this.address,
    required this.phone,
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [
        website,
        address,
        phone,
        latitude,
        longitude,
      ];
}
