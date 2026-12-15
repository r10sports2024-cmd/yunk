return function(src)
	local s = tostring(src or ""):gsub("%s+", ""):gsub("[xX]", "*")
	local pos = 1
	local expr
	local function peek()
		return s:sub(pos, pos)
	end
	local function number()
		local n = s:match("^%d*%.?%d+", pos)
		if not n then error("bad number", 0) end
		pos += #n
		return tonumber(n)
	end
	local function atom()
		local c = peek()
		if c == "(" then
			pos += 1
			local v = expr()
			if peek() ~= ")" then error("missing )", 0) end
			pos += 1
			return v
		elseif c == "-" then
			pos += 1
			return -atom()
		elseif c == "+" then
			pos += 1
			return atom()
		end
		return number()
	end
	local function power()
		local base = atom()
		if peek() == "^" then
			pos += 1
			return base ^ power()
		end
		return base
	end
	local function term()
		local v = power()
		while true do
			local c = peek()
			if c ~= "*" and c ~= "/" and c ~= "%" then return v end
			pos += 1
			local r = power()
			if c == "*" then v *= r elseif c == "/" then v /= r else v %= r end
		end
	end
	function expr()
		local v = term()
		while true do
			local c = peek()
			if c ~= "+" and c ~= "-" then return v end
			pos += 1
			local r = term()
			if c == "+" then v += r else v -= r end
		end
	end
	if s == "" then return nil, "empty" end
	local ok, v = pcall(expr)
	if not ok then return nil, v end
	if pos <= #s then return nil, "unexpected " .. s:sub(pos, pos) end
	if v ~= v or v == math.huge or v == -math.huge then return nil, "not a number" end
	return v
end
