local yesno = require('Module:Yesno')
local chart = require('Module:Chart data')
local array = require('Module:Array')
local addCommas = require('Module:Addcommas')._add
local negativeHypergeometric  = require('Module:Probability').negativeHypergeometric
local min = math.min
local max = math.max
local floor = math.floor
local abs = math.abs

local p = {}

local function formatDecimal(num, isTrueMinMax)
    num = max(min(num, 100 - 1e-9), 0)
    local x = num

    if num > 99 then
        x = abs(100 - num)
    end

    local mag = min(max(-floor(math.log10(x)) + 2, 2), 9)
    local res = string.format('%.' .. mag .. 'f', num ):gsub('0+$', ''):gsub( '%.$', '.0') .. '%'

    if num == 100 - 1e-9 then
        if isTrueMinMax then
            res = '100%'
        else
            res = '99.999999999...%'
        end
    end

    if num < 2^-1074 then
        if isTrueMinMax then
            res = '0%'
        else
            res = res .. string.format(' (<span class="hover-text" title="Exact value can\'t be show as it is smaller than the lowest value that can be represented by a 64 bit floating point">Less than</span> %.2e%%)', 2^-1074)
        end
    elseif num < 1e-4 then
        res = res .. string.format(' (%.2e%%)', num)
    end

    return res
end

local function createPlot(probArr, attempts)
    local plot = chart.newChart{ type='scatter' }
        :setTitle('Chance vs opened sarcophagi')
        :setDimensions('max(1100px, 50vw)', 'max(500px, 45vh)')
        :setXLabel('Opened sarcophagi')
        :setYLabel('Chance [%]')
        :showLegend(false)

    plot.options.colorPalette = {
        chart.colorPalettes.qualitative[1],
        chart.colorPalettes.qualitative[3],
    }

    plot:newDataSet{
        data = chart.convertToXYFormat(probArr),
        pointRadius = 0,
    }

    if attempts <= #probArr then
        plot:newDataSet{
            data = { {x=0, y=probArr[attempts]}, {x=attempts, y=probArr[attempts]}, {x=attempts, y=0} },
            pointRadius = 0,
            borderDash = {10, 10},
            borderWidth = 1,
            lineTension = 0,
            label = '- - -'
        }
    end

    return plot
end

function p.main(frame)
    return p._main(frame:getParent().args)
end

function p._main(args)
    local attempts = tonumber(args.attempts) or 1
    local useLuck = yesno(args.luckRing) or yesno(args.camo)

    local dropDenominator = useLuck and 480 or 625
    local averageAttempts = negativeHypergeometric.mean(dropDenominator, 20)
    averageAttempts = math.floor(averageAttempts * 10 + 0.5) / 10  -- Round to 1 decimal place
    local attemptProb = negativeHypergeometric.cdf(attempts, dropDenominator, 20, true)

    local attemptCountFor50 = negativeHypergeometric.inverseCdf(0.50, dropDenominator, 20)
    local attemptCountFor90 = negativeHypergeometric.inverseCdf(0.90, dropDenominator, 20)
    local attemptCountFor99 = negativeHypergeometric.inverseCdf(0.99, dropDenominator, 20)
    local attemptCountFor9999 = negativeHypergeometric.inverseCdf(0.9999, dropDenominator, 20)
    
    local probArr = {}
    for x = 1, attemptCountFor9999 do
    	probArr[x] = negativeHypergeometric.cdf(x, dropDenominator, 20, true)
    end

    local plot = createPlot(probArr, attempts)

    local res = ''
    .. string.format('You have %s chance to get a scepter after %s opened sarcophagi.',
        formatDecimal(attemptProb),
        addCommas(attempts)
    )
    .. string.format(string.rep('\n* %s at %s attempts', 3),
        '50%', addCommas(attemptCountFor50),
        '90%', addCommas(attemptCountFor90),
        '99%', addCommas(attemptCountFor99)
    )
    .. '\nAverage: ' .. addCommas(averageAttempts)
    .. tostring(plot)

    return res
end

return p