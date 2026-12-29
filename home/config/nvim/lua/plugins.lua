-- plugins with a .vim config keep it in plugins.d/, the rest are set up here
local lazypath = vim.fn.stdpath 'data' .. '/lazy/lazy.nvim'
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system { 'git', 'clone', '--filter=blob:none', '--branch=stable', 'https://github.com/folke/lazy.nvim.git', lazypath }
end
vim.opt.rtp:prepend(lazypath)

local not_firenvim = not vim.g.started_by_firenvim

-- the header from init.vim, padded because the dashboard centers each line
local function header()
  local lines = {}
  for line in io.lines(vim.env.VIM_ROOT .. '/init.vim') do
    if line == '' then break end
    lines[#lines + 1] = ('%-70s'):format(line:sub(3))
  end
  return table.concat(lines, '\n', 3, #lines - 1)
end

require('lazy').setup({
  { 'glacambre/firenvim', cond = not not_firenvim, build = ':call firenvim#install(0)' },

  -- Core
  { 'folke/snacks.nvim', priority = 1000, config = function() require 'ui' (header()) end },
  'nvim-tree/nvim-web-devicons',
  'liuchengxu/vim-which-key',
  { 'folke/persistence.nvim', opts = {} }, -- sessions

  -- Languages
  'neovim/nvim-lspconfig',
  { 'mason-org/mason.nvim', opts = { PATH = 'append' } }, -- installs language servers
  { 'mrcjkb/rustaceanvim', version = '^9', init = function()
    vim.g.rustaceanvim = { server = { default_settings = { ['rust-analyzer'] = {
      cargo = { noDefaultFeatures = true },
      check = { command = 'clippy' },
      completion = { callable = { snippets = 'none' } },
      diagnostics = { disabled = { 'incorrect-ident-case', 'macro-error', 'unresolved-macro-call' }, experimental = { enable = true } },
      inlayHints = { chainingHints = { enable = false } },
    } } } }
  end },
  { 'folke/lazydev.nvim', ft = 'lua', opts = {} }, -- completes the nvim api
  { 'nvim-treesitter/nvim-treesitter', branch = 'main', build = ':TSUpdate', dependencies = 'mason-org/mason.nvim', config = function()
    vim.api.nvim_create_autocmd('FileType', { callback = function(ev) pcall(vim.treesitter.start, ev.buf) end })
    local function parsers()
      require('nvim-treesitter').install {
        'bash', 'c', 'cpp', 'css', 'diff', 'dockerfile', 'fish', 'git_config', 'git_rebase', 'gitcommit', 'hcl', 'html',
        'java', 'javascript', 'json', 'kitty', 'kotlin', 'lua', 'make', 'markdown', 'markdown_inline', 'python', 'query',
        'regex', 'rust', 'sql', 'terraform', 'toml', 'tsx', 'typescript', 'vim', 'vimdoc', 'yaml', 'yuck',
      }
    end
    if vim.fn.executable 'tree-sitter' == 1 then parsers() else require 'install' ('tree-sitter-cli', parsers) end
  end },
  { 'nvim-treesitter/nvim-treesitter-textobjects', branch = 'main', config = function()
    for lhs, query in pairs {
      af = '@function.outer', ['if'] = '@function.inner', ac = '@class.outer', ic = '@class.inner',
    } do
      vim.keymap.set({ 'x', 'o' }, lhs, function()
        require('nvim-treesitter-textobjects.select').select_textobject(query, 'textobjects')
      end)
    end
  end },
  { 'lervag/vimtex', ft = 'tex' },
  { 'MeanderingProgrammer/render-markdown.nvim', ft = 'markdown', opts = {} },
  { 'dhruvasagar/vim-table-mode', ft = 'markdown' },
  'vim-test/vim-test',

  -- Autocomplete
  { 'saghen/blink.cmp', version = '1.*', cond = not_firenvim, dependencies = 'rafamadriz/friendly-snippets', opts = {
    keymap = {
      preset = 'enter',
      ['<Tab>'] = {
        'select_and_accept',
        'snippet_forward',
        function() return require('sidekick').nes_jump_or_apply() end,
        function() return vim.lsp.inline_completion.get() end,
        'fallback',
      },
      -- take the copilot suggestion even when the menu is open
      ['<M-CR>'] = { function() return vim.lsp.inline_completion.get() end, 'fallback' },
      ['<C-j>'] = { 'select_next', 'fallback' },
      ['<C-k>'] = { 'select_prev', 'fallback' },
    },
    completion = { documentation = { auto_show = true } },
    signature = { enabled = true },
    cmdline = { completion = { menu = { auto_show = true } } },
  } },
  { 'folke/sidekick.nvim', cond = not_firenvim, opts = {}, keys = { -- copilot next edits, and claude in a split
    { '<Tab>', function() return require('sidekick').nes_jump_or_apply() and '' or '<Tab>' end, expr = true },
    { '<leader>at', function() require('sidekick.cli').send { msg = '{this}' } end, mode = { 'n', 'x' } },
  } },

  -- Editor
  'andymass/vim-matchup',
  'junegunn/vim-easy-align',
  'psliwka/vim-smoothie',
  'rhysd/clever-f.vim',
  'tpope/vim-abolish',
  'tpope/vim-sleuth',
  'tpope/vim-surround',
  'zefei/vim-wintabs',
  'lambdalisue/vim-suda', -- w!!
  { 'windwp/nvim-autopairs', config = function()
    local npairs, rule, cond = require 'nvim-autopairs', require 'nvim-autopairs.rule', require 'nvim-autopairs.conds'
    npairs.setup {}
    -- pair < after a word
    npairs.add_rule(rule('<', '>', 'rust'):with_pair(cond.before_regex '[%w:]'):with_move(function(o) return o.char == '>' end))
  end },
  { 'folke/flash.nvim', opts = { modes = { char = { enabled = false } } }, keys = { -- jump anywhere
    { 's', function() require('flash').jump() end, mode = { 'n', 'x', 'o' } },
  } },

  -- Git
  'tpope/vim-fugitive',
  { 'lewis6991/gitsigns.nvim', opts = { signs = {
    add = { text = '▍' }, change = { text = '▍' }, delete = { text = '▍' }, topdelete = { text = '▍' }, changedelete = { text = '▍' },
  } } },

  -- Colorschemes (yes i know... its alot)
  'ayu-theme/ayu-vim',
  'sjl/badwolf',
  'morhetz/gruvbox',
  'lifepillar/vim-gruvbox8',
  'cormacrelf/vim-colors-github',
  'mvpopuk/inspired-github.vim',
  'NLKNguyen/papercolor-theme',
  'mvanderkamp/cocoa.vim',
  'adigitoleo/vim-mellow',
}, { change_detection = { notify = false }, rocks = { enabled = false } })
