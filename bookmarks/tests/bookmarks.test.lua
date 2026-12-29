local test = require("internal.test")

local ALICE = "did:plc:alice"
local BOB = "did:plc:bob"

local function create(as, subject, tags)
  return test.procedure("dev.happyview.bookmarks.createBookmark", { subject = subject, tags = tags }, { as = as })
end

local function list(params, as)
  return test.query("dev.happyview.bookmarks.listBookmarks", params, { as = as })
end

describe("bookmarks", function()
  it("creates, lists, updates, and deletes a bookmark", function()
    local made = create(ALICE, "https://example.com/a", { "news" })
    assert.are.equal(200, made.status)
    assert.is_true(made.body.uri:find("at://" .. ALICE .. "/community.lexicon.bookmarks.bookmark/", 1, true) == 1)

    local page = list({}, ALICE)
    assert.are.equal(200, page.status)
    assert.are.equal(1, #page.body.bookmarks)
    assert.are.equal("https://example.com/a", page.body.bookmarks[1].subject)

    local updated = test.procedure("dev.happyview.bookmarks.updateBookmark", {
      uri = made.body.uri,
      subject = "https://example.com/b",
    }, { as = ALICE })
    assert.are.equal(200, updated.status)
    page = list({ actor = ALICE })
    assert.are.equal("https://example.com/b", page.body.bookmarks[1].subject)
    assert.are.same({ "news" }, page.body.bookmarks[1].tags)

    local deleted = test.procedure("dev.happyview.bookmarks.deleteBookmark", { uri = made.body.uri }, { as = ALICE })
    assert.are.equal(200, deleted.status)
    page = list({}, ALICE)
    assert.are.equal(0, #page.body.bookmarks)
  end)

  it("filters by tag and keeps accounts apart", function()
    create(ALICE, "https://example.com/1", { "news" })
    create(ALICE, "https://example.com/2", { "recipes" })
    create(BOB, "https://example.com/3", { "news" })
    local page = list({ actor = ALICE, tag = "news" })
    assert.are.equal(1, #page.body.bookmarks)
    assert.are.equal("https://example.com/1", page.body.bookmarks[1].subject)
  end)

  it("refuses to change another account's bookmark", function()
    local made = create(ALICE, "https://example.com/mine")
    local res = test.procedure("dev.happyview.bookmarks.deleteBookmark", { uri = made.body.uri }, { as = BOB })
    assert.are.equal("NotYours", res.body.error)
    res = test.procedure("dev.happyview.bookmarks.updateBookmark", { uri = made.body.uri, subject = "https://x.test" }, { as = BOB })
    assert.are.equal("NotYours", res.body.error)
  end)

  it("needs an actor or a caller to list", function()
    local res = list({})
    assert.are.equal("ActorRequired", res.body.error)
  end)
end)
