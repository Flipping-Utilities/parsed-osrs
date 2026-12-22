-- <pre>
local p = {}

local floor = math.floor
local lang = mw.getContentLanguage()

function p.main(frame)
	local invokeArgs = frame.args
    local args = frame:getParent().args
    
    return p._main( invokeArgs, args )
end

function p._main(invokeArgs,args)
	--arguments
	local defence = tonumber(args.defenceLevel) or 0
	local armour = tonumber(args.totalArmour) or 0

	--array
	local fungalShieldArr = {}
	for i = -10, 10 do
		fungalShieldArr[i] = calculateFungalShieldLifePointsPool(defence,armour,i)
	end
	
	   --table for output
	local resultsDiv = mw.html.create( 'div' )
	local resultsTable = mw.html.create( 'table' )
	
		resultsTable:addClass( 'wikitable' )
		:attr("style","text-align: center")
		:tag( 'tr' )
			:tag( 'th' )
				:wikitext('Possible amount of Life Points stored in the Fungal Shield')
					:attr( 'colspan', 21)
			:done()
		:done()
		:tag( 'tr' )
			:tag( 'th' )
				:wikitext('Minimum')
			:done()
			:tag( 'th' )
				:wikitext('')
					:attr( 'colspan', 9)
			:done()
			:tag( 'th' )
				:wikitext('Median')
			:done()
			:tag( 'th' )
				:wikitext('')
					:attr( 'colspan', 9)
			:done()
			:tag( 'th' )
				:wikitext('Maximum')
			:done()
		:done()
		:tag ( 'tr' )
			:tag( 'td' )
				:wikitext( string.format("%s",lang:formatNum(fungalShieldArr[-10])) )
			:done()
			:tag( 'td' )
				:wikitext( string.format("%s",lang:formatNum(fungalShieldArr[-9])) )
			:done()
			:tag( 'td' )
				:wikitext( string.format("%s",lang:formatNum(fungalShieldArr[-8])) )
			:done()
			:tag( 'td' )
				:wikitext( string.format("%s",lang:formatNum(fungalShieldArr[-7])) )
			:done()
			:tag( 'td' )
				:wikitext( string.format("%s",lang:formatNum(fungalShieldArr[-6])) )
			:done()
			:tag( 'td' )
				:wikitext( string.format("%s",lang:formatNum(fungalShieldArr[-5])) )
			:done()
			:tag( 'td' )
				:wikitext( string.format("%s",lang:formatNum(fungalShieldArr[-4])) )
			:done()
			:tag( 'td' )
				:wikitext( string.format("%s",lang:formatNum(fungalShieldArr[-3])) )
			:done()
			:tag( 'td' )
				:wikitext( string.format("%s",lang:formatNum(fungalShieldArr[-2])) )
			:done()
			:tag( 'td' )
				:wikitext( string.format("%s",lang:formatNum(fungalShieldArr[-1])) )
			:done()
			:tag( 'td' )
				:wikitext( string.format("<b>%s</b>",lang:formatNum(fungalShieldArr[0])) )
			:done()
			:tag( 'td' )
				:wikitext( string.format("%s",lang:formatNum(fungalShieldArr[1])) )
			:done()
			:tag( 'td' )
				:wikitext( string.format("%s",lang:formatNum(fungalShieldArr[2])) )
			:done()
			:tag( 'td' )
				:wikitext( string.format("%s",lang:formatNum(fungalShieldArr[3])) )
			:done()
			:tag( 'td' )
				:wikitext( string.format("%s",lang:formatNum(fungalShieldArr[4])) )
			:done()
			:tag( 'td' )
				:wikitext( string.format("%s",lang:formatNum(fungalShieldArr[5])) )
			:done()
			:tag( 'td' )
				:wikitext( string.format("%s",lang:formatNum(fungalShieldArr[6])) )
			:done()
			:tag( 'td' )
				:wikitext( string.format("%s",lang:formatNum(fungalShieldArr[7])) )
			:done()
			:tag( 'td' )
				:wikitext( string.format("%s",lang:formatNum(fungalShieldArr[8])) )
			:done()
			:tag( 'td' )
				:wikitext( string.format("%s",lang:formatNum(fungalShieldArr[9])) )
			:done()
			:tag( 'td' )
				:wikitext( string.format("%s",lang:formatNum(fungalShieldArr[10])) )
			:done()
		:done()
		
	--return results (table)
	resultsDiv:node(tostring(resultsTable))
	return resultsDiv

end

function calculateFungalShieldLifePointsPool(defenceVal,armourVal,N)
	local fungalShield = floor( floor(armourVal*defenceVal/100) + (armourVal)*defenceVal/100*0.01*N)
	return fungalShield
end

return p