local db = require("happyview.db")
local record = require("happyview.record")
local site = require("../../../../lib/templates/standard-site/site")

function handle(input, ctx)
  local page = db.records(site.RECOMMEND)
    :did(ctx.caller_did)
    :where("document", "=", input.document)
    :limit(100)
    :run()
  for _, entry in ipairs(page.records) do
    record.delete(entry.uri)
  end
  return { removed = #page.records }
end
