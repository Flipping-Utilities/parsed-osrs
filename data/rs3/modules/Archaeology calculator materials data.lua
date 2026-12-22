local mats = {
	"Third Age iron",
	"Samite silk",
	"White oak",
	"Goldrune",
	"Orthenglass",
	"Vellum",
	"Leather scraps",
	"Animal furs",
	"Fossilised bone",
	"Soapstone",
	"Stormguard steel",
	"Wings of War",
	"Armadylean yellow",
	"Aetherium alloy",
	"Quintessence",
	"Malachite green",
	"Mark of the Kyzaj",
	"Vulcanised rubber",
	"Warforged bronze",
	"Yu'biusk clay",
	"Keramos",
	"White marble",
	"Cobalt blue",
	"Everlight silvthril",
	"Star of Saradomin",
	"Cadmium red",
	"Chaotic brimstone",
	"Demonhide",
	"Eye of Dagon",
	"Hellfire metal",
	"Zarosian insignia",
	"Imperial steel",
	"Ancient vis",
	"Tyrian purple",
	"Blood of Orcus",
	"Compass rose",
	"Felt",
	"Orgone",
	"Carbon black",
	"Dragon metal",
	"Banded limestone",
	"Cashmere",
	"Triskelion",
	"Burnt umber",
	"Ivory",
	"Sapphire",
	"Emerald",
	"Ruby",
	"Diamond",
	"Dragonstone",
	"Bronze bar",
	"Silver bar",
	"Phoenix feather",
	"Clockwork",
	"Black mushroom ink",
	"White candle",
	"Death rune",
	"Rope",
	"Molten glass",
	"Weapon poison (3)",
	"Skeka's hypnowand focus",
	"Skeka's hypnowand projector",
	"Skeka's hypnowand handle",
	"Skeka's hypnowand base",
	"Draconic energy",
	"Softened fungal shafts",
	"Soft clay",
	"Grapes"
}
local prices = mw.loadJsonData('Module:GEPrices/data.json')
local p = {}

function p.main(frame)
	local ret = mw.html.create('div')
	ret:addClass('archcalc-mat-prices hidden'):css('display', 'none')
	for i,v in ipairs(mats) do
		local pr = prices[v]
		if not v then
			pr = 0
		end
		ret:tag('span')
			:attr('data-mat', v)
			:wikitext(pr)
	end
	ret:tag('span')
		:attr('data-mat', "Balarak's sash brush (damaged)"):wikitext(prices["Balarak's sash brush head"]+prices["Balarak's sash brush handle"]+prices["Balarak's sash brush base"])
	return ret
end

return p