local pt = require('Module:Paramtest')
local dt = pt.default_to
local edit = 'Unknown <span class="small plainlinks">'..require('Module:Edit button')()..'</span>'
local p = {}
local lang = mw.getContentLanguage()
local title = mw.title.getCurrentTitle()

function fdate(d)
	return {lang:formatDate('[[j F]] [[Y]]', d), tonumber(lang:formatDate('U', d))}
end

function try_fdate(d)
	local good, val = pcall(fdate, d)
	if good then
		return val
	else
		return nil
	end
end

function cat(x)
	if title.namespace == 0 then
		return '[[Category:'..x..']]'
	end
	return ''
end

function isNo(x)
	local _x = string.lower(x)
	return _x == 'no' or x == 'n' or x == 'n/a'
end

function p.line(frame)
	local args = frame:getParent().args
	local releaseDate = dt(args.start, dt(args.release, ''))
	local releaseUpdateName = dt(args.update, '')
	local removalDate = dt(args['end'], dt(args.removal, ''))
	local removalUpdateName = dt(args.endupdate, dt(args.removalupdate, ''))
	local endtime = dt(args.endtime, '23:59')
	local content = dt(args.content, dt(args.event, ''))
	local notes = dt(args.notes, '')
	
	local start_ts, end_ts, endless = nil, nil, false
	
	local startCellContents, startCellAttrs = '', ''
	if isNo(releaseDate) then
		startCellContents = 'N/A'
		startCellAttrs = 'class="table-na"'
	else
		local t = try_fdate(releaseDate)
		if t == nil then
			startCellContents = edit .. cat('Missing recurring date')
		else
			startCellContents = t[1]
			startCellAttrs = 'data-start-ts="'..tostring(t[2])..'"'
			start_ts = t[2]
			if releaseUpdateName ~= '' then
				startCellContents = startCellContents .. ' [[Update:'..releaseUpdateName..'|Update]]'
			end
		end
	end
	
	local endCellContents, endCellAttrs = '', ''
	if isNo(removalDate) then
		endCellContents = 'N/A'
		endCellAttrs = 'class="table-na"'
		endless = true
	else
		local t = try_fdate(removalDate)
		if t == nil then
			endCellContents = edit .. cat('Missing recurring date')
		else
			endCellContents = t[1]
			endCellAttrs = 'data-end-ts="'..tostring(t[2])..'"'
			end_ts = t[2]
			if removalUpdateName ~= '' then
				endCellContents = endCellContents .. ' [[Update:'..removalUpdateName..'|Update]]'
			end
		end
	end
	
	local contentCellContents, contentCellAttrs = '', ''
	if isNo(content) then
		contentCellContents = 'N/A'
		contentCellAttrs = 'class="table-na"'
	else
		if content == '' then
			contentCellContents = edit
		else
			contentCellContents = content
		end
	end
	if notes ~= '' then
		contentCellContents = contentCellContents .. '\n| ' .. notes
	end
	if start_ts and (end_ts or endless) then
		local now = os.time()
		if now >= start_ts then
			if now <= end_ts or endless then
				contentCellContents = contentCellContents .. cat('Discontinued content that is currently available')
			end
		end
	end
	
	local out = '|-\n| '
	if startCellAttrs ~= '' then
		out = out .. startCellAttrs .. ' | '
	end
	out = out .. startCellContents .. '\n| '
	if endCellAttrs ~= '' then
		out = out .. endCellAttrs .. ' | '
	end
	out = out .. endCellContents .. '\n| '
	if contentCellAttrs ~= '' then
		out = out .. contentCellAttrs .. ' | '
	end
	out = out .. contentCellContents
	return out
end

return p