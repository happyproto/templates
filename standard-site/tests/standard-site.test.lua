local test = require("internal.test")

local ALICE = "did:plc:alice"
local BOB = "did:plc:bob"
local NS = "dev.happyview.standardsite."

local function call(name, input, as)
  return test.procedure(NS .. name, input, { as = as })
end

local function query(name, params, as)
  return test.query(NS .. name, params, { as = as })
end

local function publication(as, name)
  local res = call("createPublication", { record = { url = "https://" .. name .. ".example", name = name } }, as)
  assert.are.equal(200, res.status)
  return res.body.uri
end

local function document(as, site, title, extra)
  local record = { site = site, title = title, publishedAt = "2026-12-01T00:00:00Z" }
  for k, v in pairs(extra or {}) do
    record[k] = v
  end
  return call("createDocument", { record = record }, as)
end

describe("standard-site", function()
  it("creates, lists, updates, and deletes publications and documents", function()
    local pub = publication(ALICE, "alice")
    local made = document(ALICE, pub, "Hello", { tags = { "intro" }, textContent = "first words" })
    assert.are.equal(200, made.status)

    local pubs = query("listPublications", { actor = ALICE })
    assert.are.equal(1, #pubs.body.publications)
    assert.are.equal("alice", pubs.body.publications[1].record.name)

    local docs = query("listDocuments", { publication = pub })
    assert.are.equal(1, #docs.body.documents)
    docs = query("listDocuments", { tag = "intro" })
    assert.are.equal(1, #docs.body.documents)

    local updated = call("updateDocument", {
      uri = made.body.uri,
      record = { site = pub, title = "Hello again", publishedAt = "2026-12-01T00:00:00Z" },
    }, ALICE)
    assert.are.equal(200, updated.status)
    docs = query("listDocuments", { actor = ALICE })
    assert.are.equal("Hello again", docs.body.documents[1].record.title)

    local found = query("searchDocuments", { q = "again" })
    assert.are.equal(1, #found.body.documents)

    assert.are.equal(200, call("deleteDocument", { uri = made.body.uri }, ALICE).status)
    assert.are.equal(200, call("deletePublication", { uri = pub }, ALICE).status)
    assert.are.equal(0, #query("listDocuments", { actor = ALICE }).body.documents)
    assert.are.equal(0, #query("listPublications", { actor = ALICE }).body.publications)
  end)

  it("refuses a document in another account's publication", function()
    local pub = publication(ALICE, "alice")
    local res = document(BOB, pub, "Not mine")
    assert.are.equal("NotYours", res.body.error)
    res = document(BOB, "https://bob.example/post", "A loose document")
    assert.are.equal(200, res.status)
  end)

  it("refuses to change another account's records", function()
    local pub = publication(ALICE, "alice")
    local res = call("deletePublication", { uri = pub }, BOB)
    assert.are.equal("NotYours", res.body.error)
    res = call("updatePublication", { uri = pub, record = { url = "https://x.example", name = "x" } }, BOB)
    assert.are.equal("NotYours", res.body.error)
  end)

  it("subscribes, recommends, and counts", function()
    local pub = publication(ALICE, "alice")
    local doc = document(ALICE, pub, "Counted").body.uri

    local first = call("subscribe", { publication = pub }, BOB)
    assert.are.equal(200, first.status)
    local again = call("subscribe", { publication = pub }, BOB)
    assert.are.equal(first.body.uri, again.body.uri)
    assert.are.equal(200, call("recommend", { document = doc }, BOB).status)

    local subs = query("listSubscribers", { publication = pub })
    assert.are.equal(1, subs.body.count)
    assert.are.equal(BOB, subs.body.subscribers[1].did)
    assert.are.equal(1, #query("listSubscriptions", { actor = BOB }).body.subscriptions)

    local stats = query("getDocumentStats", { uri = doc })
    assert.are.same({ recommends = 1, subscribers = 1 }, stats.body)

    assert.are.equal(1, call("unsubscribe", { publication = pub }, BOB).body.removed)
    assert.are.equal(1, call("unrecommend", { document = doc }, BOB).body.removed)
    stats = query("getDocumentStats", { uri = doc })
    assert.are.same({ recommends = 0, subscribers = 0 }, stats.body)
  end)
end)
