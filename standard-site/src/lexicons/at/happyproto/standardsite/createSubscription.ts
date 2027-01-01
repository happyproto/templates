import db from "happyview.db";
import record from "happyview.record";
import type { ProcedureCtx } from "happyview:ctx";
import type { Input } from "happyview:lexicons/at.happyproto.standardsite.createSubscription";
import { SUBSCRIPTION } from "../../../../lib/templates/standard-site/collections";
import { now } from "../../../../lib/templates/standard-site/now";

export default async function handle(input: Input, ctx: ProcedureCtx) {
  const existing = await db.records(SUBSCRIPTION)
    .did(ctx.caller_did)
    .where("publication", "=", input.publication)
    .first();
  if (existing) {
    return { uri: existing.uri, cid: existing.cid };
  }
  return record.create(SUBSCRIPTION, { publication: input.publication, createdAt: now() });
}
