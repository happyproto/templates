local site = require("./lib/templates/standard-site/site")

describe("STANDARD_SITE_SCOPE", function()
  it("allows every account when unset or 'all'", function()
    assert.is_nil(site.scope({ env = {} }))
    assert.is_nil(site.scope({ env = { STANDARD_SITE_SCOPE = "all" } }))
  end)

  it("allows only the DIDs listed", function()
    local scope = site.scope({ env = { STANDARD_SITE_SCOPE = "did:plc:a, did:plc:b" } })
    assert.is_true(site.in_scope(scope, "did:plc:b"))
    assert.is_false(site.in_scope(scope, "did:plc:c"))
    local views = site.views({
      { uri = "at://did:plc:a/x/1", did = "did:plc:a", record = {} },
      { uri = "at://did:plc:c/x/2", did = "did:plc:c", record = {} },
    }, { env = { STANDARD_SITE_SCOPE = "did:plc:a" } })
    assert.are.equal(1, #views)
  end)
end)

describe("a document's site", function()
  it("may name a publication only in its own repo", function()
    local pub = "at://did:plc:a/site.standard.publication/1"
    assert.is_true(site.site_ok({ did = "did:plc:a", record = { site = pub } }))
    assert.is_false(site.site_ok({ did = "did:plc:b", record = { site = pub } }))
    assert.is_true(site.site_ok({ did = "did:plc:b", record = { site = "https://b.example" } }))
  end)
end)
