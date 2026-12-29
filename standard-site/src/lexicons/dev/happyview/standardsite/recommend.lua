local db = require("happyview.db")
local record = require("happyview.record")
local site = require("../../../../lib/templates/standard-site/site")

function handle(input, ctx)
  local existing = db.records(site.RECOMMEND)
    :did(ctx.caller_did)
    :where("document", "=", input.document)
    :first()
  if existing then
    return { uri = existing.uri, cid = existing.cid }
  end
  return record.create(site.RECOMMEND, { document = input.document, createdAt = site.now() })
end
