-- Module:Skill_calc/Archaeology/chronotes
local p = {}

local data = mw.loadData('Module:Skill_calc/Archaeology/data')
local collections = data.collections
local lang = mw.getContentLanguage()

-- List of items required for restorations that cannot be gathered from Archaeology material caches
local IGNORED_MATERIALS = {
	["Phoenix feather"] = true,
	["Black mushroom ink"] = true,
	["White candle"] = true,
	["Clockwork"] = true,
	["Rope"] = true,
	["Weapon poison (3)"] = true,
	["Molten glass"] = true,
	["Bronze bar"] = true,
	["Silver bar"] = true,
	["Diamond"] = true,
	["Ruby"] = true,
	["Sapphire"] = true,
	["Emerald"] = true,
	["Dragonstone"] = true,
	["Death rune"] = true,
	["Chaotic spike"] = true
}

local function fnum(x)
	if type(x) == "number" then return lang:formatNum(x) end
	return x
end

local function normalizeName(s)
	s = tostring(s or "")
	s = s:gsub("’", "'"):gsub("‘", "'")
	s = s:gsub("“", '"'):gsub("”", '"')
	s = s:match("^%s*(.-)%s*$")
	return s
end

local function stripDamaged(name)
	name = normalizeName(name)
	return (name:gsub(' ?%(damaged%)', ''))
end

local function artefactChronotes(artefactName)
	local name = stripDamaged(artefactName)
	local art = data.artefacts and data.artefacts[name]
	if art and art.chronotes then
		return tonumber(art.chronotes) or 0
	end
	return 0
end

local function getCollector(name)
	local collector_raw = data.collectors and data.collectors[name] or "Unknown"

	local display = "Unknown"
	if collector_raw ~= "Unknown" then
		if collector_raw:match("Bentnoze") and collector_raw:match("Wartface") then
			display = "[[File:General Bentnoze chathead.png|21x21px|link=General Bentnoze]] [[File:General Wartface chathead.png|21x21px|link=General Wartface]] [[" .. collector_raw .. "]]"
		else
			local chathead_img = collector_raw .. " chathead.png"
			if collector_raw == "Soran" then
				chathead_img = "Soran, Emissary of Zaros chathead.png"
			end
			display = "[[File:" .. chathead_img .. "|21x21px|link=" .. collector_raw .. "]] [[" .. collector_raw .. "]]"
		end
	end

	return collector_raw, display
end

local function collectionCounts(collection)
	local counts = {}
	if not collection or type(collection.arts) ~= "table" then
		return counts
	end
	for _, artName in ipairs(collection.arts) do
		artName = stripDamaged(artName)
		counts[artName] = (counts[artName] or 0) + 1
	end
	return counts
end

-- ---------- artefact -> hotspot sources ----------
local function buildArtefactSources()
	local sources = {}
	for hotspotName, hs in pairs(data.hotspots) do
		if type(hs) == "table" and type(hs.artefacts) == "table" then
			local share = 0
			for _ in ipairs(hs.artefacts) do share = share + 1 end

			for _, a in ipairs(hs.artefacts) do
				local raw = (type(a) == "table") and a[1] or a
				local artName = stripDamaged(raw)
				sources[artName] = sources[artName] or {}
				table.insert(sources[artName], {
					hotspotName = hotspotName,
					hotspot = hs,
					share = share
				})
			end
		end
	end
	return sources
end

local ARTEFACT_SOURCES = buildArtefactSources()

-- ---------- excavation rate models ----------
local function calcHotspotArtefactsPerHour(args, hotspot, hs_name)
	if not hotspot or type(hotspot) ~= "table" then return 0 end

	local e = hotspot.hitpoints
	if (not e) and hotspot.level and hotspot.level > 19 then
		e = (17500/(1+(25*(1.035^(-2*(hotspot.level-20))))))+3000
	end
	if not e or e <= 0 then return 0 end

	local skillcape = args.capeselect or 'None'
	if skillcape == '120 cape' then e = e * 0.9 end

	local activity = tonumber(args.activity) or 86
	local havg = 15 * activity
	local portable = args.portable or "None"
	if portable == "None" or portable == "" then havg = (15 * activity) - ((15 * activity) / 8) end

	local mattockName = args.mattock or "Bronze"
	if mattockName == "" then mattockName = "Bronze" end
	local mattock = data.mattocks and data.mattocks[mattockName] or {Precision = 0}
	local tony = 0
	if mattock.Tony and tonumber(mattock.Tony) == 1 then tony = 0.1 end

	local skillctmp = args.skillchompa or 'None'
	local skillchompa = (data.skillchompa and data.skillchompa[skillctmp]) or {Level = 0, Precision = 0}
	local upgradeKey = args.upgrade or "None"
	local upgrade = (data.upgrade and data.upgrade[upgradeKey]) or 0

	local precision = mattock.Precision or 0
	if skillchompa.Level and mattock.Level and skillchompa.Level > mattock.Level then
		precision = skillchompa.Precision or 0
	end
	precision = precision + upgrade

	local outfittmp = args.outfit or 'None'
	local piecesKey = args.pieces or 'None'
	local pieces = (data.pieces and data.pieces[piecesKey]) or 1
	local masteroutfitbuff = tonumber(pieces) or 1
	if tonumber(pieces) == 1.06 and outfittmp == "Master Archaeologists Outfit" then
		masteroutfitbuff = 1.07
	end

	local flowstate = 1
	if tostring(args.autoscreener) == 'Flow State Relic' then flowstate = 1.2 end

	local monocle = tonumber(args.monocle) or 0
	local prec_monocle = monocle * ((data.monocle or 1.2) - 1)

	local sashbrush = tonumber(args.sashbrush) or 0
	local sash_mult = (data.sashbrush and data.sashbrush.precision_mult) or 1.0
	local prec_sash = sashbrush * (sash_mult - 1)

	local prec_flowstate = flowstate - 1
	local prec_master = masteroutfitbuff - 1

	local pylon = args.pylonroar or "None"
	local pylonprecision = 1
	if pylon == "Pylon active" and hotspot.soil == "Ancient gravel" and hs_name ~= "Venator remains" then 
		pylonprecision = 1.05 
	end
	local prec_pylon = pylonprecision - 1

	local methodInput = (args.method or 'AFK'):lower()
	local methodtmp = 'AFK'
	if methodInput:find('medium') then methodtmp = 'Time Sprite Medium Intensity'
	elseif methodInput:find('high') then methodtmp = 'Time Sprite High Intensity' end

	local cosmic = tostring(args.cosmic) or "None"
	local brooch = tonumber(args.brooch) or 0
	local archaeology_level = tonumber(args.archaeology_level) or 120

	local crit_bonus = 0
	if data.crit_bonus_level and data.crit_bonus then
		for i = 1,4 do
			if archaeology_level >= (data.crit_bonus_level[i] or 999) then
				crit_bonus = (data.crit_bonus[i] or 0) + brooch
			else break end
		end
	end

	local sprite_percneeded, sprite_percgained, sprite_accavg, sprite_accactivetime = 40, 2, 0, 60
	if skillcape ~= 'None' and skillcape ~= '' then sprite_percgained = 3 end
	if cosmic == 'Cosmic accumulator' then sprite_accavg = havg * 0.01 / sprite_accactivetime end

	local sprite_hits_per_crit = sprite_percneeded / (sprite_percgained + sprite_accavg)
	local hits_per_crit = math.ceil(sprite_hits_per_crit)
	local focusperhit = 1 + 1/(4*math.ceil(200/hits_per_crit))
	local spriteprecision = focusperhit * (sprite_hits_per_crit + crit_bonus) / hits_per_crit

	local prec_active = 0
	local dxp = tonumber(args.dxp) or 0

	if methodtmp == "Time Sprite Medium Intensity" then
		prec_active = 0.1
	elseif methodtmp == "Time Sprite High Intensity" then
		if sashbrush == 1 and data.sashbrush then
			local chronal_focus_bonus = 5 * (1/hits_per_crit) * (data.sashbrush.chronal_focus_activation or 0)
			crit_bonus = crit_bonus + chronal_focus_bonus
			spriteprecision = focusperhit * (sprite_hits_per_crit + crit_bonus) / hits_per_crit
		end
		prec_active = spriteprecision - 1
	end

	local baseprecision = precision * (1 + prec_flowstate + prec_monocle + prec_master + prec_sash)
	precision = baseprecision * (1 + prec_pylon + prec_active + dxp)

	if precision <= 0 then return 0 end
	
	local base_gained = (havg / (e / precision)) + (tony * (havg / (e / precision)))
	
	local hasty_str = args.hasty or 'None'
	local hasty_rank = tonumber(hasty_str:match("%d")) or 0
	local lvl20 = tonumber(args.lvl20) or 1
	local hasty_chance = (hasty_rank * 0.01) * lvl20
	local hasty_art_mult = 1 + (2 * hasty_chance)
	
	local waterfiend = tonumber(args.waterfiend) or 0
	local wf_mult = 1 + (0.05 * waterfiend)

	return base_gained * hasty_art_mult * wf_mult
end

local function calcMaterialRatePerHour(args, hotspot, hs_name)
	local activity = tonumber(args.activity) or 86
	local havg = 15 * activity
	local portable = args.portable or "None"
	if portable == "None" or portable == "" then havg = havg - (havg / 8) end

	local mattockName = args.mattock or "Bronze"
	if mattockName == "" then mattockName = "Bronze" end
	local mattock = data.mattocks and data.mattocks[mattockName] or {Focus = 0}
	local focus = mattock.Focus or 0
	local s = 0.21 + (focus * 0.0111)

	local outfittmp = args.outfit or 'None'
	local piecesKey = args.pieces or 'None'
	local pieces = (data.pieces and data.pieces[piecesKey]) or 1
	local masteroutfitbuff = 1
	
	if outfittmp ~= 'None' then
		masteroutfitbuff = tonumber(pieces) or 1
		if masteroutfitbuff == 1.06 and outfittmp == "Master Archaeologists Outfit" then
			masteroutfitbuff = 1.07
		end
	end

	local sashbrush = tonumber(args.sashbrush) or 0
	local sash_mult = (data.sashbrush and data.sashbrush.success_mult) or 1.0
	local sash_success = sashbrush * (sash_mult - 1)

	local methodInput = (args.method or 'AFK'):lower()
	local spritesuccesschance = 0
	if methodInput:find('high') then
		local skillcape = args.capeselect or 'None'
		local cosmic = tostring(args.cosmic) or "None"
		local sprite_percneeded, sprite_percgained, sprite_accavg = 40, 2, 0
		if skillcape ~= 'None' and skillcape ~= '' then sprite_percgained = 3 end
		if cosmic == 'Cosmic accumulator' then sprite_accavg = havg * 0.01 / 60 end
		local sprite_hits_per_crit = sprite_percneeded / (sprite_percgained + sprite_accavg)
		spritesuccesschance = 1 / sprite_hits_per_crit
	end

	s = (s + spritesuccesschance) * (1 + (masteroutfitbuff - 1) + sash_success)
	
	-- BUGFIX: Sandbox the Osseus Roar material buff so it only applies to Orthen (Volcanic ash)
	-- Daemonheim hotspots also drop Volcanic Ash but do not benefit from Osseus Roar
	local DAEMONHEIM_HOTSPOTS = {
		["Castle hall rubble"] = true,
		["Tunnelling equipment repository"] = true,
		["Botanical reserve"] = true,
		["Communal space"] = true,
		["Projection space"] = true,
		["Security booth"] = true,
		["Traveller's station"] = true
	}
	
	local roar = 1
	if hotspot and args.pylonroar == "Osseus Roar" and hotspot.soil == "Volcanic ash" and not DAEMONHEIM_HOTSPOTS[hs_name] then
		roar = 1.1
	end
	
	local manual = tonumber(args.manual) or 1
	local materialboosts = 1 + (roar - 1) + (manual - 1) + (((data.sashbrush and data.sashbrush.doublemat_chance) or 1.1) - 1) * sashbrush
	
	local hasty_str = args.hasty or 'None'
	local hasty_rank = tonumber(hasty_str:match("%d")) or 0
	local lvl20 = tonumber(args.lvl20) or 1
	local hasty_chance = (hasty_rank * 0.01) * lvl20
	local hasty_mat_mult = 1 - hasty_chance
	
	local waterfiend = tonumber(args.waterfiend) or 0
	local wf_mult = 1 + (0.05 * waterfiend)

	return (havg * s * materialboosts) * hasty_mat_mult * wf_mult
end

-- Collection Camp-Time & Bottleneck logic
local function collectionMetrics(args, collection, doCaches)
	local items = collectionCounts(collection)
	if next(items) == nil then return 0, 0, 0, 0 end

	local alevel = tonumber(args.archaeology_level) or 120

	local best_hotspot_for_art = {}
	local accessible_count = 0
	local total_arts = 0
	local collection_req_level = 0

	-- 1. Find the best hotspot for each artefact
	for art, need in pairs(items) do
		total_arts = total_arts + 1
		local srcs = ARTEFACT_SOURCES[art]
		local best_rate = 0
		local best_hs_name = nil
		local art_req_level = math.huge

		if srcs then
			-- Calculate absolute minimum level to access this artefact
			for _, s in ipairs(srcs) do
				local hs_level = s.hotspot.level or 1
				if hs_level < art_req_level then art_req_level = hs_level end
			end
			if art_req_level > collection_req_level then collection_req_level = art_req_level end

			-- Scan for the best accessible hotspot
			for _, s in ipairs(srcs) do
				local hs_level = s.hotspot.level or 1
				if alevel >= hs_level then
					local gg = calcHotspotArtefactsPerHour(args, s.hotspot, s.hotspotName)
					local rate = gg / (s.share or 1)
					if rate > best_rate then
						best_rate = rate
						best_hs_name = s.hotspotName
					end
				end
			end

			if best_hs_name then
				accessible_count = accessible_count + 1
			else
				-- If inaccessible, simulate farming the lowest requirement hotspot utilizing the player's current stats 
				-- to prevent an artificially inflated unachievable rate.
				for _, s in ipairs(srcs) do
					local hs_level = s.hotspot.level or 1
					if hs_level == art_req_level then
						local gg = calcHotspotArtefactsPerHour(args, s.hotspot, s.hotspotName)
						local rate = gg / (s.share or 1)
						if rate > best_rate then
							best_rate = rate
							best_hs_name = s.hotspotName
						end
					end
				end
			end
		end
		
		local hs_data = nil
		if best_hs_name then
			hs_data = data.hotspots[best_hs_name]
		else
			best_hs_name = "MissingData_" .. art 
		end
		
		if best_rate <= 0 then best_rate = 0.0001 end 
		best_hotspot_for_art[art] = { name = best_hs_name, rate = best_rate, hotspot = hs_data }
	end

	-- 2. Determine exact hours camped at each hotspot to satisfy requirements
	local time_at_hotspot = {}
	for art, need in pairs(items) do
		local hs_info = best_hotspot_for_art[art]
		local hs_name = hs_info.name
		local time_needed = need / hs_info.rate
		if not time_at_hotspot[hs_name] or time_needed > time_at_hotspot[hs_name].time then
			time_at_hotspot[hs_name] = { time = time_needed, hotspot = hs_info.hotspot }
		end
	end

	-- 3. Calculate total time excavating and passive materials gained during that time
	local t_excavate = 0
	local mats_gained = {}

	for hs_name, info in pairs(time_at_hotspot) do
		t_excavate = t_excavate + info.time
		local hs = info.hotspot
		if hs and hs.materials then
			-- Calculate the specific material gathering rate for THIS hotspot
			local hs_mat_rate = calcMaterialRatePerHour(args, hs, hs_name)
			
			local total_weight = 0
			for _, m in ipairs(hs.materials) do total_weight = total_weight + m[2] end
			for _, m in ipairs(hs.materials) do
				local m_name = m[1]
				local weight = m[2]
				local mats_per_hour = hs_mat_rate * (weight / total_weight)
				mats_gained[m_name] = (mats_gained[m_name] or 0) + (mats_per_hour * info.time)
			end
		end
	end

	-- 4. Calculate cache deficit gathering time (if opted in)
	local t_cache = 0
	if doCaches then
		-- Generic cache rate does not get Hotspot-specific buffs like Roar
		local cache_mat_rate = calcMaterialRatePerHour(args, nil, nil)
		
		local pres_str = args.preservationist or 'None'
		local pres_rank = tonumber(pres_str:match("%d")) or 0
		local lvl20 = tonumber(args.lvl20) or 1
		local pres_chance = (pres_rank * 0.01) * lvl20
		
		local mats_req = {}
		for art, need in pairs(items) do
			local artData = data.artefacts[art]
			if artData and artData.mats then
				local need_to_restore = need * (1 - pres_chance)
				for m_name, m_amt in pairs(artData.mats) do
					if not m_name:match("damaged") and not IGNORED_MATERIALS[m_name] then
						mats_req[m_name] = (mats_req[m_name] or 0) + (m_amt * need_to_restore)
					end
				end
			end
		end

		for m_name, req in pairs(mats_req) do
			local gained = mats_gained[m_name] or 0
			if req > gained then
				t_cache = t_cache + ((req - gained) / cache_mat_rate)
			end
		end
	end

	local t_total = t_excavate + t_cache
	local cph = 0
	if t_total > 0 then cph = 1 / t_total end
	
	return cph, collection_req_level, accessible_count, total_arts
end

local function chronotesPerCompletion(collection)
	local items = collectionCounts(collection)

	local artefactSum = 0
	for art, count in pairs(items) do
		artefactSum = artefactSum + artefactChronotes(art) * (tonumber(count) or 1)
	end

	local veluciaBonus = tonumber(collection.chronotes) or 0
	return artefactSum, veluciaBonus, artefactSum + veluciaBonus
end

-- ---------- output ----------
function p.main(frame)
	local args = frame:getParent().args
	
	local matsource = args.matsource or "Buy missing"
	local doCaches = (matsource == "Gather from caches")

	local t = mw.html.create('table'):addClass('wikitable sortable')
	local row = t:tag('tr')
	row:tag('th'):wikitext('Collection'):done()
	row:tag('th'):wikitext('Level'):done()
	row:tag('th'):wikitext('Collector'):done()
	row:tag('th'):wikitext('Total chronotes / completion'):done()
	row:tag('th'):wikitext('Collections / hour'):done()
	row:tag('th'):wikitext('Total chronotes / hour'):done()

	local coll_list = {}
	for name, c in pairs(collections) do
		if type(name) == "string" and type(c) == "table" then
			local cph, req_level, access_count, total_arts = collectionMetrics(args, c, doCaches)
			
			if total_arts > 0 then
				local _, _, totalComp = chronotesPerCompletion(c)
				
				local sort_tier = 3 -- Default Red
				if access_count == total_arts then
					sort_tier = 1 -- Green
				elseif access_count > 0 then
					sort_tier = 2 -- Orange
				end
				
				local collector_raw, collector_display = getCollector(name)
				
				table.insert(coll_list, {
					name = name,
					req_level = req_level,
					collector_raw = collector_raw,
					collector_display = collector_display,
					totalComp = totalComp,
					cph = cph,
					total_hr = cph * totalComp,
					access_count = access_count,
					total_arts = total_arts,
					sort_tier = sort_tier
				})
			end
		end
	end

	-- Smart sorting: Tier -> Lowest level -> Alphabetical
	table.sort(coll_list, function(a, b)
		if a.sort_tier ~= b.sort_tier then
			return a.sort_tier < b.sort_tier
		end
		if a.req_level == b.req_level then
			return a.name < b.name
		end
		return a.req_level < b.req_level
	end)

	local chronotes_icon = " [[File:Chronotes.png|21x21px|link=Chronotes]]"

	for _, coll in ipairs(coll_list) do
		local row_class = ""
		if coll.sort_tier == 1 then
			row_class = 'table-bg-green'
		elseif coll.sort_tier == 2 then
			row_class = 'table-bg-yellow'
		else
			row_class = 'table-bg-red'
		end

		-- Pad the sort values so Green always dominates Orange, which dominates Red when sorted Descending
		local sort_base = (4 - coll.sort_tier) * 1000000000

		local r = t:tag('tr'):addClass(row_class)
		
		r:tag('td'):attr('data-sort-value', coll.sort_tier .. "_" .. coll.name)
			:wikitext('[[' .. coll.name .. ']]'):done()
			
		-- We multiply the tier so that Ascending sort places Green -> Orange -> Red
		r:tag('td'):attr('data-sort-value', (coll.sort_tier * 1000) + coll.req_level)
			:wikitext(tostring(coll.req_level)):css('text-align','center'):done()
			
		r:tag('td'):attr('data-sort-value', coll.sort_tier .. "_" .. coll.collector_raw)
			:wikitext(coll.collector_display):done()
		
		r:tag('td'):attr('data-sort-value', sort_base + coll.totalComp)
			:wikitext(fnum(math.floor(coll.totalComp)) .. chronotes_icon)
			:css('text-align','right'):done()
			
		r:tag('td'):attr('data-sort-value', sort_base + coll.cph)
			:wikitext(string.format('%.3f', coll.cph))
			:css('text-align','right'):done()
			
		r:tag('td'):attr('data-sort-value', sort_base + coll.total_hr)
			:wikitext(fnum(math.floor(coll.total_hr)) .. chronotes_icon)
			:css('text-align','right'):done()
	end
	
	local msg = mw.html.create('div')
	
	msg:tag('p'):wikitext(
	  string.format(
		  "Inputs: Archaeology level=%s, Mattock=%s, Activity=%s%% | Material Mode: %s",
		  tostring(args.archaeology_level or "120 (default)"),
		  tostring(args.mattock or "Bronze (default)"),
		  tostring(args.activity or "86 (default)"),
		  matsource
		)
	)
	
	return tostring(msg) .. tostring(t)
end

return p