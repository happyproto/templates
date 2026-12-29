local db = require("happyview.db")
local record = require("happyview.record")
local site = require("../../../../lib/templates/standard-site/site")

function handle(input, ctx)
  local page = db.records(site.SUBSCRIPTION)
    :did(ctx.caller_did)
    :where("publication", "=", input.publication)
    :limit(100)
    :run()
  for _, entry in ipairs(page.records) do
    record.delete(entry.uri)
  end
  return { removed = #page.records }
end
