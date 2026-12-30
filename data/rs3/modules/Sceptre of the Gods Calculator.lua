local chart = require('Module:Chart data')
local addCommas = require('Module:Addcommas')._add
local min = math.min
local max = math.max
local floor = math.floor
local abs = math.abs

local p = {}

-- Builds a cumulative distribution and calculates the expected attempts.
local function variableProbability(probabilityFunction, maxAttempts, targetChance, tailProbability)
	local distribution = {}
	local survival = 1
	local average = 0
	local attempt = 0

	while true do
		attempt = attempt + 1
		average = average + survival

		local chance = probabilityFunction(attempt)
		survival = survival * (1 - chance)

		distribution[attempt] = 1 - survival

		if attempt >= maxAttempts and distribution[attempt] >= targetChance then
			break
		end
	end

	-- Expected attempts remaining after the final calculated attempt.
	average = average + survival / tailProbability
	
	return distribution, average
end

-- Returns the first attempt where the cumulative probability reaches chance.
local function inverseCdf(distribution, chance)
	for attempt = 1, #distribution do
		if distribution[attempt] >= chance then
			return attempt
		end
	end

	return nil
end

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
            data = { 
				{ x=0, y=probArr[attempts] }, 
				{ x=attempts, y=probArr[attempts] }, 
				{ x=attempts, y=0 } 
			},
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
	local luckModifiers = {
		none = 0,
		t2 = 0.01,
		t3 = 0.02,
		t4 = 0.03
	}

	local luck = tostring(args.luck or 'none'):lower()
	local luckModifier = luckModifiers[luck] or 0

	-- First attempt uses n = 0, giving base denominator of 480.
	-- Decreases the denominator for each attempt after that until 1/20
	local minimumDenominator = 20
	local maxAttempts = 480 - minimumDenominator + 1
	local function scepterDropProbability(attempt)
		local denominator = max(minimumDenominator, 480 - (attempt - 1))

		return 1 / (denominator * (1 - luckModifier))
	end

	-- The base sequence reaches a guaranteed drop within 480 attempts.
	local tailProbability = 1 / (minimumDenominator * (1 - luckModifier))

	local distribution, averageAttempts = variableProbability(scepterDropProbability, maxAttempts, 0.9999, tailProbability)

	averageAttempts = floor(averageAttempts * 10 + 0.5) / 10
	local attempts = floor(tonumber(args.attempts) or 1)
	attempts = max(1, min(attempts, maxAttempts))

	local attemptProb = distribution[attempts] * 100
	local attemptCountFor50 = inverseCdf(distribution, 0.50)
	local attemptCountFor90 = inverseCdf(distribution, 0.90)
	local attemptCountFor99 = inverseCdf(distribution, 0.99)
	local attemptCountFor9999 = inverseCdf(distribution, 0.9999)

	-- Convert distribution to percentages for the chart.
	local probArr = {}
	for attempt = 1, maxAttempts do
		probArr[attempt] = distribution[attempt] * 100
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