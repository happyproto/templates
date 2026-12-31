import record from "happyview.record";
import type { ProcedureCtx } from "happyview:ctx";
import type { Input } from "happyview:lexicons/at.happyproto.bookmarks.updateBookmark";
import type { Record as Bookmark } from "happyview:lexicons/community.lexicon.bookmarks.bookmark";
import { refuseUnlessOwned } from "../../../../lib/templates/bookmarks/refuseUnlessOwned";

export default async function handle(input: Input, ctx: ProcedureCtx) {
  const refused = refuseUnlessOwned(input.uri, ctx);
  if (refused) {
    return refused;
  }
  const current = await record.load(input.uri);
  if (!current) {
    return { error: "NotFound", message: `${input.uri} is not indexed here` };
  }
  const body = current.record as Bookmark;
  return record.put(
    input.uri,
    {
      subject: input.subject ?? body.subject,
      tags: input.tags ?? body.tags,
      createdAt: body.createdAt,
    },
    { swap_cid: input.swapCid ?? current.cid },
  );
}
