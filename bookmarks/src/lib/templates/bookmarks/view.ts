import type { RecordEnvelope } from "happyview.db";
import type { Record as Bookmark } from "happyview:lexicons/community.lexicon.bookmarks.bookmark";

export function view(entry: RecordEnvelope): Bookmark {
  const { subject, tags, createdAt } = entry.record as Bookmark;
  return { subject, tags, createdAt };
}
