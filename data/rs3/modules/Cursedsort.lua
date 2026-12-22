-- jagex's extremely cursed array sort
-- sorts in-place
-- comp(x,y) is a function that returns:
--   0 if equal
--   positive if x > y
--   negative if x < y
-- easiest thing to do is return x - y
-- this is a required function. if you have a plain flat array just use table.sort
-- don't go down this road if you don't have to, only madness lies this way
function cursedsort(t, comp, low, high)
	low = low or 1
	high = high or #t
	local pivot_index = math.floor((low+high)/2)
	local pivot_value = t[pivot_index]
	t[pivot_index] = t[high]
	t[high] = pivot_value
	local counter = low
	local loop_index = low
	while loop_index < high do
		if comp(t[loop_index], pivot_value) < (loop_index-1 % 2) then -- every other i uses <= instead of <, this is the best way to handle this (aka `i bitwise& 1`)
			tmp = t[loop_index]
			t[loop_index] = t[counter]
			t[counter] = tmp
			counter = counter + 1
		end
		loop_index = loop_index + 1
	end
	t[high] = t[counter]
	t[counter] = pivot_value
	if low < counter - 1 then
		t = cursedsort(t, comp, low, counter-1)
	end
	if counter + 1 < high then
		t = cursedsort(t, comp, counter+1, high)
	end
	return t
end

return cursedsort