local db = require("happyview.db")
local site = require("../../../../lib/templates/standard-site/site")

function handle(input, ctx)
  local page = db.records(site.SUBSCRIPTION)
    :did(input.actor)
    :limit(input.limit)
    :cursor(input.cursor)
    :run()
  return { subscriptions = site.views(page.records, ctx), cursor = page.cursor }
end
