import db from "happyview.db";
import record from "happyview.record";
import type { ProcedureCtx } from "happyview:ctx";
import type { Input } from "happyview:lexicons/at.happyproto.events.createRSVP";
import { EVENT, RSVP } from "../../../../lib/templates/events/collections";

export default async function handle(input: Input, ctx: ProcedureCtx) {
  const event = await db.get(input.event);
  if (event?.collection !== EVENT || !event.cid) {
    return { error: "NotFound", message: `${input.event} is not an indexed event` };
  }
  const answered = await db.records(RSVP).did(ctx.caller_did).where("subject.uri", "=", input.event).first();
  if (answered) {
    return { error: "AlreadyAnswered", message: `${answered.uri} already answers this event` };
  }
  return record.create(RSVP, { subject: { uri: event.uri, cid: event.cid }, status: input.status });
}
