local coins = require( "Module:Currency" )._coins
local geprices = mw.loadJsonData( "Module:GEPrices/data.json" )
local gelimits = mw.loadJsonData( "Module:GELimits/data.json" )
local plinkp = require( "Module:Plink" )._plinkp
local htmlext = require( "Module:Mw.html extension" )
local lang = mw.language.getContentLanguage()
local p = {}

-- mushes enum
local MUSHES = {
	"Flowery",
	"Fruity",
	"Buggy",
	"Meaty",
	"Mushy",
	"Variety",
	"Seedy",
	"Veggie",
}

-- :plinkt() func to generate two table cells in mw.html objects
htmlext.addFunction( function( self, item )
	self
		:td{ plinkp( item ), css = { "border-right", "none" } }
		:td{ "[[" .. item .. "]]", css = { "border-left", "none" } }
	return self
end, "plinkt" )

function p.main()
	local total = 0
	local success = true
	
	-- start building mush table (the preceding text is generated later)
	local costtable = mw.html.create( "table" )
		:addClass( "wikitable align-right-6 mw-collapsible mw-collapsed" )
		:tag( "caption" ):wikitext( "Mush material costs" ):done()
		:tr()
			:th{ "Mush", attr = { "colspan", "2" } }
			:th{ "Item", attr = { "colspan", "2" } }
			:th( "Quantity" )
			:th( "GE cost" )
	
	for _, mush in ipairs( MUSHES ) do
		mush = mush .. " mush"
		
		-- create row in mush table
		local row = costtable:tr()
		row:plinkt( mush )
		
		-- query Bucket for this mush's Production JSON
		local bucket_data = bucket('recipe')
			.select('production_json')
			.where('page_name', mush)
			.run()
		
		local data = {}
		for _,entry in pairs(bucket_data) do
			table.insert(data, mw.text.jsonDecode(entry.production_json))
		end

		if #data > 0 then
			local min_price = math.huge
			local min_item
			local min_item_qty
			
			-- for each recipe, assume the mush is created by a single material
			for _, recipe in ipairs( data ) do
				local item = recipe.materials[1].name
				local price = geprices[item]
				local qty = recipe.materials[1].quantity or 1
				local limit = gelimits[item]
				
				-- only consider this item if it has a price (means tradeable) and a GE buy limit of at least 500
				-- the latter is just a simplification to prevent requiring multiple buys of <500 for a given mush
				if price and limit >= 500 then
					price = price * qty * 500
					if price < min_price then
						min_price = price
						min_item = item
						min_item_qty = qty * 500
					end
				end
			end
			
			-- the first recipe should always overwrite this, but verify the value was set anyway
			if min_price and min_price < math.huge then
				row
					:plinkt( min_item )
					:td( lang:formatNum( min_item_qty ) )
					:td( coins( min_price ) )
				total = total + min_price
			else
				row:na():na():na()
				success = false
				mw.log( "ERROR: Could not calculate price for: " .. mush )
			end
		else
			row:na():na():na()
			success = false
			mw.log( "ERROR: Could not retrieve bucket data for: " .. mush )
		end
	end
	
	return string.format(
		'The Mushy Magnolia reward is worth <span class="nocoins coins-pos">%s coins</span>, assuming each mush type is created using the cheapest material option with a [[Grand Exchange#Buying limits|buy limit]] of at least 500; see the table below for the relevant items based on current GE guide prices.\n%s%s',
		lang:formatNum( total ),
		tostring( costtable:allDone() ),
		( success and "" or "[[Category:Pages with script errors]]" )
	)
end

return p