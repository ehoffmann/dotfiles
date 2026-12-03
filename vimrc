" Vim configuration in one file. Sections fold with markers: zM closes them
" all, za toggles one. Code loaded on demand stays in vim/autoload/, and
" overrides that must run after Vim's indent or syntax scripts stay in
" vim/after/.

" Runtime path {{{1
set nocompatible
" Define the leader before any mappings or plugin setup.
let mapleader = " "

" Restart detection on reload. At startup it is not on yet, and turning it off
" would fail on the missing filetypedetect group.
if exists('#filetypedetect')
  filetype off
endif

" Resolve the ~/.vimrc symlink so the runtime follows this checkout.
let s:vim_dir = fnamemodify(resolve(expand('<sfile>:p')), ':h') . '/vim'
" Keep these paths unique when reloading the vimrc.
" Commas need escaping in the list as well as in the :set argument.
let s:runtime_dir = escape(escape(s:vim_dir, ','), ' \')
let s:after_dir = escape(escape(s:vim_dir . '/after', ','), ' \')
execute 'set runtimepath-=' . s:runtime_dir
execute 'set runtimepath-=' . s:after_dir
execute 'set runtimepath^=' . s:runtime_dir
execute 'set runtimepath+=' . s:after_dir

" Options {{{1
set encoding=utf-8
set synmaxcol=1024  " Avoid slow syntax highlighting on very long lines.
set noeb vb t_vb=   " Disable error bell

set number
set ruler
set scrolloff=3
" set scrolloff=999

" Buffer switching behavior
" set hidden
set confirm

" Required for 'git review' custom alias
set tabpagemax=100

" Search {{{2
set incsearch
set showmatch
set ignorecase  " ignore case when searching
set smartcase   " override 'ignorecase' if pattern contains uppercase - ignorecase should be set

" Indentation {{{2
set tabstop=2                   " a tab is two spaces
set shiftwidth=2                " an autoindent (with <<) is two spaces
set expandtab                   " use spaces, not tabs
set backspace=indent,eol,start  " backspace through everything in insert mode

" Wrap {{{2
set wrap                        " wrap lines
set linebreak                   " breaks by word rather than character
set breakindent                 " wrapped line visually indented (same amount as the beginning line)
set showbreak=↪\                " break symbol

" Mouse, views, diff and clipboard {{{2
set mouse=a
if !has('nvim')
  if has('mouse_sgr')
    set ttymouse=sgr
  else
    set ttymouse=xterm2
  endif
endif

" Save folds and cursor without restoring unrelated options or cwd.
set viewoptions=folds,cursor

" Git gutter and diff defaults.
set updatetime=250
set diffopt+=iwhite

" Global ignore
set wildignore+=*/tmp/*,*.so,*.swp,*.zip,*/Cache/*

" Use clipboard. https://stackoverflow.com/a/30691754/1876625
set clipboard^=unnamed,unnamedplus

" Plugins {{{1
" Plugin variables must be set before plug#end() enables filetype plugins.
let g:gutentags_modules = ['ctags']

call plug#begin('~/.vim/plugged')

" Interpret a file by function and cache file automatically, used by
" other plugin
Plug 'MarcWeber/vim-addon-mw-utils'

" Snippets
Plug 'garbas/vim-snipmate'
Plug 'honza/vim-snippets'

" Vifm
Plug 'vifm/vifm.vim', { 'on': ['Vifm', 'EditVifm', 'SplitVifm', 'VsplitVifm', 'DiffVifm', 'TabVifm'] }

" Fern
Plug 'lambdalisue/vim-fern', { 'on': 'Fern' }
Plug 'lambdalisue/vim-fern-git-status', { 'on': 'Fern' }

" Vim script for text filtering and alignment
Plug 'godlygeek/tabular', { 'on': 'Tabularize' }

" Fuzzy file finder
Plug 'junegunn/fzf'
Plug 'junegunn/fzf.vim'

" Comment
Plug 'tomtom/tcomment_vim'

" Some utility functions for VIM
Plug 'tomtom/tlib_vim'

" Ruby support
Plug 'vim-ruby/vim-ruby'

" Required for 'nelstrom/vim-textobj-rubyblock'
Plug 'kana/vim-textobj-user'

" New text objects, al 'a line' and il 'inner line'
Plug 'kana/vim-textobj-line'

" Text objects for indented blocks of lines
Plug 'kana/vim-textobj-indent'

" Ruby text object
Plug 'nelstrom/vim-textobj-rubyblock', { 'for': 'ruby' }

" Indent-level based motion.
Plug 'jeetsukumaran/vim-indentwise'

" Git wrapper
Plug 'tpope/vim-fugitive'
Plug 'shumphrey/fugitive-gitlab.vim'

" GitHub extension for fugitive.vim, GBrowse, hub, completion in commit msg
Plug 'tpope/vim-rhubarb'

" Dot repeat at plugin level
Plug 'tpope/vim-repeat'

" Quoting/parenthesizing made simple
Plug 'tpope/vim-surround'

" Easily search for, substitute, and abbreviate multiple variants of a word
Plug 'tpope/vim-abolish'

" Rails
Plug 'tpope/vim-rails'

" Retro groove color scheme for Vim
Plug 'morhetz/gruvbox'

" Transparent editing of gpg encrypted files
Plug 'jamessan/vim-gnupg'

" Navigate seamlessly between vim and tmux splits
Plug 'christoomey/vim-tmux-navigator'

" Simplifies the transition between multiline and single-line code
Plug 'andrewradev/splitjoin.vim'

" Toggle ruby block with <Leader>b
Plug 'jgdavey/vim-blockle', { 'for': 'ruby' }

" Perform an interactive diff on two blocks of text
Plug 'AndrewRadev/linediff.vim', { 'on': ['Linediff', 'LinediffAdd', 'LinediffLast', 'LinediffPick', 'LinediffReset', 'LinediffMerge'] }

" A git diff in the gutter (sign column), stages/undoes hunks and partial hunks.
Plug 'airblade/vim-gitgutter'

" Tags
Plug 'ludovicchabant/vim-gutentags'

" Plugin variables {{{2
let g:fern#default_hidden = 1
let g:fern#drawer_width = 40
let g:tmux_navigator_disable_when_zoomed = 1
let g:snipMate = {'snippet_version': 1}

" Syntax
let g:ruby_space_errors = 1
let g:ruby_operators = 1
let g:ruby_pseudo_operators = 1
let g:ruby_line_continuation_error = 1
let g:ruby_global_variable_error = 1
let g:ruby_spellcheck_strings = 1

let g:markdown_fenced_languages = ['c', 'ruby', 'js=javascript', 'json', 'yaml', 'bash=sh', 'html']

let g:fugitive_gitlab_domains = {
      \ 'gitlab.myjungly.com': 'https://gitlab.myjungly.com'
      \ }

" Tags (Gutentags) {{{2
" Keep generated tag files outside repositories.
let g:gutentags_cache_dir = expand('~/.cache/vim/gutentags')

" Explicitly use Universal Ctags.
let g:gutentags_ctags_executable = 'ctags'

" Let Git decide which files belong to the project:
"   -c: tracked files
"   -o: untracked files
"   --exclude-standard: respect .gitignore, .git/info/exclude and global ignore
let g:gutentags_file_list_command = {
      \ 'markers': {
      \   '.git': 'git ls-files -co --exclude-standard'
      \ }
      \ }

" Generate qualified entries such as namespaced classes and scoped methods.
let g:gutentags_ctags_extra_args = ['--extras=+q', '--fields=+nKS']

" Useful if some generated directories contain tracked files.
let g:gutentags_ctags_exclude = [
      \ 'log/*',
      \ 'tmp/*',
      \ 'storage/*',
      \ 'coverage/*',
      \ 'node_modules/*',
      \ 'vendor/*',
      \ 'public/assets/*',
      \ 'public/packs/*'
      \ ]

" These are defaults, but keeping them explicit documents the behaviour.
let g:gutentags_generate_on_missing = 1
let g:gutentags_generate_on_write = 1
let g:gutentags_background_update = 1

" Jump immediately when unique; show the selection list when ambiguous.
" nnoremap <C-]> g<C-]>

" Open in new tab
nnoremap <leader>] :tab tag <C-R><C-W><CR>

" Open in new split
nnoremap <leader>[ :stag <C-R><C-W><CR>

" Useful native commands:
" CTRL-]          Jump to definition; mapped above
" g]              Always show all matching tags
" CTRL-T          Return through the tag stack
" :tags           Display the current tag stack
" :tnext          Next matching tag
" :tprevious      Previous matching tag
" CTRL-W g CTRL-] Open the definition in a split
"
" Vim maintains a real tag stack, so CTRL-T is preferable to relying exclusively on CTRL-O
"
" A Normal workflow would be:
"
" CTRL-]       Symbol directly under cursor
" g]           Inspect ambiguous definitions
" :Tags Foo    Search for an approximately known class or method
" :BTags       Browse the structure of a large current file
" CTRL-T       Return

" Rails projections {{{2
" - Navigation between services and specs
" - Navigation controller and request specs
" - typing `:Efactory user` will open the user factory
"
let g:rails_projections = {
      \  "app/services/*_service.rb": {
      \    "command": "service",
      \    "template":
      \      ["module {camelcase|capitalize|dirname}",
      \       "  class {camelcase|capitalize|basename}Service",
      \       "    def call",
      \       "    end",
      \       "  end",
      \       "end"],
      \    "test": [
      \      "spec/services/{}_service_spec.rb"
      \    ]
      \  },
      \  "app/controllers/*_controller.rb": {
      \    "test": [
      \      "spec/requests/{}_spec.rb",
      \      "spec/requests/{}/index_spec.rb",
      \      "spec/requests/{}/create_spec.rb",
      \      "spec/requests/{}/show.rb",
      \      "spec/requests/{}/update_spec.rb",
      \      "spec/requests/{}/update_published.rb",
      \      "spec/requests/{}/delete_spec.rb",
      \    ]
      \  },
      \  "spec/requests/*_spec.rb": {
      \    "alternate": "app/controllers/{}_controller.rb",
      \  },
      \  "spec/requests/*/index_spec.rb": {
      \    "alternate": "app/controllers/{}_controller.rb",
      \  },
      \  "spec/requests/*/create_spec.rb": {
      \    "alternate": "app/controllers/{}_controller.rb",
      \  },
      \  "spec/requests/*/show_spec.rb": {
      \    "alternate": "app/controllers/{}_controller.rb",
      \  },
      \  "spec/requests/*/update_spec.rb": {
      \    "alternate": "app/controllers/{}_controller.rb",
      \  },
      \  "spec/requests/*/update_published_spec.rb": {
      \    "alternate": "app/controllers/{}_controller.rb",
      \  },
      \  "spec/requests/*/destroy_spec.rb": {
      \    "alternate": "app/controllers/{}_controller.rb",
      \  },
      \  "spec/factories/*_factory.rb": {
      \    "command": "factory",
      \    "affinity": "collection",
      \    "alternate": "app/models/%i.rb",
      \    "related": "db/schema.rb#%s",
      \    "test": "spec/models/%i_spec.rb",
      \    "template": "FactoryGirl.define do\n  factory :%i do\n  end\nend",
      \    "keywords": "factory sequence"
      \  }
      \}

" End of plugin list {{{2
call plug#end()

" Vim's built-in debugger, loaded on first :Termdebug invocation.
let g:termdebug_config = {
      \ 'wide': 1,
      \ 'variables_window': v:true,
      \ 'variables_window_height': 12,
      \ 'disasm_window': v:false,
      \ 'disasm_window_height': 1,
      \ 'popup': 1,
      \ 'sign': '>>',
      \}

function! s:load_termdebug(bang, args) abort
  delcommand Termdebug
  packadd termdebug
  execute 'Termdebug' . (a:bang ? '!' : '') . (empty(a:args) ? '' : ' ' . a:args)
endfunction

if !exists(':Termdebug')
  command! -bang -nargs=* -complete=file Termdebug call s:load_termdebug(<bang>0, <q-args>)
endif

filetype plugin indent on
runtime macros/matchit.vim
syntax on

" Appearance {{{1
" Solarized (manual install from https://github.com/altercation/vim-colors-solarized/tree/master#option-1-manual-installation
" set background=dark
" let g:solarized_diffmode="high"
" let g:solarized_diffmode="low"
" colorscheme solarized

" Fix issue with spell check and solarized " https://github.com/altercation/vim-colors-solarized/issues/195
" set t_Cs=

" Gruvbox
" Vim only sets the true-color codes for xterm-like terminals; tmux reports
" tmux-256color, so set them there too.
if &term =~# '^\%(tmux\|screen\)'
  let &t_8f = "\<Esc>[38;2;%lu;%lu;%lum"
  let &t_8b = "\<Esc>[48;2;%lu;%lu;%lum"
endif
set termguicolors
let g:gruvbox_italic=1
set background=light
colorscheme gruvbox
" let g:gruvbox_number_column='bg2'
" let g:gruvbox_color_column='bg3'

" Match fzf and its bat previews to the cream editor palette.
let g:fzf_colors = {
      \ 'fg': ['fg', 'Normal'],
      \ 'bg': ['bg', 'Normal'],
      \ 'fg+': ['fg', 'Normal'],
      \ 'bg+': ['bg', 'CursorLine'],
      \ 'query': ['fg', 'Normal'],
      \ 'input-bg': ['bg', 'Normal'],
      \ 'preview-fg': ['fg', 'Normal'],
      \ 'preview-bg': ['bg', 'Normal'],
      \ 'hl': ['fg', 'Statement'],
      \ 'hl+': ['fg', 'Statement'],
      \ 'info': ['fg', 'PreProc'],
      \ 'border': ['fg', 'Comment'],
      \ 'prompt': ['fg', 'Conditional'],
      \ 'pointer': ['fg', 'Exception'],
      \ 'marker': ['fg', 'Keyword'],
      \ 'spinner': ['fg', 'Label'],
      \ 'header': ['fg', 'Comment'],
      \ }
let $BAT_THEME = 'gruvbox-light'

" Highlight col 101 and onward
" let &colorcolumn=join(range(101,6999),",")

" Highlight tabs and trailing spaces
set list listchars=tab:→\ ,nbsp:␣,trail:•,precedes:«,extends:»

" Always show a clean status line with buffer path, flags, filetype, and position.
set laststatus=2
let &statusline = ' %f%( %m%)%( %r%)%=%{gutentags#statusline("[","]")}%( %y%)  %l:%c  %p%% '

" Keep gutter styling and transparent background so tmux can tint inactive panes.
function! s:apply_appearance() abort
  highlight! link SignColumn LineNr
  highlight Normal guibg=NONE ctermbg=NONE
  highlight LineNr guibg=NONE ctermbg=NONE
  highlight VertSplit guibg=NONE ctermbg=NONE
endfunction

call s:apply_appearance()
augroup dotfiles_appearance
  autocmd!
  autocmd ColorScheme * call s:apply_appearance()
augroup END

" Mappings {{{1
" F7 switch to cp1252 encoding
nnoremap <F7> :e ++enc=cp1252<CR>

" F8 switch to UTF-8 encoding
nnoremap <F8> :e ++enc=utf-8<CR>

" Clean dirty file
nnoremap <F9> :retab<CR>:%s/\s*$//<CR>

" Search for visually selected text
vnoremap // y/<C-R>"<CR>

" Type "visual" yourself!
nnoremap Q <Nop>

" Swap quotes " for '
nmap <leader>q :s/"/'/g<CR>

" Normalize space between curly (depends on Surround.vim)
nmap <leader>cr cs{}cs}{

" Mark task as done
nmap <leader>x :s/\[ \]/[X]/<CR>

" Select pasted text visually
nnoremap gp `[v`]

" Toggle Fern and reveal the current file.
nnoremap <silent> <Leader>e :Fern . -drawer -toggle -reveal=%<CR>

augroup fern_custom_mappings
  autocmd!
  autocmd FileType fern call s:fern_mappings()
augroup END

function! s:fern_mappings() abort
  " Preview without leaving Fern
  nmap <silent> <buffer> p <Plug>(fern-action-preview)

  " Open file in editor, then return focus to Fern
  nmap <silent> <buffer> o <Plug>(fern-action-open:edit)<C-w>p
endfunction

nnoremap <silent> <leader>v :Vifm %:p:h<CR>

" ============================================================================
"  fzf.vim configuration
" ============================================================================
"
"  COMMANDS                     (add ! for fullscreen, e.g. :Rg!)
"  --------------------------------------------------------------------------
"  :Files [dir]   Project files (hidden files included, .gitignore ignored)
"  :Buffers       Open buffers
"  :History       Recently opened files, including previous sessions
"  :BTags         Tags in current buffer (requires universal-ctags)
"  :BLines        Fuzzy search lines in current buffer (a fuzzy "/")
"  :Lines         Fuzzy search lines in all open buffers (sees unsaved changes)
"  :Rg [pattern]  Run rg once, then fuzzy-filter results with fzf
"                 Extended syntax: 'exact  ^prefix  suffix$  !exclude  a | b
"  :RG [regex]    Live grep: rg is re-run on every keystroke (real regex)
"
"  MAPPINGS
"  --------------------------------------------------------------------------
"  <C-P>          :Files! (fullscreen)
"  <leader>fb     :Buffers
"  <leader>fh     :History
"  <leader>ft     :BTags
"  <leader>fl     :BLines
"  <leader>fL     :Lines
"  <leader>f*     :BLines with word under cursor
"  <leader>rw     :Rg! with word under cursor (fullscreen)
"  <leader>rg     :RG! live grep (fullscreen)
"  <leader>rg     (visual) :Rg! with selection (fullscreen)
"
"  KEYS INSIDE FZF
"  --------------------------------------------------------------------------
"  Ctrl-/         Cycle preview: bottom -> right 80% -> hidden -> default
"  Alt-w          Toggle line wrap in the list (long lines)
"  Alt-j / Alt-k  Scroll preview half page down / up
"  Ctrl-G         (Rg) Toggle matching: content only <-> whole line (path too)
"  Tab            Select line
"  Alt-a / Alt-d  Select all / deselect all
"  Enter          With multiple selections (Rg/RG): send to quickfix list
"                 then e.g.  :cdo s/old/new/g | update
"  Ctrl-T/X/V     Open in tab / split / vsplit
"
" ============================================================================

" ---------- Sources ----------
" Shared rg filtering: hidden files included, .gitignore ignored,
" symlinks followed, .git excluded. ~/.ignore also applies under $HOME.
let s:rg_base = 'rg --hidden --no-ignore-vcs --follow'

" Shared rg command
let s:rg_cmd = s:rg_base
      \ . ' --column --line-number --no-heading --color=always --smart-case'

" Make :Files list the same files :Rg searches.
" Set here, so it only affects Vim, not the shell.
let $FZF_DEFAULT_COMMAND = s:rg_base . ' --files'

" ---------- fzf options ----------
" Shared by all commands
let s:common_opts = [
      \ '--style', 'full',
      \ '--hscroll-off', '50',
      \ '--bind', 'alt-w:toggle-wrap',
      \ '--bind', 'alt-j:preview-half-page-down,alt-k:preview-half-page-up',
      \ '--bind', 'alt-a:select-all,alt-d:deselect-all',
      \ ]

" File lists: Files, Buffers, History
let s:files_opts = s:common_opts + [
      \ '--header', 'C-/ preview · A-w wrap · A-j/k scroll · C-t/x/v tab/split/vsplit',
      \ '--bind', 'ctrl-/:change-preview-window(down,60%,wrap|right,80%,wrap|hidden|)',
      \ ]

" No preview: BTags, BLines, Lines
let s:nopreview_opts = s:common_opts + [
      \ '--header', 'A-w wrap · Tab select',
      \ ]

" Content search: Rg, RG
" +{2}-/2 centers the preview on the matching line
let s:rg_opts = s:common_opts + [
      \ '--delimiter', ':',
      \ '--header', 'C-/ preview · A-w wrap · C-g content/all · A-j/k scroll · Tab select · A-a all',
      \ '--bind', 'ctrl-/:change-preview-window(down,60%,wrap,+{2}-/2|right,80%,wrap,+{2}-/2|hidden|)',
      \ '--bind', 'ctrl-g:change-nth(4..|)',
      \ ]

" Default preview: right side, 55%, wrapped lines
" (no toggle key here: ctrl-/ cycles through layouts instead)
let g:fzf_vim = {}
let g:fzf_vim.preview_window = ['right,55%,wrap']

" ---------- Commands ----------
" Project files
command! -bang -nargs=? -complete=dir Files call fzf#vim#files(
      \ <q-args>, fzf#vim#with_preview({'options': s:files_opts}), <bang>0)

" Open buffers
command! -bar -bang -nargs=? -complete=buffer Buffers call fzf#vim#buffers(
      \ <q-args>,
      \ fzf#vim#with_preview({'options': s:files_opts, 'placeholder': '{1}'}),
      \ <bang>0)

" Recently opened files (including previous sessions)
command! -bang -nargs=* History call fzf#vim#history(
      \ fzf#vim#with_preview({'options': s:files_opts}), <bang>0)

" Tags in current buffer (requires universal-ctags)
command! -bang -nargs=* BTags call fzf#vim#buffer_tags(
      \ <q-args>, {'options': s:nopreview_opts}, <bang>0)

" Lines in current buffer
command! -bang -nargs=* BLines call fzf#vim#buffer_lines(
      \ <q-args>, {'options': s:nopreview_opts}, <bang>0)

" Lines in all open buffers
command! -bang -nargs=* Lines call fzf#vim#lines(
      \ <q-args>, {'options': s:nopreview_opts}, <bang>0)

" Run rg once, then fuzzy-filter with fzf
command! -bang -nargs=* Rg call fzf#vim#grep(
      \ s:rg_cmd . ' -- ' . fzf#shellescape(<q-args>),
      \ fzf#vim#with_preview({'options': s:rg_opts}), <bang>0)

" Live grep: rg re-run on every keystroke
command! -bang -nargs=* RG call fzf#vim#grep2(
      \ s:rg_cmd . ' -- ', <q-args>,
      \ fzf#vim#with_preview({'options': s:rg_opts}), <bang>0)

" ---------- Mappings ----------
" Files / buffers / history
nnoremap <silent> <C-P>      :Files!<CR>
nnoremap <silent> <leader>fb  :Buffers<CR>
nnoremap <silent> <leader>fh  :History<CR>

" Inside buffer(s)
nnoremap <silent> <leader>ft  :BTags<CR>
nnoremap <silent> <leader>fl  :BLines<CR>
nnoremap <silent> <leader>fL  :Lines<CR>
nnoremap          <leader>f*  :BLines <C-R><C-W><CR>

" Project-wide
nnoremap <leader>rw :Rg! <C-R><C-W><CR>
nnoremap <leader>rg :RG!<CR>
vnoremap <leader>rg y:Rg! <C-R>"<CR>

" nnoremap <F5> :w<CR>:silent! :make<CR>:cwindow<CR>
nnoremap <leader>5 :update<CR>:silent! make \| redraw! \| cwindow<CR>
" Keep the Insert-mode shortcut on backslash so typing Space stays immediate.
inoremap <Bslash>5 <Esc>:update<CR>:silent! make \| redraw! \| cwindow<CR>
" inoremap <F5> <Esc>:update<CR>:silent! make \| redraw! \| cwindow<CR>a

" Autocommands {{{1
" hlsearch only when cmd
augroup vimrc-incsearch-highlight
  autocmd!
  autocmd CmdlineEnter [\/\?] :set hlsearch
  autocmd CmdlineLeave [\/\?] :set nohlsearch
augroup END

" Remember each file's folds and cursor position. The modeline and filetype
" settings keep choosing how folds are computed, and an older view saved with
" 'curdir' must not change the working directory.
function! s:load_view() abort
  let l:method = &l:foldmethod
  let l:expr = &l:foldexpr
  let l:marker = &l:foldmarker
  let l:had_local = haslocaldir()
  let l:global_dir = getcwd(-1)
  let l:local_dir = getcwd()
  silent! loadview 1
  if l:had_local
    if getcwd(-1) !=# l:global_dir
      execute 'silent cd ' . fnameescape(l:global_dir)
    endif
    if getcwd() !=# l:local_dir
      execute 'silent lcd ' . fnameescape(l:local_dir)
    endif
  elseif haslocaldir() || getcwd() !=# l:local_dir
    execute 'silent cd ' . fnameescape(l:global_dir)
  endif
  if [&l:foldmethod, &l:foldexpr, &l:foldmarker] !=# [l:method, l:expr, l:marker]
    let &l:foldexpr = l:expr
    let &l:foldmarker = l:marker
    let &l:foldmethod = l:method
  endif
endfunction

function! s:should_remember_view() abort
  return &buftype ==# '' && !empty(expand('%:p'))
        \ && &filetype !=# 'gitcommit' && &filetype !=# 'gitrebase'
        \ && expand('%:t') !~# '^\%(COMMIT_EDITMSG\|MERGE_MSG\|TAG_EDITMSG\|git-rebase-todo\)$'
endfunction

augroup remember_folds
  autocmd!
  autocmd BufWinLeave * if s:should_remember_view() | silent! mkview 1 | endif
  autocmd BufWinEnter * if s:should_remember_view() | call s:load_view() | endif
augroup END

" Refresh the window's matches without accumulating them on every visit.
function! s:highlight_keywords() abort
  for id in get(w:, 'dotfiles_keyword_matches', [])
    silent! call matchdelete(id)
  endfor
  let w:dotfiles_keyword_matches = [
        \ matchadd('Error', 'BROKEN\|WTF', -1),
        \ matchadd('Todo', 'HACK\|BUG\|REVIEW\|FIXME\|TODO\|NOTE', -1),
        \ matchadd('Special', 'DONE', -1),
        \ ]
endfunction

augroup dotfiles_keywords
  autocmd!
  autocmd BufWinEnter * call s:highlight_keywords()
augroup END

" Filetypes {{{1
" Detection {{{2
augroup dotfiles_filetypes
  autocmd!
  autocmd BufNewFile,BufRead Guardfile setfiletype ruby
  " Vim 9.2 detects .env.local as "env"; keep shell highlighting for env files.
  autocmd BufNewFile,BufRead .env.local,*.env.* setlocal filetype=sh
  autocmd BufNewFile,BufRead *.go setfiletype go
augroup END

" Settings {{{2
" Each s:ft_<name>() works like an after/ftplugin script: this FileType
" handler is defined after `filetype plugin on`, so it runs after Vim's
" ftplugins, and the cleanup it registers in b:undo_ftplugin runs when the
" buffer changes filetype. Dotted filetypes apply each part, like ftplugins.
function! s:apply_ftplugins() abort
  for l:name in split(&filetype, '\.')
    if l:name !~# '^\w\+$' || !exists('*s:ft_' . l:name)
      continue
    endif
    let l:guard = 'b:dotfiles_' . l:name . '_settings'
    if exists(l:guard)
      continue
    endif
    execute 'let ' . l:guard . ' = 1'
    call call(function('s:ft_' . l:name), [])
  endfor
endfunction

" Register cleanup for one filetype's settings and its guard variable.
" {commands} are separated by "|" with no space before it: an unmap command
" would include that space in the key it removes. The cleanup runs before the
" standard ftplugin's, so an error there cannot skip it.
function! s:undo_ftplugin(name, commands) abort
  let l:undo = get(b:, 'undo_ftplugin', '')
  let b:undo_ftplugin = a:commands . '|unlet! b:dotfiles_' . a:name . '_settings'
        \ . (empty(l:undo) ? '' : '|' . l:undo)
endfunction

function! s:ft_c() abort
  setlocal tabstop=2 softtabstop=2 shiftwidth=2 expandtab
  setlocal makeprg=make\ -k\ NAME=%:r
  setlocal errorformat=%f:%l:%c:\ %m
  call s:undo_ftplugin('c',
        \ 'setlocal tabstop< softtabstop< shiftwidth< expandtab< makeprg< errorformat<')
endfunction

function! s:ft_fern() abort
  nnoremap <buffer> <silent> <C-h> :TmuxNavigateLeft<CR>
  nnoremap <buffer> <silent> <C-j> :TmuxNavigateDown<CR>
  nnoremap <buffer> <silent> <C-k> :TmuxNavigateUp<CR>
  nnoremap <buffer> <silent> <C-l> :TmuxNavigateRight<CR>
  call s:undo_ftplugin('fern', 'silent! nunmap <buffer> <C-h>'
        \ . '|silent! nunmap <buffer> <C-j>'
        \ . '|silent! nunmap <buffer> <C-k>'
        \ . '|silent! nunmap <buffer> <C-l>')
endfunction

function! s:ft_go() abort
  " Hide tab markers in Go buffers.
  setlocal nolist
  call s:undo_ftplugin('go', 'setlocal list<')
endfunction

function! s:ft_html() abort
  setlocal tabstop=2 softtabstop=2 shiftwidth=2 expandtab
  call s:undo_ftplugin('html', 'setlocal tabstop< softtabstop< shiftwidth< expandtab<')
endfunction

function! s:ft_javascript() abort
  setlocal tabstop=2 softtabstop=2 shiftwidth=2 expandtab
  call s:undo_ftplugin('javascript', 'setlocal tabstop< softtabstop< shiftwidth< expandtab<')
endfunction

function! s:ft_qf() abort
  nnoremap <buffer> gd :call GitQfDiff()<CR>
  nnoremap <buffer> gc :call GitQfReviewCommit()<CR>
  " In work tree reviews, open with GitGutter on the first hunk, previewed.
  nnoremap <buffer> <silent> <CR> :call gitreview#qf_open()<CR>
  " Read marks of review lists: x toggles them, gr shows the files to read.
  nnoremap <buffer> <silent> x :call gitreview#toggle_read(line('.'), line('.'))<CR>
  xnoremap <buffer> <silent> x :<C-u>call gitreview#toggle_read(line("'<"), line("'>"))<CR>
  nnoremap <buffer> <silent> gr :call gitreview#filter_unread()<CR>
  " :ReviewCommits: - returns from a commit's files, <leader>k shows its message.
  nnoremap <buffer> <silent> - :<C-u>call gitreview#up()<CR>
  nnoremap <buffer> <silent> <leader>k :call gitreview#message()<CR>
  " Fuzzy filter with fzf's extended search, such as 'service !spec'.
  nnoremap <buffer> <silent> g/ :call gitreview#fzf()<CR>
  call s:undo_ftplugin('qf', 'silent! nunmap <buffer> gd|silent! nunmap <buffer> gc'
        \ . '|silent! nunmap <buffer> <CR>'
        \ . '|silent! nunmap <buffer> x|silent! xunmap <buffer> x'
        \ . '|silent! nunmap <buffer> gr|silent! nunmap <buffer> g/'
        \ . '|silent! nunmap <buffer> -|silent! nunmap <buffer> <leader>k')
endfunction

function! s:ft_ruby() abort
  setlocal tabstop=2 softtabstop=2 shiftwidth=2 expandtab
  setlocal path+=lib/,app/

  " Workaround: vim-ruby ftplugin resets &l:tags and drops Gutentags' cached
  " tags file. This handler runs after it, so restore the file here.
  "
  " Symptom:
  "   E433: No tags file
  "   E426: Tag not found: ...
  "
  " Diagnosed 2026-09-10.
  if exists('b:gutentags_files') && has_key(b:gutentags_files, 'ctags')
    execute 'setlocal tags+=' . fnameescape(b:gutentags_files.ctags)
  endif
  setlocal iskeyword+=!
  setlocal iskeyword+=?
  " Use Ruby-aware tag navigation with the native tag stack.
  nnoremap <buffer> <silent> <C-]> :call rubytag#jump()<CR>

  " Ruby 1.9 hash: convert from `':test' => 123` to `test: 123`,
  " memo: Colon
  nnoremap <buffer> <leader>hc :s/:\([^ ]*\)\(\s*\)=>/\1:/g<cr>

  " Rocket to Hash convert "id"=>"1" to id: "1",
  " memo: Hash
  nnoremap <buffer> <leader>hh :s/["']\(\w*\)["']\(\s*\)=>\s*/\1: /g<CR>

  " Hash to Rocket id: "1" to "id" => "1"
  " memo: Rocket
  nnoremap <buffer> <leader>hr :s/\(\w*\):\s*/'\1' => /g<CR>

  " Fold all `def`, unfold with zR
  nnoremap <buffer> <leader>fr :g/^\s*def\s/normal zfam<CR>

  call s:undo_ftplugin('ruby',
        \ 'setlocal tabstop< softtabstop< shiftwidth< expandtab< path< tags< iskeyword<'
        \ . '|silent! nunmap <buffer> <C-]>'
        \ . '|silent! nunmap <buffer> <leader>hc'
        \ . '|silent! nunmap <buffer> <leader>hh'
        \ . '|silent! nunmap <buffer> <leader>hr'
        \ . '|silent! nunmap <buffer> <leader>fr')
endfunction

function! s:ft_rust() abort
  setlocal tabstop=2 softtabstop=2 shiftwidth=2 expandtab
  " Save and cargo run in Rust buffers.
  inoremap <buffer> <C-s> <Esc>:update<CR>:! cargo run<CR>
  call s:undo_ftplugin('rust', 'setlocal tabstop< softtabstop< shiftwidth< expandtab<'
        \ . '|silent! iunmap <buffer> <C-s>')
endfunction

function! s:ft_yaml() abort
  setlocal tabstop=2 shiftwidth=2 softtabstop=2 expandtab autoindent
  setlocal foldmethod=indent foldlevel=99
  " indentkeys is set in vim/after/indent/yaml.vim: the YAML indent script
  " sets it after this handler has run.
  call s:undo_ftplugin('yaml',
        \ 'setlocal tabstop< softtabstop< shiftwidth< expandtab< autoindent< foldmethod< foldlevel<')
endfunction

augroup dotfiles_ftplugin
  autocmd!
  autocmd FileType * call s:apply_ftplugins()
augroup END

" Commands {{{1
" Public entry points and small helpers. Substantial implementations load
" from vim/autoload/ on first use. Define commands before .vim.custom so
" project overrides can use them.

" Agent integration {{{2
" Send code to an agent running in another pane of the same tmux window.
function! s:agent_error(message) abort
  echohl ErrorMsg
  echomsg a:message
  echohl None
endfunction

" Run a tmux command; report its error output and return 0 on failure.
function! s:agent_tmux(args, ...) abort
  let l:output = call('system', ['tmux ' . a:args] + a:000)
  if v:shell_error
    call s:agent_error(printf('tmux %s failed: %s', split(a:args)[0],
          \ substitute(l:output, '\n\+$', '', '')))
    return 0
  endif
  return 1
endfunction

function! s:agent_select_pane() abort
  if empty($TMUX)
    call s:agent_error('Vim is not running inside tmux')
    return 0
  endif

  let l:panes = systemlist(
        \ "tmux list-panes -F '#{pane_id} #{pane_index} #{pane_current_command}'")
  if v:shell_error
    call s:agent_error('Unable to list tmux panes')
    return 0
  endif

  " Vim's own pane cannot be the agent.
  call filter(l:panes, '!empty(v:val) && split(v:val)[0] !=# $TMUX_PANE')
  if empty(l:panes)
    call s:agent_error('No other tmux pane in this window')
    return 0
  endif

  let l:menu = ['Select agent pane:']
  for l:i in range(len(l:panes))
    call add(l:menu, printf('%d. %s', l:i + 1, l:panes[l:i]))
  endfor

  let l:choice = inputlist(l:menu)
  if l:choice < 1 || l:choice > len(l:panes)
    return 0
  endif

  let g:agent_pane = split(l:panes[l:choice - 1])[0]
  echomsg 'Agent pane: ' . g:agent_pane
  return 1
endfunction

function! s:agent_explain(first, last) abort
  if !exists('g:agent_pane') && !s:agent_select_pane()
    return
  endif

  let l:file = empty(expand('%')) ? '[No Name]' : expand('%:.')
  let l:prompt = printf("Explain this code from %s (lines %d-%d):\n\n%s",
        \ l:file, a:first, a:last, join(getline(a:first, a:last), "\n"))
  let l:target = ' -t ' . shellescape(g:agent_pane)

  " A named buffer keeps the user's tmux paste stack intact. Bracketed paste
  " (-p) keeps newlines from submitting each line of the prompt separately.
  if !s:agent_tmux('load-buffer -b vim-agent -', l:prompt)
    return
  endif
  if !s:agent_tmux('paste-buffer -p -d -b vim-agent' . l:target)
    call system('tmux delete-buffer -b vim-agent')
    return
  endif
  call s:agent_tmux('send-keys' . l:target . ' Enter')
endfunction

command! AgentSelectPane call s:agent_select_pane()
command! -range AgentExplain call s:agent_explain(<line1>, <line2>)

" Git review {{{2
" Public Git review API, including the entry point used by gitmr.
let g:git_review_left = get(g:, 'git_review_left', '')
let g:git_review_right = get(g:, 'git_review_right', '')

function! ReviewGitGutter(base) abort
  return gitreview#gutter(a:base)
endfunction

function! GitReview(...) abort
  return call('gitreview#open', a:000)
endfunction

function! GitQfDiff() abort
  return gitreview#qf_diff()
endfunction

function! GitQfReviewCommit() abort
  return gitreview#qf_commit()
endfunction

command! -nargs=? Review
      \ call ReviewGitGutter(empty(<q-args>) ? 'origin/main' : <q-args>)

command! ReviewLast
      \ let g:gitgutter_diff_base = 'HEAD^' |
      \ GitGutterAll |
      \ GitGutterQuickFix |
      \ copen

command! ReviewEnd
      \ let g:gitgutter_diff_base = '' |
      \ GitGutterAll |
      \ cclose

command! -nargs=+ GitReview call GitReview(<f-args>)

" The branch and its uncommitted changes, from the merge base with origin/main
" or the given ref; gd opens work tree files, and <CR> opens them with
" GitGutter against that merge base.
command! -nargs=? ReviewFiles
      \ call gitreview#files(empty(<q-args>) ? 'origin/main' : <q-args>)

" The commits of the branch since the merge base, then its uncommitted
" changes; <CR> lists the files of one, and - returns to the commits.
command! -nargs=? ReviewCommits
      \ call gitreview#commits(empty(<q-args>) ? 'origin/main' : <q-args>)

" Keep the quickfix entries matching an fzf query, such as 'service !spec'.
command! -nargs=+ ReviewFilter call gitreview#filter(<q-args>)

" Review context from .review/context.json: the annotation at the cursor in
" a popup, every annotation in the location list, marks on their lines, and
" the summary of the whole change in a tab.
command! ReviewContext call reviewcontext#show()
command! ReviewContextList call reviewcontext#list()
command! ReviewContextMarks call reviewcontext#toggle_marks()
command! ReviewSummary call reviewcontext#summary()
nnoremap <silent> <leader>k :ReviewContext<CR>
nnoremap <silent> <leader>K :ReviewSummary<CR>

" Refresh marks when a file is read, or on entering it after the context
" changed. Looking for the file first keeps the implementation unloaded in
" repositories without a review context. findfile() would skip paths that
" match 'wildignore', such as */tmp/*.
function! s:review_context_refresh(force) abort
  " Fugitive blobs, as opened by :GitReview and :MR, map to their work tree file.
  let l:file = expand('%:p')
  if l:file =~# '^fugitive:' && exists('*FugitiveReal')
    let l:file = FugitiveReal(l:file)
  elseif !empty(&buftype)
    return
  endif
  if !filereadable(l:file)
    return
  endif
  let l:dir = fnamemodify(resolve(l:file), ':h')
  let l:context = ''
  while empty(l:context)
    if filereadable(l:dir . '/.review/context.json')
      let l:context = l:dir . '/.review/context.json'
    elseif fnamemodify(l:dir, ':h') ==# l:dir
      break
    endif
    let l:dir = fnamemodify(l:dir, ':h')
  endwhile
  if empty(l:context) && !exists('b:review_context_mtime')
    return
  endif
  if a:force || getftime(l:context) != get(b:, 'review_context_mtime', -2)
    call reviewcontext#marks(bufnr('%'))
  endif
endfunction

augroup dotfiles_review_context
  autocmd!
  autocmd BufReadPost * call s:review_context_refresh(1)
  autocmd BufEnter * call s:review_context_refresh(0)
augroup END

" GitLab MR selector; reuses GitReview and the quickfix gd/gc mappings above.
if exists(':GitMRs') == 2
  delcommand GitMRs
endif
command! -nargs=? -complete=customlist,gitmr#complete MR call gitmr#open(<q-args>)

" Markdown preview {{{2
function! Glow() abort
  return glow#open()
endfunction

command! Glow call Glow()

" Navigation {{{2
function! Tabs() abort
  return navigation#tabs()
endfunction

function! Today() abort
  return navigation#today()
endfunction

command! Tabs call Tabs()
command! Today call Today()

" Ruby tools {{{2
function! OpenRubyAPI() abort
  return rubytools#api()
endfunction

function! OpenCorrespondingSpec() abort
  return rubytools#spec()
endfunction

command! OpenSpec call OpenCorrespondingSpec()

" Project override {{{1
" Keep the existing per-project override, after personal preferences.
if filereadable('.vim.custom')
  source .vim.custom
endif

" vim: foldmethod=marker
