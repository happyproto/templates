local db = require("happyview.db")
local site = require("../../../../lib/templates/standard-site/site")

function handle(input, ctx)
  local query = db.records(site.DOCUMENT)
    :did(input.actor)
    :sort("publishedAt", "desc")
    :limit(input.limit)
    :cursor(input.cursor)
  if input.publication then
    query = query:where("site", "=", input.publication)
  end
  if input.tag then
    query = query:where("tags", "like", '%"' .. input.tag .. '"%')
  end
  local page = query:run()
  return { documents = site.views(page.records, ctx, site.site_ok), cursor = page.cursor }
end
