local p = {}

local tag_map = {
	['*'] = 'ul',
	['#'] = 'ol'
}

function p.main(frame)
	return p.do_list(frame:getParent().args[1])
end

function p.do_list(s)
	local _s = mw.html.create('')
	local curr_list = _s
	local nesting = {}
	for line in mw.text.gsplit(s, '\r?\n') do
		local start_symbols = string.match(line, '^([#%*]*)')
		if #start_symbols == 0 then
			-- not in a list
			-- close all lists
			curr_list = _s
			if #nesting > 0 then
				_s:allDone()
				_s:newline()
			end
			nesting = {}
			_s:wikitext(line)
			_s:newline()
		else
			for sym_i=1,#start_symbols do
				local sym = string.sub(start_symbols, sym_i, sym_i)
				--mw.log('line: ', line, '; sym_i: ', sym_i, '; sym '..sym, '; nesting[sym_i] '..tostring(nesting[sym_i]), 'cmp '..tostring(sym == nesting[sym_i]), '; #nesting: ', #nesting, '; nesting ', table.concat(nesting, ','))
				if nesting[sym_i] ~= nil and sym == nesting[sym_i] then
					--mw.log('same symbol')
					-- we have the same symbol so do nothing
				else
					-- different symbol, close any more nests and this is now a new list
					local new_nesting = {}
					if #nesting >= sym_i then
						for nest_i, nest in ipairs(nesting) do
							--mw.log('sym_i: ', sym_i, '; nest_i: ', nest_i, '; cmp: ', nest_i < sym_i)
							if nest_i < sym_i then
								table.insert(new_nesting, nest)
							else
								curr_list = curr_list:done()
							end
						end
						nesting = new_nesting
					end
					--mw.log('creating '..tag_map[sym])
					curr_list = curr_list:tag(tag_map[sym])
					table.insert(nesting, sym)
				end
			end
			if #start_symbols < #nesting then
				-- close extra lists
				for nest_i=#start_symbols+1, #nesting do
					nesting[nest_i] = nil
					curr_list = curr_list:done()
				end
			end
			curr_list:tag('li'):wikitext(mw.text.trim(string.sub(line, #start_symbols+1)))
			curr_list:newline()
			--mw.log(' ')
		end
	end
	_s:allDone()
	return _s
end


return p