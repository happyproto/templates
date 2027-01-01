import db from "happyview.db";
import record from "happyview.record";
import type { ProcedureCtx } from "happyview:ctx";
import type { Input } from "happyview:lexicons/at.happyproto.standardsite.createRecommendation";
import { RECOMMEND } from "../../../../lib/templates/standard-site/collections";
import { now } from "../../../../lib/templates/standard-site/now";

export default async function handle(input: Input, ctx: ProcedureCtx) {
  const existing = await db.records(RECOMMEND)
    .did(ctx.caller_did)
    .where("document", "=", input.document)
    .first();
  if (existing) {
    return { uri: existing.uri, cid: existing.cid };
  }
  return record.create(RECOMMEND, { document: input.document, createdAt: now() });
}
