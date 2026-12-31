import db from "happyview.db";
import type { QueryCtx } from "happyview:ctx";
import type { Params } from "happyview:lexicons/at.happyproto.standardsite.listSubscribers";
import { SUBSCRIPTION } from "../../../../lib/templates/standard-site/collections";
import { views } from "../../../../lib/templates/standard-site/views";

export default async function handle(input: Params, ctx: QueryCtx) {
  const subscriptions = () => db.records(SUBSCRIPTION).where("publication", "=", input.publication);
  const [page, count] = await Promise.all([
    subscriptions().limit(input.limit).cursor(input.cursor).run(),
    subscriptions().count(),
  ]);
  return { subscribers: views(page.records, ctx), cursor: page.cursor, count };
}
