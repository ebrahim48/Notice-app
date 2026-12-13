import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../domain/entities/notice.dart';

/// Picks the right language of a notice for the current locale.
extension NoticeL10n on Notice {
  bool _isBangla(BuildContext context) => context.locale.languageCode == 'bn';

  String title(BuildContext context) => _isBangla(context) ? titleBn : titleEn;

  String body(BuildContext context) => _isBangla(context) ? bodyBn : bodyEn;
}

extension NoticeCategoryUi on NoticeCategory {
  String label(BuildContext context) => context.tr('category.$name');

  IconData get icon => switch (this) {
    NoticeCategory.exams => Icons.campaign_outlined,
    NoticeCategory.classes => Icons.videocam_outlined,
    NoticeCategory.general => Icons.description_outlined,
  };
}
