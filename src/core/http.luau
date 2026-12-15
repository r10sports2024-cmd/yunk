return function(env)
local _nvL = env._nvL
local _request = env._request
	local function pickRequest()
		local fn = _request
		if type(fn) ~= "function" then
			pcall(function()
				if syn and type(syn.request) == "function" then fn = syn.request end
			end)
		end
		if type(fn) ~= "function" then
			pcall(function()
				if type(http_request) == "function" then fn = http_request end
			end)
		end
		if type(fn) ~= "function" then
			pcall(function()
				if type(request) == "function" then fn = request end
			end)
		end
		if type(fn) ~= "function" then
			pcall(function()
				if fluxus and type(fluxus.request) == "function" then fn = fluxus.request end
			end)
		end
		if type(fn) ~= "function" then
			pcall(function()
				if http and type(http.request) == "function" then fn = http.request end
			end)
		end
		return type(fn) == "function" and fn or nil
	end
	local function mirrorsOf(url)
		local out = { url }
		local user, repo, ref, path = string.match(url, "^https://raw%.githubusercontent%.com/([^/]+)/([^/]+)/([^/]+)/(.+)$")
		if user then
			out[#out + 1] = "https://cdn.jsdelivr.net/gh/" .. user .. "/" .. repo .. "@" .. ref .. "/" .. path
			out[#out + 1] = "https://github.com/" .. user .. "/" .. repo .. "/raw/" .. ref .. "/" .. path
			return out
		end
		local jUser, jRepo, rest = string.match(url, "^https://cdn%.jsdelivr%.net/gh/([^/]+)/([^@]+)@(.+)$")
		if jUser then
			local jRef, jPath = string.match(rest, "^([^/]+)/(.+)$")
			if jRef then
				out[#out + 1] = "https://raw.githubusercontent.com/" .. jUser .. "/" .. jRepo .. "/" .. jRef .. "/" .. jPath
			end
		end
		return out
	end
	local function flattenUrls(urls)
		local raw = type(urls) == "table" and urls or { urls }
		local seen, list = {}, {}
		for i = 1, #raw do
			local u = raw[i]
			if type(u) == "string" and u ~= "" then
				local m = mirrorsOf(u)
				for j = 1, #m do
					local v = m[j]
					if not seen[v] then
						seen[v] = true
						list[#list + 1] = v
					end
				end
			end
		end
		return list
	end
	local function bodyOk(body, minLen, expect)
		if type(body) ~= "string" or #body < minLen then return false end
		if expect == "lua" then
			if string.sub(body, 1, 1) == "{" then return false end
			if string.match(body, "^%s*<") then return false end
		end
		return true
	end
	_nvL._nvHttpGet = function(urls, opts)
		opts = opts or {}
		local minLen = tonumber(opts.minLen) or 1
		local expect = opts.expect
		local retries = math.clamp(math.floor(tonumber(opts.retries) or 2), 0, 8)
		local retryDelay = tonumber(opts.retryDelay) or 0.7
		local list = flattenUrls(urls)
		for attempt = 0, retries do
			local req = pickRequest()
			for i = 1, #list do
				local url = list[i]
				local skipHttpGet = false
				if req then
					local ok, res = pcall(req, {
						Url = url,
						Method = "GET",
						Headers = {
							["User-Agent"] = "Mozilla/5.0",
							["Accept"] = "*/*",
						},
					})
					if ok and type(res) == "table" then
						local code = tonumber(res.StatusCode) or 0
						if code >= 400 then
							skipHttpGet = true
						elseif bodyOk(res.Body, minLen, expect) and (res.Success == true or code == 0 or code < 400) then
							return res.Body
						end
					end
				end
				if not skipHttpGet then
					local ok, data = pcall(function()
						return game:HttpGet(url, true)
					end)
					if ok and bodyOk(data, minLen, expect) then
						return data
					end
				end
			end
			if attempt < retries then
				task.wait(retryDelay * (1 + attempt * 0.65))
			end
		end
		return nil
	end
	_G._nvHttpGet = _nvL._nvHttpGet
end
