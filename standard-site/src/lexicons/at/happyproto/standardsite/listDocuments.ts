import db from "happyview.db";
import type { QueryCtx } from "happyview:ctx";
import type { Params } from "happyview:lexicons/at.happyproto.standardsite.listDocuments";
import { DOCUMENT } from "../../../../lib/templates/standard-site/collections";
import { siteOk } from "../../../../lib/templates/standard-site/siteOk";
import { views } from "../../../../lib/templates/standard-site/views";

export default async function handle(input: Params, ctx: QueryCtx) {
  let query = db.records(DOCUMENT)
    .did(input.actor)
    .sort("publishedAt", "desc")
    .limit(input.limit)
    .cursor(input.cursor);
  if (input.publication) {
    query = query.where("site", "=", input.publication);
  }
  if (input.tag) {
    query = query.where("tags", "like", `%"${input.tag}"%`);
  }
  const page = await query.run();
  return { documents: views(page.records, ctx, siteOk), cursor: page.cursor };
}
