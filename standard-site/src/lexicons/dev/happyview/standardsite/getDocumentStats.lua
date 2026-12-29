local db = require("happyview.db")
local site = require("../../../../lib/templates/standard-site/site")

function handle(input, ctx)
  local document = db.get(input.uri)
  if not document or document.collection ~= site.DOCUMENT then
    return { error = "NotFound", message = input.uri .. " is not an indexed document" }
  end
  local subscribers = 0
  local publication = document.record.site
  if site.parse(publication) then
    subscribers = db.records(site.SUBSCRIPTION):where("publication", "=", publication):count()
  end
  return {
    recommends = db.records(site.RECOMMEND):where("document", "=", input.uri):count(),
    subscribers = subscribers,
  }
end
