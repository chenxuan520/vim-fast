
func! s:HppCppturn()
	let s:type=split(expand('%:p'),'\.')[-1]
	let s:way=split(expand('%:p'),'\.')
	let s:name=""
	for s:temp in s:way
		if s:temp=='hpp'||s:temp=='cpp'
			continue
		endif
		let s:name =s:name.s:temp.'.'
	endfor
	if s:type=='hpp'||s:type=='h'
		if filereadable(s:name . 'c')
			let s:name=s:name.'c'
		else
			let s:name=s:name.'cpp'
		endif
	elseif s:type=='cpp'||s:type=='c'
		if filereadable(s:name . 'h')
			let s:name=s:name.'h'
		else
			let s:name=s:name.'hpp'
		endif
	endif
	let @s=s:name
endfunc

nnoremap <silent><buffer><space>xc  :call <sid>HppCppturn()<cr>:e <c-r>=@s<cr><cr>

if exists('g:did_coc_loaded')
	nnoremap <silent><buffer><space>xc :CocCommand clangd.switchSourceHeader<cr>
	" auto format
	augroup CppFormat
		autocmd!
		autocmd BufWritePre *.cpp,*.hpp,*.h,*.c silent! call CocAction('format')
	augroup END
endif

func! s:Enter()
	let s:str=getline('.')
	let s:col=col('.')-2
	while s:str[s:col]==' '||s:str[s:col]==nr2char(9)
		let s:col-=1
		if s:col<=0
			break
		endif
	endwhile
	if s:col<=0
		return "\<cr>"
	endif
	if s:str[s:col]=='{'||s:str[s:col]==';'||s:str[s:col]=='>'||s:str[0]=='#'
				" \||s:str[s:col]==')'
		return "\<cr>"
	endif
	return ";\<cr>"
endfunc

if get(g:,"cpp_enter",0)
	inoremap <silent><expr><buffer><c-m> <sid>Enter()
endif

" for popup menu
func CppMenu()
	unmenu PopUp
	call MouseConfig()
endfunc
let g:rightmouse_popupmenu['cpp']=function("CppMenu")
