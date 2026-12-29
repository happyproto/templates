local record = require("happyview.record")
local common = require("../../../../lib/templates/bookmarks/common")

function handle(input, ctx)
  local refused = common.refuse_unless_owned(input.uri, ctx)
  if refused then
    return refused
  end
  local current = record.load(input.uri)
  if not current then
    return { error = "NotFound", message = input.uri .. " is not indexed here" }
  end
  local body = current.record
  return record.put(input.uri, {
    subject = input.subject or body.subject,
    tags = input.tags or body.tags,
    createdAt = body.createdAt,
  }, { swap_cid = input.swapCid or current.cid })
end
