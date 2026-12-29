local M = {}

M.COLLECTION = "community.lexicon.bookmarks.bookmark"

function M.view(entry)
  local r = entry.record
  return {
    uri = entry.uri,
    cid = entry.cid,
    subject = r.subject,
    tags = r.tags,
    createdAt = r.createdAt,
  }
end

-- The repo DID and collection an at-uri names, or nil.
function M.parse(uri)
  return uri:match("^at://([^/]+)/([^/]+)/[^/]+$")
end

-- An error response when `uri` isn't a bookmark in the caller's repo.
function M.refuse_unless_owned(uri, ctx)
  local did, collection = M.parse(uri)
  if collection ~= M.COLLECTION then
    return { error = "NotFound", message = uri .. " is not a bookmark" }
  end
  if did ~= ctx.caller_did then
    return { error = "NotYours", message = "only the account that made a bookmark can change it" }
  end
  return nil
end

return M
