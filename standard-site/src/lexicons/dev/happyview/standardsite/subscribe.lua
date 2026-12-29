local db = require("happyview.db")
local record = require("happyview.record")
local site = require("../../../../lib/templates/standard-site/site")

function handle(input, ctx)
  local existing = db.records(site.SUBSCRIPTION)
    :did(ctx.caller_did)
    :where("publication", "=", input.publication)
    :first()
  if existing then
    return { uri = existing.uri, cid = existing.cid }
  end
  return record.create(site.SUBSCRIPTION, { publication = input.publication, createdAt = site.now() })
end
