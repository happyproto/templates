local record = require("happyview.record")
local site = require("../../../../lib/templates/standard-site/site")

function handle(input, ctx)
  local refused = site.refuse_unless_owned(input.uri, site.PUBLICATION, ctx)
  if refused then
    return refused
  end
  if not record.load(input.uri) then
    return { error = "NotFound", message = input.uri .. " is not indexed here" }
  end
  record.delete(input.uri)
  return {}
end
