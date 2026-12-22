{{documentation}}
Helps create the json to generate charts using [https://www.chartjs.org/ Chart.js v3] through [[MediaWiki:Gadget-Charts-core.js]].

{{Helper module|name = Chart data
|fname1 = _main(&nbsp;args&nbsp;)
|ftype1 = table/chart
|fuse1 = Turns a table/chart object into a json string.

|fname2 = <nowiki>convertToXYFormat(&nbsp;ys, [xs|{}]&nbsp;)</nowiki>
|ftype2 = table, table
|fuse2 = Converts the <code>ys</code> array into an array of <code>{x = n, y = y[n]}</code> tables. If <code>xs</code> is already partially filled it will use <code>{x = x[n], y = y[n]}</code> until all values in <code>xs</code> are used, then it will use <code>{x = n, y = y[n]}</code> again for the remaining values in <code>ys</code>.

|fname3 = <nowiki>generateXYFromFunc(&nbsp;func, start_x, end_x, [step|1]&nbsp;)</nowiki>
|ftype3 = function, number, number, number
|fuse3 = Returns an arry of <code>{x = n, y = fun(n)}</code> tables where n ranges from <code>start_x</code> to <code>end_x</code> in <code>step</code> increments. Be careful when using decimal <code>step</code> values as floating point error can cause the generator to stop one element too soon.

|fname4 = <nowiki>jagexInterpolation(&nbsp;low_chance, high_chance, start_level, end_level&nbsp;)</nowiki>
|ftype4 = number, number, number, number
|fuse4 =

|fname5 = <nowiki>newChart(&nbsp;[options]&nbsp;)</nowiki>
|ftype5 = table
|fuse5 = Returns a new chart object. <code>options</code> is a table with options in the [https://www.chartjs.org/ Chart.js] format. Most options will be set automatically or will be set later with other functions if not already defined. Usually all you need to define here is the chart type e.g. <code>newChart{ type = 'scatter' }</code>. '''Check the modules documentation for more info'''.

|fname6 = <nowiki>chart:addDataSets(&nbsp;...&nbsp;)</nowiki>
|ftype6 = table/dataSet object
|fuse6 = Appends all given data sets to the <code>chart.data.datasets</code> table.

|fname7 = <nowiki>chart:addDataLabels(&nbsp;labels&nbsp;)</nowiki>
|ftype7 = table
|fuse7 = Appends all items in <code>labels</code> to the <code>chart.data.labels</code> table.

|fname8 = <nowiki>chart:setDimensions(&nbsp;width, [height|width], [minWidth|400], [minHeight|400], [resizable|true]&nbsp;)</nowiki>
|ftype8 = number/string, number/string, number/string, number/string, boolean
|fuse8 = Sets the dimensions of the chart. If a number is given to <code>width</code>, <code>height</code>, <code>minWidth</code> and <code>minHeight</code> it will be assumed you meant pixels. You can also use strings like <code>100%</code> to fill the available space, <code>60vw</code>/<code>60vh</code> to dynamically scale the simensions to the viewport size (i.e. 60vw = 60% of browser's window width). If <code>resizable</code> is true, the chart can be dragged by the lower right corner to change its size. If this function is not called the default values are width = 60vw, height = 60vh, minWidth = 400px, minHeight = 400px and resizable = true.

|fname9 = <nowiki>chart:setTitle(&nbsp;[text|nil], [position|'top']&nbsp;)</nowiki>
|ftype9 = string, string
|fuse9 = Sets the label title of the chart. A value of nil will remove the current title.

|fname10 = <nowiki>chart:setXLabel(&nbsp;[label|nil]&nbsp;)</nowiki>
|ftype10 = string
|fuse10 = Sets the label for the x axis. Only works on chart types 'line', 'bar', 'bubble' and 'scatter'. If used without arguments it will remove the current label.

|fname11 = <nowiki>chart:setYLabel(&nbsp;[label|nil]&nbsp;)</nowiki>
|ftype11 = string
|fuse11 = Sets the label for the y axis. Only works on chart types 'line', 'bar', 'bubble' and 'scatter'. If used without arguments it will remove the current label.

|fname12 = <nowiki>chart:setXLimits(&nbsp;[min|nil], [max|nil], [step|nil]&nbsp;)</nowiki>
|ftype12 = number, number, number
|fuse12 = Sets the start, stop and step size of the x axis. Any argument with a value of nil will remove that setting. Only works on chart types 'bubble' and 'scatter'.

|fname13 = <nowiki>chart:setYLimits(&nbsp;[min|nil], [max|nil], [step|nil]&nbsp;)</nowiki>
|ftype13 = number, number, number
|fuse13 = Sets the start, stop and step size of the y axis. Any argument with a value of nil will remove that setting. Only works on chart types 'line', 'bar', 'bubble' and 'scatter'.

|fname14 = <nowiki>chart:setRadialLimits(&nbsp;[min|nil], [max|nil], [step|nil]&nbsp;)</nowiki>
|ftype14 = number, number, number
|fuse14 = Sets the start, stop and step size of the r axis on polar plots. Any argument with a value of nil will remove that setting. Only works on chart types 'radar' and 'polarArea'.

|fname15 = <nowiki>chart:setXAxisType(&nbsp;[type|nil]&nbsp;)</nowiki>
|ftype15 = string
|fuse15 = Sets the axis type. Supported values are 'linear', 'logarithmic', 'category' and 'time'. If called without arguments it will reset back to the default value 'linear'. Only works on chart types 'bar', 'bubble', 'line' and 'scatter'.

|fname16 = <nowiki>chart:setYAxisType(&nbsp;[type|nil]&nbsp;)</nowiki>
|ftype16 = string
|fuse16 = Same as <code>chart:setXAxisType()</code> but for the y axis. Only works on chart types 'bar', 'bubble', 'line' and 'scatter'.

|fname17 = <nowiki>chart:showLegend(&nbsp;val&nbsp;)</nowiki>
|ftype17 = boolean
|fuse17 = Hides the legend if <code>val</code> is <samp>false</samp>.

|fname18 = <nowiki>chart:setOptions(&nbsp;options&nbsp;)</nowiki>
|ftype18 = table
|fuse18 = Sets options using [https://www.chartjs.org/ Chart.js] format but makes sure you only change the given settings and not accidentally delete already existing settings. i.e. using <code><nowiki>chart:setOptions{ scales = {x = {max = 100}} }</nowiki></code> while <code><nowiki>{scales = {x = {min = 0}}}</nowiki></code> already exists will result in <code><nowiki>{scales = {x = {min = 0, max = 100}}}</nowiki></code>.

|fname19 = chart:flipXY()
|ftype19 = N/A
|fuse19 = Turn the bar chart into a horizontal one. Only has an effect on bar charts.

|fname20 = chart:debug()
|ftype20 = N/A
|fuse20 = Pretty prints the internal structure since you can't use mw.logObject to do so.

|fname21 = <nowiki>chart:newDataSet(&nbsp;[options]&nbsp;)</nowiki>
|ftype21 = table
|fuse21 = Returns a new dataSet object which is also automatically added to the chart datasets table.

|fname22 = dataSet:addData(&nbsp;data&nbsp;)
|ftype22 = table
|fuse22 = Appends the values of <code>data</code> to the already existing data stored in the dataSet.data array. Using <code>dataset.data = data</code> will overwrite any stored data.

|fname23 = dataSet:addDataPoint(&nbsp;data&nbsp;)
|ftype23 = number/table
|fuse23 = Append a single value to the <code>dataSet.data</code> array. Same as <code>table.insert(&nbsp;dataSet.data, data&nbsp;)</code>.

|fname24 = dataSet:setOptions(&nbsp;options&nbsp;)
|ftype24 = table
|fuse24 = Sets options using [https://www.chartjs.org/ Chart.js] format.

|fname25 = dataSet:done()
|ftype25 = N/A
|fuse25 = Returns the parent chart object again.

|example =
<syntaxhighlight lang='lua'>
local p = {}
local chart = require( 'Module:Chart data' )

-- This chart can then be added to a page using {{Chart data|<module name>|pie}} or {{#Invoke:<module name>|pie}}
-- It could also further be used be another module/function
function p.pie()
    local plot = chart.newChart{ type = 'pie' }
    plot:setDimensions( '40vw', nil, 400, nil, true ) -- Pie chart is always square
    plot.colorPalette = chart.colorPalettes.green
    local labels = {}
    local set = plot:newDataSet()

    for i = 1, 6 do
        set:addDataPoint( math.floor( math.sqrt( i ) * 10 + 0.5 ) / 10 )
        table.insert( labels, 'Value ' .. i )
    end

    plot:addDataLabels( labels )

    return plot
end

return p

-------------------------------------------------------------
local p = {}
local chart = require( 'Module:Chart data' )

function p.bar()
    local plot = chart.newChart{ type = 'bar' }
        :setDimensions( '40%', 600, 400, 400, true ) -- Settings can be chained
        :setXLabel( 'x axis label' )
        :setYLabel( 'y axis label' )

    for i = 1, 2 do
        local set = plot:newDataSet()
        for j = 1, 6 do
            set:addDataPoint( math.sqrt( i*j ) )
        end
        set.label = 'Set ' .. i

        if i == 1 then
            set.color = chart.colorPalettes.green[3]
        else
            set.color = chart.colorPalettes.orange[3]
        end
    end

    local labels = {}

    for i = 1, 6 do
        table.insert( labels, 'Value ' .. i )
    end

    plot:addDataLabels( labels )

    return 'Some header text' .. plot -- Charts are automatically converted to strings when appended to another string
end

return p
</syntaxhighlight>
}}

==Usage==
To create a chart we need to create JSON in a format described by [https://www.chartjs.org/docs/latest/charts/line.html chart.js].
To make this a bit easier we can write a lua table instead which is then converted to a JSON using <code>chart._main()</code>.
An example of this is [[Module:Chart data/xp chart]], which can then be displayed on a page using {{t|Chart data|Chart data/xp chart|width=40vw|height=40vh}} resulting in:

{{Chart data|Chart data/xp chart|width=40vw|height=40vh}}

To make the construction of this table a bit easier, the chart class is provided which internally has the extact same structure as if we manually created the table. The chart class just sets a bunch of default settings based on what chart type you are creating; it also makes it a lot easier to deal with the colors of your data and provides a bunch of functions to easily set axis labels, axis start and stop values, axis type, etc.

===Create new chart object===
<syntaxhighlight lang='lua'>
local chart = require( 'Module:Chart data' )

local plot = chart.newChart{ type = 'scatter' } -- If no type is given it will default to 'scatter'
plot.fill = true -- Show background, exact behaviour depends on chart type

-- The above two lines are equivalent to
local plot = chart.newChart{ type = 'scatter', fill = true }
</syntaxhighlight>

===Chaining functions===
<syntaxhighlight lang='lua'>
local plot = chart.newChart()
    :setDimensions( '40vh', '50vw', '400px', '400px', true )
    :setTitle( 'My title' )
    
-- Or
local plot = chart.newChart()
plot:setDimensions( '40vh', '50vw', '400px', '400px', true )
plot:setTitle( 'My title' )
</syntaxhighlight>

===Datasets===
<syntaxhighlight lang='lua'>
local plot = chart.newChart()

local dataSet = plot:newDataSet() -- This data set is already added to plot so you don't need to use plot:addDataSets( dataSet )
dataSet.data = chart.generateXYFromFunc( ... )
dataSet:addDataPoint( { x=5, y=10} ) -- Append another data point to the already existing data
dataSet:setOptions{ fill = true }

-- Or
plot:newDataSet{ data = chart.generateXYFromFunc( ... ), fill = true }
    :addDataPoint( { x=5, y=10 } )
</syntaxhighlight>

You can also add datasets that you created somewhere else. The downside is that you then can't use addData/addDataPoint/setOptions functions on that set.
<syntaxhighlight lang='lua'>
local set = chart.generateXYFromFunc( ... )

plot:addDataSets( set )
</syntaxhighlight>

Datasets can also chain functions
<syntaxhighlight lang='lua'>
local plot = chart.newChart()
    :newDataSet{ data = myDataSet }
        :addDataPoint( { x=5, y=10 } )
    :done()
    :newDataSet{ data = anotherDataSet }:done()
</syntaxhighlight>

===Color Palettes===
chart.colorPalettes has a few pre-defined color Palettes. These Palettes are made up of [[Module:Rgba]] objects. Colors will default to black if there are more datasets than colors in the palette.

You can set your prefered Palette for your chart with <code>myChart.colorPalette = chart.colorPalettes.blue</code>, in case of chart type bar of horizontalbar your can also set it per data set <code>myDataSet.colorPalette = chart.colorPalettes.orange</code> or if you want all bars of a given set to be the same color <code>myDataSet.color = chart.colorPalettes.orange[3]</code>.

It is possible to define your own color Palette as an array of [[Module:Rgba]] objects.

The chart class has the following color opions:

* <code>backgroundAlpha</code> - sets the <code>rgba:fade()</code> value for background colors.
* <code>hoverLightenValue</code> - sets the <code>rgba:lighten()</code> value for when you hover over a data point.
* <code>hoverAlpha</code> - sets the <code>rgba:fade()</code> value for when you hover over a data point.
* <code>hoverSaturateValue</code> - sets the <code>rgba:saturate()</code> value for when you hover over a data point.

Their default value depend on the cart type but you can manually set them using:
<pre>
chart:setOptions{
    backgroundAlpha = <number>,
    hoverLightenValue = <number>,
    hoverAlpha = <number>,
    hoverSaturateValue = <number>
}
</pre>
<div style="display:flex;flex-wrap:wrap;align-items:center;">
<div>
{{Chart data|Chart data/doc examples|colorQualitative}}
{| class="wikitable mw-collapsible mw-collapsed" style="width:100%"
|-
|Code
|-
|
{{t|Chart data|Chart data/doc examples|colorQualitative}}
{{#Invoke:Chart data/doc examples|getFunctionText|colorQualitative}}
|}
</div>
<div>
{{Chart data|Chart data/doc examples|colorBlue}}
{| class="wikitable mw-collapsible mw-collapsed" style="width:100%"
|-
|Code
|-
|
{{t|Chart data|Chart data/doc examples|colorBlue}}
{{#Invoke:Chart data/doc examples|getFunctionText|colorBlue}}
|}
</div>
<div>
{{Chart data|Chart data/doc examples|colorGreen}}
{| class="wikitable mw-collapsible mw-collapsed" style="width:100%"
|-
|Code
|-
|
{{t|Chart data|Chart data/doc examples|colorGreen}}
{{#Invoke:Chart data/doc examples|getFunctionText|colorGreen}}
|}
</div>
<div>
{{Chart data|Chart data/doc examples|colorBlueGreen}}
{| class="wikitable mw-collapsible mw-collapsed" style="width:100%"
|-
|Code
|-
|
{{t|Chart data|Chart data/doc examples|colorBlueGreen}}
{{#Invoke:Chart data/doc examples|getFunctionText|colorBlueGreen}}
|}
</div>
<div>
{{Chart data|Chart data/doc examples|colorOrange}}
{| class="wikitable mw-collapsible mw-collapsed" style="width:100%"
|-
|Code
|-
|
{{t|Chart data|Chart data/doc examples|colorOrange}}
{{#Invoke:Chart data/doc examples|getFunctionText|colorOrange}}
|}
</div>
<div>
{{Chart data|Chart data/doc examples|colorOverflow}}
{| class="wikitable mw-collapsible mw-collapsed" style="width:100%"
|-
|Code
|-
|
{{t|Chart data|Chart data/doc examples|colorOverflow}}
{{#Invoke:Chart data/doc examples|getFunctionText|colorOverflow}}
|}
</div>
<div>
{{Chart data|Chart data/doc examples|customColorPalette}}
{| class="wikitable mw-collapsible mw-collapsed" style="width:100%"
|-
|Code
|-
|
{{t|Chart data|Chart data/doc examples|customColorPalette}}
{{#Invoke:Chart data/doc examples|getFunctionText|customColorPalette}}
|}
</div>
<div>
{{Chart data|Chart data/doc examples|colorOptions}}
{| class="wikitable mw-collapsible mw-collapsed" style="width:100%"
|-
|Code
|-
|
{{t|Chart data|Chart data/doc examples|colorOptions}}
{{#Invoke:Chart data/doc examples|getFunctionText|colorOptions}}
|}
</div>
</div>
===Examples===
<div style="display:flex;flex-wrap:wrap;align-items:center;">
<div>
{{#Invoke:Chart data/doc examples|line}}
{| class="wikitable mw-collapsible mw-collapsed" style="width:100%"
|-
|Code
|-
|
<code><nowiki>{{#Invoke:Chart data/doc examples|line}}</nowiki></code>
{{#Invoke:Chart data/doc examples|getFunctionText|line}}
|}
</div>
<div>
{{Chart data|Chart data/doc examples|bar}}
{| class="wikitable mw-collapsible mw-collapsed" style="width:100%"
|-
|Code
|-
|
{{t|Chart data|Chart data/doc examples|bar}}
{{#Invoke:Chart data/doc examples|getFunctionText|bar}}
|}
</div>
<div>
{{Chart data|Chart data/doc examples|horizontalBar}}
{| class="wikitable mw-collapsible mw-collapsed" style="width:100%"
|-
|Code
|-
|
{{t|Chart data|Chart data/doc examples|horizontalBar}}
{{#Invoke:Chart data/doc examples|getFunctionText|horizontalBar}}
|}
</div>
<div>
{{Chart data|Chart data/doc examples|radar}}
{| class="wikitable mw-collapsible mw-collapsed" style="width:100%"
|-
|Code
|-
|
{{t|Chart data|Chart data/doc examples|radar}}
{{#Invoke:Chart data/doc examples|getFunctionText|radar}}
|}
</div>
<div>
{{Chart data|Chart data/doc examples|pie}}
{| class="wikitable mw-collapsible mw-collapsed" style="width:100%"
|-
|Code
|-
|
{{t|Chart data|Chart data/doc examples|pie}}
{{#Invoke:Chart data/doc examples|getFunctionText|pie}}
|}
</div>
<div>
{{Chart data|Chart data/doc examples|doughnut}}
{| class="wikitable mw-collapsible mw-collapsed" style="width:100%"
|-
|Code
|-
|
{{t|Chart data|Chart data/doc examples|doughnut}}
{{#Invoke:Chart data/doc examples|getFunctionText|doughnut}}
|}
</div>
<div>
{{Chart data|Chart data/doc examples|polarArea}}
{| class="wikitable mw-collapsible mw-collapsed" style="width:100%"
|-
|Code
|-
|
{{t|Chart data|Chart data/doc examples|polarArea}}
{{#Invoke:Chart data/doc examples|getFunctionText|polarArea}}
|}
</div>
<div>
{{Chart data|Chart data/doc examples|bubble}}
{| class="wikitable mw-collapsible mw-collapsed" style="width:100%"
|-
|Code
|-
|
{{t|Chart data|Chart data/doc examples|bubble}}
{{#Invoke:Chart data/doc examples|getFunctionText|bubble}}
|}
</div>
<div>
{{Chart data|Chart data/doc examples|scatter}}
{| class="wikitable mw-collapsible mw-collapsed" style="width:100%"
|-
|Code
|-
|
{{t|Chart data|Chart data/doc examples|scatter}}
{{#Invoke:Chart data/doc examples|getFunctionText|scatter}}
|}
</div>
</div>