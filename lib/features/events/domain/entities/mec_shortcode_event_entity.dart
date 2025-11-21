import 'package:equatable/equatable.dart';

class MECShortCodeEventEntity extends Equatable {
  final int id;
  final String title;
  final String content;
  final MECPostEntity post;
  final MECMetaEntity meta;
  final MECMecEntity mec;
  final MECTimeEntity time;
  final MECThumbnailsEntity thumbnails;
  final MECFeaturedImageEntity featuredImage;
  final Map<String, MECCategoryEntity> categories;
  final Map<String, MECTagEntity> tags;
  final Map<String, MECOrganizerEntity> organizers;
  final Map<String, MECLocationEntity> locations;
  final MECTZOEntity tzo;
  final DateTime? end;
  final DateTime? start;
  final String permalink;
  final String color;
  final List<MECTicketEntity> tickets;
  final List<dynamic> hourlySchedules;
  final bool isAJetQueenLoyaltyEvent;

  const MECShortCodeEventEntity({
    required this.id,
    required this.title,
    required this.content,
    required this.post,
    required this.meta,
    required this.mec,
    required this.time,
    required this.thumbnails,
    required this.featuredImage,
    required this.categories,
    required this.tags,
    required this.organizers,
    required this.locations,
    required this.tzo,
    required this.end,
    required this.start,
    required this.permalink,
    required this.color,
    required this.tickets,
    required this.hourlySchedules,
    this.isAJetQueenLoyaltyEvent = false,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        content,
        post,
        meta,
        mec,
        time,
        thumbnails,
        featuredImage,
        categories,
        tags,
        organizers,
        locations,
        tzo,
        end,
        start,
        permalink,
        color,
        tickets,
        hourlySchedules,
        isAJetQueenLoyaltyEvent,
      ];
}

class MECCategoryEntity extends Equatable {
  final int id;
  final String name;
  final String icon;
  final String color;

  const MECCategoryEntity({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });

  @override
  List<Object> get props => [id, name, icon, color];
}

class MECFeaturedImageEntity extends Equatable {
  final String thumbnail;
  final String thumblist;
  final String gridsquare;
  final String meccarouselthumb;
  final String medium;
  final String large;
  final String full;
  final String tileview;

  const MECFeaturedImageEntity({
    required this.thumbnail,
    required this.thumblist,
    required this.gridsquare,
    required this.meccarouselthumb,
    required this.medium,
    required this.large,
    required this.full,
    required this.tileview,
  });

  @override
  List<Object> get props => [
        thumbnail,
        thumblist,
        gridsquare,
        meccarouselthumb,
        medium,
        large,
        full,
        tileview
      ];
}

class MECLocationEntity extends Equatable {
  final int id;
  final String name;
  final String address;
  final String openingHour;
  final String latitude;
  final String longitude;
  final String url;
  final String tel;
  final String thumbnail;

  const MECLocationEntity({
    required this.id,
    required this.name,
    required this.address,
    required this.openingHour,
    required this.latitude,
    required this.longitude,
    required this.url,
    required this.tel,
    required this.thumbnail,
  });

  @override
  List<Object> get props => [
        id,
        name,
        address,
        openingHour,
        latitude,
        longitude,
        url,
        tel,
        thumbnail
      ];
}

class MECMecEntity extends Equatable {
  final String start;
  final String end;

  const MECMecEntity({
    required this.start,
    required this.end,
  });

  @override
  List<Object> get props => [start, end];
}

class MECMetaEntity extends Equatable {
  final String mecStartDate;
  final String mecEndDate;

  const MECMetaEntity({
    required this.mecStartDate,
    required this.mecEndDate,
  });

  @override
  List<Object> get props => [mecStartDate, mecEndDate];
}

class MECOrganizerEntity extends Equatable {
  final int id;
  final String name;
  final String tel;
  final String email;
  final String url;
  final String pageLabel;
  final String thumbnail;

  const MECOrganizerEntity({
    required this.id,
    required this.name,
    required this.tel,
    required this.email,
    required this.url,
    required this.pageLabel,
    required this.thumbnail,
  });

  @override
  List<Object> get props => [id, name, tel, email, url, pageLabel, thumbnail];
}

class MECPostEntity extends Equatable {
  final int id;
  final String postTitle;
  final String postContent;

  const MECPostEntity({
    required this.id,
    required this.postTitle,
    required this.postContent,
  });

  @override
  List<Object> get props => [id, postTitle, postContent];
}

class MECTagEntity extends Equatable {
  final int id;
  final String name;

  const MECTagEntity({
    required this.id,
    required this.name,
  });

  @override
  List<Object> get props => [id, name];
}

class MECThumbnailsEntity extends Equatable {
  final String thumbnail;
  final String thumblist;
  final String gridsquare;
  final String meccarouselthumb;
  final String medium;
  final String large;
  final String full;
  final String tileview;

  const MECThumbnailsEntity({
    required this.thumbnail,
    required this.thumblist,
    required this.gridsquare,
    required this.meccarouselthumb,
    required this.medium,
    required this.large,
    required this.full,
    required this.tileview,
  });

  @override
  List<Object> get props => [
        thumbnail,
        thumblist,
        gridsquare,
        meccarouselthumb,
        medium,
        large,
        full,
        tileview
      ];
}

class MECTimeEntity extends Equatable {
  final String start;
  final String end;
  final String startRaw;
  final String endRaw;
  final int startTimestamp;
  final int endTimestamp;

  const MECTimeEntity({
    required this.start,
    required this.end,
    required this.startRaw,
    required this.endRaw,
    required this.startTimestamp,
    required this.endTimestamp,
  });

  @override
  List<Object> get props =>
      [start, end, startRaw, endRaw, startTimestamp, endTimestamp];
}

class MECTZOEntity extends Equatable {
  final int timezoneType;
  final String timezone;

  const MECTZOEntity({
    required this.timezoneType,
    required this.timezone,
  });

  @override
  List<Object> get props => [timezoneType, timezone];
}

class MECTicketEntity extends Equatable {
  final String name;
  final String description;
  final String price;
  final int limit;

  const MECTicketEntity({
    required this.name,
    required this.description,
    required this.price,
    required this.limit,
  });

  @override
  List<Object> get props => [name, description, price, limit];
}

class MECShortCodeEvent extends Equatable {
  final int id;
  final String title;
  final String content;
  final MECPost post;
  final MECMeta meta;
  final MECMec mec;
  final MECTime time;
  final MECThumbnails thumbnails;
  final MECFeaturedImage featuredImage;
  final Map<String, MECCategory> categories;
  final Map<String, MECTag> tags;
  final Map<String, MECOrganizer> organizers;
  final Map<String, MECLocation> locations;
  final MECTZO tzo;
  final DateTime? end;
  final DateTime? start;
  final String permalink;
  final String color;
  final List<MECTicket> tickets;
  final List<dynamic> hourlySchedules;
  final bool isAJetQueenLoyaltyEvent;

  const MECShortCodeEvent({
    required this.id,
    required this.title,
    required this.content,
    required this.post,
    required this.meta,
    required this.mec,
    required this.time,
    required this.thumbnails,
    required this.featuredImage,
    required this.categories,
    required this.tags,
    required this.organizers,
    required this.locations,
    required this.tzo,
    required this.end,
    required this.start,
    required this.permalink,
    required this.color,
    required this.tickets,
    required this.hourlySchedules,
    this.isAJetQueenLoyaltyEvent = false,
  });

  @override
  List<Object?> get props => [
        id,
        title,
        content,
        post,
        meta,
        mec,
        time,
        thumbnails,
        featuredImage,
        categories,
        tags,
        organizers,
        locations,
        tzo,
        end,
        start,
        permalink,
        color,
        tickets,
        hourlySchedules,
        isAJetQueenLoyaltyEvent,
      ];
}

class MECCategory extends Equatable {
  final int id;
  final String name;
  final String icon;
  final String color;

  const MECCategory({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });

  @override
  List<Object> get props => [id, name, icon, color];
}

class MECFeaturedImage extends Equatable {
  final String thumbnail;
  final String thumblist;
  final String gridsquare;
  final String meccarouselthumb;
  final String medium;
  final String large;
  final String full;
  final String tileview;

  const MECFeaturedImage({
    required this.thumbnail,
    required this.thumblist,
    required this.gridsquare,
    required this.meccarouselthumb,
    required this.medium,
    required this.large,
    required this.full,
    required this.tileview,
  });

  @override
  List<Object> get props => [
        thumbnail,
        thumblist,
        gridsquare,
        meccarouselthumb,
        medium,
        large,
        full,
        tileview
      ];
}

class MECLocation extends Equatable {
  final int id;
  final String name;
  final String address;
  final String openingHour;
  final String latitude;
  final String longitude;
  final String url;
  final String tel;
  final String thumbnail;

  const MECLocation({
    required this.id,
    required this.name,
    required this.address,
    required this.openingHour,
    required this.latitude,
    required this.longitude,
    required this.url,
    required this.tel,
    required this.thumbnail,
  });

  @override
  List<Object> get props => [
        id,
        name,
        address,
        openingHour,
        latitude,
        longitude,
        url,
        tel,
        thumbnail
      ];
}

class MECMec extends Equatable {
  final String start;
  final String end;

  const MECMec({
    required this.start,
    required this.end,
  });

  @override
  List<Object> get props => [start, end];
}

class MECMeta extends Equatable {
  final String mecStartDate;
  final String mecEndDate;

  const MECMeta({
    required this.mecStartDate,
    required this.mecEndDate,
  });

  @override
  List<Object> get props => [mecStartDate, mecEndDate];
}

class MECOrganizer extends Equatable {
  final int id;
  final String name;
  final String tel;
  final String email;
  final String url;
  final String pageLabel;
  final String thumbnail;

  const MECOrganizer({
    required this.id,
    required this.name,
    required this.tel,
    required this.email,
    required this.url,
    required this.pageLabel,
    required this.thumbnail,
  });

  @override
  List<Object> get props => [id, name, tel, email, url, pageLabel, thumbnail];
}

class MECPost extends Equatable {
  final int id;
  final String postTitle;
  final String postContent;

  const MECPost({
    required this.id,
    required this.postTitle,
    required this.postContent,
  });

  @override
  List<Object> get props => [id, postTitle, postContent];
}

class MECTag extends Equatable {
  final int id;
  final String name;

  const MECTag({
    required this.id,
    required this.name,
  });

  @override
  List<Object> get props => [id, name];
}

class MECThumbnails extends Equatable {
  final String thumbnail;
  final String thumblist;
  final String gridsquare;
  final String meccarouselthumb;
  final String medium;
  final String large;
  final String full;
  final String tileview;

  const MECThumbnails({
    required this.thumbnail,
    required this.thumblist,
    required this.gridsquare,
    required this.meccarouselthumb,
    required this.medium,
    required this.large,
    required this.full,
    required this.tileview,
  });

  @override
  List<Object> get props => [
        thumbnail,
        thumblist,
        gridsquare,
        meccarouselthumb,
        medium,
        large,
        full,
        tileview
      ];
}

class MECTime extends Equatable {
  final String start;
  final String end;
  final String startRaw;
  final String endRaw;
  final int startTimestamp;
  final int endTimestamp;

  const MECTime({
    required this.start,
    required this.end,
    required this.startRaw,
    required this.endRaw,
    required this.startTimestamp,
    required this.endTimestamp,
  });

  @override
  List<Object> get props =>
      [start, end, startRaw, endRaw, startTimestamp, endTimestamp];
}

class MECTZO extends Equatable {
  final int timezoneType;
  final String timezone;

  const MECTZO({
    required this.timezoneType,
    required this.timezone,
  });

  @override
  List<Object> get props => [timezoneType, timezone];
}

class MECTicket extends Equatable {
  final String name;
  final String description;
  final String price;
  final int limit;

  const MECTicket({
    required this.name,
    required this.description,
    required this.price,
    required this.limit,
  });

  @override
  List<Object> get props => [name, description, price, limit];
}
