local db = require("happyview.db")
local site = require("../../../../lib/templates/standard-site/site")

function handle(input, ctx)
  local function subscriptions()
    return db.records(site.SUBSCRIPTION):where("publication", "=", input.publication)
  end
  local page = subscriptions():limit(input.limit):cursor(input.cursor):run()
  return {
    subscribers = site.views(page.records, ctx),
    cursor = page.cursor,
    count = subscriptions():count(),
  }
end
