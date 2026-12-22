local weaknesses = mw.loadData('Module:Weakness clickpic/data')
local p = {}
local attack_styles = {
	melee = { image = 'Attack-icon', link = 'Melee' },
	ranged = { image = 'Ranged-icon', link = 'Ranged' },
	magic = { image = 'Magic-icon', link = 'Magic' },
	dragonfire = { image = 'Dragonfire icon', link = 'Dragonfire' },
	na = { image = 'Zero weakness icon', link = '', text = 'N/A' },
	typeless = { image = 'Zero weakness icon', link = '', text = 'Typeless' }
}

function clickpic(_wk)
	_wk = string.lower(_wk)
	local w = weaknesses[_wk]
	if w then
		return string.format('[[File:%s|link=%s|30px|%s]]', w.image, w.link, w.text or w.link)
	end
	return nil
end
function clickpic2(_as)
	_as = string.lower(_as)
	local a = attack_styles[_as]
	if a then
		return string.format('[[File:%s.png|link=%s|30px|%s]]', a.image, a.link, a.text or a.link)
	end
	return nil
end

function get(mob, prop)
	local data = bucket('infobox_monster')
		.select(prop)
		.where(bucket.Or({'page_name', mob}, {'page_name_sub', mob}))
		.limit(1)
		.run()
	
	if #data > 0 then
		return data[1][prop]
	end
end

p.main = function(frame)
	return p._main(frame:getParent().args[1])
end
p._main = function(mob)
	local data = get(mob, 'weakness_text')
	if data then
		local ret = {}
		if type(data) == 'string' then
			table.insert(ret, clickpic(data))
		else
			for i,v in ipairs(data) do
				table.insert(ret, clickpic(v))
			end
		end
		if #ret < 1 then
			return 'N/A'
		end
		table.sort(ret)
		return table.concat(ret, '')
	else
		return 'N/A'
	end
end

p.main2 = function(frame)
	return p._main2(frame:getParent().args[1])
end
p._main2 = function(mob)
	local data = get(mob, 'attack_style_text')
	if data then
		local ret = {}
		for i,v in ipairs(data) do
			table.insert(ret, clickpic2(v))
		end
		if #ret < 1 then
			return 'N/A'
		end
		table.sort(ret)
		return table.concat(ret, '')
	else
		return 'N/A'
	end
end
return p