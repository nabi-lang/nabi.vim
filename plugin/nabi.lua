-- Neovim: start nabils for nabi buffers (and .nabion files) with the
-- built-in LSP client. Needs only this repo on the runtimepath.
--   vim.g.nabi_lsp = 0           -- turn the server off (highlighting stays)
--   vim.g.nabi_server = "nabils"  -- or a full path / { "nabils", "--flag" }
--   vim.g.nabi_settings = {}      -- the server's `nabi` settings section
--   vim.g.nabi_codelens = 0       -- no Run / Run test lenses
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

-- `path` made absolute, with forward slashes.
local function full(path)
  return (vim.fn.fnamemodify(path, ":p"):gsub("\\", "/"))
end

-- The nearest directory at or above `file`'s holding nabi.nabion.
local function package_root(file)
  local found = vim.fn.findfile("nabi.nabion", vim.fn.fnamemodify(file, ":p:h") .. ";")
  if found == "" then
    return nil
  end
  return (full(found):gsub("/nabi%.nabion$", ""))
end

-- The module path of `file` in the package at `root`, as test names
-- carry it: src/lib.nabi and src/main.nabi are the root (""),
-- src/a/b.nabi is `a::b`, tests/it.nabi is `tests::it`.
local function module_path(root, file)
  local path = full(file)
  if path:sub(1, #root + 1) ~= root .. "/" or not path:match("%.nabi$") then
    return nil
  end
  local rel = path:sub(#root + 2):gsub("%.nabi$", "")
  if rel == "src/lib" or rel == "src/main" then
    return ""
  end
  rel = rel:gsub("^src/", "")
  return (rel:gsub("/", "::"))
end

-- Run `cmd` in a terminal split, in `cwd`.
local function terminal(cmd, cwd)
  vim.cmd("botright new")
  if vim.fn.has("nvim-0.11") == 1 then
    vim.fn.jobstart(cmd, { term = true, cwd = cwd })
  else
    vim.fn.termopen(cmd, { cwd = cwd })
  end
end

local function file_of(command)
  local arg = command.arguments and command.arguments[1] or {}
  return vim.uri_to_fname(arg.uri), arg.name
end

-- The commands of nabils's code lenses: `nabi.run` {uri} runs the
-- program, `nabi.test` {uri, name} one test.
local commands = {
  ["nabi.run"] = function(command)
    local file = file_of(command)
    local root = package_root(file)
    if root and full(file) == root .. "/src/main.nabi" then
      terminal({ "nabi", "run" }, root)
    else
      terminal({ "nabi", "run", vim.fn.fnamemodify(file, ":t") }, vim.fn.fnamemodify(file, ":p:h"))
    end
  end,
  ["nabi.test"] = function(command)
    local file, name = file_of(command)
    local root = package_root(file)
    local mod = root and module_path(root, file)
    if mod then
      terminal({ "nabi", "test", "--exact", mod == "" and name or mod .. "::" .. name }, root)
    else
      terminal({ "nabi", "test", vim.fn.fnamemodify(file, ":t"), "--exact", name }, vim.fn.fnamemodify(file, ":p:h"))
    end
  end,
}
for name, f in pairs(commands) do
  vim.lsp.commands[name] = f
end

local function capabilities()
  local caps = vim.lsp.protocol.make_client_capabilities()
  caps.experimental = vim.tbl_extend("force", caps.experimental or {}, {
    commands = { commands = vim.tbl_keys(commands) },
  })
  return caps
end

local group = vim.api.nvim_create_augroup("nabi_lsp", { clear = true })

vim.api.nvim_create_autocmd("FileType", {
  pattern = { "nabi", "nabion" },
  group = group,
  callback = function(args)
    if vim.g.nabi_lsp == 0 then
      return
    end
    -- nabils serves .nabion files; nabi.lock is NABION too but not its.
    if args.match == "nabion" and not vim.api.nvim_buf_get_name(args.buf):match("%.nabion$") then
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
    local settings = vim.g.nabi_settings or vim.empty_dict()
    vim.lsp.start({
      name = "nabils",
      cmd = type(cmd) == "table" and cmd or { cmd },
      root_dir = root or vim.fn.getcwd(),
      capabilities = capabilities(),
      init_options = settings,
      settings = { nabi = settings },
    }, { bufnr = args.buf })
  end,
})

-- Run / Run test lenses on nabi buffers, where the server offers them.
vim.api.nvim_create_autocmd("LspAttach", {
  group = group,
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if vim.g.nabi_codelens == 0 or not client or client.name ~= "nabils" then
      return
    end
    if vim.bo[args.buf].filetype ~= "nabi" or not client.server_capabilities.codeLensProvider then
      return
    end
    if vim.lsp.codelens.enable then
      vim.lsp.codelens.enable(true, { bufnr = args.buf })
      return
    end
    local function refresh()
      pcall(vim.lsp.codelens.refresh, { bufnr = args.buf })
    end
    vim.api.nvim_create_autocmd({ "BufEnter", "InsertLeave", "BufWritePost" }, {
      group = group,
      buffer = args.buf,
      callback = refresh,
    })
    refresh()
  end,
})
