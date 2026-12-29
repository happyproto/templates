local time = require("internal.time")

local M = {}

M.PUBLICATION = "site.standard.publication"
M.DOCUMENT = "site.standard.document"
M.SUBSCRIPTION = "site.standard.graph.subscription"
M.RECOMMEND = "site.standard.graph.recommend"

function M.now()
  return time.to_iso8601(time.now())
end

-- The repo DID, collection, and rkey an at-uri names, or nil.
function M.parse(uri)
  if type(uri) ~= "string" then
    return nil
  end
  return uri:match("^at://([^/]+)/([^/]+)/([^/]+)$")
end

function M.view(entry)
  return { uri = entry.uri, cid = entry.cid, did = entry.did, record = entry.record }
end

-- The DIDs STANDARD_SITE_SCOPE allows, or nil for every account.
function M.scope(ctx)
  local raw = ctx.env and ctx.env.STANDARD_SITE_SCOPE
  if type(raw) ~= "string" or raw == "" or raw == "all" then
    return nil
  end
  local dids = {}
  for did in raw:gmatch("[^,%s]+") do
    dids[did] = true
  end
  return dids
end

function M.in_scope(scope, did)
  return scope == nil or scope[did] == true
end

-- A document may name a publication only in its own repo.
function M.site_ok(entry)
  local site = entry.record and entry.record.site
  local did, collection = M.parse(site)
  if did == nil then
    return true
  end
  return did == entry.did and collection == M.PUBLICATION
end

-- Views of the entries in scope, and that `keep` allows when given.
function M.views(entries, ctx, keep)
  local scope = M.scope(ctx)
  local out = {}
  for _, entry in ipairs(entries) do
    if M.in_scope(scope, entry.did) and (keep == nil or keep(entry)) then
      out[#out + 1] = M.view(entry)
    end
  end
  return out
end

-- An error response unless `uri` is a record of `collection` in the
-- caller's repo.
function M.refuse_unless_owned(uri, collection, ctx)
  local did, found = M.parse(uri)
  if found ~= collection then
    return { error = "NotFound", message = uri .. " is not a " .. collection .. " record" }
  end
  if did ~= ctx.caller_did then
    return { error = "NotYours", message = "only the account that owns a record can change it" }
  end
  return nil
end

return M
