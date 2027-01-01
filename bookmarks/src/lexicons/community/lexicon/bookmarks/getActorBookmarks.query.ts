import db from "happyview.db";
import type { QueryCtx } from "happyview:ctx";
import type { Params, Output } from "happyview:lexicons/community.lexicon.bookmarks.getActorBookmarks";
import { COLLECTION } from "../../../../lib/templates/bookmarks/collection";
import { view } from "../../../../lib/templates/bookmarks/view";

export default async function handle(input: Params, ctx: QueryCtx): Promise<Output> {
  if (!ctx.caller_did) {
    throw new Error("AUTH_ERROR: sign in to list your bookmarks");
  }
  let query = db.records(COLLECTION)
    .did(ctx.caller_did)
    .sort("createdAt", "desc")
    .limit(input.limit)
    .cursor(input.cursor);
  for (const tag of input.tags ?? []) {
    query = query.where("tags", "like", `%${JSON.stringify(tag)}%`);
  }
  const page = await query.run();
  return { bookmarks: page.records.map(view), cursor: page.cursor };
}
