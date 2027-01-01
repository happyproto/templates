import record from "happyview.record";
import time from "internal.time";
import type { ProcedureCtx } from "happyview:ctx";
import type { Input } from "happyview:lexicons/at.happyproto.bookmarks.createBookmark";
import { COLLECTION } from "../../../../lib/templates/bookmarks/collection";

export default function handle(input: Input, ctx: ProcedureCtx) {
  return record.create(COLLECTION, {
    subject: input.subject,
    tags: input.tags,
    createdAt: time.to_iso8601(time.now()),
  });
}
