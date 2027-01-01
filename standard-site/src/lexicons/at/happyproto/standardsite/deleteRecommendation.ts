import db from "happyview.db";
import record from "happyview.record";
import type { ProcedureCtx } from "happyview:ctx";
import type { Input } from "happyview:lexicons/at.happyproto.standardsite.deleteRecommendation";
import { RECOMMEND } from "../../../../lib/templates/standard-site/collections";

export default async function handle(input: Input, ctx: ProcedureCtx) {
  const page = await db.records(RECOMMEND)
    .did(ctx.caller_did)
    .where("document", "=", input.document)
    .limit(100)
    .run();
  await Promise.all(page.records.map((entry) => record.delete(entry.uri)));
  return { removed: page.records.length };
}
