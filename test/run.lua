-- Headless Neovim test of the plugin on test/fixture:
--   nvim --headless -u NONE -l test/run.lua
-- NABILS names the server (default nabils on PATH). NABI_PARSERS names a
-- directory holding parser/nabi.so and parser/nabion.so to test the
-- tree-sitter side too; without it that part is skipped. The fixture is
-- never written.
local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")
vim.opt.runtimepath:prepend(root)
if os.getenv("NABI_PARSERS") then
  vim.opt.runtimepath:append(os.getenv("NABI_PARSERS"))
end
if os.getenv("NABILS") then
  vim.g.nabi_server = os.getenv("NABILS")
end
vim.cmd("filetype plugin indent on")
vim.cmd("syntax on")
for _, f in ipairs(vim.fn.glob(root .. "/plugin/*", false, true)) do
  vim.cmd.source(f)
end

local failed = 0
local function check(name, f)
  local ok, err = pcall(f)
  if ok then
    print("ok   " .. name)
  else
    failed = failed + 1
    print("FAIL " .. name .. ": " .. tostring(err))
  end
end

local function wait(what, ms, cond)
  if not vim.wait(ms, cond, 50) then
    error("timed out waiting for " .. what)
  end
end

local main = root .. "/test/fixture/src/main.nabi"
vim.cmd.edit(main)
local buf = vim.api.nvim_get_current_buf()

check("filetype nabi", function()
  assert(vim.bo[buf].filetype == "nabi", vim.bo[buf].filetype)
end)

check("filetype nabion for nabi.nabion", function()
  vim.cmd.split(root .. "/test/fixture/nabi.nabion")
  assert(vim.bo.filetype == "nabion", vim.bo.filetype)
  vim.cmd.close()
end)

check("ftplugin settings", function()
  assert(vim.bo[buf].shiftwidth == 4 and vim.bo[buf].expandtab)
  assert(vim.bo[buf].commentstring == "// %s", vim.bo[buf].commentstring)
end)

check("indent after an opening brace", function()
  local ind = vim.api.nvim_buf_call(buf, function()
    vim.v.lnum = 2
    return vim.fn.eval(vim.bo[buf].indentexpr)
  end)
  assert(ind == 4, "indent " .. tostring(ind))
end)

local ts = pcall(vim.treesitter.language.inspect, "nabi")
if ts then
  check("tree-sitter highlights the buffer", function()
    assert(vim.treesitter.highlighter.active[buf], "no highlighter")
    local q = vim.treesitter.query.get("nabi", "highlights")
    assert(q, "no highlights query")
    for _, lang in ipairs({ "nabi", "nabion" }) do
      for _, kind in ipairs({ "highlights", "locals", "folds", "indents", "injections" }) do
        vim.treesitter.query.get(lang, kind)
      end
    end
    vim.treesitter.get_parser(buf):parse()
    local caps = vim.treesitter.get_captures_at_pos(buf, 1, 4)
    local names = vim.tbl_map(function(c) return c.capture end, caps)
    assert(vim.tbl_contains(names, "keyword"), "let: " .. vim.inspect(names))
    caps = vim.treesitter.get_captures_at_pos(buf, 1, 11)
    names = vim.tbl_map(function(c) return c.capture end, caps)
    assert(vim.tbl_contains(names, "type.builtin"), "i64: " .. vim.inspect(names))
  end)
else
  print("skip tree-sitter: no nabi parser (set NABI_PARSERS)")
  check("Vim syntax without tree-sitter", function()
    assert(vim.b[buf].current_syntax == "nabi", tostring(vim.b[buf].current_syntax))
    local id = vim.fn.synID(2, 12, 1)
    assert(vim.fn.synIDattr(id, "name") == "nabiType", vim.fn.synIDattr(id, "name"))
  end)
end

local client
check("nabils attaches", function()
  wait("a client", 20000, function()
    client = vim.lsp.get_clients({ bufnr = buf, name = "nabils" })[1]
    return client ~= nil and client.initialized
  end)
  assert(client.server_info and client.server_info.name == "nabils")
  assert(client.root_dir == root .. "/test/fixture", tostring(client.root_dir))
end)

check("nabils answers hover", function()
  local text
  wait("a hover", 30000, function()
    local res = vim.lsp.buf_request_sync(buf, "textDocument/hover", {
      textDocument = vim.lsp.util.make_text_document_params(buf),
      position = { line = 1, character = 8 },
    }, 5000)
    for _, r in pairs(res or {}) do
      if r.result and r.result.contents then
        text = r.result.contents.value or vim.inspect(r.result.contents)
      end
    end
    return text ~= nil
  end)
  assert(text:find("n: i64", 1, true), text)
end)

check("nabils reports a type error as it is typed", function()
  vim.api.nvim_buf_set_lines(buf, 3, 3, false, { '    let bad: i64 = "x";' })
  local diags
  wait("diagnostics", 30000, function()
    diags = vim.diagnostic.get(buf)
    return #diags > 0
  end)
  assert(diags[1].lnum == 3 and diags[1].message:find("mismatched types", 1, true), vim.inspect(diags))
  vim.cmd("silent edit!")
end)

check("vim.g.nabi_lsp = 0 keeps the server off", function()
  vim.g.nabi_lsp = 0
  vim.cmd.edit(root .. "/test/fixture/src/main.nabi")
  for _, c in ipairs(vim.lsp.get_clients()) do
    c:stop()
  end
  vim.wait(500)
  vim.cmd("silent edit!")
  vim.wait(500)
  assert(#vim.lsp.get_clients({ name = "nabils" }) == 0)
end)

os.exit(failed == 0 and 0 or 1)
