import record from "happyview.record";
import type { ProcedureCtx } from "happyview:ctx";
import type { Input } from "happyview:lexicons/at.happyproto.standardsite.createDocument";
import { DOCUMENT, PUBLICATION } from "../../../../lib/templates/standard-site/collections";
import { parseUri } from "../../../../lib/templates/standard-site/parseUri";

export default function handle(input: Input, ctx: ProcedureCtx) {
  const site = parseUri(input.record.site);
  if (site && (site.did !== ctx.caller_did || site.collection !== PUBLICATION)) {
    return {
      error: "NotYours",
      message: "a document's site must be a publication in your own repo, or an https URL",
    };
  }
  return record.create(DOCUMENT, input.record);
}
