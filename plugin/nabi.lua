-- Neovim: start nabils for nabi buffers with the built-in LSP client.
-- Needs only this repo on the runtimepath.
--   vim.g.nabi_lsp = 0           -- turn the server off (highlighting stays)
--   vim.g.nabi_server = "nabils"  -- or a full path / { "nabils", "--flag" }
if vim.fn.has("nvim-0.8") == 0 then
  return
end

-- Default links for nabi semantic tokens, for colorschemes that lack them.
if vim.fn.has("nvim-0.9") == 1 then
  vim.api.nvim_set_hl(0, "@lsp.type.macro.nabi", { link = "Macro", default = true })
  vim.api.nvim_set_hl(0, "@lsp.type.decorator.nabi", { link = "PreProc", default = true })
  vim.api.nvim_set_hl(0, "@lsp.type.keyword.nabi", { link = "Keyword", default = true })
  vim.api.nvim_set_hl(0, "@lsp.type.operator.nabi", { link = "Operator", default = true })
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "nabi",
  group = vim.api.nvim_create_augroup("nabi_lsp", { clear = true }),
  callback = function(args)
    if vim.g.nabi_lsp == 0 then
      return
    end
    local cmd = vim.g.nabi_server or "nabils"
    local exe = type(cmd) == "table" and cmd[1] or cmd
    if vim.fn.executable(exe) == 0 then
      return
    end
    local root
    if vim.fs and vim.fs.root then
      root = vim.fs.root(args.buf, { "nabi.nabion", "nabi.lock", ".git" })
    end
    vim.lsp.start({
      name = "nabils",
      cmd = type(cmd) == "table" and cmd or { cmd },
      root_dir = root or vim.fn.getcwd(),
    })
  end,
})
