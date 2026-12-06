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
vim.g.nabi_settings = { checkOn = "change", inlayHints = true }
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

-- Outside the fixture: a build there may write its own lock.
local lockdir = vim.fn.tempname()
vim.fn.mkdir(lockdir, "p")
local lock = lockdir .. "/nabi.lock"
vim.fn.writefile({ "Lock {", "    version: 1,", "    packages: [],", "}" }, lock)

check("filetype nabion for nabi.lock", function()
  vim.cmd.split(lock)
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

check(":compiler nabi reads nabic's diagnostics", function()
  assert(vim.bo[buf].makeprg == "nabi $*", vim.bo[buf].makeprg)
  vim.fn.setqflist({}, "r", {
    efm = vim.bo[buf].errorformat,
    lines = {
      "   Compiling fixture (.)",
      "error[E0040]: mismatched types: `let x` expects `i64`, found `str`",
      "  --> src/main.nabi:2:18",
      "   |",
      ' 2 |     let x: i64 = "a";',
      "   |                  ^^^",
      "   ::: src/meta.nabi:4:5: declared here",
      "   |",
      "   = help: or, to keep the `str`, drop `: i64`",
      "warning[E0131]: unused variable `y`",
      "  --> src/lib.nabi:7:9",
      "error: could not build fixture (1 error, 1 warning)",
    },
  })
  local qf = vim.tbl_filter(function(e) return e.valid == 1 end, vim.fn.getqflist())
  assert(#qf == 2, vim.inspect(qf))
  assert(qf[1].type == "E" and qf[1].nr == 40 and qf[1].lnum == 2 and qf[1].col == 18, vim.inspect(qf[1]))
  assert(qf[1].text:find("drop `: i64`", 1, true), qf[1].text)
  assert(qf[2].type == "W" and qf[2].lnum == 7 and qf[2].col == 9, vim.inspect(qf[2]))
  assert(vim.fn.bufname(qf[2].bufnr) == "src/lib.nabi", vim.fn.bufname(qf[2].bufnr))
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

check("nabils gets the settings and the lens commands", function()
  assert(client.config.init_options.checkOn == "change", vim.inspect(client.config.init_options))
  assert(client.settings.nabi.inlayHints == true, vim.inspect(client.settings))
  local cmds = client.config.capabilities.experimental.commands.commands
  table.sort(cmds)
  assert(vim.deep_equal(cmds, { "nabi.run", "nabi.test" }), vim.inspect(cmds))
  assert(type(vim.lsp.commands["nabi.run"]) == "function")
end)

check("nabils offers Run and Run test lenses, if it serves lenses", function()
  if not client.server_capabilities.codeLensProvider then
    print("     (this nabils serves no code lenses)")
    return
  end
  local found = {}
  wait("lenses", 30000, function()
    local res = vim.lsp.buf_request_sync(buf, "textDocument/codeLens", {
      textDocument = vim.lsp.util.make_text_document_params(buf),
    }, 5000)
    found = {}
    for _, r in pairs(res or {}) do
      for _, l in ipairs(r.result or {}) do
        table.insert(found, l.command.command)
      end
    end
    return #found == 2
  end)
  table.sort(found)
  assert(vim.deep_equal(found, { "nabi.run", "nabi.test" }), vim.inspect(found))
end)

check("nabi.test runs the test in a terminal", function()
  local win = vim.api.nvim_get_current_win()
  vim.lsp.commands["nabi.test"]({ arguments = { { uri = vim.uri_from_fname(main), name = "answer" } } }, {})
  local term = vim.api.nvim_get_current_buf()
  assert(vim.bo[term].buftype == "terminal")
  local code = vim.fn.jobwait({ vim.b[term].terminal_job_id }, 120000)[1]
  assert(code == 0, "exit " .. code)
  vim.wait(200)
  local text = table.concat(vim.api.nvim_buf_get_lines(term, 0, -1, false), "\n")
  assert(text:find("test answer ... ok", 1, true) and text:find("1 passed", 1, true), text)
  vim.api.nvim_buf_delete(term, { force = true })
  vim.api.nvim_set_current_win(win)
end)

check("nabils attaches to a .nabion file", function()
  vim.cmd.split(root .. "/test/fixture/nabi.nabion")
  local nb = vim.api.nvim_get_current_buf()
  wait("a client on nabi.nabion", 20000, function()
    return #vim.lsp.get_clients({ bufnr = nb, name = "nabils" }) > 0
  end)
  vim.cmd.close()
end)

check("nabils attaches to nabi.lock", function()
  vim.cmd.split(lock)
  local lb = vim.api.nvim_get_current_buf()
  wait("a client on nabi.lock", 20000, function()
    return #vim.lsp.get_clients({ bufnr = lb, name = "nabils" }) > 0
  end)
  vim.cmd("bwipeout! " .. lb)
  vim.fn.delete(lockdir, "rf")
end)

check("nabils completes nabi.nabion keys, if it serves them", function()
  vim.cmd.split(root .. "/test/fixture/nabi.nabion")
  local nb = vim.api.nvim_get_current_buf()
  local client
  wait("a client on nabi.nabion", 20000, function()
    client = vim.lsp.get_clients({ bufnr = nb, name = "nabils" })[1]
    return client ~= nil and client.server_capabilities ~= nil
  end)
  -- Manifest completion came with `"` as a trigger character.
  local triggers = (client.server_capabilities.completionProvider or {}).triggerCharacters or {}
  if not vim.tbl_contains(triggers, '"') then
    print("     (this nabils does not complete manifests)")
    vim.cmd.close()
    return
  end
  -- Before the closing `}`: the fields not written yet.
  local labels = {}
  local res = vim.lsp.buf_request_sync(nb, "textDocument/completion", {
    textDocument = vim.lsp.util.make_text_document_params(nb),
    position = { line = vim.api.nvim_buf_line_count(nb) - 1, character = 0 },
  }, 10000)
  for _, r in pairs(res or {}) do
    local items = r.result and (r.result.items or r.result) or {}
    for _, i in ipairs(items) do
      labels[i.label] = true
    end
  end
  vim.cmd.close()
  assert(labels.description and not labels.name, vim.inspect(labels))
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

check("af and if select a function and its body", function()
  vim.cmd.edit(main)
  local function sel(keys)
    vim.cmd("normal " .. keys)
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<Esc>", true, false, true), "nx", false)
    return { vim.fn.line("'<"), vim.fn.line("'>") }
  end
  local got = sel("8Gvaf")
  assert(vim.deep_equal(got, { 6, 9 }), "af " .. vim.inspect(got))
  got = sel("8Gvif")
  assert(vim.deep_equal(got, { 8, 8 }), "if " .. vim.inspect(got))
  got = sel("2Gvaf")
  assert(vim.deep_equal(got, { 1, 4 }), "af in main " .. vim.inspect(got))
end)

os.exit(failed == 0 and 0 or 1)
