import db from "happyview.db";
import type { RecordEnvelope } from "happyview.db";
import type { QueryCtx } from "happyview:ctx";
import type { Params } from "happyview:lexicons/at.happyproto.standardsite.searchDocuments";
import { DOCUMENT } from "../../../../lib/templates/standard-site/collections";
import { siteOk } from "../../../../lib/templates/standard-site/siteOk";
import { views } from "../../../../lib/templates/standard-site/views";

const FIELDS = ["title", "description", "textContent"];

export default async function handle(input: Params, ctx: QueryCtx) {
  const limit = input.limit ?? 25;
  const results = await Promise.all(FIELDS.map((field) => db.search(DOCUMENT, field, input.q, limit)));
  const hits = new Map<string, RecordEnvelope>();
  for (const entry of results.flat()) {
    if (!hits.has(entry.uri)) {
      hits.set(entry.uri, entry);
    }
  }
  return { documents: views([...hits.values()], ctx, siteOk).slice(0, limit) };
}
