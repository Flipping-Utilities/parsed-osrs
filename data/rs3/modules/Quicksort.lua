--in-place quicksort
function quicksort(t, comp, start, endi)
	comp = comp or function(a,b) return a <= b end
	start, endi = start or 1, endi or #t
	--partition w.r.t. first element
	if(endi - start < 1) then return t end
	local pivot = start
	for i = start + 1, endi do
		if comp(t[i], t[pivot]) then
			if i == pivot + 1 then
				t[pivot],t[pivot+1] = t[pivot+1],t[pivot]
			else
				t[pivot],t[pivot+1],t[i] = t[i],t[pivot],t[pivot+1]
			end
			pivot = pivot + 1
		end
	end
	t = quicksort(t, comp, start, pivot - 1)
	return quicksort(t, comp, pivot + 1, endi)
end

return quicksort
-- example tests for the console
-- =unpack(p({5, 2, 7, 3, 4, 7, 1}))
--    sorts in ascending order
-- =unpack(p({5, 2, 7, 3, 4, 7, 1}, function(a,b) return a>b end))
--    sorts in descending order
-- mw.logObject(p({{'a', 5}, {'b', 2}, {'c', 7}, {'d', 3}, {'e', 4}, {'f', 7}, {'g', 1}}, function(a,b) return a[2]<b[2] end))
--    sorts in ascending order of second element
-- mw.logObject(p({{'a', 5}, {'b', 2}, {'c', 7}, {'d', 3}, {'e', 4}, {'f', 7}, {'g', 1}}, function(a,b) return a[2]<=b[2] end))
--    sorts in ascending order of second element - slight difference between c and f vs the previous sort