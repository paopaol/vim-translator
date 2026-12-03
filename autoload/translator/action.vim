" ============================================================================
" FileName: action.vim
" Author: voldikss <dyzplus@gmail.com>
" GitHub: https://github.com/voldikss
" ============================================================================

function! translator#action#window(translations) abort
  let marker = '• '
  let content = []
  " 标题行不能带换行：nvim_buf_set_lines 会把换行写成 NUL
  let header = substitute(a:translations['text'], "\n", ' ', 'g')
  if len(header) > 30
    let header = header[:30] . '...'
  endif
  call add(content, printf('⟦ %s ⟧', header))

  for t in a:translations['results']
    if empty(t.paraphrase) && empty(t.explains)
      continue
    endif
    call add(content, '')
    call add(content, printf('─── %s ───', t.engine))
    if !empty(t.phonetic)
      let phonetic = marker . printf('[%s]', t.phonetic)
      call add(content, phonetic)
    endif
    if !empty(t.paraphrase)
      " 译文保留原文的换行：只有第一行带标记，其余顶格，代码缩进才对得上
      let plines = split(t['paraphrase'], "\n", 1)
      while !empty(plines) && plines[-1] =~# '^\s*$'
        call remove(plines, -1)
      endwhile
      let first = 1
      for pline in plines
        call add(content, (first ? marker : '') . pline)
        let first = 0
      endfor
    endif
    if !empty(t.explains)
      for expl in t.explains
        let expl = translator#util#safe_trim(expl)
        if !empty(expl)
          let explains = marker . expl
          call add(content, explains)
        endif
      endfor
    endif
  endfor
  call translator#logger#log(content)
  call translator#window#open(content)
endfunction

function! translator#action#echo(translations) abort
  let phonetic = ''
  let paraphrase = ''
  let explains = ''

  for t in a:translations['results']
    if !empty(t.phonetic) && empty(phonetic)
      let phonetic = printf('[%s]', t.phonetic)
    endif
    if !empty(t.paraphrase) && empty(paraphrase)
      let paraphrase = substitute(t.paraphrase, "\n", ' ', 'g')
    endif
    if !empty(t.explains) && empty(explains)
      let explains = join(t.explains, ' ')
    endif
  endfor

  let header = substitute(a:translations['text'], "\n", ' ', 'g')
  if len(header) > 30
    let header = header[:30] . '...'
  endif
  call translator#util#echo('Function', header)
  call translator#util#echon('Constant', '==>')
  call translator#util#echon('Type', phonetic)
  call translator#util#echon('Normal', paraphrase)
  call translator#util#echon('Normal', explains)
endfunction

function! translator#action#replace(translations) abort
  for t in a:translations['results']
    if !empty(t.paraphrase)
      let reg_tmp = @a
      let @a = t.paraphrase
      normal! gv"ap
      let @a = reg_tmp
      unlet reg_tmp
      return
    endif
  endfor
  call translator#util#show_msg('No paraphrases for the replacement', 'warning')
endfunction
