local record = require("happyview.record")
local common = require("../../../../lib/templates/bookmarks/common")

function handle(input, ctx)
  return record.create(common.COLLECTION, {
    subject = input.subject,
    tags = input.tags,
    createdAt = os.date("!%Y-%m-%dT%H:%M:%SZ"),
  })
end
