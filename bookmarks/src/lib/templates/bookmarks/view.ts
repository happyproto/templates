import type { RecordEnvelope } from "happyview.db";
import type { Record as Bookmark } from "happyview:lexicons/community.lexicon.bookmarks.bookmark";

export function view(entry: RecordEnvelope) {
  const record = entry.record as Bookmark;
  return {
    uri: entry.uri,
    cid: entry.cid,
    subject: record.subject,
    tags: record.tags,
    createdAt: record.createdAt,
  };
}
