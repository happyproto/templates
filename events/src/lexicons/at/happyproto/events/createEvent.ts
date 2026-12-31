import record from "happyview.record";
import type { ProcedureCtx } from "happyview:ctx";
import type { Input } from "happyview:lexicons/at.happyproto.events.createEvent";
import { EVENT } from "../../../../lib/templates/events/collections";

export default function handle(input: Input, ctx: ProcedureCtx) {
  return record.create(EVENT, input.record);
}
