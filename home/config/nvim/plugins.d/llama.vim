" llama.vim configuration
" needs: llama-server --fim-qwen-1.5b-default --cors-origins localhost
"
let g:llama_config = {
      \ 'enable_at_startup':      v:false,
      \ 'show_info':              0,
      \ 'keymap_fim_trigger':     '',
      \ 'keymap_fim_accept_word': '',
      \ 'keymap_fim_next':        '',
      \ 'keymap_fim_prev':        '',
      \ 'keymap_inst_trigger':    '',
      \ 'keymap_inst_rerun':      '',
      \ 'keymap_inst_continue':   '',
      \ 'keymap_inst_accept':     '',
      \ 'keymap_inst_cancel':     '',
      \ 'keymap_debug_toggle':    '',
      \ }

function! s:ai_swap()
  if get(g:, 'copilot_enabled', 1)
    Copilot disable
    LlamaEnable
    echo 'AI: local Qwen'
  else
    LlamaDisable
    Copilot enable
    echo 'AI: Copilot'
  endif
endfunction
command! AiSwap call s:ai_swap()

" vim: sw=2 sts=2 tw=0 fdm=marker
