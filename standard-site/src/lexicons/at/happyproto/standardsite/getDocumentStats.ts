import db from "happyview.db";
import type { QueryCtx } from "happyview:ctx";
import type { Params } from "happyview:lexicons/at.happyproto.standardsite.getDocumentStats";
import { DOCUMENT, RECOMMEND, SUBSCRIPTION } from "../../../../lib/templates/standard-site/collections";
import { parseUri } from "../../../../lib/templates/standard-site/parseUri";

export default async function handle(input: Params, ctx: QueryCtx) {
  const document = await db.get(input.uri);
  if (!document || document.collection !== DOCUMENT) {
    return { error: "NotFound", message: `${input.uri} is not an indexed document` };
  }
  const publication = (document.record as { site?: unknown }).site;
  const [recommends, subscribers] = await Promise.all([
    db.records(RECOMMEND).where("document", "=", input.uri).count(),
    parseUri(publication)
      ? db.records(SUBSCRIPTION).where("publication", "=", publication as string).count()
      : 0,
  ]);
  return { recommends, subscribers };
}
