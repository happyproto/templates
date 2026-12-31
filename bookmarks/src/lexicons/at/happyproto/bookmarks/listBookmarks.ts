import db from "happyview.db";
import type { QueryCtx } from "happyview:ctx";
import type { Params } from "happyview:lexicons/at.happyproto.bookmarks.listBookmarks";
import { COLLECTION } from "../../../../lib/templates/bookmarks/collection";
import { view } from "../../../../lib/templates/bookmarks/view";

export default async function handle(input: Params, ctx: QueryCtx) {
  const actor = input.actor ?? ctx.caller_did;
  if (!actor) {
    return { error: "ActorRequired", message: "name an actor, or sign in to list your own" };
  }
  let query = db.records(COLLECTION)
    .did(actor)
    .sort("createdAt", "desc")
    .limit(input.limit)
    .cursor(input.cursor);
  if (input.tag) {
    query = query.where("tags", "like", `%"${input.tag}"%`);
  }
  const page = await query.run();
  return { bookmarks: page.records.map(view), cursor: page.cursor };
}
