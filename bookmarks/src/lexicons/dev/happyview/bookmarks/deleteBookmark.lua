local record = require("happyview.record")
local common = require("../../../../lib/templates/bookmarks/common")

function handle(input, ctx)
  local refused = common.refuse_unless_owned(input.uri, ctx)
  if refused then
    return refused
  end
  if not record.load(input.uri) then
    return { error = "NotFound", message = input.uri .. " is not indexed here" }
  end
  record.delete(input.uri)
  return {}
end
