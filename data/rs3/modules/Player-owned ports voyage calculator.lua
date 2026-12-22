-- <nowiki>
-- =p.main{voyageMorale = 0, voyageCombat = 20485, voyageSeafaring = 20485}
-- local data = mw.loadData('Module:Player-owned ports voyage calculator/data')
local tables = require('Module:Tables')
local mathMin = math.min

local p = {}

function p.invoke_main(frame)
	return p.main(frame:getParent().args)
end

function p.main(args)
	local voyageMorale = tonumber(args.voyageMorale) or 0
	local voyageCombat = tonumber(args.voyageCombat) or 0
	local voyageSeafaring = tonumber(args.voyageSeafaring) or 0
	if voyageMorale + voyageCombat + voyageSeafaring == 0 then
		return p.render_results(nil)
	end
	
	local commandCentreTiers = {
		["None"] = 1.0,
		["Tier 1"] = 0.97,
		["Tier 2"] = 0.93,
		["Tier 3"] = 0.9
	}
	local commandCentreBonus = commandCentreTiers[args.commandCentreTier] or 1.0
	
	local preBonusVoyageMorale = voyageMorale
	local preBonusVoyageCombat = voyageCombat
	local preBonusVoyageSeafaring = voyageSeafaring
	
	voyageMorale = voyageMorale * commandCentreBonus
	voyageCombat = voyageCombat * commandCentreBonus
	voyageSeafaring = voyageSeafaring * commandCentreBonus
	
	local regions = {
		["The Arc"] = 1,
		["The Skull"] = 2,
		["The Hook"] = 3,
		["The Scythe"] = 4,
		["The Bowl"] = 5,
		["The Pincers"] = 6,
		["The Loop"] = 7,
		["The Shield"] = 8
	}
	local region = regions[args.farthestRegion] or 8
	
	local unlockedCrew = {}
	for i=1,8 do
		local crewUnlock = args["crewUnlock" .. i]
		if crewUnlock == 'true' then
			table.insert(unlockedCrew, i)
		end
	end
	local excludeGolems = args.excludeGolems == 'true'
	
	local crew = get_crew(region, unlockedCrew, excludeGolems)
	local crewNames = crew.names
	local crewLinks = crew.links
	local crewMorale = crew.morale
	local crewCombat = crew.combat
	local crewSeafaring = crew.seafaring
	local crewTraits = crew.traits
	local crewTraitValues = crew.traitValues
	local crewNumber = #crewNames
	
	local rams = get_rams(region)
	local ramNames = rams.names
    local ramsMorale = rams.morale
    local ramsCombat = rams.combat
    local ramsSeafaring = rams.seafaring
    local numRams = 2
    
    local decks = get_decks(region)
    local deckNames = decks.names
    local decksMorale = decks.morale
    local decksCombat = decks.combat
    local decksSeafaring = decks.seafaring
    local numDecks = 3
    
    local hulls = get_hulls(region)
    local hullNames = hulls.names
    local hullsMorale = hulls.morale
    local hullsCombat = hulls.combat
    local hullsSeafaring = hulls.seafaring
    local numHulls = #hullNames
    
    local shipwrights = get_shipwrights(region)
    local shipwrightNames = shipwrights.names
    local shipwrightsMorale = shipwrights.morale
    local shipwrightsCombat = shipwrights.combat
    local shipwrightsSeafaring = shipwrights.seafaring
    local numShipwrights = #shipwrightNames
    
    local captains = get_captains(region)
    local captainNames = captains.names
    local captainsMorale = captains.morale
    local captainsCombat = captains.combat
    local captainsSeafaring = captains.seafaring
    local numCaptains = 3
    
    local bestRam = 0
    local bestDeck1 = 0
    local bestHull = 0
    local bestShipwright = 0
    local bestCaptain = 0
    local bestCrew1 = 0
    local bestCrew2 = 0
    local bestCrew3 = 0
    local bestCrew4 = 0
    local bestCrew5 = 0
    
    local highestMorale = 0
    local highestCombat = 0
    local highestSeafaring = 0
    
    local highestSuccess = 100
	local origVoyageMorale = voyageMorale
	local origVoyageCombat = voyageCombat
	local origVoyageSeafaring = voyageSeafaring
	local divider = math.max(((voyageMorale + voyageCombat + voyageSeafaring) / 10000) - (region / 2), 1.5) -- Somewhat arbitrary formula for start divider value, but this one gives numbers often close to the one we need
	divider = divider - divider % 0.5 -- Truncate to .5 or .0
	-- The loop goes much faster when succes chance is closes to 100%; so we scale the input values 
	while highestSuccess >= 100 and divider > 1 do
		highestSuccess = 0
		highestMorale = 0
		highestCombat = 0
		highestSeafaring = 0
		divider = divider - 0.5
		voyageMorale = origVoyageMorale / divider
		voyageCombat = origVoyageCombat / divider
		voyageSeafaring = origVoyageSeafaring / divider
		
		-- Loops through all ship, captain, crew and port setup combinations
		---- Rams / figureheads
	    for ramIndex=1,numRams do
	        local sumMorale = ramsMorale[ramIndex]
	        local sumCombat = ramsCombat[ramIndex]
	        local sumSeafaring = ramsSeafaring[ramIndex]
			
			-- These duplicated variables force each loop to use the parent loop's
			-- sum variables instead of the current loop's.
			local prevSumMorale = sumMorale
			local prevSumCombat = sumCombat
			local prevSumSeafaring = sumSeafaring
			---- Deck items 1
			for deck1Index=1,numDecks do
				sumMorale = prevSumMorale + decksMorale[deck1Index]
				sumCombat = prevSumCombat + decksCombat[deck1Index]
				sumSeafaring = prevSumSeafaring + decksSeafaring[deck1Index]
				
				local prevSumMorale = sumMorale
				local prevSumCombat = sumCombat
				local prevSumSeafaring = sumSeafaring
				---- Deck items 2
				for deck2Index=1,numDecks do
					sumMorale = prevSumMorale + decksMorale[deck2Index]
					sumCombat = prevSumCombat + decksCombat[deck2Index]
					sumSeafaring = prevSumSeafaring + decksSeafaring[deck2Index]
					
					local prevSumMorale = sumMorale
					local prevSumCombat = sumCombat
					local prevSumSeafaring = sumSeafaring
					---- Hulls
					for hullIndex=1,numHulls do
						sumMorale = prevSumMorale + hullsMorale[hullIndex]
						sumCombat = prevSumCombat + hullsCombat[hullIndex]
						sumSeafaring = prevSumSeafaring + hullsSeafaring[hullIndex]
						
						local prevSumMorale = sumMorale
						local prevSumCombat = sumCombat
						local prevSumSeafaring = sumSeafaring
						---- Captains
						for captainIndex=1,numCaptains do
							sumMorale = prevSumMorale + captainsMorale[captainIndex]
							sumCombat = prevSumCombat + captainsCombat[captainIndex]
							sumSeafaring = prevSumSeafaring + captainsSeafaring[captainIndex]
							
							local prevSumMorale = sumMorale
							local prevSumCombat = sumCombat
							local prevSumSeafaring = sumSeafaring
							
							---- Crew member 1
							for crew1Key=1,crewNumber do
								sumMorale = prevSumMorale + crewMorale[crew1Key]
								sumCombat = prevSumCombat + crewCombat[crew1Key]
								sumSeafaring = prevSumSeafaring + crewSeafaring[crew1Key]
								
								local prevSumMorale = sumMorale
								local prevSumCombat = sumCombat
								local prevSumSeafaring = sumSeafaring
								---- Crew member 2
								for crew2Key=1,crewNumber do
									sumMorale = prevSumMorale + crewMorale[crew2Key]
									sumCombat = prevSumCombat + crewCombat[crew2Key]
									sumSeafaring = prevSumSeafaring + crewSeafaring[crew2Key]
									
									local prevSumMorale = sumMorale
									local prevSumCombat = sumCombat
									local prevSumSeafaring = sumSeafaring
									---- Crew member 3
									for crew3Key=1,crewNumber do
										sumMorale = prevSumMorale + crewMorale[crew3Key]
										sumCombat = prevSumCombat + crewCombat[crew3Key]
										sumSeafaring = prevSumSeafaring + crewSeafaring[crew3Key]
										
										local prevSumMorale = sumMorale
										local prevSumCombat = sumCombat
										local prevSumSeafaring = sumSeafaring
										---- Crew member 4
										for crew4Key=1,crewNumber do
											sumMorale = prevSumMorale + crewMorale[crew4Key]
											sumCombat = prevSumCombat + crewCombat[crew4Key]
											sumSeafaring = prevSumSeafaring + crewSeafaring[crew4Key]
											
											local prevSumMorale = sumMorale
											local prevSumCombat = sumCombat
											local prevSumSeafaring = sumSeafaring
											
											local x = highestSuccess * 0.0065 -- If current sum values aren't at least 65% of the highest ever they have 0 chance of becoming the new highest so we skip them
											if highestSuccess < 100 and
											sumMorale > (x * mathMin(highestMorale, voyageMorale)) and
											sumCombat > (x * mathMin(highestCombat, voyageCombat)) and
											sumSeafaring > (x * mathMin(highestSeafaring, voyageSeafaring)) then
												---- Crew member 5
												for crew5Key=1,crewNumber do
													if crewTraits[crew5Key] == "S" then
														local hash = {}
														local uniques = 2
														hash[crew1Key] = true
														if not hash[crew2Key] then hash[crew2Key] = true; uniques = uniques + 1 end
														if not hash[crew3Key] then hash[crew3Key] = true; uniques = uniques + 1 end
														if not hash[crew4Key] then hash[crew4Key] = true; uniques = uniques + 1 end
														if not hash[crew5Key] then hash[crew5Key] = true; uniques = uniques + 1 end
	
														sumMorale = prevSumMorale + crewMorale[crew5Key] + crewTraitValues[crew5Key] * uniques  -- N. of unique crew members plus the captain
														sumCombat = prevSumCombat + crewCombat[crew5Key] + crewTraitValues[crew5Key] * uniques
														sumSeafaring = prevSumSeafaring + crewSeafaring[crew5Key] + crewTraitValues[crew5Key] * uniques
													else
														sumMorale = prevSumMorale + crewMorale[crew5Key]
														sumCombat = prevSumCombat + crewCombat[crew5Key]
														sumSeafaring = prevSumSeafaring + crewSeafaring[crew5Key]
													end
						        					
													local prevSumMorale = sumMorale
													local prevSumCombat = sumCombat
													local prevSumSeafaring = sumSeafaring
													
													local x = highestSuccess * 0.0092 -- If current sum values aren't at least 92% of the highest ever they have 0 chance of becoming the new highest so we skip them
													if sumMorale > (x * mathMin(highestMorale, voyageMorale)) and
													sumCombat > (x * mathMin(highestCombat, voyageCombat)) and
													sumSeafaring > (x * mathMin(highestSeafaring, voyageSeafaring)) then
														---- Shipwrights
														for shipwrightIndex=1,numShipwrights do
															sumMorale = prevSumMorale * shipwrightsMorale[shipwrightIndex]
															sumCombat = prevSumCombat * shipwrightsCombat[shipwrightIndex]
															sumSeafaring = prevSumSeafaring * shipwrightsSeafaring[shipwrightIndex]
															
															local successMorale, successCombat, successSeafaring
															
															-- If a type of adversity is 0, its success is 100%
															if (voyageMorale > 0) then
																successMorale = (sumMorale / voyageMorale) * 100
															else
																successMorale = 100
															end
															if (voyageCombat > 0) then
																successCombat = (sumCombat / voyageCombat) * 100
															else
																successCombat = 100
															end
															if (voyageSeafaring > 0) then
																successSeafaring = (sumSeafaring / voyageSeafaring) * 100
															else
																successSeafaring = 100
															end
															
															-- Finds the lowest type of adversity,
															-- which will determine the voyage's chance of success
															local successTotal = mathMin(successMorale, successCombat, successSeafaring)
															
															-- If the current loop's chance of success is higher than
															-- any encountered before, update the relevant variables
															if (successTotal > highestSuccess) then
																-- If the chance of success is higher than 100%, make it 100%
																highestSuccess = (successTotal >= 100) and 100 or successTotal
																
																highestMorale = sumMorale
																highestCombat = sumCombat
																highestSeafaring = sumSeafaring
																
																bestRam = ramIndex
																bestDeck1 = deck1Index
																bestDeck2 = deck2Index
																bestHull = hullIndex
																bestShipwright = shipwrightIndex
																bestCaptain = captainIndex
																bestCrew1 = crew1Key
																bestCrew2 = crew2Key
																bestCrew3 = crew3Key
																bestCrew4 = crew4Key
																bestCrew5 = crew5Key
															end
														end
													end
												end
											end
										end
									end
								end
							end
						end
					end
				end
			end
		end
	end
	
	-- Restore original values
	highestSuccess = highestSuccess / divider
	voyageMorale = origVoyageMorale
	voyageCombat = origVoyageCombat
	voyageSeafaring = origVoyageSeafaring
	
	mw.log(highestSuccess)
	
	local results = {
		success = math.floor(highestSuccess * 10) / 10,  -- Round to one decimal
		morale = highestMorale,
		combat = highestCombat,
		seafaring = highestSeafaring,
		voyageMorale = voyageMorale,
		voyageCombat = voyageCombat,
		voyageSeafaring = voyageSeafaring,
		preBonusVoyageMorale = preBonusVoyageMorale,
		preBonusVoyageCombat = preBonusVoyageCombat,
		preBonusVoyageSeafaring = preBonusVoyageSeafaring,
		ram = ramNames[bestRam],
		deck1 = deckNames[bestDeck1],
		deck2 = deckNames[bestDeck2],
		hull = hullNames[bestHull],
		shipwright = shipwrightNames[bestShipwright],
		captain = captainNames[bestCaptain],
		crew1name = crewNames[bestCrew1],
		crew2name = crewNames[bestCrew2],
		crew3name = crewNames[bestCrew3],
		crew4name = crewNames[bestCrew4],
		crew5name = crewNames[bestCrew5],
		crew1link = crewLinks[bestCrew1],
		crew2link = crewLinks[bestCrew2],
		crew3link = crewLinks[bestCrew3],
		crew4link = crewLinks[bestCrew4],
		crew5link = crewLinks[bestCrew5]
	}
	
	-- Display the results
	return p.render_results(results)
end

function p.render_results(results)
	local resultsDiv = mw.html.create('div')
	if results == nil then
		return resultsDiv:node("Voyage adversity must be greater than 0.")
	end
	local moralePerc = (results.voyageMorale > 0) and (tostring((results.morale / results.voyageMorale) >= 1 and 100 or math.floor(results.morale / results.voyageMorale * 1000) / 10) .. '%') or '100%'
	local combatPerc = (results.voyageCombat > 0) and (tostring((results.combat / results.voyageCombat) >= 1 and 100 or math.floor(results.combat / results.voyageCombat * 1000) / 10) .. '%') or '100%'
	local seafaringPerc = (results.voyageSeafaring > 0) and (tostring((results.seafaring / results.voyageSeafaring) >= 1 and 100 or math.floor(results.seafaring / results.voyageSeafaring * 1000) / 10) .. '%') or '100%'
	local percs = {moralePerc, combatPerc, seafaringPerc}
	local voyageRatings = {results.voyageMorale, results.voyageCombat, results.voyageSeafaring}
	local crew1name = results.crew1name
	local crew2name = results.crew2name
	local crew3name = results.crew3name
	local crew4name = results.crew4name
	local crew5name = results.crew5name
	local crew1link = results.crew1link
	local crew2link = results.crew2link
	local crew3link = results.crew3link
	local crew4link = results.crew4link
	local crew5link = results.crew5link
	local bars = {'', '', ''}
	-- Create progress bar div's for each type of adversity
	for n,perc in ipairs(percs) do
		-- except if the adversity is 0
		if voyageRatings[n] ~= 0 then
			bars[n] = mw.html.create('div')
			bars[n]:addClass('popVoyagesProgressContainer')
				:done()
				:tag('div')
					:addClass('popVoyagesProgressBar')
					:css{ width = perc }
				:done()
				:tag('span')
					:addClass('popVoyagesProgressPercent')
					:wikitext(perc)
			v = tostring(v)
		end
	end
	
	-- Success chance
	local successTable = resultsDiv:tag('table')
		:attr('id', 'successTable')
		:css{
			['border-bottom-style'] = 'solid',
		    ['border-color'] = '#cbd9f4',
		    ['border-width'] = '1px',
			['text-align'] = 'right'
		}
    local successData = {
    	{
    		{tag = 'th', text = 'Success chance:'},
    		{tag = 'td', text = tostring(results.success) .. '%'}
    	}
	}
	tables._table(successTable, successData)
	
	-- Ratings for each type of adversity
	local ratingTable = resultsDiv:tag('table')
		:attr('id', 'ratingTable')
		:css{
			['text-align'] = 'right'
		}
    local ratingData = {
    	{
    		{tag = 'th', text = 'Morale rating:'},
    		{tag = 'td', text = tostring(math.floor(results.morale))},
    		{tag = 'td', text = tostring(bars[1])},
    		{tag = 'td', text = tostring(results.voyageMorale)},
    		{tag = 'td', text = '('..tostring(results.preBonusVoyageMorale)..')'},
    	},
    	{
    		{tag = 'th', text = 'Combat rating:'},
    		{tag = 'td', text = tostring(math.floor(results.combat))},
    		{tag = 'td', text = tostring(bars[2])},
    		{tag = 'td', text = tostring(results.voyageCombat)},
    		{tag = 'td', text = '('..tostring(results.preBonusVoyageCombat)..')'},
    	},
    	{
    		{tag = 'th', text = 'Seafaring rating:'},
    		{tag = 'td', text = tostring(math.floor(results.seafaring))},
    		{tag = 'td', text = tostring(bars[3])},
    		{tag = 'td', text = tostring(results.voyageSeafaring)},
    		{tag = 'td', text = '('..tostring(results.preBonusVoyageSeafaring)..')'},
    	}
    }
	tables._table(ratingTable, ratingData)
	
	-- Recommended captain and crew members
	local crewTable = resultsDiv:tag('table')
		:attr('id', 'crewTable')
		:css{
		    ['border-color'] = '#cbd9f4',
		    ['border-right-style'] = 'solid',
		    ['border-top-style'] = 'solid',
		    ['border-width'] = '1px',
		    ['display'] = 'inline-table',
		    ['text-align'] = 'left'
		}
	local captainAnchor = ''
	if string.sub(results.captain,2,2) == '5' then captainAnchor = 'Tier_5_Captains' else captainAnchor = 'Tier_1-4_Captains' end
    local crewData = {
    	{
    		{tag = 'th', text = 'Captain:', css = {['text-align'] = 'right'}},
    		{tag = 'td', text = "[[File:Captain (player-owned port) icon.png|20px|link=Captain (player-owned port)#" .. captainAnchor .. "]]"},
    		{tag = 'td', text = "[[Captain (player-owned port)#" .. captainAnchor .. "|" .. results.captain .. "]]"},
    		{tag = 'td', text = "LV10"}
    	},
    	{
    		{tag = 'td', text = '', attr = {['colspan'] = '4'}, css = {
    				['padding'] = "0",
    				['border-bottom-style'] = 'dotted',
    				['border-width'] = '1px'
    			}
			}
		},
    	{
    		{tag = 'th', text = 'Crew 1:', css = {['text-align'] = 'right'}},
    		{tag = 'td', text = "[[File:" .. (crew1link or crew1name) .. ".png|20px|link=" .. (crew1link or crew1name) .. "]]"},
    		{tag = 'td', text = "[[" .. (crew1link or crew1name) .. "|" .. crew1name .. "]]"},
    		{tag = 'td', text = "LV10"}
    	},
    	{
    		{tag = 'th', text = 'Crew 2:', css = {['text-align'] = 'right'}},
    		{tag = 'td', text = "[[File:" .. (crew2link or crew2name) .. ".png|20px|link=" .. (crew2link or crew2name) .. "]]"},
    		{tag = 'td', text = "[[" .. (crew2link or crew2name) .. "|" .. crew2name .. "]]"},
    		{tag = 'td', text = "LV10"}
    	},
    	{
    		{tag = 'th', text = 'Crew 3:', css = {['text-align'] = 'right'}},
    		{tag = 'td', text = "[[File:" .. (crew3link or crew3name) .. ".png|20px|link=" .. (crew3link or crew3name) .. "]]"},
    		{tag = 'td', text = "[[" .. (crew3link or crew3name) .. "|" .. crew3name .. "]]"},
    		{tag = 'td', text = "LV10"}
    	},
    	{
    		{tag = 'th', text = 'Crew 4:', css = {['text-align'] = 'right'}},
    		{tag = 'td', text = "[[File:" .. (crew4link or crew4name) .. ".png|20px|link=" .. (crew4link or crew4name) .. "]]"},
    		{tag = 'td', text = "[[" .. (crew4link or crew4name) .. "|" .. crew4name .. "]]"},
    		{tag = 'td', text = "LV10"}
    	},
    	{
    		{tag = 'th', text = 'Crew 5:', css = {['text-align'] = 'right'}},
    		{tag = 'td', text = "[[File:" .. (crew5link or crew5name) .. ".png|20px|link=" .. (crew5link or crew5name) .. "]]"},
    		{tag = 'td', text = "[[" .. (crew5link or crew5name) .. "|" .. crew5name .. "]]"},
    		{tag = 'td', text = "LV10"}
    	},
	}
	tables._table(crewTable, crewData)
	
	-- Recommended ship upgrades and shipwright
	local upgradesTable = resultsDiv:tag('table')
		:attr('id', 'upgradesTable')
		:css{
		    ['border-color'] = '#cbd9ef',
		    ['border-top-style'] = 'solid',
		    ['border-width'] = '1px',
			['display'] = 'inline-table',
			['text-align'] = 'left'
		}
    local upgradesData = {
    	{
    		{tag = 'th', text = 'Ram / figurehead:', css = {['text-align'] = 'right'}},
    		{tag = 'td', text = results.ram}
    	},
    	{
    		{tag = 'th', text = 'Deck items 1:', css = {['text-align'] = 'right'}},
    		{tag = 'td', text = results.deck1}
    	},
    	{
    		{tag = 'th', text = 'Deck items 2:', css = {['text-align'] = 'right'}},
    		{tag = 'td', text = results.deck2}
    	},
    	{
    		{tag = 'th', text = 'Hull:', css = {['text-align'] = 'right'}},
    		{tag = 'td', text = results.hull}
    	},
    	{
    		{tag = 'td', text = '', attr = {['colspan'] = '4'}, css = {
    				['padding'] = "0",
    				['border-bottom-style'] = 'dotted',
    				['border-width'] = '1px'
    			}
			}
		},
		{
    		{tag = 'th', text = 'Shipwright:', css = {['text-align'] = 'right'}},
    		{tag = 'td', text = results.shipwright}
    	},
	}
	tables._table(upgradesTable, upgradesData)
	mw.log(os.clock())
	return resultsDiv
end

function get_crew(region, unlocks, excludeGolems)
	local crew
	if region == 1 then
		crew = {
			names = {"Varrock Chef","Brimhaven Pirate","Catherby Fisherman","Ardougne Shopkeeper","First Mate"},
			links = {false,false,false,false,"First Mate (player-owned port)"},
			morale = {300,0,0,100,100},
			combat = {0,300,0,0,100},
			seafaring = {0,0,300,0,100},
			traits = {false,false,false,'M','S'},
			traitValues = {false,false,false,1.1,25}
		}
	elseif region == 2 then
		crew = {
			names = {"Eastern Bannerman","Eastern Musketeer","Eastern Guide","Eastern Overseer"},
			links = {false,false,false,false},
			morale = {700,0,0,240},
			combat = {0,700,0,240},
			seafaring = {0,0,700,240},
			traits = {false,false,false,'S'},
			traitValues = {false,false,false,50}
		}
	elseif region == 3 then
		crew = {
			names = {"Blazing Lantern Clansman","Golden Katana Clansman","Storm Riders Clansman","Trader"},
			links = {false,false,false,"Trader (player-owned-port)"},
			morale = {1000,0,0,300},
			combat = {0,1000,0,0},
			seafaring = {0,0,1000,0},
			traits = {false,false,false,'M'},
			traitValues = {false,false,false,1.2}
		}
	elseif region == 4 then
		crew = {
			names = {"Card Sharp","Crows' Nest Sniper","Cartographer","Merchant","Bureaucrat"},
			links = {false,false,false,"Merchant (player-owned-port)",false},
			morale = {1500,0,0,500,500},
			combat = {0,1500,0,0,500},
			seafaring = {0,0,1500,0,500},
			traits = {false,false,false,'M','S'},
			traitValues = {false,false,false,1.25,75}
		}
	elseif region == 5 then
		crew = {
			names = {"Farcrier","Bounty Hunter","Sea Dog","Jade Merchant",},
			links = {false,"Bounty Hunter (player-owned port)",false,false},
			morale = {2000,0,0,600},
			combat = {0,2000,0,0},
			seafaring = {0,0,2000,0},
			traits = {false,false,false,'M'},
			traitValues = {false,false,false,1.3}
		}
	elseif region == 6 then
		crew = {
			names = {"Travelling Band","Ferocious Tiger-Rider","Harem of Fortune Tellers"},
			links = {false,false,false},
			morale = {2400,0,0},
			combat = {0,2400,0},
			seafaring = {0,0,2400},
			traits = {false,false,false},
			traitValues = {false,false,false}
		}
	elseif region == 7 then
		crew = {
			names = {"Party Animal","Sea-fort Guard","Pearl Diver","Reef Rider","Terracotta Merchant"},
			links = {false,false,false,false,false},
			morale = {3000,0,0,900,1300},
			combat = {0,3000,0,900,0},
			seafaring = {0,0,3000,900,0},
			traits = {false,false,false,false,'M'},
			traitValues = {false,false,false,false,1.33}
		}
	elseif region == 8 then
		crew = {
			names = {"Zhonghu Player","Gu Bodyguard","Stargazer"},
			links = {false,false,false},
			morale = {4200,0,0},
			combat = {0,4200,0},
			seafaring = {0,0,4200},
			traits = {false,false,false},
			traitValues = {false,false,false}
		}
	end
	if #unlocks == 0 then
		if excludeGolems or region == 6 or region == 7 then
			return crew
		else
			return join_crews( crew, get_golems( region ) )
		end
	else
		local newCrew = join_crews( crew, get_spec_crew( region, unlocks ) )
		if excludeGolems or region == 6 or region == 7 then
			return newCrew
		else
			return join_crews( newCrew, get_golems( region ) )
		end
	end
end

function get_spec_crew(region, unlocks)
	if region == 1 then
		return {
			names = {"Cyclops"},
			links = {"Cyclops (player-owned port)"},
			morale = {200},
			combat = {300},
			seafaring = {0},
			traits = {false},
			traitValues = {false}
		}
	end
	if region == 2 then
		return {
			names = {"Siren Whalerider"},
			links = {false},
			morale = {0},
			combat = {400},
			seafaring = {700},
			traits = {false},
			traitValues = {false}
		}
	end
	if region == 3 then
		local crew = {
			names = {"Siren Whalerider","Feral Chimera"},
			links = {false,false},
			morale = {0,700},
			combat = {400,1000},
			seafaring = {700,0},
			traits = {false,false},
			traitValues = {false,false}
		}
		return exclude_locked(crew, unlocks, 2, 3)
	end
	if region == 4 then
		local crew = {
			names = {"Feral Chimera","Sea Witch"},
			links = {false,false},
			morale = {700,700},
			combat = {1000,0},
			seafaring = {0,1500},
			traits = {false,false},
			traitValues = {false,false}
		}
		return exclude_locked(crew, unlocks, 3, 4)
	end
	if region == 5 then
		local crew = {
			names = {"Sea Witch","Judge of Dice"},
			links = {false,false},
			morale = {700,900},
			combat = {0,900},
			seafaring = {1500,900},
			traits = {false,'S'},
			traitValues = {false,100}
		}
		return exclude_locked(crew, unlocks, 4, 5)
	end
	if region == 6 then
		local crew = {
			names = {"Judge of Dice","Oxhead and Horseface"},
			links = {false,false},
			morale = {900,1000},
			combat = {900,1000},
			seafaring = {900,1000},
			traits = {'S',false},
			traitValues = {100,false}
		}
		return exclude_locked(crew, unlocks, 5, 6)
	end
	if region == 7 then
		local crew = {
			names = {"Oxhead and Horseface","Wisp"},
			links = {false,"Wisp (player-owned port)"},
			morale = {1000,600},
			combat = {1000,1500},
			seafaring = {1000,1500},
			traits = {false,false},
			traitValues = {false,false}
		}
		return exclude_locked(crew, unlocks, 6, 7)
	end
	if region == 8 then
		local crew = {
			names = {"Wisp","Kharidian Exile"},
			links = {"Wisp (player-owned port)",false},
			morale = {600,900},
			combat = {1500,900},
			seafaring = {1500,2900},
			traits = {false,'S'},
			traitValues = {false,125}
		}
		return exclude_locked(crew, unlocks, 7, 8)
	end
end

function get_golems(region)
	if region == 1 then
		return {
			names = {"Bamboo Golem"},
			links = {false},
			morale = {120},
			combat = {200},
			seafaring = {0},
			traits = {false},
			traitValues = {false}
		}
	end
	if region == 2 then
		return {
			names = {"Exploding Golem"},
			links = {false},
			morale = {340},
			combat = {400},
			seafaring = {0},
			traits = {false},
			traitValues = {false}
		}
	end
	if region == 3 then
		return {
			names = {"Slate Golem"},
			links = {false},
			morale = {500},
			combat = {600},
			seafaring = {0},
			traits = {false},
			traitValues = {false}
		}
	end
	if region == 4 then
		return {
			names = {"Cherrywood Golem"},
			links = {false},
			morale = {600},
			combat = {1000},
			seafaring = {0},
			traits = {false},
			traitValues = {false}
		}
	end
	if region == 5 then
		return {
			names = {"Jade Golem"},
			links = {false},
			morale = {800},
			combat = {1300},
			seafaring = {0},
			traits = {false},
			traitValues = {false}
		}
	end
	if region == 8 then
		return {
			names = {"Azure Golem"},
			links = {false},
			morale = {1800},
			combat = {2200},
			seafaring = {0},
			traits = {false},
			traitValues = {false}
		}
	end
end

function join_crews(crew, specCrew)
	local jointCrew = crew
	for k,v in pairs(specCrew) do
		for _,w in pairs(v) do
			table.insert( jointCrew[k], w )
		end
	end
	return jointCrew
end

function exclude_locked(crew, unlocks, u1, u2)
	if #unlocks == 1 then
		local delIndex = (unlocks[1] == u1 and 2) or (unlocks[1] == u2 and 1)
		for k,v in pairs(crew) do
			crew[k][delIndex] = nil
		end
	end
	return crew
end

function get_rams(region)
	if region == 1 then
		return {
			names = {"Polished Figurehead","Sturdy Ram"},
			morale = {100,0},
			combat = {0,100},
			seafaring = {0,0}
		}
	end
	if region == 2 then
		return {
			names = {"Enchanted Figurehead","Reinforced Ram"},
			morale = {200,0},
			combat = {0,200},
			seafaring = {0,0}
		}
	end
	if region == 3 then
		return {
			names = {"Skeletal Figurehead","Armoured Ram"},
			morale = {350,0},
			combat = {0,350},
			seafaring = {0,0}
		}
	end
	if region == 4 then
		return {
			names = {"Ghostly Figurehead","Battle Ram"},
			morale = {500,0},
			combat = {0,500},
			seafaring = {0,0}
		}
	end
	if region == 5 then
		return {
			names = {"Intrepid Figurehead","War Ram"},
			morale = {600,0},
			combat = {0,600},
			seafaring = {0,0}
		}
	end
	if region == 6 then
		return {
			names = {"Inspiring Figurehead","Spitfire Cannon"},
			morale = {800,0},
			combat = {0,800},
			seafaring = {0,0}
		}
	end
	if region == 7 then
		return {
			names = {"Spitfire Cannon","Figurehead of the Spires"},
			morale = {0,950},
			combat = {800,0},
			seafaring = {0,100}
		}
	end
	if region == 8 then
		return {
			names = {"Figurehead of the Spires","Ram of the Bladewing"},
			morale = {950,0},
			combat = {0,1100},
			seafaring = {100,0}
		}
	end
end

function get_decks(region)
    if region == 1 then
        return {
            names = {"Sturdy Rigging","Large Crate of Food","Single Cannon"},
            morale = {0,200,0},
            combat = {0,0,200},
            seafaring = {200,0,0}
        }
    end
    if region == 2 then
        return {
            names = {"Entwined Rigging","Small Crate of Riches","Cannon x2"},
            morale = {0,450,0},
            combat = {0,0,450},
            seafaring = {450,0,0}
        }
    end
    if region == 3 then
        return {
            names = {"Oxskin Rigging","Large Crate of Riches","Heavy Cannon x2"},
            morale = {0,700,0},
            combat = {0,0,700},
            seafaring = {700,0,0}
        }
    end
    if region == 4 then
        return {
            names = {"Ornate Rigging","Eastern Artefacts","Cannon x3"},
            morale = {0,1000,0},
            combat = {0,0,1000},
            seafaring = {1000,0,0}
        }
    end
    if region == 5 then
        return {
            names = {"Whaleskin Rigging","Eastern Treasures","Cannon x4"},
            morale = {0,1200,0},
            combat = {0,0,1200},
            seafaring = {1200,0,0}
        }
    end
    if region == 6 then
        return {
            names = {"Dragonskin Rigging","Eastern Relics","Heavy Cannon x4"},
            morale = {0,1350,0},
            combat = {0,0,1350},
            seafaring = {1350,0,0}
        }
    end
    if region == 7 then
        return {
            names = {"Dragonskin Rigging","Eastern Relics","Overwhelmingly Large Cannon x4"},
            morale = {0,1350,0},
            combat = {0,0,1750},
            seafaring = {1350,0,0}
        }
    end
    if region == 8 then
        return {
            names = {"Overwhelmingly Large Cannon x4","Bladewing Rigging","Fineglow Lanterns"},
            morale = {0,0,2000},
            combat = {1750,0,0},
            seafaring = {0,2000,0}
        }
    end
end

function get_hulls(region)
	if region == 1 then
		return {
			names = {"Reinforced Hull","Sleek Hull"},
			morale = {100,100},
			combat = {150,100},
			seafaring = {100,150}
		}
	end
	if region == 2 then
		return {
			names = {"Battle Hull","Golden Hull"},
			morale = {200,450},
			combat = {450,200},
			seafaring = {200,200}
		}
	end
	if region == 3 then
		return {
			names = {"Golden Hull","Hull of Tides","Armoured Hull"},
			morale = {450,300,300},
			combat = {200,300,700},
			seafaring = {200,700,300}
		}
	end
	if region == 4 then
		return {
			names = {"Golden Hull","Hull of Storms","War Hull"},
			morale = {450,400,400},
			combat = {200,400,900},
			seafaring = {200,900,400}
		}
	end
	if region == 5 then
		return {
			names = {"War Hull","Hull of Glory","Storm Rider Hull"},
			morale = {400,1200,500},
			combat = {900,500,500},
			seafaring = {400,500,1200}
		}
	end
	if region == 6 then
		return {
			names = {"Storm Rider Hull","Golden Katana Hull","Blazing Lantern Hull"},
			morale = {500,500,1400},
			combat = {500,1400,500},
			seafaring = {1200,500,500}
		}
	end
	if region == 7 then
		return {
			names = {"Golden Katana Hull","Blazing Lantern Hull","Blackwater Hull"},
			morale = {500,1400,850},
			combat = {1400,500,750},
			seafaring = {500,500,1700}
		}
	end
	if region == 8 then
		return {
			names = {"Golden Katana Hull","Blazing Lantern Hull","Blackwater Hull","Shimmering Azure Hull"},
			morale = {500,1400,850,1325},
			combat = {1400,500,750,1325},
			seafaring = {500,500,1700,1325}
		}
	end
end

function get_captains(region)
	if region == 1 then
		return {
			names = {"T2 Morale","T2 Combat","T2 Seafaring"},
			morale = {400,200,200},
			combat = {200,400,200},
			seafaring = {200,200,400}
		}
	end
	if region == 2 then
		return {
			names = {"T3 Morale","T3 Combat","T3 Seafaring"},
			morale = {1000,400,400},
			combat = {400,1000,400},
			seafaring = {400,400,1000}
		}
	end
	if 3 <= region and region <= 7 then
		return {
			names = {"T4 Morale","T4 Combat","T4 Seafaring"},
			morale = {1400,700,700},
			combat = {700,1400,700},
			seafaring = {700,700,1400}
		}
	end
	if region == 8 then
		return {
			names = {"T5 Morale","T5 Combat","T5 Seafaring"},
			morale = {2100,1200,1100},
			combat = {1100,2100,1200},
			seafaring = {1200,1100,2100}
		}
	end
end

function get_shipwrights(region)
	if region == 1 then
		return {
			names = {"Refitted shipwright"},
			morale = {1.02},
			combat = {1.02},
			seafaring = {1.02}
		}
	end
	if region == 2 or region == 3 then
		return {
			names = {"Renovated shipwright"},
			morale = {1.03},
			combat = {1.03},
			seafaring = {1.03}
		}
	end
	if region == 4 or region == 5 then
		return {
			names = {"Nautical shipwright"},
			morale = {1.03},
			combat = {1.03},
			seafaring = {1.05}
		}
	end
	if region == 6 or region == 7 then
		return {
			names = {"Nautical shipwright","Warship shipwright","Luxurious shipwright"},
			morale = {1.03,1.03,1.05},
			combat = {1.03,1.05,1.03},
			seafaring = {1.05,1.03,1.03}
		}
	end
	if region == 8 then
		return {
			names = {"Ostentatious shipwright","Battleship shipwright","Maritime shipwright"},
			morale = {1.08,1.05,1.05},
			combat = {1.05,1.08,1.05},
			seafaring = {1.05,1.05,1.08}
		}
	end
end

return p
-- </nowiki>