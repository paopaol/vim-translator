" ============================================================================
" FileName: util.vim
" Author: voldikss <dyzplus@gmail.com>
" GitHub: https://github.com/voldikss
" ============================================================================

function! translator#util#echo(group, msg) abort
  if a:msg == '' | return | endif
  execute 'echohl' a:group
  echo a:msg
  echon ' '
  echohl NONE
endfunction

function! translator#util#echon(group, msg) abort
  if a:msg == '' | return | endif
  execute 'echohl' a:group
  echon a:msg
  echon ' '
  echohl NONE
endfunction

function! translator#util#show_msg(message, ...) abort
  if a:0 == 0
    let msg_type = 'info'
  else
    let msg_type = a:1
  endif

  if type(a:message) != 1
    let message = string(a:message)
  else
    let message = a:message
  endif

  call translator#util#echo('Constant', '[vim-translator]')

  if msg_type == 'info'
    call translator#util#echon('Normal', message)
  elseif msg_type == 'warning'
    call translator#util#echon('WarningMsg', message)
  elseif msg_type == 'error'
    call translator#util#echon('Error', message)
  endif
endfunction

function! translator#util#pad(text, width, char) abort
  let padding_size = (a:width - strdisplaywidth(a:text)) / 2
  let padding = repeat(a:char, padding_size / strdisplaywidth(a:char))
  let padend = repeat(a:char, (a:width - strdisplaywidth(a:text)) % 2)
  let text = padding . a:text . padding
  if a:width >= strdisplaywidth(text) + strdisplaywidth(padend)
    let text .= padend
  endif
  return text
endfunction

function! translator#util#fit_lines(linelist, width) abort
  for i in range(len(a:linelist))
    let line = a:linelist[i]
    if match(line, '───') == 0 && a:width > strdisplaywidth(line)
      let a:linelist[i] = translator#util#pad(a:linelist[i], a:width, '─')
    elseif match(line, '⟦') == 0 && a:width > strdisplaywidth(line)
      let a:linelist[i] = translator#util#pad(a:linelist[i], a:width, ' ')
    endif
  endfor
  return a:linelist
endfunction

function! translator#util#visual_select(range, line1, line2) abort
  if a:range == 0
    return expand('<cword>')
  elseif a:range == 1
    return getline('.')
  endif

  " getregion() 按 visualmode() 处理字符/行/块三种选区：块选区只取列范围内
  " 的内容，不会把没选中的列也发出去；多行之间用换行保留行结构。
  if !exists('*getregion')
    return join(getline(a:line1, a:line2), "\n")
  endif
  let region = getregion(getpos("'<"), getpos("'>"), {'type': visualmode()})
  if empty(region)
    call translator#util#show_msg('No lines were selected', 'error')
    return ''
  endif

  let lines = []
  for line in region
    call add(lines, substitute(line, '\s\+$', '', ''))
  endfor
  return join(lines, "\n")
endfunction

function! translator#util#safe_trim(text) abort
  return substitute(a:text,'\%#=1^[[:space:]]\+\|[[:space:]]\+$', '', 'g')
endfunction

function! translator#util#text_proc(text) abort
  " 换行要留着：多行选区靠它按行翻回来
  let text = substitute(a:text, "\r\n", "\n", 'g')
  let text = substitute(text, '^\_s\+', '', '')
  let text = substitute(text, '\_s\+$', '', '')
  " 文本是按 argv 传给 python 的，不经过 shell，不用转义引号
  let text = printf('"%s"', text)
  return text
endfunction
