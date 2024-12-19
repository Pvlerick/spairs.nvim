local M = {}

local pairs = {
  [string.byte("(")] = ')',
  [string.byte("{")] = '}',
}

local schedule_insert = function(c)
end

M.setup = function(opt)
  print("spairs module loading")

  local bufn = vim.api.nvim_get_current_buf()

  vim.api.nvim_create_autocmd("InsertCharPre", {
    group = vim.api.nvim_create_augroup(string.format("spairs_%d", bufn), { clear = true }),
    buffer = bufn,
    callback = function()
      print(string.format("inserted '%s' in buffer '%s'", vim.v.char, bufn))
      local closing = pairs(string.char(vim.v.char))
      if (closing) then
        vim.schedule_wrap
        vim.v.char = string.format("%s%s", vim.v.char, closing)
      end
    end
  })
end

M.force_attach = function(bufnr)
  M.set_attach(bufnr, 0)
  M.on_attach(bufnr)
end

M.set_attach = function(bufnr, value)
  vim.api.nvim_buf_set_var(bufnr or 0, "nvim-autopairs", value)
end

M.on_attach = function(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
end

return M
