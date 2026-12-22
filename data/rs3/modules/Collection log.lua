require("strict");

local getArgs = require("Module:Arguments").getArgs;

local p = {};

local function isFrame(frame)
	return type(frame) == "table"
		and type(frame.args) == "table"
		and type(frame.getParent) == "function";
end

function p.buildTable(frame)
	local args = getArgs(frame);
	frame = isFrame(frame) and frame or mw.getCurrentFrame();

	local function plink(item, img)
		return frame:expandTemplate{ title = "plink", args = { item, img = img } };
	end

	local t = mw.html.create("table")
		:addClass("wikitable lighttable individual");

	local cols = tonumber(args.cols) or 6;

	do
		local caption = args.caption;
		if caption then
			t:tag("caption"):wikitext(caption);
		end
	end

	local l;
	local i = 1;
	while (args[i] ~= nil) do
		local item = args[i];
		if (i % cols == 1) then
			if (l ~= nil) then
				l:newline():wikitext("\t");
			end
			-- Start a new line
			l = t:newline():wikitext("\t"):tag("tr");
		end

		local img = args["img"..i];
		l:newline():wikitext("\t\t"):tag("td"):wikitext(plink(item, img));

		i = i + 1;
	end
	
	if (l ~= nil) and (i > cols) then
		while (i % cols ~= 1) do
			l:newline():wikitext("\t\t"):tag("td")
				:addClass("table-na nohighlight")
				:css("text-align", "center")
				:wikitext("-");
			i = i + 1;
		end
		l:newline():wikitext("\t");
		t:newline();
	end

	return t;
end

return p;