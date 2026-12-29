" markdown ft configuration
"

set concealcursor=c
set synmaxcol=3000  " For long paragraphs
set nonu nornu

if exists('g:loaded_ftmarkdown')
  finish
endif

let g:md_auto_compile = 1
let g:md_auto_compile_outdir = "~/.cache/"
let g:loaded_ftmarkdown = 1

function! CompileMarkdown()
  if !executable('pandoc') | return | endif
  call jobstart(['pandoc', expand('%'), '-o', expand(g:md_auto_compile_outdir) . expand('%:t:r') . '.pdf',
        \ '--toc', '--toc-depth=3', '--number-sections'])
endfunction

function! InsertMarkdownScreenShot()
  let l:scr_dir = expand('%:h') . '/.screenshots'
  silent! execute "!mkdir -p " . l:scr_dir
  let l:path = system('SCR_DIR=' . l:scr_dir . ' SCR_PREFIX=' . expand('%:t:r') . '_ scr -s')

  if strlen(l:path) != 0
    silent! execute "normal! i![" . fnamemodify(l:path, ':t:r') . "](" . fnamemodify(l:path, ':.') . ")\<Esc>"
  endif
endfunction

augroup markdown_tools
  autocmd! BufWritePost *.md if g:md_auto_compile | call CompileMarkdown() | endif
  autocmd FileType md,markdown noremap <buffer> s :call InsertMarkdownScreenShot()<CR>
augroup end


" vim: sw=2 sts=2 tw=0 fdm=marker
