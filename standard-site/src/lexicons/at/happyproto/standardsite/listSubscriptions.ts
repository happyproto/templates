import db from "happyview.db";
import type { QueryCtx } from "happyview:ctx";
import type { Params } from "happyview:lexicons/at.happyproto.standardsite.listSubscriptions";
import { SUBSCRIPTION } from "../../../../lib/templates/standard-site/collections";
import { views } from "../../../../lib/templates/standard-site/views";

export default async function handle(input: Params, ctx: QueryCtx) {
  const page = await db.records(SUBSCRIPTION)
    .did(input.actor)
    .limit(input.limit)
    .cursor(input.cursor)
    .run();
  return { subscriptions: views(page.records, ctx), cursor: page.cursor };
}
