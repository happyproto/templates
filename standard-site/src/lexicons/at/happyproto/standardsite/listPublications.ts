import db from "happyview.db";
import type { QueryCtx } from "happyview:ctx";
import type { Params } from "happyview:lexicons/at.happyproto.standardsite.listPublications";
import { PUBLICATION } from "../../../../lib/templates/standard-site/collections";
import { view } from "../../../../lib/templates/standard-site/view";
import { views } from "../../../../lib/templates/standard-site/views";

export default async function handle(input: Params, ctx: QueryCtx) {
  const featuredUri = ctx.env?.STANDARD_SITE_FEATURED;
  const [page, featured] = await Promise.all([
    db.records(PUBLICATION).did(input.actor).limit(input.limit).cursor(input.cursor).run(),
    typeof featuredUri === "string" && featuredUri !== "" ? db.get(featuredUri) : null,
  ]);
  return {
    publications: views(page.records, ctx),
    cursor: page.cursor,
    featured: featured ? view(featured) : undefined,
  };
}
