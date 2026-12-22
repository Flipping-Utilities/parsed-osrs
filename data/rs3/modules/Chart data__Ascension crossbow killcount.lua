-- <nowiki>
local chart = require 'Module:Chart data'

local p = {}
local KEY_DROPRATE = 1/64
local SIGNET_DROPRATE = 1/50
local KEYTYPE_COUNT = 6

function p.main()
    local oneBow = {}
    local twoBows = {}
    local threeBows = {}

    local d = KEY_DROPRATE * SIGNET_DROPRATE / KEYTYPE_COUNT
    local D = 1 - d

    for kc = 0, 200000, 500 do
        table.insert( oneBow, { x=kc, y=(1 - D^kc)^6 * 100 } )
        table.insert( twoBows, { x=kc, y=(1 - (D^kc + kc * d * D^(kc - 1)))^6 * 100 } )
        table.insert( threeBows, { x=kc, y=(1 - (D^kc + kc * d * D^(kc - 1) + kc * (kc - 1) / 2 * d^2 * D^(kc - 2)))^6 * 100 } )
    end

    local plot = chart.newChart{ type='scatter' }
        :setTitle( 'Probability to get one or two ascension crossbows assuming not buying any keys' )
        :setXLabel( 'Capsarius kill count' )
        :setYLabel( 'Probability [%]' )
        :setDimensions( '40vw', '40vh' )

    plot:newDataSet{
        data = oneBow,
        label = 'First crossbow',
        pointRadius = 0
    }
    plot:newDataSet{
        data = twoBows,
        label = 'Two crossbows',
        pointRadius = 0
    }
    plot:newDataSet{
        data = threeBows,
        label = 'Three crossbows',
        pointRadius = 0
    }

    return plot
end

return p
-- </nowiki>