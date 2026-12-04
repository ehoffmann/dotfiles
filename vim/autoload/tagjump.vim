" Tag navigation with Ruby scope resolution, fzf disambiguation, and native
" tag-stack support.

function! s:error(message) abort
  echohl ErrorMsg
  echomsg a:message
  echohl None
endfunction

function! s:ruby_nesting() abort
  let l:nesting = []
  let l:lnum = line('.')
  let l:ind = indent(l:lnum)
  for l:l in range(l:lnum - 1, 1, -1)
    let l:m = matchlist(getline(l:l), '^\s*\%(module\|class\)\s\+\([A-Z][A-Za-z0-9_:]*\)')
    if !empty(l:m) && indent(l:l) < l:ind
      call extend(l:nesting, split(l:m[1], '::'), 0)
      let l:ind = indent(l:l)
      if l:ind == 0
        break
      endif
    endif
  endfor
  return l:nesting
endfunction

function! s:ruby_identifier() abort
  let l:line = getline('.')
  let l:col = col('.') - 1
  if l:col >= len(l:line) || l:line[l:col] !~# '[A-Za-z0-9_!?]'
    return exists('*RubyCursorIdentifier') ? RubyCursorIdentifier() : expand('<cword>')
  endif
  let l:left = l:col > 0 ? matchstr(l:line[: l:col - 1], '[A-Za-z0-9_]*$') : ''
  let l:right = matchstr(l:line[l:col :], '^[A-Za-z0-9_]*[!?]\?')
  let l:ident = l:left . l:right
  if empty(l:ident) || l:ident =~# '^[!?]$'
    return exists('*RubyCursorIdentifier') ? RubyCursorIdentifier() : expand('<cword>')
  endif
  let l:start = l:col - len(l:left)
  let l:before = l:start > 0 ? l:line[: l:start - 1] : ''
  let l:qual = matchstr(l:before,
        \ '\%(^\|[^A-Za-z0-9_:.]\)\zs\%(::\)\?\%([A-Z][A-Za-z0-9_]*::\)*\%([A-Z][A-Za-z0-9_]*\.\)\?$')
  return l:qual . l:ident
endfunction

function! s:tag_scope(tag, is_ruby) abort
  for l:field in ['module', 'class', 'namespace', 'struct', 'interface', 'enum']
    if has_key(a:tag, l:field) && !empty(a:tag[l:field])
      return a:tag[l:field]
    endif
  endfor
  " Universal Ctags can attach Ruby 3 endless methods to a 'method' scope
  " (e.g. method:Qgis.Import.failed_ids_for); recover the leading class/module.
  if a:is_ruby && has_key(a:tag, 'method') && !empty(a:tag.method)
    let l:consts = []
    for l:seg in split(a:tag.method, '\.')
      if l:seg =~# '^[A-Z]'
        call add(l:consts, l:seg)
      else
        break
      endif
    endfor
    return join(l:consts, '.')
  endif
  return ''
endfunction

function! s:dedupe(tags) abort
  let l:seen = {}
  let l:result = []
  for l:t in a:tags
    let l:key = fnamemodify(l:t.filename, ':p') . ':' . get(l:t, 'line', get(l:t, 'cmd', ''))
    if !has_key(l:seen, l:key)
      let l:seen[l:key] = 1
      call add(l:result, l:t)
    endif
  endfor
  return l:result
endfunction

function! s:compare_items(a, b) abort
  if a:a.rank != a:b.rank
    return a:a.rank - a:b.rank
  endif
  if a:a.path !=# a:b.path
    return a:a.path <# a:b.path ? -1 : 1
  endif
  return a:a.line - a:b.line
endfunction

function! s:rank_tags(tags, scope_ranks, current_file, is_ruby) abort
  let l:default_rank = len(a:scope_ranks) + 2
  let l:same_file_rank = len(a:scope_ranks) + 1
  let l:items = []
  for l:t in a:tags
    let l:scope = s:tag_scope(l:t, a:is_ruby)
    if has_key(a:scope_ranks, l:scope)
      let l:rank = a:scope_ranks[l:scope]
    elseif fnamemodify(l:t.filename, ':p') ==# a:current_file
      let l:rank = l:same_file_rank
    else
      let l:rank = l:default_rank
    endif
    call add(l:items, {
          \ 'tag': l:t,
          \ 'rank': l:rank,
          \ 'path': fnamemodify(l:t.filename, ':.'),
          \ 'line': str2nr(get(l:t, 'line', '0')),
          \ })
  endfor
  call sort(l:items, 's:compare_items')
  return map(l:items, 'v:val.tag')
endfunction

function! s:jump_to(tag, action, origin) abort
  if a:action ==# 'ctrl-t'
    tabnew
  elseif a:action ==# 'ctrl-x'
    split
  elseif a:action ==# 'ctrl-v'
    vsplit
  endif
  call settagstack(win_getid(),
        \ {'items': [{'tagname': a:tag.name, 'from': a:origin}]}, 't')
  if expand('%:p') !=# fnamemodify(a:tag.filename, ':p')
    execute 'edit' fnameescape(a:tag.filename)
  endif
  if has_key(a:tag, 'line')
    execute a:tag.line
  else
    let l:save = &magic | set nomagic
    keeppatterns execute a:tag.cmd
    let &magic = l:save
  endif
  normal! zv
endfunction

function! s:format_lines(tags, is_ruby) abort
  let l:rows = []
  let l:max_kind = 0
  let l:max_scope = 0
  for l:i in range(len(a:tags))
    let l:t = a:tags[l:i]
    let l:kind = get(l:t, 'kind', '')
    let l:scope = s:tag_scope(l:t, a:is_ruby)
    if a:is_ruby && !empty(l:scope)
      let l:scope = substitute(l:scope, '\.', '::', 'g')
    endif
    let l:path = fnamemodify(l:t.filename, ':.')
    let l:lnum = has_key(l:t, 'line') ? '' . l:t.line : ''
    let l:loc = empty(l:lnum) ? l:path : l:path . ':' . l:lnum
    let l:max_kind = max([l:max_kind, strdisplaywidth(l:kind)])
    let l:max_scope = max([l:max_scope, strdisplaywidth(l:scope)])
    call add(l:rows, {
          \ 'idx': l:i,
          \ 'file': l:t.filename,
          \ 'line': empty(l:lnum) ? '1' : l:lnum,
          \ 'kind': l:kind,
          \ 'scope': l:scope,
          \ 'loc': l:loc,
          \ })
  endfor

  let l:lines = []
  for l:r in l:rows
    let l:parts = []
    if l:max_kind > 0
      call add(l:parts, l:r.kind . repeat(' ', l:max_kind - strdisplaywidth(l:r.kind)))
    endif
    if l:max_scope > 0
      call add(l:parts, l:r.scope . repeat(' ', l:max_scope - strdisplaywidth(l:r.scope)))
    endif
    call add(l:parts, l:r.loc)
    call add(l:lines, printf("%d\t%s\t%s\t%s",
          \ l:r.idx, l:r.file, l:r.line, join(l:parts, '  ')))
  endfor
  return l:lines
endfunction

function! s:fzf_sink(tags, origin, lines) abort
  if len(a:lines) < 2
    return
  endif
  let l:action = a:lines[0]
  let l:idx = str2nr(split(a:lines[1], "\t")[0])
  if l:idx < 0 || l:idx >= len(a:tags)
    return
  endif
  call s:jump_to(a:tags[l:idx], l:action, a:origin)
endfunction

function! s:open_fzf(word, tags, origin, is_ruby) abort
  let l:bat = executable('bat') ? 'bat' : (executable('batcat') ? 'batcat' : '')
  let l:preview = !empty(l:bat)
        \ ? l:bat . ' --style=numbers --color=always --highlight-line {3} -- {2}'
        \ : 'nl -ba -- {2}'
  let l:options = [
        \ '--style', 'full',
        \ '--hscroll-off', '50',
        \ '--delimiter', "\t",
        \ '--with-nth', '4',
        \ '--expect', 'ctrl-t,ctrl-x,ctrl-v',
        \ '--prompt', 'Tags (' . a:word . ')> ',
        \ '--header', 'C-/ preview · A-w wrap · A-j/k scroll · C-t/x/v tab/split/vsplit',
        \ '--preview', l:preview,
        \ '--preview-window', 'right,55%,wrap,+{3}-/2',
        \ '--bind', 'ctrl-/:change-preview-window(down,60%,wrap,+{3}-/2|right,80%,wrap,+{3}-/2|hidden|)',
        \ '--bind', 'alt-w:toggle-wrap',
        \ '--bind', 'alt-j:preview-half-page-down,alt-k:preview-half-page-up',
        \ ]
  let l:spec = {
        \ 'source': s:format_lines(a:tags, a:is_ruby),
        \ 'sink*': function('s:fzf_sink', [a:tags, a:origin]),
        \ 'options': l:options,
        \ }
  try
    call fzf#run(exists('*fzf#wrap') ? fzf#wrap('tagjump', l:spec, 1) : l:spec)
  catch /^Vim\%((\a\+)\)\=:E117:/
    execute "normal! g\<C-]>"
  endtry
endfunction

function! s:dispatch(always_pick) abort
  if &buftype ==# 'help'
    execute a:always_pick ? "normal! g]" : "normal! \<C-]>"
    return
  endif

  let l:is_ruby = &filetype ==# 'ruby'
  let l:word = l:is_ruby ? s:ruby_identifier() : expand('<cword>')
  if empty(l:word)
    call s:error('E349: No identifier under cursor')
    return
  endif

  let l:parts = l:is_ruby ? split(l:word, '\%(::\|\.\)') : [l:word]
  if empty(l:parts)
    call s:error('E349: No identifier under cursor')
    return
  endif
  let l:name = l:parts[-1]
  let l:prefix = l:parts[:-2]

  let l:tags = s:dedupe(taglist('\C^' . escape(l:name, '\.*$^~[]') . '$'))
  if empty(l:tags)
    if empty(tagfiles())
      call s:error('E433: No tags file')
    else
      call s:error('E426: Tag not found: ' . l:word)
    endif
    return
  endif

  let l:origin = [bufnr('%')] + getcurpos()[1:]
  let l:current_file = expand('%:p')
  let l:scope_ranks = {}
  let l:scoped = []

  if l:is_ruby
    let l:nest = l:word =~# '^::' ? [] : s:ruby_nesting()
    let l:rank = 0
    for l:n in range(len(l:nest), 0, -1)
      let l:want = join((l:n == 0 ? [] : l:nest[: l:n - 1]) + l:prefix, '.')
      let l:scope_ranks[l:want] = l:rank
      let l:rank += 1
      if empty(l:scoped)
        let l:matches = filter(copy(l:tags), 's:tag_scope(v:val, l:is_ruby) ==# l:want')
        if !empty(l:matches)
          let l:scoped = l:matches
        endif
      endif
    endfor
  endif

  if !a:always_pick
    let l:candidates = !empty(l:scoped) ? l:scoped : l:tags
    if len(l:candidates) == 1
      call s:jump_to(l:candidates[0], '', l:origin)
      return
    endif
    let l:ranked = s:rank_tags(l:candidates, l:scope_ranks, l:current_file, l:is_ruby)
    call s:open_fzf(l:word, l:ranked, l:origin, l:is_ruby)
    return
  endif

  let l:ranked = s:rank_tags(l:tags, l:scope_ranks, l:current_file, l:is_ruby)
  call s:open_fzf(l:word, l:ranked, l:origin, l:is_ruby)
endfunction

function! tagjump#jump() abort
  call s:dispatch(0)
endfunction

function! tagjump#select() abort
  call s:dispatch(1)
endfunction
