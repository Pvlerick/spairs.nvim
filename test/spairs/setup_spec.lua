local config = require("spairs.config")

describe("spairs.setup", function()
  before_each(function()
    config.options = vim.deepcopy(config.defaults)
  end)

  it("can be required", function()
    assert.is_table(require("spairs"))
  end)

  it("uses defaults when called without options", function()
    require("spairs").setup()
    assert.are.same(config.defaults, config.options)
  end)

  it("merges user options over defaults", function()
    require("spairs").setup({ pairs = { ["<"] = ">" } })
    assert.are.equal(">", config.options.pairs["<"])
    assert.are.equal(")", config.options.pairs["("])
  end)

  it("rejects invalid options", function()
    assert.has_error(function()
      require("spairs").setup({ enabled = "yes" })
    end)
  end)

  it("rejects an unknown jump_out fallback", function()
    assert.has_error(function()
      require("spairs").setup({ jump_out = { fallback = "somewhere" } })
    end)
  end)
end)
