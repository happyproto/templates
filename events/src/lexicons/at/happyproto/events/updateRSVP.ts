import record from "happyview.record";
import type { ProcedureCtx } from "happyview:ctx";
import type { Input } from "happyview:lexicons/at.happyproto.events.updateRSVP";
import type { Record as Rsvp } from "happyview:lexicons/community.lexicon.calendar.rsvp";
import { RSVP } from "../../../../lib/templates/events/collections";
import { refuseUnlessOwned } from "../../../../lib/templates/events/refuseUnlessOwned";

export default async function handle(input: Input, ctx: ProcedureCtx) {
  const refused = refuseUnlessOwned(input.uri, RSVP, ctx);
  if (refused) {
    return refused;
  }
  const current = await record.load(input.uri);
  if (!current) {
    return { error: "NotFound", message: `${input.uri} is not indexed here` };
  }
  const body = current.record as Rsvp;
  return record.put(input.uri, { ...body, status: input.status }, { swap_cid: input.swapCid ?? current.cid });
}
