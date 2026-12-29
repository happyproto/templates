local record = require("happyview.record")
local site = require("../../../../lib/templates/standard-site/site")

function handle(input, ctx)
  return record.create(site.PUBLICATION, input.record)
end
