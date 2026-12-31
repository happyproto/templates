import db from "happyview.db";
import type { QueryCtx } from "happyview:ctx";
import type { Params, Output } from "happyview:lexicons/community.lexicon.calendar.getRSVP";
import type { Record as Rsvp } from "happyview:lexicons/community.lexicon.calendar.rsvp";
import { RSVP } from "../../../../lib/templates/events/collections";

export default async function handle(input: Params, ctx: QueryCtx) {
  const rsvp = await db.records(RSVP).did(input.identity).where("subject.uri", "=", input.event).first();
  if (!rsvp?.cid) {
    return { error: "NotFound", message: `${input.identity} has no indexed RSVP to ${input.event}` };
  }
  const answer: Output = { uri: rsvp.uri, cid: rsvp.cid, record: rsvp.record as Rsvp };
  return answer;
}
