import type { ProcedureCtx } from "happyview:ctx";
import { COLLECTION } from "./collection";
import { parseUri } from "./parseUri";

export function refuseUnlessOwned(uri: string, ctx: ProcedureCtx) {
  const parsed = parseUri(uri);
  if (parsed?.collection !== COLLECTION) {
    return { error: "NotFound", message: `${uri} is not a bookmark` };
  }
  if (parsed.did !== ctx.caller_did) {
    return { error: "NotYours", message: "only the account that made a bookmark can change it" };
  }
  return null;
}
