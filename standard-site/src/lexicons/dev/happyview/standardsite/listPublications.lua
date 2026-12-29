local db = require("happyview.db")
local site = require("../../../../lib/templates/standard-site/site")

function handle(input, ctx)
  local page = db.records(site.PUBLICATION)
    :did(input.actor)
    :limit(input.limit)
    :cursor(input.cursor)
    :run()
  local out = { publications = site.views(page.records, ctx), cursor = page.cursor }
  local featured = ctx.env and ctx.env.STANDARD_SITE_FEATURED
  if type(featured) == "string" and featured ~= "" then
    local entry = db.get(featured)
    if entry then
      out.featured = site.view(entry)
    end
  end
  return out
end
