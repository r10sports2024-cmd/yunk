local R = {}

local function hash(s)
	local h = 2166136261
	for i = 1, #s do
		h = bit32.bxor(h, string.byte(s, i))
		h = (h * 16777619) % 4294967296
	end
	h = bit32.bxor(h, bit32.rshift(h, 15))
	h = (h * 2246822507) % 4294967296
	return bit32.bxor(h, bit32.rshift(h, 13))
end

function R.match(registry, gameId, placeId)
	local name, scripts = nil, {}
	local games = type(registry) == "table" and registry.games
	if type(games) ~= "table" then return name, scripts end
	for _, g in games do
		if type(g) == "table" and type(g.scripts) == "table" then
			local places = type(g.places) == "table" and g.places or {}
			local inPlace = table.find(places, placeId) ~= nil
			local inGame = tonumber(g.universe) == gameId and (#places == 0 or inPlace)
			if inGame or inPlace then
				name = name or g.name
				for _, s in g.scripts do
					if type(s) == "table" and type(s.id) == "string" and type(s.url) == "string" then
						scripts[#scripts + 1] = s
					end
				end
			end
		end
	end
	return name, scripts
end

function R.rank(scripts, seed)
	local featured, verified, listed = nil, {}, {}
	for _, s in scripts do
		if s.tier == "featured" and not featured then
			featured = s
		elseif s.tier == "featured" or s.tier == "verified" then
			verified[#verified + 1] = s
		else
			listed[#listed + 1] = s
		end
	end
	local function shuffle(list)
		local keys = {}
		for _, s in list do keys[s] = hash(tostring(seed) .. ":" .. s.id) end
		table.sort(list, function(a, b)
			if keys[a] ~= keys[b] then return keys[a] < keys[b] end
			return a.id < b.id
		end)
	end
	shuffle(verified)
	shuffle(listed)
	local out = {}
	if featured then out[1] = featured end
	for _, s in verified do out[#out + 1] = s end
	for _, s in listed do out[#out + 1] = s end
	return out
end

return R
