require('strict')
require('Module:Mw.html extension')
local yesno = require ("Module:Yesno")
local lang = mw.getContentLanguage()

local p = {}

--armor piece melee strength bonus value
local function calculateArmourPieceStrengthValue(slot,slotTier,slotBonus,slotModifier)
	if slot=='Tier' then
		--return to 1 decimal
		return math.floor( slotModifier*slotTier*10 ) / 10
	elseif slot=='Bonus' then
		return slotBonus
	else
		return 0
	end
end

function p.main(frame)
	local args = frame:getParent().args
	return p._main( args )
end

function p._main( args )
	--arguments
	local headSlot = tostring(args.headSlot) or ""
	local headSlotTier = tonumber(args.headSlotTier) or 0
	local headSlotBonus = tonumber(args.headSlotBonus) or 0
	
	local bodySlot = tostring(args.bodySlot) or ""
	local bodySlotTier = tonumber(args.bodySlotTier) or 0
	local bodySlotBonus = tonumber(args.bodySlotBonus) or 0
	
	local legsSlot = tostring(args.legsSlot) or ""
	local legsSlotTier = tonumber(args.legsSlotTier) or 0
	local legsSlotBonus = tonumber(args.legsSlotBonus) or 0
	
	local glovesSlot = tostring(args.glovesSlot) or ""
	local glovesSlotTier = tonumber(args.glovesSlotTier) or 0
	local glovesSlotBonus = tonumber(args.glovesSlotBonus) or 0
	
	local bootsSlot = tostring(args.bootsSlot) or ""
	local bootsSlotTier = tonumber(args.bootsSlotTier) or 0
	local bootsSlotBonus = tonumber(args.bootsSlotBonus) or 0
	
	local lifePoints = tonumber(args.lifePoints) or 0

	--calculate total strength bonus from melee armour
	local headStrengthValue = calculateArmourPieceStrengthValue(headSlot,headSlotTier,headSlotBonus,0.25)
	local bodyStrengthValue = calculateArmourPieceStrengthValue(bodySlot,bodySlotTier,bodySlotBonus,0.375)
	local legsStrengthValue = calculateArmourPieceStrengthValue(legsSlot,legsSlotTier,legsSlotBonus,0.3125)
	local glovesStrengthValue = calculateArmourPieceStrengthValue(glovesSlot,glovesSlotTier,glovesSlotBonus,0.15625)
	local bootsStrengthValue = calculateArmourPieceStrengthValue(bootsSlot,bootsSlotTier,bootsSlotBonus,0.15625)
	
	local totalStrengthValue = headStrengthValue + bodyStrengthValue + legsStrengthValue + glovesStrengthValue + bootsStrengthValue

	--calculate the permanent and conditional damage bonuses displayes on the spike harness tooltip
	local permanentDamageBonus = math.floor(totalStrengthValue*0.65)
	local conditionalDamageBonus = math.floor(totalStrengthValue*0.5)
	
	--calculate the conditionl bonus threshold
	local conditionThreshold =  math.floor(lifePoints*0.6)

	--return results
	--style copied from [[Template:Item tooltip]]
	local res = mw.html.create('div')
		:css('max-width','400px')
		:css('box-sizing','border-box')
		:css('background-color','#16252d')
		:css('border','1px solid #52616b')
		:css('border-color','#52616b #293842')
		:css('padding','2px')
		:css('background-color','#16252d')
		:tag('div')
			:css('text-align','center')
			:css('border','1px solid #25343d')
			:css('vertical-align','middle')
			:css('background','black')
			:css('color','#ebe0bc')
			:css('padding','5px 1px')
			:css('box-sizing','border-box')
			:css('font-family','Noto Sans')
			:css('line-height','1.25')
			
			:tag('div')
				:tag('span')
					:css('color','#f8d56b')
					:css('font-size','16px')
					:wikitext("Nodon Spike Harness")
				:done()
			:done()
			
			:tag('div')
				:wikitext("Melee damage bonus: ")
				:tag('span')
					:css('color','#00ff00')
					:wikitext("24")
				:done()
			:done()
			
			:tag('div')
				:wikitext("Passive: Karmic Retribution")
			:done()
			
			:tag('div')
				:wikitext("- ")
				:tag('span')
					:css('color','#ffffff')
					:wikitext("Charging (5.4s)")
				:done()
				:wikitext(" - Passive will be active after item has been equipped for ")
				:tag('span')
					:css('color','#ffffff')
					:wikitext("5.4s")
				:done()
			:done()
			
			:tag('div')
				:wikitext("- Your armour spikes gain ")
				:tag('span')
					:css('color','#ffffff')
					:wikitextIf(permanentDamageBonus>0,permanentDamageBonus)
				:done()
				:wikitextIf(permanentDamageBonus>0," (")
				:tag('span')
					:css('color','#ffffff')
					:wikitext("65%")
				:done()
				:wikitextIf(permanentDamageBonus<=0," of melee power armour damage bonus as bonus damage.")
				:wikitextIf(permanentDamageBonus>0," of melee power armour damage bonus) as bonus damage.")
			:done()
			
			:tag('div')
				:wikitext("- Increase this bonus damage by ")
				:tag('span')
					:css('color','#ffffff')
					:wikitextIf(conditionalDamageBonus>0,conditionalDamageBonus)
				:done()
				:wikitextIf(conditionalDamageBonus>0," (")
				:tag('span')
					:css('color','#ffffff')
					:wikitext("50%")
				:done()
				:wikitextIf(conditionalDamageBonus<=0," of melee power armour damage bonus if your ")
				:wikitextIf(conditionalDamageBonus>0," of melee power armour damage bonus) if your ")
				:tag('span')
					:css('color','#ed705a')
					:wikitext("[[File:Tooltip Life Points.png|18x18px|link=]]Life Points")
				:done()
				:wikitext(" are below ")
				:tag('span')
					:css('color','#ffffff')
					:wikitext(conditionThreshold)
				:done()
				:wikitext(" (")
				:tag('span')
					:css('color','#ffffff')
					:wikitext("60%")
				:done()
				:tag('span')
					:css('color','#ed705a')
					:wikitext(" [[File:Tooltip Life Points.png|18x18px|link=]]Maximum Life Points")
				:done()
				:wikitext(").")
			:done()
		:done()
	:done()
	
	return res

end

return p