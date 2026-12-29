local db = require("happyview.db")
local site = require("../../../../lib/templates/standard-site/site")

local FIELDS = { "title", "description", "textContent" }

function handle(input, ctx)
  local limit = input.limit or 25
  local seen = {}
  local hits = {}
  for _, field in ipairs(FIELDS) do
    for _, entry in ipairs(db.search(site.DOCUMENT, field, input.q, limit)) do
      if not seen[entry.uri] then
        seen[entry.uri] = true
        hits[#hits + 1] = entry
      end
    end
  end
  local documents = site.views(hits, ctx, site.site_ok)
  while #documents > limit do
    table.remove(documents)
  end
  return { documents = documents }
end
