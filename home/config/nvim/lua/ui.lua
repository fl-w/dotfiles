-- start screen, file drawer, picker and terminal, all from snacks.nvim
return function(header)
  require('snacks').setup {
    bigfile = {},
    dashboard = {
      width = 70,
      preset = { header = header },
      sections = {
        { section = 'header' },
        { section = 'keys', padding = 1 },
        { title = 'Recent here', section = 'recent_files', cwd = true, indent = 2, padding = 1 },
        { title = 'Recent', section = 'recent_files', indent = 2, padding = 1 },
        { title = 'Projects', section = 'projects', indent = 2 },
      },
    },
    explorer = {},
    image = {},
    indent = { indent = { char = '┆' }, animate = { enabled = false } },
    input = {},
    notifier = {},
    picker = { sources = {
      files = { hidden = true, follow = true },
      grep = { hidden = true, follow = true },
      explorer = {
        hidden = true,
        ignored = true,
        layout = { layout = { width = 40 } },
        win = { list = { keys = { -- the fern keys
          L = 'explorer_focus', C = 'explorer_focus', H = 'explorer_up', u = 'explorer_up',
          o = 'confirm', i = 'edit_split', s = 'edit_vsplit', t = 'tab',
          D = 'explorer_del', cd = 'tcd', c = false, Y = 'explorer_copy',
          m = false, mf = 'explorer_add', md = 'explorer_add', mv = 'explorer_move', -- end a name with / for a directory
          ['.'] = 'toggle_hidden', ['<C-r>'] = 'explorer_update',
        } } },
      },
    } },
    styles = { zen = { width = 104 } },
  }

  local command = vim.api.nvim_create_user_command
  command('Pick', function(o) Snacks.picker[o.args]() end, { nargs = 1 })
  command('SymbolsDrawer', function()
    Snacks.picker.lsp_symbols { layout = 'right', focus = 'list', auto_close = false, jump = { close = false } }
  end, {})
  command('PickWindow', function()
    local win = Snacks.picker.util.pick_win()
    if win then vim.api.nvim_set_current_win(win) end
  end, {})

  -- one shell at the bottom of the screen
  local shell = { win = { position = 'bottom', height = 0.21, keys = { term_normal = { '<Esc>', '<C-\\><C-n>', mode = 't' } } } }
  local function open()
    local term = assert(Snacks.terminal.get(nil, shell)):show()
    term:focus()
    return term
  end
  local actions = {
    toggle = function() Snacks.terminal.toggle(nil, shell) end,
    open = open,
    close = function()
      local term = Snacks.terminal.get(nil, vim.tbl_extend('error', shell, { create = false }))
      if term then term:hide() end
    end,
    exec = function()
      vim.ui.input({ prompt = 'exec> ' }, function(cmd)
        if cmd and cmd ~= '' then vim.fn.chansend(vim.bo[open().buf].channel, cmd .. '\n') end
      end)
    end,
  }
  command('Terminal', function(o) actions[o.args]() end, { nargs = 1, complete = function() return vim.tbl_keys(actions) end })

  vim.keymap.set('n', '<C-t>', function() Snacks.picker.files() end)
  vim.keymap.set('n', '?', function() Snacks.picker.grep() end)
end
