import record from "happyview.record";
import type { ProcedureCtx } from "happyview:ctx";
import type { Input } from "happyview:lexicons/at.happyproto.standardsite.updatePublication";
import { PUBLICATION } from "../../../../lib/templates/standard-site/collections";
import { refuseUnlessOwned } from "../../../../lib/templates/standard-site/refuseUnlessOwned";

export default async function handle(input: Input, ctx: ProcedureCtx) {
  const refused = refuseUnlessOwned(input.uri, PUBLICATION, ctx);
  if (refused) {
    return refused;
  }
  const current = await record.load(input.uri);
  if (!current) {
    return { error: "NotFound", message: `${input.uri} is not indexed here` };
  }
  return record.put(input.uri, input.record, { swap_cid: input.swapCid ?? current.cid });
}
