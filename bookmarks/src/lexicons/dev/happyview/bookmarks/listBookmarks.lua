local db = require("happyview.db")
local common = require("../../../../lib/templates/bookmarks/common")

function handle(input, ctx)
  local actor = input.actor or ctx.caller_did
  if not actor then
    return { error = "ActorRequired", message = "name an actor, or sign in to list your own" }
  end
  local query = db.records(common.COLLECTION)
    :did(actor)
    :sort("createdAt", "desc")
    :limit(input.limit)
    :cursor(input.cursor)
  if input.tag then
    query = query:where("tags", "like", '%"' .. input.tag .. '"%')
  end
  local page = query:run()
  local bookmarks = {}
  for _, entry in ipairs(page.records) do
    bookmarks[#bookmarks + 1] = common.view(entry)
  end
  return { bookmarks = bookmarks, cursor = page.cursor }
end
