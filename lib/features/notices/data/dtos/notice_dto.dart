import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/notice.dart';

part 'notice_dto.freezed.dart';
part 'notice_dto.g.dart';

/// A notice exactly as the API sends it (snake_case JSON).
@freezed
abstract class NoticeDto with _$NoticeDto {
  const factory NoticeDto({
    required String id,
    required String category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required DateTime publishedAt,
    required bool isRead,
    String? link,
  }) = _NoticeDto;

  factory NoticeDto.fromJson(Map<String, dynamic> json) =>
      _$NoticeDtoFromJson(json);
}

/// Body of `GET /notices`: `{ server_time, notices: [...] }`.
@freezed
abstract class NoticesResponseDto with _$NoticesResponseDto {
  const factory NoticesResponseDto({
    required DateTime serverTime,

    /// Defaults to empty, so a response without `notices` shows the
    /// empty state instead of crashing.
    @Default(<NoticeDto>[]) List<NoticeDto> notices,
  }) = _NoticesResponseDto;

  factory NoticesResponseDto.fromJson(Map<String, dynamic> json) =>
      _$NoticesResponseDtoFromJson(json);
}

extension NoticeDtoMapper on NoticeDto {
  Notice toDomain({bool? isReadOverride}) => Notice(
    id: id,
    category: NoticeCategory.values.firstWhere(
      (c) => c.name == category,
      orElse: () => NoticeCategory.general,
    ),
    titleEn: titleEn,
    titleBn: titleBn,
    bodyEn: bodyEn,
    bodyBn: bodyBn,
    publishedAt: publishedAt,
    isRead: isReadOverride ?? isRead,
    link: link,
  );
}
