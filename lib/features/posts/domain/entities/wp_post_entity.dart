import 'package:equatable/equatable.dart';

class WpPostEntity extends Equatable {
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
  final Map<String, dynamic> content;
  final Map<String, dynamic> excerpt;
  final int author;
  final int featuredMedia;
  final String commentStatus;
  final String pingStatus;
  final bool sticky;
  final String template;
  final String format;
  final Map<String, dynamic> meta;
  final List<int> categories;
  final List<int> tags;
  final Map<String, dynamic> acf;
  // final Map<String, dynamic> links; // Consider if _links is needed as a complex object or simplified

  const WpPostEntity({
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
    required this.excerpt,
    required this.author,
    required this.featuredMedia,
    required this.commentStatus,
    required this.pingStatus,
    required this.sticky,
    required this.template,
    required this.format,
    required this.meta,
    required this.categories,
    required this.tags,
    required this.acf,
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
        content,
        excerpt,
        author,
        featuredMedia,
        commentStatus,
        pingStatus,
        sticky,
        template,
        format,
        meta,
        categories,
        tags,
        acf,
        // links,
      ];
}
