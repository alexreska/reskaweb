import 'package:equatable/equatable.dart';

class WpMediaEntity extends Equatable {
  final int id;
  final DateTime date;
  final DateTime dateGmt;
  final Map<String, dynamic> guid;
  final DateTime modified;
  final DateTime modifiedGmt;
  final String slug;
  final String status;
  final String type;
  final String link;
  final Map<String, dynamic> title;
  final int author;
  final String commentStatus;
  final String pingStatus;
  final Map<String, dynamic> meta;
  final String template;
  final String altText;
  final String caption;
  final String description;
  final String mediaType;
  final String mimeType;
  final Map<String, dynamic> mediaDetails;
  final int? post;
  final String sourceUrl;
  // final Map<String, dynamic> links; // Consider if _links is needed

  const WpMediaEntity({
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
    required this.author,
    required this.commentStatus,
    required this.pingStatus,
    required this.meta,
    required this.template,
    required this.altText,
    required this.caption,
    required this.description,
    required this.mediaType,
    required this.mimeType,
    required this.mediaDetails,
    this.post,
    required this.sourceUrl,
    // required this.links,
  });

  @override
  List<Object?> get props => [
        id,
        date,
        dateGmt,
        guid,
        modified,
        modifiedGmt,
        slug,
        status,
        type,
        link,
        title,
        author,
        commentStatus,
        pingStatus,
        meta,
        template,
        altText,
        caption,
        description,
        mediaType,
        mimeType,
        mediaDetails,
        post,
        sourceUrl,
        // links,
      ];
}
