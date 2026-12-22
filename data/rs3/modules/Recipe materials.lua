--<nowiki>

local p = {}

-- convert some used globals to locals to improve performance
local math = math
local string = string
local table = table
local mw = mw
local expr = mw.ext.ParserFunctions.expr

local commas = require('Module:Addcommas')

--skill#              = <!-- Name of the main skill; Set to None or exclude this parameter if there are no skill requirements --> 
--skill#lvl           = <!-- Level requirement of the first skill -->
--skill#boostable     = <!-- Boostable skill requirement or not; Default is unknown; Fill in with yes or no if known -->
--skill#exp           = <!-- Experience gained for the first skill -->

--mat#                = <!-- Name of the material -->
--mat#quantity        = <!-- (Optional) Quantity of the material; Defaults to 1 -->

--output	          = <!-- Name of the item produced. Note that only output1 will be passed to Bucket -->
--outputquantity      = <!-- (Optional) Quantity of the item produced; defaults to 1 -->

local function stripCommas(str)
	if str == nil then
		return str
	end
	
    str = tostring(str)
    return str:gsub(',', '')
end

local function paramDefaultIfNil(arg, default)
	if arg == nil then
		return default
	else
		return arg
	end
end

local function paramHasContent(arg)
	return string.find(arg or '', '%S')
end

local function paramDefaultTo(arg, default)
	if string.find(arg or '', '%S') then
		return arg
	else
		return default
	end
end

local function getMaterials(args)
	local ret_list = {}
	
	for i = 1, 11, 1 do
		local mat = args['mat' .. i]
		if mat and paramHasContent(mat) then
			table.insert(ret_list, {
				name = mat,
				quantity = paramDefaultIfNil(args['mat' .. i .. 'quantity'], 1),
			} )
		end
	end
	
	return ret_list
end

local function getOutputItem(args)
	return {
		output = paramDefaultTo(args['output'], nil),
		outputQuantity = paramDefaultIfNil(args['outputquantity'], 1),
	}
end

local function getSkillList(args)
	local function getSkillSet(parentTable, num)
		local skill = args['skill' .. num]
		if skill and paramHasContent(skill) then
			table.insert(parentTable, {
				name = skill:gsub("^%l", string.upper),
				level = args['skill' .. num .. 'lvl'],
				boostable = args['skill' .. num .. 'boostable'],
				experience = stripCommas(args['skill' .. num .. 'exp']),
			})
		end
	end
	
	local skillTable = {}
	getSkillSet(skillTable, '')

	for i = 1, 10, 1 do
		getSkillSet(skillTable, i)
	end
	
	return skillTable
end

function p.main(frame)
	local args = frame:getParent().args

	return p._main(
		frame,
		args,
		getOutputItem(args),
		getSkillList(args),
		getMaterials(args))
end

local function generateOutputContent(item)
	if item.output == nil then
		return 'N/A'
	end
	
	local template = '[[File:{0}.png|link={0}]] [[{0}]]'
	local quantity = ''
	if item.outputQuantity > 1 then
		quantity = item.outputQuantity .. ' x '
	end

	return quantity .. string.gsub(template, '{0}', item.output)
end

local function generateSkillsContent(skills)
	local template = '{0} [[File:{1}-icon.png|link={1}]]<br />'
	local cellText = ''
	
	-- Only display the skill if it has a level value.
	-- Some things might reward exp but don't require a level?
	for i, v in ipairs(skills) do
		if v.level then
			local curr = template:gsub('{0}', v.level):gsub('{1}', v.name)
			cellText = cellText .. curr
		end
	end
	
	return cellText
end

local function generateExperienceContent(skills)
	local template = '{0} XP [[File:{1}-icon.png|link={1}]]<br />'
	local cellText = ''
	
	-- Only display the skill if it has an experience value.
	-- Some things require a skill but don't give exp in that skill.
	for i, v in ipairs(skills) do
		if v.experience then
			local curr = template:gsub('{0}', commas._add(v.experience)):gsub('{1}', v.name)
			cellText = cellText .. curr
		end
	end
	
	return cellText
end

local function generateMaterialsContent(materials)
	local template = '{0} x [[File:{1}.png|link={1}|x22px]] [[{1}]]<br />'
	local cellText = ''
	for i, v in ipairs(materials) do
		curr = template:gsub('{0}', v.quantity):gsub('{1}', v.name)
		cellText = cellText .. curr
	end
	
	return cellText
end

local function makeRow(output, skills, materials)
	return mw.html.create('tr')
		:tag('td'):wikitext(generateOutputContent(output)):done()
		:tag('td'):wikitext(generateSkillsContent(skills)):done()
		:tag('td'):wikitext(generateExperienceContent(skills)):done()
		:tag('td'):wikitext(generateMaterialsContent(materials)):done()
end

--
-- Main
--
function p._main(frame, args, output, skills, materials)
	return tostring(makeRow(output, skills, materials))
end

return p