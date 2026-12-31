import record from "happyview.record";
import type { ProcedureCtx } from "happyview:ctx";
import type { Input } from "happyview:lexicons/at.happyproto.standardsite.createPublication";
import { PUBLICATION } from "../../../../lib/templates/standard-site/collections";

export default function handle(input: Input, ctx: ProcedureCtx) {
  return record.create(PUBLICATION, input.record);
}
