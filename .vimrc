" VIMRC

" Windows Vim may not default to UTF-8, and this file contains non-ASCII
" characters (see fillchars).
if has('win32')
    set encoding=utf-8
endif
scriptencoding utf-8

" CONFIGURATION {{{

" Searching
set hlsearch
set incsearch
set ignorecase
set smartcase   " case-sensitive if expresson contains a capital letter

" turn hybrid line numbers on
" set number norelativenumber
set number
set signcolumn=number

set viminfo=!,'100,<1000,s200,h

set wildmenu
set wildoptions=pum

" SPACING
set tabstop=4
set shiftwidth=4
set smarttab
set expandtab
set backspace=indent,eol,start
" set list listchars=tab:\ \ ,precedes:<,extends:>,trail:\
set wrap
set pastetoggle=<F12>

set fillchars=vert:│

set diffopt+=vertical

" Jump to the last position when reopening a file
if has("autocmd")
    au BufReadPost * if line("'\"") > 0 && line("'\"") <= line("$")
    \| exe "normal! g'\"" | endif
endif

" }}}

""" FUNCTIONS

" Zoom / Restore window.
function! s:ZoomToggle() abort
    if exists('t:zoomed') && t:zoomed
        execute t:zoom_winrestcmd
        let t:zoomed = 0
    else
        let t:zoom_winrestcmd = winrestcmd()
        resize
        vertical resize
        let t:zoomed = 1
    endif
endfunction

command! ZoomToggle call s:ZoomToggle()

" noremap <silent> <Leader>z :ZoomToggle<CR>
noremap <silent> <C-a>z :ZoomToggle<CR>


" Removes trailing spaces
map <F6> :StripWhitespace<CR>

function! ToggleGutter()
    if &number
        set nonumber
        set signcolumn=no
    else
        set number
        set signcolumn=number
    endif
endfunction

" Map to a key of your choice (e.g., <F3>)
nnoremap <F3> :call ToggleGutter()<CR>

" noremap > :norm .<CR>

" osc52.vim {{{
" Needs a Unix shell (base64, tr, /dev/tty). Native Windows Vim uses the
" system clipboard instead.
if has('unix')
" Sends default register to terminal TTY using OSC 52 escape sequence
function! Osc52Yank()
    let buffer=system('base64 | tr -d "\n"', @0)
    let buffer='\033]52;c;'.buffer.'\033\'
    silent exe "!echo -ne ".shellescape(buffer).
        \ " > ".(exists('g:tty') ? shellescape(g:tty) : '/dev/tty')
endfunction

" Like Osc52Yank, except send all the contents to a single line
" TODO: Figure out how to do this more cleanly.
function! Osc52YankOneLine()
  let @"=substitute(@", '\n', '', 'g')
  call Osc52Yank() | redraw!
endfunction

" Automatically call OSC52 function on yank to sync register with host clipboard
augroup Yank
  autocmd!
  autocmd TextYankPost * if v:event.operator ==# 'y' | call Osc52Yank() | endif
augroup END
else
    set clipboard=unnamed
endif
" }}}

" Automatically source .vimrc on save
augroup Vimrc
  autocmd!
  autocmd! bufwritepost .vimrc source %
augroup END


""" COLOURS

colorscheme inatick

if has("gui_running")
    if has("macunix")
        " set guifont=Iosevka\ Fixed:h14
        " Match the iTerm2 profile: IosevkaTermNF 12pt, vertical spacing 1.0.
        " iTerm2 sets the row height to the font's ascent + descent (15px at
        " 12pt). MacVim uses NSLayoutManager's line height, which adds the
        " font's line gap (18px), so take 3px back. Change this if the font
        " size changes.
        set guifont=IosevkaTermNF:h12
        set linespace=-3
    elseif has("win32")
        " IosevkaTerm Nerd Font Mono, by the short family name gVim sees
        " (NFM). Mono keeps every icon one cell wide. Windows draws a point
        " a third larger than macOS, so the size is below MacVim's 12.
        " DirectWrite draws the Nerd Font icons and powerline symbols more
        " cleanly than GDI.
        set guifont=IosevkaTerm_NFM:h10.5
        set renderoptions=type:directx
    else
        set guifont=JetBrains\ Mono:h12
    endif

    set guioptions-=T
    set columns=160
    set lines=64

    set guicursor=a:block-Cursor-blinkwait500-blinkoff500-blinkon500

    if has('gui_macvim')
        set fullscreen
    endif

    set guioptions-=r " Removes right hand scroll bar

    " This sets the matched listchars characters (tabs and trailing whitespace)
    " highlight SpecialKey    term=reverse    cterm=reverse   ctermfg=254         ctermbg=black   gui=reverse         guifg=#E9E9E9   guibg=Black
else
    " highlight SpecialKey    term=reverse    cterm=reverse   ctermfg=235         ctermbg=black   gui=reverse         guifg=#262626   guibg=Black
endif

if has('python3_dynamic')
endif

""" PLUGINS
" Specify a directory for plugins
" - For Neovim: stdpath('data') . '/plugged'
" - Avoid using standard Vim directory names like 'plugin'
call plug#begin('~/.vim/plugged')

" let g:polyglot_disabled = ['terraform']
Plug 'sheerun/vim-polyglot'

" Plug 'hashivim/vim-terraform'
let g:terraform_fmt_on_save=1
let g:terraform_binary_path="terraform"

Plug 'godlygeek/tabular'

Plug 'tpope/vim-commentary'         " Comment stuff out

Plug 'dense-analysis/ale' " Check syntax asynchronously and fix files, with Language Server Protocol (LSP) support
let g:ale_virtualtext_cursor = 'disabled'

Plug 'tpope/vim-fugitive'           " Vim plugin for Git
" Plug 'pearofducks/ansible-vim'      " A vim plugin for syntax highlighting Ansible's common filetypes
augroup ansible_vim_ftyaml_ansible
    autocmd!
    autocmd BufRead,BufNewFile */plays_*/*.yml          set filetype=yaml.ansible
    autocmd BufRead,BufNewFile */plays_*/hosts          set filetype=ansible_hosts
    autocmd BufRead,BufNewFile */ansible/roles*/*.yml   set filetype=yaml.ansible
augroup END
Plug 'tpope/vim-rhubarb'           " rhubarb.vim: GitHub extension for fugitive.vim

Plug 'fatih/vim-go', { 'do': ':GoUpdateBinaries' }  " Go development plugin for Vim

Plug 'charlespascoe/vim-go-syntax'                  " Fast, 'tree-sitter'-like Vim Syntax Highlighting for Go
let g:go_highlight_parens = 0
let g:go_highlight_braces = 0
let g:go_highlight_brackets = 0
let g:go_highlight_dot = 0

Plug 'vim-airline/vim-airline'                      " lean & mean status/tabline for vim that's light as air
Plug 'vim-airline/vim-airline-themes'

""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""
" Vim Airline
""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

set laststatus=2
let g:airline_powerline_fonts = 1
let g:airline_theme = "powerlineish"

Plug 'preservim/tagbar'                             " Vim plugin that displays tags in a window, ordered by scope
let g:tagbar_autoshowtag = 1
let g:tagbar_sort = 0
let g:tagbar_singleclick = 1

let g:tagbar_type_ansible = {
    \ 'ctagstype' : 'ansible',
    \ 'kinds' : [
        \ 't:tasks',
        \ 'h:hosts'
    \ ],
    \ 'sort' : 0
\ }

let g:tagbar_type_terraform = {
    \ 'ctagstype' : 'terraform',
    \ 'kinds' : [
        \ 'r:resources',
        \ 'm:modules',
        \ 'o:outputs',
        \ 'v:variables',
        \ 'f:tfvars',
        \ 'd:data'
    \ ],
    \ 'sort' : 0
\ }
nmap <F8> :TagbarToggle<CR>

Plug 'preservim/nerdtree', { 'on':  'NERDTreeToggle' }
Plug 'PhilRunninger/nerdtree-buffer-ops'

nnoremap <leader>n :NERDTreeFocus<CR>
nnoremap <leader>t :NERDTreeToggle<CR>

" Make sure this is NOT set to 0. Remove it or set it to 1:
let g:NERDTreeHijackNetrw = 1

" Start NERDTree when Vim starts with a directory argument.
autocmd StdinReadPre * let s:std_in=1
autocmd VimEnter * if argc() == 1 && isdirectory(argv()[0]) && !exists('s:std_in') |
    \ execute 'NERDTree' argv()[0] | wincmd p | enew | execute 'cd '.argv()[0] | endif

" ycmd runs on the Python that built its core. On macOS, use the versioned
" python@3.14 formula (declared in config.macos.toml): a core built with
" Homebrew's default python3 breaks when Homebrew moves it to a new minor
" version, and mise's Python can't load the core at all, because its
" interpreter is statically linked and the core links libpython.
" On Windows, the build needs Visual Studio Build Tools, and the Python on
" PATH must match the version Vim was built against.
Plug 'ycm-core/YouCompleteMe', { 'do': has('win32')
    \ ? 'python install.py'
    \ : (has('mac')
    \   ? '${HOMEBREW_PREFIX:-/opt/homebrew}/opt/python@3.14/bin/python3.14'
    \   : '/usr/bin/python3') . ' ./install.py' }

Plug 'christoomey/vim-tmux-navigator'

Plug 'ntpeters/vim-better-whitespace'

Plug 'preservim/vim-indent-guides'
let g:indent_guides_enable_on_vim_startup = 1
let g:indent_guides_space_guides = 0
let g:indent_guides_auto_colors = 0

" Plug 'jgerry/terraform-vim-folding'
" set foldlevel=1
" set foldlevelstart=1

Plug 'nvim-treesitter/nvim-treesitter'

Plug 'christoomey/vim-system-copy'

Plug 'bullets-vim/bullets.vim'

" Initialize plugin system
call plug#end()
