-- Module: AutoIncrementTable
local p = {}

-- Function to generate a table with auto-incrementing "Step" column
function p.AutoIncrementProgressTable(frame)
    local args = frame.args
    local rows = {}
    local steps = 1
    local rowData = {}

    -- Start building the table with the specified class
    table.insert(rows, '{| class="wikitable lighttable align-center-1"')
    
    -- Add headers for "Step", "Activity", and "Notes" columns with specified widths
    table.insert(rows, '! Step !! style="width:40%;" | Activity !! style="width:60%;" | Notes')

    -- Iterate through the provided arguments
    local i = 1
    while args[i] do
    	
    	mw.log(args[i])
    	
        if mw.text.trim(args[i]) == "-" then
            -- Process the collected row data when encountering '-'
            if #rowData > 0 then
                local activity = rowData[1] or ""
                local notes = rowData[2] or ""
                
                table.insert(rows, "|-")
                
                if string.find(notes, "N/A") then
				    table.insert(rows, "<tr><td>" .. steps .. "</td><td>" .. activity .. "</td><td " .. notes .. ">N/A</td></tr>")
				else
	                table.insert(rows, "| " .. steps .. " || " .. activity .. " || " .. notes)
                end
                
                steps = steps + 1
                rowData = {}  -- Reset rowData for the next row
            end
        else
            -- Collect row data
            table.insert(rowData, args[i])
        end

        i = i + 1
    end

    -- Handle any remaining data not followed by '-'
    if #rowData > 0 then
        local activity = rowData[1] or ""
        local notes = rowData[2] or ""
        table.insert(rows, "|-")
        table.insert(rows, "| " .. steps .. " || " .. activity .. " || " .. notes)
    end

    -- End the table
    table.insert(rows, "|}")

    -- Return the constructed table
    return table.concat(rows, "\n")
end

return p