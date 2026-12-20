function! vimrc#on_filetype() abort
    if execute('filetype') =~# 'OFF'
        " Lazy loading
        silent! filetype plugin indent on
        syntax enable
        filetype detect
    endif
endfunction

" Enter between an opening and a closing tag puts the cursor on a line of its own.
function! vimrc#tag_return() abort
    return getline('.') =~# '>\%' .. col('.') .. 'c</' ? "\<CR>\<Esc>O" : "\<CR>"
endfunction
