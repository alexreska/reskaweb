import 'package:logger/logger.dart';
import 'package:mobile/features/media/domain/entities/wp_media_entity.dart';
import 'package:mobile/injected_container.dart';

class WpMediaModel extends WpMediaEntity {
  const WpMediaModel({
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
    required super.author,
    required super.commentStatus,
    required super.pingStatus,
    required super.meta,
    required super.template,
    required super.altText,
    required super.caption,
    required super.description,
    required super.mediaType,
    required super.mimeType,
    required super.mediaDetails,
    super.post,
    required super.sourceUrl,
    // required super.links,
  });

  factory WpMediaModel.fromJson(Map<String, dynamic> json) {
    injector<Logger>().i(
      'WpMediaModel: Parsing JSON to WpMediaModel: ${json.toString()}',
    );
    return WpMediaModel(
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
      author: json['author'] as int,
      commentStatus: json['comment_status'] as String,
      pingStatus: json['ping_status'] as String,
      meta: json['meta'] as Map<String, dynamic>,
      template: json['template'] as String,
      altText: json['alt_text'] as String,
      caption: json['caption']['rendered']
          as String, // Assuming you want the rendered caption
      description: json['description']['rendered']
          as String, // Assuming you want the rendered description
      mediaType: json['media_type'] as String,
      mimeType: json['mime_type'] as String,
      mediaDetails: json['media_details'] as Map<String, dynamic>,
      post: json['post'] as int?,
      sourceUrl: json['source_url'] as String,
      // links: json['_links'] as Map<String, dynamic>,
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
      'author': author,
      'comment_status': commentStatus,
      'ping_status': pingStatus,
      'meta': meta,
      'template': template,
      'alt_text': altText,
      'caption': {'rendered': caption},
      'description': {'rendered': description},
      'media_type': mediaType,
      'mime_type': mimeType,
      'media_details': mediaDetails,
      'post': post,
      'source_url': sourceUrl,
      // '_links': links,
    };
  }
}
