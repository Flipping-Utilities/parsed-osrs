local yesno = require('Module:Yesno')
local params = require('Module:Paramtest')
local commas = require('Module:Addcommas')._add
local currency_image = require('Module:Currency Image')
local var = mw.ext.VariablesLua
local lang = mw.getContentLanguage()
require('Module:Mw.html extension')

local p = {}

local function formatCost(cost)
    if cost == 0 then
        return 'Free'
    elseif cost then
        return commas(cost) ..
            '<span class="dropsline-altval" style="margin-left:0.3em;">[[File:' ..
            currency_image('chronotes', cost) .. '|link=|frameless|20px]]</span>'
    end
end

function p.main(frame)
    local args = frame:getParent().args

    local levels = yesno(var.var('levels', 'no'), false)
    local requirements = yesno(var.var('requirements', 'no'), false)
    local notes = yesno(var.var('notes', 'no'), false)
    local chronotes = yesno(var.var('chronotes', 'no'), false)
    local experience = yesno(var.var('experience', 'no'), false)
    local rewards = yesno(var.var('rewards', 'no'), false)
    local digsites = yesno(var.var('digsites', 'no'), false)

    local name = args.name
    local id = args.id or name
    
    local bucket_data = bucket('infobox_research')
    	.join('infobox_research_details', 'page_name', 'infobox_research_details.page_name')
    	.join('research_notes', 'page_name', 'research_notes.page_name')
    	.select('page_name', 'name', 'dig_site', 'infobox_research_details.level', 'infobox_research_details.experience', 'infobox_research_details.json', 'research_notes.json')
    	.where('page_name', name)
    	.limit(1)
    	.run()

    if #bucket_data == 0 then
    	error("Did not find research data for "..name)
    end
	
    local research = bucket_data[1]
    local raw = research['infobox_research_details.json']
    if raw ~= nil then
        local json = mw.text.jsonDecode(raw)
        for k, v in pairs(json) do
            research[k] = v
        end
    end
    research.notes = mw.text.jsonDecode(research['research_notes.json']).notes

    local rowData = {
        name = {
            wikitext = string.format("[[%s|%s]]", research.page_name, research.name),
            attr = { ["data-sort-value"] = research.name },
        },
        level = research['infobox_research_details.level'],
        requirements = '\n' .. (research.requirements or '') .. '\n',
        notes = lang:ucfirst(research.notes or ''),
        chronotes = {
            css = {
                ["white-space"] = "nowrap",
            },
            class = 'sell-col',
            attr = {
                ['data-sort-value'] = research.chronotes,
                ["data-store-value"] = research.chronotes,
                ["data-store-currency"] = "chronotes",
            },
            wikitext = formatCost(research.chronotes),
        },
        experience = commas(research['infobox_research_details.experience']),
        digsite = string.format("[[%s]]", research.dig_site),
    }

    if research.rewards ~= nil and research.rewards ~= '' then
        rowData.rewards = '\n' .. research.rewards .. '\n'
    else
        rowData.rewards = {
            wikitext = "N/A",
            attr = { ["data-sort-value"] = 0 },
            css = { ['text-align'] = 'center' },
            class = "table-na nohighlight"
        }
    end

    -- build table row to return
    -- column order (from {{ResearchTableHead}}): Name, Dig sites, Levels, Requirements, Notes, Chronotes, Rewards

    local ret = mw.html.create('tr')
    ret
        :td(rowData.name):done()
        :IF(digsites):td(rowData.digsite):done():END()
        :IF(levels):td(rowData.level):done():END()
        :IF(requirements):td(rowData.requirements):done():END()
        :IF(notes):td(rowData.notes):done():END()
        :IF(chronotes):td(rowData.chronotes):done():END()
        :IF(experience):td(rowData.experience):done():END()
        :IF(rewards):td(rowData.rewards):done():END()
    -- data-rowid attribute for lighttables
        :attrIf(params.has_content(id), 'data-rowid', id)
    return ret:allDone()
end

return p