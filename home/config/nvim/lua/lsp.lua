-- servers are configured by nvim-lspconfig. opening a file installs the
-- ones it's missing, in the background.
-- rust is in plugins.lua.
local servers = { -- lspconfig name = { mason package, binary }
  bashls = { 'bash-language-server', 'bash-language-server' },
  biome = { 'biome', 'biome' },
  clangd = { 'clangd', 'clangd' },
  copilot = { 'copilot-language-server', 'copilot-language-server' },
  cssls = { 'css-lsp', 'vscode-css-language-server' },
  fish_lsp = { 'fish-lsp', 'fish-lsp' },
  html = { 'html-lsp', 'vscode-html-language-server' },
  jsonls = { 'json-lsp', 'vscode-json-language-server' },
  kotlin_lsp = { 'kotlin-lsp', 'intellij-server' },
  lua_ls = { 'lua-language-server', 'lua-language-server' },
  ruff = { 'ruff', 'ruff' },
  terraformls = { 'terraform-ls', 'terraform-ls' },
  ty = { 'ty', 'ty' },
  vtsls = { 'vtsls', 'vtsls' },
  yamlls = { 'yaml-language-server', 'yaml-language-server' },
}
local missing = {}
for name, server in pairs(servers) do
  if vim.fn.executable(server[2]) == 1 then vim.lsp.enable(name) else missing[name] = server[1] end
end

vim.api.nvim_create_autocmd('FileType', {
  callback = function(ev)
    if vim.bo[ev.buf].buftype ~= '' or #vim.api.nvim_list_uis() == 0 then return end
    for name, package in pairs(missing) do
      local filetypes = vim.lsp.config[name].filetypes
      if not filetypes or vim.list_contains(filetypes, ev.match) then
        missing[name] = nil
        require 'install' (package, function() vim.lsp.enable(name) end)
      end
    end
  end,
})

-- servers start in their project's root, where mise's shims pick that project's
-- version of a tool. mason comes last on PATH, for projects that don't have it.
-- this is after the checks above because a shim exists even where it has no version.
local shims = (vim.env.MISE_DATA_DIR or vim.fs.dirname(vim.fn.stdpath 'data') .. '/mise') .. '/shims'
if vim.fn.isdirectory(shims) == 1 then vim.env.PATH = shims .. ':' .. vim.env.PATH end

vim.diagnostic.config {
  severity_sort = true,
  virtual_text = true,
  signs = { text = { '\u{f057}', '\u{f071}', '\u{f05a}', '\u{f0eb}' } },
}

-- vtsls would fight biome over formatting
local function format()
  vim.lsp.buf.format { timeout_ms = 2000, filter = function(client) return client.name ~= 'vtsls' end }
end
local function code_action(kind)
  vim.lsp.buf.code_action(kind and { context = { only = { kind }, diagnostics = {} }, apply = true } or nil)
end

local command = vim.api.nvim_create_user_command
command('Format', format, {})
command('LspAction', function(o) code_action(o.fargs[1]) end, { nargs = '?' })
command('InlayHints', function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled()) end, {})
command('DiagnosticLines', function()
  local lines = not vim.diagnostic.config().virtual_lines
  vim.diagnostic.config { virtual_lines = lines, virtual_text = not lines }
end, {})

local map = vim.keymap.set
local function jump(count, severity)
  return function() vim.diagnostic.jump { count = count, severity = severity, float = true } end
end
map('n', '[e', jump(-1))
map('n', ']e', jump(1))
map('n', '[E', jump(-1, vim.diagnostic.severity.ERROR))
map('n', ']E', jump(1, vim.diagnostic.severity.ERROR))
map('n', 'ge', function() Snacks.picker.diagnostics() end)
map('n', 'gE', function() Snacks.picker.diagnostics_buffer() end)
-- grow the selection by syntax node, nvim's an
map('n', '<C-s>', 'van', { remap = true })
map('x', '<C-s>', 'an', { remap = true })

vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    if client.name == 'copilot' then
      vim.lsp.inline_completion.enable(true, { bufnr = ev.buf })
      return
    end

    local pick, lsp = Snacks.picker, vim.lsp.buf
    for lhs, rhs in pairs {
      K = lsp.hover,
      gd = pick.lsp_definitions,
      gy = pick.lsp_type_definitions,
      gi = pick.lsp_implementations,
      gr = pick.lsp_references,
      gR = lsp.rename,
      go = pick.lsp_symbols,
      gO = pick.lsp_workspace_symbols,
    } do
      map('n', lhs, function() rhs() end, { buffer = ev.buf, nowait = true })
    end
  end,
})

vim.api.nvim_create_autocmd('BufWritePre', { pattern = '*.rs', callback = format })
