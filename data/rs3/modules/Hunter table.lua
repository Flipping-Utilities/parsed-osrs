require('Module:Mw.html extension')
local Tables = require('Module:Tables')
local Array = require('Module:Array')
local p = {}

function p.bait()
	local ret = mw.html.create('table')
		:addClass("wikitable sortable sticky-header")

	local b = bucket('recipe')
		.select('page_name', 'uses_material', 'uses_tool', 'production_json')
		.where('uses_skill', '=', "Hunter")
		.where('production_json','!=',bucket.Null())
		.where('Category:Hunter creatures')
	local data = b.run()
	local header = {
		"Creature",
		"Hunter level",
		"Bait"
	}
	Tables._row(ret:tr(), header, true)
	local parsed_data = {}
	for i, line in ipairs(data) do
		local production_json = mw.text.jsonDecode(line.production_json)
		local skill_data = production_json.skills
		skill_data = Array.filter(skill_data, function (skill_table) return skill_table.name == "Hunter" end)[1]
		local hunter_level = skill_data.level
	
		local material
		if line.uses_material then
			if type(line.uses_material) ~= "table" then 
				material = "[["..line.uses_material.."]]"
			else
				local material_table = {}
				for i, material_iter in ipairs(line.uses_material) do
					material_table[i] = "[[".. material_iter.."]]"
				end
				material = table.concat(material_table, ", ")
			end
			if not (string.find(material, " jar", 1, true) or string.find(material, " box", 1, true)) then
				table.insert(parsed_data, {creature="[["..line.page_name.."]]", level=hunter_level, material=material})
			end
		end
	end
	
	local function compare_level(a, b)
	    return tonumber(a.level) < tonumber(b.level)
	end
	
	table.sort(parsed_data, compare_level)
	
	for _, line in ipairs(parsed_data) do

		local row = {
			line.creature,
			line.level,
			line.material
		}
		Tables._row(ret:tr(), row, false)
	end
	return ret
end

function p.creatures()
	local ret = mw.html.create('table')
		:addClass("wikitable sortable sticky-header")

	local b = bucket('recipe')
		.select('page_name', 'page_name_sub', 'uses_material', 'uses_tool', 'production_json')
		.where('uses_skill', '=', "Hunter")
		.where('production_json','!=',bucket.Null())
		.where('Category:Hunter creatures')
        .where(bucket.Not('Category:Event non-player characters'))
	local data = b.run()
	local header = {
		"Creature",
		"Variant",
		"Hunter level",
		"Hunter XP",
		"Trap",
		"Uses material"
	}
	Tables._row(ret:tr(), header, true)
	
    local parsed_data = {}
    for i, line in ipairs(data) do
        local production_json = mw.text.jsonDecode(line.production_json)
        local skill_data = production_json.skills
        skill_data = Array.filter(skill_data, function (skill_table) return skill_table.name == "Hunter" end)[1]
        local hunter_level = skill_data.level
        local hunter_xp = skill_data.experience

		local variant = ""
		if line.page_name_sub and line.page_name ~= line.page_name_sub then
		    local prefix = line.page_name .. "#"
		    if string.sub(line.page_name_sub, 1, #prefix) == prefix then
		        variant = string.sub(line.page_name_sub, #prefix + 1)
		    else
		        variant = line.page_name_sub
		    end
		end
        
		local tool
		if line.uses_tool then
			if type(line.uses_tool) ~= "table" then 
				tool = "[["..line.uses_tool.."]]"
			else
				local tool_table = {}
				for i, tool_iter in ipairs(line.uses_tool) do
					tool_table[i] = "[["..tool_iter.."]]"
				end
				tool = table.concat(tool_table, ", ")
			end
		else
			tool = {text="<small>N/A</small>", class="table-na"}
		end
	
		local material
		if line.uses_material then
			if type(line.uses_material) ~= "table" then 
				material = "[["..line.uses_material.."]]"
			else
				local material_table = {}
				for i, material_iter in ipairs(line.uses_material) do
					material_table[i] = "[[".. material_iter.."]]"
				end
				material = table.concat(material_table, ", ")
			end
		else
			material = {text="<small>N/A</small>", class="table-na"}
		end
		
		-- Not technically guaranteed to have a match every time, so just use table insert
        table.insert(parsed_data, {
            page_name = line.page_name,
            creature = "[["..line.page_name.."]]",
            variant = variant,
            level = hunter_level,
            xp = hunter_xp,
            trap = tool,
            material = material
        })
	end
	
	-- Sort by level then page name
    local function compare(a, b)
        if tonumber(a.level) ~= tonumber(b.level) then
            return tonumber(a.level) < tonumber(b.level)
        end
        return a.page_name < b.page_name
    end
    table.sort(parsed_data, compare)
    
    -- Group by page_name and count for rowspan
    local groups = {}
    local group_order = {}
    for _, line in ipairs(parsed_data) do
        if not groups[line.page_name] then
            groups[line.page_name] = {}
            table.insert(group_order, line.page_name)
        end
        table.insert(groups[line.page_name], line)
    end
	
    for _, page_name in ipairs(group_order) do
        local group = groups[page_name]
        for idx, line in ipairs(group) do
            local tr = ret:tag('tr')
            
            -- First row of group gets the creature cell with rowspan
            if idx == 1 then
                local rowspan = #group
                if rowspan > 1 then
                    tr:tag('td'):attr('rowspan', rowspan):wikitext(line.creature)
                else
                    tr:tag('td'):wikitext(line.creature)
                end
            end
            
            -- Variant column (or N/A if no variant)
            local variant_text = line.variant ~= "" and line.variant or {text="<small>N/A</small>", class="table-na"}
            if type(variant_text) == "string" then
                tr:tag('td'):wikitext(variant_text)
            else
                tr:tag('td'):addClass(variant_text.class):wikitext(variant_text.text)
            end
            
            -- Remaining columns
            local function addCell(value)
                if type(value) == "table" then
                    tr:tag('td'):addClass(value.class):wikitext(value.text)
                else
                    tr:tag('td'):wikitext(tostring(value))
                end
            end
            
            addCell(line.level)
            addCell(line.xp)
            addCell(line.trap)
            addCell(line.material)
        end
    end
    
    return ret
end

function p.main(frame)
	local args = frame:getParent().args
	local kind = (args[1] or 'creatures'):lower()
	local ret = {}
	if kind == 'creatures' then
		ret = p.creatures()
	else
		ret = p.bait()
	end
	return ret
end

return p