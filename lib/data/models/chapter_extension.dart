import 'package:thajcina/data/database/app_database.dart';
import 'package:thajcina/models/access_tier.dart';
import 'package:thajcina/services/chapter_access_service.dart';

extension ChapterAccessTierX on Chapter {
  AccessTier get accessTier {
    // The ChapterAccessService already has the logic to map ID to AccessTier.
    // We use a temporary instance since Chapter is a simple DataClass and
    // accessTier is derived from the ID.
    // We pass free tier because we only care about the mapping logic.
    return ChapterAccessService(AccessTier.free).getTierForChapter(id);
  }
}
