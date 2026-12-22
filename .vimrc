set background=dark             " use brighter colors
syntax enable                   " syntax highlighting
filetype plugin indent on       " filetype-based indentation
set tabstop=4 shiftwidth=0 softtabstop=-1 expandtab
set autoindent                  " copy indent of current line when starting new line
set number                      " show line numbers
set relativenumber              " use relative line numbers for easier jumps
set cursorline                  " highlight current line
set showmatch                   " highlight matching parens/brackets
set wildmode=longest:full       " don't auto-fill the first match when tab completing buffer names
set completeopt=menu,longest
set wildoptions=pum             " use popup menu for completion (vim 9)
set splitbelow                  " default horizontal split is below
set splitright                  " default vertical split is right
set hidden                      " allow hidden buffers
set mouse=a                     " enable mouse support
set hlsearch                    " highlight search matches
set ignorecase                  " ignore case
set incsearch                   " show partial matches as typing
set smartcase                   " case-incensitive searching, unless there is a capital
set ttymouse=sgr
set undofile undodir=~/.vim/undodir
call mkdir(expand(&undodir), 'p', 0700)

set wildignore+=tags            " ignore tags file when vimgrep'ing over **/*
set scrolloff=5                 " display some context lines when scrolling
set ttimeoutlen=50              " remove esc delays
set list
set listchars=trail:␣
set termguicolors
packadd! matchit                " nicer use of %

let mapleader=' '               " set space to leader key

nnoremap <Esc>     :nohl \| cclose \| lclose \| helpclose<CR>
nnoremap <leader>n :Lexplore<CR>
nnoremap <leader>m :Lexplore %:p:h<CR>
nnoremap <leader>c :setlocal spell! spelllang=en_us<CR>
nnoremap <leader>b :ls<CR>
nnoremap <C-J> <C-W><C-J>
nnoremap <C-K> <C-W><C-K>
nnoremap <C-L> <C-W><C-L>
nnoremap <C-H> <C-W><C-H>
nnoremap <C-X> :close<CR>
nnoremap <silent> <Tab> :cnext<CR>zz
nnoremap <silent> <S-Tab> :cprev<CR>zz
nnoremap <leader>y "+y
nnoremap <leader>d "_d
nnoremap <leader>s :%s/\<<C-r><C-w>\>/
nnoremap <C-d> <C-d>zz
nnoremap <C-u> <C-u>zz
if executable('fzf')
    set rtp+=/opt/homebrew/opt/fzf
    nnoremap <leader><SPACE> :FZF<CR>
endif
if executable('rg')
    set grepprg=rg\ --vimgrep
    nnoremap S :Rg -w -s <C-R><C-W><CR>:cw<CR>
    command! -nargs=+ -complete=file -bar Rg silent! grep! <args>|cwindow|redraw!
    nnoremap \ :Rg<SPACE>
    vnoremap S y:Rg -w \"<C-R>"\"<CR>:cw<CR>
endif

inoremap <C-]> <C-X><C-]>
inoremap <C-F> <C-X><C-F>
inoremap <C-D> <C-X><C-D>
inoremap <C-L> <C-X><C-L>
inoremap <C-O> <C-X><C-O>

vnoremap J :m '>+1<CR>gv=gv
vnoremap K :m '<-2<CR>gv=gv
vnoremap <leader>y "+y
xnoremap <leader>d "_d

" Better looking file/dir browsing via built-in netrw
let g:netrw_banner = 0                  " Get rid of the default help banner at the top
let g:netrw_liststyle = 3               " Use the tree-style listing (can cycle with i)
let g:netrw_browse_split = 4            " When opening a file, use previous window
let g:netrw_altv = 1                    " Split on left
let g:netrw_winsize = 20                " Window size for left split
let g:netrw_fastbrowse = 0              " Never re-use directory listing
let g:netrw_special_syntax = 1          " Special highlighting in netrw based on filetype
augroup VimWindowSettings
    autocmd!
    autocmd FileType netrw setlocal bufhidden=wipe
    autocmd WinLeave * setlocal nocursorline
    autocmd WinEnter * setlocal cursorline
augroup END

inoremap <expr> <Tab> SmartTab()
function! SmartTab() abort
    if pumvisible()
        return "\<C-N>"
    endif

    let word = matchstr(strpart(getline('.'), 0, col('.') - 1), '\S*$')
    if empty(word)
        return "\<Tab>"
    elseif word =~# '/'
        return "\<C-X>\<C-F>"
    elseif !empty(&omnifunc)
        return "\<C-X>\<C-O>"
    endif
    return "\<C-N>"
endfunction

colorscheme evening

set statusline=%f\ %m\ %r
set statusline+=%=
set statusline+=\ %y
set statusline+=\ %{&fileencoding?&fileencoding:&encoding}
set statusline+=\ %l/%L\ %p%%\ 
