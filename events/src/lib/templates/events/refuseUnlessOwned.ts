import type { ProcedureCtx } from "happyview:ctx";
import { parseUri } from "./parseUri";

export function refuseUnlessOwned(uri: string, collection: string, ctx: ProcedureCtx) {
  const parsed = parseUri(uri);
  if (parsed?.collection !== collection) {
    return { error: "NotFound", message: `${uri} is not a ${collection} record` };
  }
  if (parsed.did !== ctx.caller_did) {
    return { error: "NotYours", message: "only the account that owns a record can change it" };
  }
  return null;
}
