import 'package:mobile/features/posts/domain/entities/wp_post_entity.dart';

class WpPostModel extends WpPostEntity {
  const WpPostModel({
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
    required super.excerpt,
    required super.author,
    required super.featuredMedia,
    required super.commentStatus,
    required super.pingStatus,
    required super.sticky,
    required super.template,
    required super.format,
    required super.meta,
    required super.categories,
    required super.tags,
    required super.acf,
    // required super.links,
  });

  factory WpPostModel.fromJson(Map<String, dynamic> json) {
    return WpPostModel(
      id: json['id'] as int,
      date: DateTime.parse(json['date'] as String),
      dateGmt: DateTime.parse(json['date_gmt'] as String),
      guid: json['guid'] as Map<String, dynamic>,
      modified: DateTime.parse(json['modified'] as String),
      modifiedGmt: DateTime.parse(json['modified_gmt'] as String),
      slug: json['slug'] as String,
      status: json['status'] as String,
      type: json['type'] as String,
      link: json['link'] as String,
      title: json['title'] as Map<String, dynamic>,
      content: json['content'] as Map<String, dynamic>,
      excerpt: json['excerpt'] as Map<String, dynamic>,
      author: json['author'] as int,
      featuredMedia: json['featured_media'] as int,
      commentStatus: json['comment_status'] as String,
      pingStatus: json['ping_status'] as String,
      sticky: json['sticky'] as bool,
      template: json['template'] as String,
      format: json['format'] as String,
      meta: json['meta']
          as Map<String, dynamic>, // Adjust if meta is more complex
      categories: List<int>.from(json['categories'] as List),
      tags: List<int>.from(json['tags'] as List),
      acf: json['acf'] as Map<String, dynamic>? ?? {},
      // links: json['_links'] as Map<String, dynamic>, // Adjust if _links is more complex
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'date_gmt': dateGmt.toIso8601String(),
      'guid': guid,
      'modified': modified.toIso8601String(),
      'modified_gmt': modifiedGmt.toIso8601String(),
      'slug': slug,
      'status': status,
      'type': type,
      'link': link,
      'title': title,
      'content': content,
      'excerpt': excerpt,
      'author': author,
      'featured_media': featuredMedia,
      'comment_status': commentStatus,
      'ping_status': pingStatus,
      'sticky': sticky,
      'template': template,
      'format': format,
      'meta': meta,
      'categories': categories,
      'tags': tags,
      'acf': acf,
      // '_links': links,
    };
  }
}
