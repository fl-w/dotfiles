" which-key.vim configuration and keybinds
"

try
  call which_key#register('<Space>', 'g:which_key_map')
catch
  echohl WarningMsg | echo "WhichKey not loaded, skipping keymaps" | echohl NONE
  finish
endtry


" todo
highlight default link WhichKey          Function
highlight default link WhichKeySeperator DiffAdded
highlight default link WhichKeyGroup     Keyword
highlight default link WhichKeyDesc      Identifier
highlight default link WhichKeyFloating  Pmenu

" map leader to which key
nnoremap <silent> <leader>  :<c-u>WhichKey '<Space>'<CR>
vnoremap <silent> <leader>  :<c-u>WhichKeyVisual '<Space>'<CR>

" let g:which_key_use_floating_win = 1
let g:which_key_map =  {}
" let g:which_key_position = 'topleft'

" Single mappings
let g:which_key_map[' '] = [':update'                            , 'write file if modified' ]
let g:which_key_map[','] = ['`.'                                 , 'goto last change location' ]
let g:which_key_map[';'] = [':lua Snacks.dashboard {}'           , 'start screen' ]
let g:which_key_map['c'] = ['gcc'                                , 'toggle comment' ]
let g:which_key_map['='] = ['<C-W>='                             , 'balance windows' ]
let g:which_key_map['Q'] = [':quit'                              , 'close window' ]
let g:which_key_map['q'] = [':WintabsClose'                      , 'close buffer' ]
let g:which_key_map['d'] = [':lua Snacks.explorer {}'            , 'toggle file drawer' ]
let g:which_key_map['e'] = [':Pick files'                        , 'edit files' ]
let g:which_key_map['E'] = [':Pick git_files'                    , 'edit project files' ]
let g:which_key_map['S'] = [':lua require("persistence").save {}', 'save session' ]
let g:which_key_map['R'] = [':lua require("persistence").load {}', 'restore session' ]
let g:which_key_map['u'] = [':packadd nvim.undotree | Undotree'  , 'undo tree' ]
let g:which_key_map['v'] = [':SymbolsDrawer'                     , 'toggle tags window' ]
let g:which_key_map['z'] = [':lua Snacks.zen {}'                 , 'zen' ]

" remove previous mappings
for k in keys(g:which_key_map)
      let key = substitute(k, ' ', '<leader>', '')
      if !empty(maparg('<leader>' . key, 'n'))
            " echom 'unmapping: <leader>'. key
            exe 'nunmap <leader>' . (key == ' ' ? '<leader>' : key)
      endif
endfor

" . is for vimrc
let g:which_key_map['.'] = {
      \ 'name': '+config',
      \ '.': [ ':if &ft=="vim" | so % | :echo "vim: sourced ".bufname("%") | else | restart | endif',
            \ 'source current file or restart' ],
      \ 'p': [':e $VIM_ROOT/lua/plugins.lua'       , 'open plugins' ],
      \ 'l': [':e $VIM_ROOT/lua/lsp.lua'           , 'open lsp conf' ],
      \ 'g': [':e $VIM_ROOT/settings.vim'          , 'open general conf' ],
      \ 'k': [':e $VIM_ROOT/maps/keys.vim'         , 'open keymaps' ],
      \ 'w': [':e $VIM_ROOT/maps/which-key.vim'    , 'open leader keymaps' ],
      \ 's': [':e $VIM_ROOT/conf.d/statusline.vim' , 'open statusline conf' ],
      \ 'c': [':e $VIM_ROOT/conf.d/colorscheme.vim', 'open colorscheme conf' ],
      \ 'r': [':restart'                           , 'restart nvim' ],
      \}

" a is for ai
let g:which_key_map.a = {
      \ 'name': '+ai',
      \ 'a': [':lua require("sidekick.cli").toggle { name = "claude", focus = true }', 'claude'],
      \ 's': [':lua require("sidekick.cli").select { filter = { installed = true } }', 'select cli'],
      \ 'f': [':lua require("sidekick.cli").send { msg = "{file}" }'                 , 'send file'],
      \ 'p': [':lua require("sidekick.cli").prompt {}'                               , 'prompts'],
      \ 't': 'send this',
      \ }

" b is for buffer
let g:which_key_map.b = {
      \ 'name' : '+buffer',
      \ 'n' : [':WintabsNext'    , 'next'],
      \ 'p' : [':WintabsPrevious', 'previous'],
      \ 'd' : [':WintabsClose'   , 'close'],
      \ '?' : [':Pick buffers'   , 'list buffers'],
      \ }

" f is for find
let g:which_key_map.f = {
      \ 'name': '+find',
      \ 'w': [':Pick grep'        , 'find word'],
      \ 'W': [':Pick grep_word'   , 'find word under cursor'],
      \ 'f': [':Pick files'       , 'find files'],
      \ 's': [':Pick smart'       , 'find buffers, recent and files'],
      \ 'c': [':Pick colorschemes', 'find colors'],
      \ 'C': [':Pick commands'    , 'find commands'],
      \ 'B': [':Pick buffers'     , 'find buffers'],
      \ 'b': [':Pick marks'       , 'find bookmarks'],
      \ 'h': [':Pick recent'      , 'find history'],
      \ 'k': [':Pick keymaps'     , 'find keymaps'],
      \ 'u': [':Pick undo'        , 'find in undo history'],
      \ 'r': [':Pick resume'      , 'resume last search'],
      \ '?': [':Pick help'        , 'find help'],
      \ 'o': [':Pick lsp_symbols' , 'find tags in file'],
      \ }

" g is for git
let g:which_key_map.g = {
      \ 'name': '+git',
      \ 'v': 'git move',
      \ 'g': 'git grep',
      \ 'm': 'git merge',
      \ 'r': 'git rebase',
      \ 'b': [':Git blame'              , 'git blame'],
      \ 'p': [':Git push'               , 'git push'],
      \ 'f': [':Git fetch'              , 'git fetch'],
      \ 'u': [':Git pull'               , 'git pull'],
      \ 's': [':Git'                    , 'git status'],
      \ 'l': [':Pick git_log'           , 'log'],
      \ 'L': [':Pick git_log_file'      , 'log for file'],
      \ 'B': [':Pick git_branches'      , 'branches'],
      \ 'P': [':Pick gh_pr'             , 'pull requests'],
      \ 'o': [':lua Snacks.gitbrowse {}', 'open on github'],
      \}

" these wait for an argument
nnoremap <leader>gv :GMove<space>
nnoremap <leader>gg :Ggrep<space>
nnoremap <leader>gm :Git merge<space>
nnoremap <leader>gr :Git rebase<space>

" h is for hunk
let g:which_key_map.h = {
      \ 'name': '+hunk',
      \ 'n': [':Gitsigns nav_hunk next'      , 'next'],
      \ 'p': [':Gitsigns nav_hunk prev'      , 'previous'],
      \ 's': [':Gitsigns stage_hunk'         , 'stage or unstage'],
      \ 'r': [':Gitsigns reset_hunk'         , 'reset'],
      \ 'v': [':Gitsigns preview_hunk_inline', 'preview'],
      \ 'b': [':Gitsigns blame_line'         , 'blame line'],
      \ 'd': [':Gitsigns diffthis'           , 'diff file'],
      \ }

" l is for language server protocol
let g:which_key_map.l = {
      \ 'name' : '+lsp',
      \ ';' : [':LspAction refactor'              , 'refactor'],
      \ 'a' : [':LspAction'                       , 'actions'],
      \ 'q' : [':LspAction quickfix'              , 'quickfix'],
      \ 'I' : [':LspAction source.organizeImports', 'organize imports'],
      \ 'c' : [':Pick lsp_config'                 , 'servers'],
      \ 'd' : [':Pick lsp_definitions'            , 'definition'],
      \ 'f' : [':Format'                          , 'format'],
      \ 'h' : [':fclose!'                         , 'hide float'],
      \ 'H' : [':InlayHints'                      , 'toggle inlay hints'],
      \ 'i' : [':Pick lsp_implementations'        , 'implementation'],
      \ 'j' : ['K'                                , 'hover, again to jump in'],
      \ 'l' : ['grx'                              , 'code lens'],
      \ 'n' : [']e'                               , 'next diagnostic'],
      \ 'N' : [']E'                               , 'next error'],
      \ 'o' : ['gx'                               , 'open link'],
      \ 'O' : [':Pick lsp_symbols'                , 'outline'],
      \ 'p' : ['[e'                               , 'prev diagnostic'],
      \ 'P' : ['[E'                               , 'prev error'],
      \ 'r' : ['gR'                               , 'rename'],
      \ 'R' : [':Pick lsp_references'             , 'references'],
      \ 's' : [':Pick lsp_workspace_symbols'      , 'project symbols'],
      \ 't' : [':Pick lsp_type_definitions'       , 'type definition'],
      \ 'u' : [':Pick resume'                     , 'resume list'],
      \ 'U' : [':Mason'                           , 'installed language servers'],
      \ 'v' : [':DiagnosticLines'                 , 'toggle full diagnostics'],
      \ 'z' : [':lsp disable'                     , 'disable lsp'],
      \ 'Z' : [':lsp enable'                      , 'enable lsp'],
      \ }

" r is for run
let g:which_key_map.r = {
      \ 'name': '+run tests',
      \ 'n': [':TestNearest', 'nearest'],
      \ 'f': [':TestFile'   , 'file'],
      \ 's': [':TestSuite'  , 'suite'],
      \ 'l': [':TestLast'   , 'last'],
      \ }

" t is for terminal
let g:which_key_map.t = {
      \ 'name': '+terminal',
      \ 't': [':Terminal toggle', 'toggle terminal'],
      \ 'o': [':Terminal open'  , 'open terminal'],
      \ 'c': [':Terminal close' , 'close terminal'],
      \ 'e': [':Terminal exec'  , 'exec input in terminal'],
      \ }

" w is for window
let g:which_key_map.w = {
      \ 'name' : '+windows',
      \ 'w' : ['<C-W>w',     'other-window']          ,
      \ 'd' : ['<C-W>c',     'delete-window']         ,
      \ '-' : ['<C-W>s',     'split-window-below']    ,
      \ '|' : ['<C-W>v',     'split-window-right']    ,
      \ '2' : ['<C-W>v',     'layout-double-columns'] ,
      \ 'h' : ['<C-W>h',     'window-left']           ,
      \ 'j' : ['<C-W>j',     'window-below']          ,
      \ 'l' : ['<C-W>l',     'window-right']          ,
      \ 'k' : ['<C-W>k',     'window-up']             ,
      \ 'H' : ['<C-W>5<',    'expand-window-left']    ,
      \ 'J' : [':resize +5', 'expand-window-below']   ,
      \ 'L' : ['<C-W>5>',    'expand-window-right']   ,
      \ 'K' : [':resize -5', 'expand-window-up']      ,
      \ '=' : ['<C-W>=',     'balance-window']        ,
      \ 's' : ['<C-W>s',     'split-window-below']    ,
      \ 'v' : ['<C-W>v',     'split-window-below']    ,
      \ '?' : [':PickWindow', 'pick-window']          ,
      \ }

""" vim-smoothie
" silent! nmap <unique> <S-j>      <Plug>(SmoothieDownwards)
" silent! nmap <unique> <S-k>      <Plug>(SmoothieUpwards)

" vim: sw=2 sts=2 tw=0 fdm=marker
