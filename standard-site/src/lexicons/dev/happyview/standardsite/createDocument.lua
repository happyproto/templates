local record = require("happyview.record")
local site = require("../../../../lib/templates/standard-site/site")

function handle(input, ctx)
  local did, collection = site.parse(input.record.site)
  if did and (did ~= ctx.caller_did or collection ~= site.PUBLICATION) then
    return { error = "NotYours", message = "a document's site must be a publication in your own repo, or an https URL" }
  end
  return record.create(site.DOCUMENT, input.record)
end
