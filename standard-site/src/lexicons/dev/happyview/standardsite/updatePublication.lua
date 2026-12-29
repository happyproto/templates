local record = require("happyview.record")
local site = require("../../../../lib/templates/standard-site/site")

function handle(input, ctx)
  local refused = site.refuse_unless_owned(input.uri, site.PUBLICATION, ctx)
  if refused then
    return refused
  end
  local current = record.load(input.uri)
  if not current then
    return { error = "NotFound", message = input.uri .. " is not indexed here" }
  end
  return record.put(input.uri, input.record, { swap_cid = input.swapCid or current.cid })
end
