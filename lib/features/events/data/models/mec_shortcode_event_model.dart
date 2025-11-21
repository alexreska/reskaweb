import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:mobile/features/events/domain/entities/mec_shortcode_event_entity.dart';
import 'package:mobile/injected_container.dart';

class MECShortCodeEventModel extends MECShortCodeEventEntity {
  const MECShortCodeEventModel({
    required super.id,
    required super.title,
    required super.content,
    required super.post,
    required super.meta,
    required super.mec,
    required super.time,
    required super.thumbnails,
    required super.featuredImage,
    required super.categories,
    required super.tags,
    required super.organizers,
    required super.locations,
    required super.tzo,
    required super.end,
    required super.start,
    required super.permalink,
    required super.color,
    required super.tickets,
    required super.hourlySchedules,
    super.isAJetQueenLoyaltyEvent,
  });

  factory MECShortCodeEventModel.fromJson(Map<String, dynamic> json) {
    final startDate = json['start'] != null
        ? parseDateTime(json['start']['date'], json['start']['hour'],
            json['start']['minutes'], json['start']['ampm'])
        : null;
    final endDate = json['end'] != null
        ? parseDateTime(json['end']['date'], json['end']['hour'],
            json['end']['minutes'], json['end']['ampm'])
        : null;

    bool isAJetQueenLoyaltyEvent = false;
    if (json['categories'] != null) {
      Map<String, dynamic>.from(json['categories']).forEach((key, value) {
        if (value != null && value is Map<String, dynamic>) {
          final category = MECCategoryModel.fromJson(value);
          if (category.name.toLowerCase() == 'loyalty') {
            isAJetQueenLoyaltyEvent = true;
          }
        }
      });
    }

    return MECShortCodeEventModel(
      id: json["ID"] is int
          ? json["ID"]
          : int.tryParse(json["ID"].toString()) ?? 0,
      title: json["title"] ?? "",
      content: json["content"] ?? "",
      post: MECPostModel.fromJson(json["post"] ?? {}),
      meta: MECMetaModel.fromJson(json["meta"] ?? {}),
      mec: MECMecModel.fromJson(json["mec"] ?? {}),
      time: MECTimeModel.fromJson(json["time"] ?? {}),
      thumbnails: MECThumbnailsModel.fromJson(json["thumbnails"] ?? {}),
      featuredImage:
          MECFeaturedImageModel.fromJson(json["featured_image"] ?? {}),
      categories: (json["categories"] != null)
          ? Map.from(json["categories"]).map((k, v) =>
              MapEntry<String, MECCategoryEntity>(
                  k, MECCategoryModel.fromJson(v ?? {})))
          : {},
      tags: (json["tags"] != null)
          ? Map.from(json["tags"]).map((k, v) =>
              MapEntry<String, MECTagEntity>(k, MECTagModel.fromJson(v ?? {})))
          : {},
      organizers: (json["organizers"] != null)
          ? Map.from(json["organizers"]).map((k, v) =>
              MapEntry<String, MECOrganizerEntity>(
                  k, MECOrganizerModel.fromJson(v ?? {})))
          : {},
      locations: (json["locations"] != null)
          ? Map.from(json["locations"]).map((k, v) =>
              MapEntry<String, MECLocationEntity>(
                  k, MECLocationModel.fromJson(v ?? {})))
          : {},
      tzo: MECTZOModel.fromJson(json["TZO"] ?? {}),
      start: startDate,
      end: endDate,
      permalink: json["permalink"] ?? "",
      color: json["color"] ?? "",
      tickets: (json["tickets"] != null) ? _parseTickets(json["tickets"]) : [],
      hourlySchedules: json["hourly_schedules"] != null
          ? List<dynamic>.from(json["hourly_schedules"].map((x) => x))
          : [],
      isAJetQueenLoyaltyEvent: isAJetQueenLoyaltyEvent,
    );
  }

  factory MECShortCodeEventModel.fromEntity(MECShortCodeEventEntity entity) {
    return MECShortCodeEventModel(
      id: entity.id,
      title: entity.title,
      content: entity.content,
      post: MECPostModel.fromEntity(entity.post),
      meta: MECMetaModel.fromEntity(entity.meta),
      mec: MECMecModel.fromEntity(entity.mec),
      time: MECTimeModel.fromEntity(entity.time),
      thumbnails: MECThumbnailsModel.fromEntity(entity.thumbnails),
      featuredImage: MECFeaturedImageModel.fromEntity(entity.featuredImage),
      categories: entity.categories.map(
          (key, value) => MapEntry(key, MECCategoryModel.fromEntity(value))),
      tags: entity.tags
          .map((key, value) => MapEntry(key, MECTagModel.fromEntity(value))),
      organizers: entity.organizers.map(
          (key, value) => MapEntry(key, MECOrganizerModel.fromEntity(value))),
      locations: entity.locations.map(
          (key, value) => MapEntry(key, MECLocationModel.fromEntity(value))),
      tzo: MECTZOModel.fromEntity(entity.tzo),
      start: entity.start,
      end: entity.end,
      permalink: entity.permalink,
      color: entity.color,
      tickets: entity.tickets
          .map((ticket) => MECTicketModel.fromEntity(ticket))
          .toList(),
      hourlySchedules: entity.hourlySchedules,
      isAJetQueenLoyaltyEvent: entity.isAJetQueenLoyaltyEvent,
    );
  }

  Map<String, dynamic> toJson() => {
        "ID": id,
        "title": title,
        "content": content,
        "post": (post as MECPostModel).toJson(),
        "meta": (meta as MECMetaModel).toJson(),
        "mec": (mec as MECMecModel).toJson(),
        "time": (time as MECTimeModel).toJson(),
        "thumbnails": (thumbnails as MECThumbnailsModel).toJson(),
        "featured_image": (featuredImage as MECFeaturedImageModel).toJson(),
        "categories": Map.from(categories).map((k, v) =>
            MapEntry<String, dynamic>(k, (v as MECCategoryModel).toJson())),
        "tags": Map.from(tags).map((k, v) =>
            MapEntry<String, dynamic>(k, (v as MECTagModel).toJson())),
        "organizers": Map.from(organizers).map((k, v) =>
            MapEntry<String, dynamic>(k, (v as MECOrganizerModel).toJson())),
        "locations": Map.from(locations).map((k, v) =>
            MapEntry<String, dynamic>(k, (v as MECLocationModel).toJson())),
        "TZO": (tzo as MECTZOModel).toJson(),
        "start": start?.toIso8601String(),
        "end": end?.toIso8601String(),
        "permalink": permalink,
        "color": color,
        "tickets": List<dynamic>.from(
            tickets.map((x) => (x as MECTicketModel).toJson())),
        "hourly_schedules": List<dynamic>.from(hourlySchedules.map((x) => x)),
        "isAQueensLoyaltyEvent": isAJetQueenLoyaltyEvent,
      };
}

List<MECTicketEntity> _parseTickets(dynamic tickets) {
  if (tickets is List) {
    return List<MECTicketEntity>.from(
        tickets.map((x) => MECTicketModel.fromJson(x)));
  } else if (tickets is Map<String, dynamic>) {
    return tickets.values.map((x) => MECTicketModel.fromJson(x)).toList();
  } else {
    return [];
  }
}

class MECCategoryModel extends MECCategoryEntity {
  const MECCategoryModel({
    required super.id,
    required super.name,
    required super.icon,
    required super.color,
  });

  factory MECCategoryModel.fromJson(Map<String, dynamic> json) =>
      MECCategoryModel(
        id: json["id"] is int
            ? json["id"]
            : int.tryParse(json["id"].toString()) ?? 0,
        name: json["name"] ?? "",
        icon: json["icon"] ?? "",
        color: json["color"] ?? "",
      );

  factory MECCategoryModel.fromEntity(MECCategoryEntity entity) =>
      MECCategoryModel(
        id: entity.id,
        name: entity.name,
        icon: entity.icon,
        color: entity.color,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "icon": icon,
        "color": color,
      };
}

class MECFeaturedImageModel extends MECFeaturedImageEntity {
  const MECFeaturedImageModel({
    required super.thumbnail,
    required super.thumblist,
    required super.gridsquare,
    required super.meccarouselthumb,
    required super.medium,
    required super.large,
    required super.full,
    required super.tileview,
  });

  factory MECFeaturedImageModel.fromJson(Map<String, dynamic> json) =>
      MECFeaturedImageModel(
        thumbnail: json["thumbnail"] ?? "",
        thumblist: json["thumblist"] ?? "",
        gridsquare: json["gridsquare"] ?? "",
        meccarouselthumb: json["meccarouselthumb"] ?? "",
        medium: json["medium"] ?? "",
        large: json["large"] ?? "",
        full: json["full"] ?? "",
        tileview: json["tileview"] ?? "",
      );

  factory MECFeaturedImageModel.fromEntity(MECFeaturedImageEntity entity) =>
      MECFeaturedImageModel(
        thumbnail: entity.thumbnail,
        thumblist: entity.thumblist,
        gridsquare: entity.gridsquare,
        meccarouselthumb: entity.meccarouselthumb,
        medium: entity.medium,
        large: entity.large,
        full: entity.full,
        tileview: entity.tileview,
      );

  Map<String, dynamic> toJson() => {
        "thumbnail": thumbnail,
        "thumblist": thumblist,
        "gridsquare": gridsquare,
        "meccarouselthumb": meccarouselthumb,
        "medium": medium,
        "large": large,
        "full": full,
        "tileview": tileview,
      };
}

class MECLocationModel extends MECLocationEntity {
  const MECLocationModel({
    required super.id,
    required super.name,
    required super.address,
    required super.openingHour,
    required super.latitude,
    required super.longitude,
    required super.url,
    required super.tel,
    required super.thumbnail,
  });

  factory MECLocationModel.fromJson(Map<String, dynamic> json) =>
      MECLocationModel(
        id: json["id"] is int
            ? json["id"]
            : int.tryParse(json["id"].toString()) ?? 0,
        name: json["name"] ?? "",
        address: json["address"] ?? "",
        openingHour: json["opening_hour"] ?? "",
        latitude: json["latitude"] ?? "",
        longitude: json["longitude"] ?? "",
        url: json["url"] ?? "",
        tel: json["tel"] ?? "",
        thumbnail: json["thumbnail"] ?? "",
      );

  factory MECLocationModel.fromEntity(MECLocationEntity entity) =>
      MECLocationModel(
        id: entity.id,
        name: entity.name,
        address: entity.address,
        openingHour: entity.openingHour,
        latitude: entity.latitude,
        longitude: entity.longitude,
        url: entity.url,
        tel: entity.tel,
        thumbnail: entity.thumbnail,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "address": address,
        "opening_hour": openingHour,
        "latitude": latitude,
        "longitude": longitude,
        "url": url,
        "tel": tel,
        "thumbnail": thumbnail,
      };
}

class MECMecModel extends MECMecEntity {
  const MECMecModel({
    required super.start,
    required super.end,
  });

  factory MECMecModel.fromJson(Map<String, dynamic> json) => MECMecModel(
        start: json["start"] ?? "",
        end: json["end"] ?? "",
      );

  factory MECMecModel.fromEntity(MECMecEntity entity) => MECMecModel(
        start: entity.start,
        end: entity.end,
      );

  Map<String, dynamic> toJson() => {
        "start": start,
        "end": end,
      };
}

class MECMetaModel extends MECMetaEntity {
  const MECMetaModel({
    required super.mecStartDate,
    required super.mecEndDate,
  });

  factory MECMetaModel.fromJson(Map<String, dynamic> json) => MECMetaModel(
        mecStartDate: json["mec_start_date"] ?? "",
        mecEndDate: json["mec_end_date"] ?? "",
      );

  factory MECMetaModel.fromEntity(MECMetaEntity entity) => MECMetaModel(
        mecStartDate: entity.mecStartDate,
        mecEndDate: entity.mecEndDate,
      );

  Map<String, dynamic> toJson() => {
        "mec_start_date": mecStartDate,
        "mec_end_date": mecEndDate,
      };
}

class MECOrganizerModel extends MECOrganizerEntity {
  const MECOrganizerModel({
    required super.id,
    required super.name,
    required super.tel,
    required super.email,
    required super.url,
    required super.pageLabel,
    required super.thumbnail,
  });

  factory MECOrganizerModel.fromJson(Map<String, dynamic> json) =>
      MECOrganizerModel(
        id: json["id"] is int
            ? json["id"]
            : int.tryParse(json["id"].toString()) ?? 0,
        name: json["name"] ?? "",
        tel: json["tel"] ?? "",
        email: json["email"] ?? "",
        url: json["url"] ?? "",
        pageLabel: json["page_label"] ?? "",
        thumbnail: json["thumbnail"] ?? "",
      );

  factory MECOrganizerModel.fromEntity(MECOrganizerEntity entity) =>
      MECOrganizerModel(
        id: entity.id,
        name: entity.name,
        tel: entity.tel,
        email: entity.email,
        url: entity.url,
        pageLabel: entity.pageLabel,
        thumbnail: entity.thumbnail,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "tel": tel,
        "email": email,
        "url": url,
        "page_label": pageLabel,
        "thumbnail": thumbnail,
      };
}

class MECPostModel extends MECPostEntity {
  const MECPostModel({
    required super.id,
    required super.postTitle,
    required super.postContent,
  });

  factory MECPostModel.fromJson(Map<String, dynamic> json) => MECPostModel(
        id: json["ID"] is int
            ? json["ID"]
            : int.tryParse(json["ID"].toString()) ?? 0,
        postTitle: json["post_title"] ?? "",
        postContent: json["post_content"] ?? "",
      );

  factory MECPostModel.fromEntity(MECPostEntity entity) => MECPostModel(
        id: entity.id,
        postTitle: entity.postTitle,
        postContent: entity.postContent,
      );

  Map<String, dynamic> toJson() => {
        "ID": id,
        "post_title": postTitle,
        "post_content": postContent,
      };
}

class MECTagModel extends MECTagEntity {
  const MECTagModel({
    required super.id,
    required super.name,
  });

  factory MECTagModel.fromJson(Map<String, dynamic> json) => MECTagModel(
        id: json["id"] is int
            ? json["id"]
            : int.tryParse(json["id"].toString()) ?? 0,
        name: json["name"] ?? "",
      );

  factory MECTagModel.fromEntity(MECTagEntity entity) => MECTagModel(
        id: entity.id,
        name: entity.name,
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
      };
}

class MECThumbnailsModel extends MECThumbnailsEntity {
  const MECThumbnailsModel({
    required super.thumbnail,
    required super.thumblist,
    required super.gridsquare,
    required super.meccarouselthumb,
    required super.medium,
    required super.large,
    required super.full,
    required super.tileview,
  });

  factory MECThumbnailsModel.fromJson(Map<String, dynamic> json) =>
      MECThumbnailsModel(
        thumbnail: json["thumbnail"] ?? "",
        thumblist: json["thumblist"] ?? "",
        gridsquare: json["gridsquare"] ?? "",
        meccarouselthumb: json["meccarouselthumb"] ?? "",
        medium: json["medium"] ?? "",
        large: json["large"] ?? "",
        full: json["full"] ?? "",
        tileview: json["tileview"] ?? "",
      );

  factory MECThumbnailsModel.fromEntity(MECThumbnailsEntity entity) =>
      MECThumbnailsModel(
        thumbnail: entity.thumbnail,
        thumblist: entity.thumblist,
        gridsquare: entity.gridsquare,
        meccarouselthumb: entity.meccarouselthumb,
        medium: entity.medium,
        large: entity.large,
        full: entity.full,
        tileview: entity.tileview,
      );

  Map<String, dynamic> toJson() => {
        "thumbnail": thumbnail,
        "thumblist": thumblist,
        "gridsquare": gridsquare,
        "meccarouselthumb": meccarouselthumb,
        "medium": medium,
        "large": large,
        "full": full,
        "tileview": tileview,
      };
}

class MECTimeModel extends MECTimeEntity {
  const MECTimeModel({
    required super.start,
    required super.end,
    required super.startRaw,
    required super.endRaw,
    required super.startTimestamp,
    required super.endTimestamp,
  });

  factory MECTimeModel.fromJson(Map<String, dynamic> json) => MECTimeModel(
        start: json["start"] ?? "",
        end: json["end"] ?? "",
        startRaw: json["start_raw"] ?? "",
        endRaw: json["end_raw"] ?? "",
        startTimestamp: json["start_timestamp"] is int
            ? json["start_timestamp"]
            : int.tryParse(json["start_timestamp"].toString()) ?? 0,
        endTimestamp: json["end_timestamp"] is int
            ? json["end_timestamp"]
            : int.tryParse(json["end_timestamp"].toString()) ?? 0,
      );

  factory MECTimeModel.fromEntity(MECTimeEntity entity) => MECTimeModel(
        start: entity.start,
        end: entity.end,
        startRaw: entity.startRaw,
        endRaw: entity.endRaw,
        startTimestamp: entity.startTimestamp,
        endTimestamp: entity.endTimestamp,
      );

  Map<String, dynamic> toJson() => {
        "start": start,
        "end": end,
        "start_raw": startRaw,
        "end_raw": endRaw,
        "start_timestamp": startTimestamp,
        "end_timestamp": endTimestamp,
      };
}

class MECTZOModel extends MECTZOEntity {
  const MECTZOModel({
    required super.timezoneType,
    required super.timezone,
  });

  factory MECTZOModel.fromJson(Map<String, dynamic> json) => MECTZOModel(
        timezoneType: json["timezone_type"] is int
            ? json["timezone_type"]
            : int.tryParse(json["timezone_type"].toString()) ?? 0,
        timezone: json["timezone"] ?? "",
      );

  factory MECTZOModel.fromEntity(MECTZOEntity entity) => MECTZOModel(
        timezoneType: entity.timezoneType,
        timezone: entity.timezone,
      );

  Map<String, dynamic> toJson() => {
        "timezone_type": timezoneType,
        "timezone": timezone,
      };
}

class MECTicketModel extends MECTicketEntity {
  const MECTicketModel({
    required super.name,
    required super.description,
    required super.price,
    required super.limit,
  });

  factory MECTicketModel.fromJson(Map<String, dynamic> json) => MECTicketModel(
        name: json["name"] ?? "",
        description: json["description"] ?? "",
        price: json["price"] ?? "0",
        limit: json["limit"] is int
            ? json["limit"]
            : int.tryParse(json["limit"].toString()) ?? 0,
      );

  factory MECTicketModel.fromEntity(MECTicketEntity entity) => MECTicketModel(
        name: entity.name,
        description: entity.description,
        price: entity.price,
        limit: entity.limit,
      );

  Map<String, dynamic> toJson() => {
        "name": name,
        "description": description,
        "price": price,
        "limit": limit,
      };
}

DateTime? parseDateTime(
    String? date, String? hour, String? minutes, String? ampm) {
  if (date == null || hour == null || minutes == null || ampm == null) {
    return null;
  }

  try {
    final String formattedHour =
        (ampm.toLowerCase() == 'pm' && int.parse(hour) < 12)
            ? (int.parse(hour) + 12).toString()
            : (ampm.toLowerCase() == 'am' && int.parse(hour) == 12)
                ? '00'
                : hour;

    final format = DateFormat('yyyy-MM-dd HH:mm');
    final dateTimeString = '$date $formattedHour:$minutes';
    return format.parse(dateTimeString);
  } catch (e) {
    if (kDebugMode) {
      injector<Logger>().e('Error parsing date: $e');
    }
    return null;
  }
}
