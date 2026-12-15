local fs = require("@lune/fs")
local serde = require("@lune/serde")

local LOG = "public/updates.json"
local SNAP = "tools/commands.json"
local ORDER = {"version", "date", "title", "added", "fixed", "changed", "removed"}

local function scan()
	local found = {}
	for _, file in fs.readDir("src/commands") do
		if file:match("%.luau$") then
			local src = fs.readFile("src/commands/" .. file)
			for name, desc in src:gmatch('reg%(%s*"([^"]+)"%s*,%s*"([^"]*)"') do found[name] = desc end
			for name, desc in src:gmatch('add%(%s*"%a+"%s*,%s*"([^"]+)"%s*,%s*"([^"]*)"') do found[name] = desc end
			for name, desc in src:gmatch('[%w_]+%(%s*"%a+"%s*,%s*"([^"]+)"%s*,%s*%b{}%s*,%s*"([^"]*)"') do found[name] = desc end
		end
	end
	local out = {}
	for name, desc in found do
		if not (name:sub(1, 2) == "un" and found[name:sub(3)]) then out[name] = desc end
	end
	return out
end

local function sorted(map)
	local keys = {}
	for k in map do keys[#keys + 1] = k end
	table.sort(keys)
	return keys
end

local function q(s)
	return serde.encode("json", s)
end

local function value(v, indent)
	if type(v) == "table" then
		if #v == 0 then return "[]" end
		local lines = {}
		for i, item in v do lines[i] = indent .. "  " .. value(item, indent .. "  ") end
		return "[\n" .. table.concat(lines, ",\n") .. "\n" .. indent .. "]"
	elseif type(v) == "string" then
		return q(v)
	end
	return tostring(v)
end

local function writeLog(log)
	local blocks = {}
	for _, e in log do
		local keys, used = {}, {}
		for _, k in ORDER do
			if e[k] ~= nil then keys[#keys + 1] = k used[k] = true end
		end
		for _, k in sorted(e) do
			if not used[k] then keys[#keys + 1] = k end
		end
		local lines = {}
		for _, k in keys do lines[#lines + 1] = "    " .. q(k) .. ": " .. value(e[k], "    ") end
		blocks[#blocks + 1] = "  {\n" .. table.concat(lines, ",\n") .. "\n  }"
	end
	fs.writeFile(LOG, "[\n" .. table.concat(blocks, ",\n") .. "\n]\n")
end

local function writeSnap(cmds)
	local lines = {}
	for _, name in sorted(cmds) do lines[#lines + 1] = "  " .. q(name) .. ": " .. q(cmds[name]) end
	fs.writeFile(SNAP, "{\n" .. table.concat(lines, ",\n") .. "\n}\n")
end

local function bump(v)
	local head, last = tostring(v or "0.0"):match("^(.-)(%d+)$")
	if not head then return "1.0" end
	return head .. tostring(tonumber(last) + 1)
end

local function lineFor(list, name)
	for i, s in list do
		if s == name or s:sub(1, #name + 1) == name .. ":" then return i end
	end
	return nil
end

local function count(n, word)
	return n .. " " .. word .. (n == 1 and "" or "s")
end

local cmds = scan()
if not fs.isFile(SNAP) then
	writeSnap(cmds)
	print("changelog: saved the command list, future builds will log changes")
	return
end
local old = serde.decode("json", fs.readFile(SNAP))
local added, removed = {}, {}
for _, name in sorted(cmds) do
	if old[name] == nil then added[#added + 1] = name end
end
for _, name in sorted(old) do
	if cmds[name] == nil then removed[#removed + 1] = name end
end
if #added == 0 and #removed == 0 then
	print("changelog: no command changes")
	return
end

local log = fs.isFile(LOG) and serde.decode("json", fs.readFile(LOG)) or {}
local today = os.date("%Y-%m-%d")
local entry = log[1]
if not (entry and entry.auto == true and entry.date == today) then
	entry = {version = bump(log[1] and log[1].version), date = today, auto = true}
	table.insert(log, 1, entry)
end
entry.added = entry.added or {}
entry.removed = entry.removed or {}
for _, name in added do
	local gone = lineFor(entry.removed, name)
	if gone then
		table.remove(entry.removed, gone)
	elseif not lineFor(entry.added, name) then
		entry.added[#entry.added + 1] = name .. ": " .. cmds[name]
	end
end
for _, name in removed do
	local fresh = lineFor(entry.added, name)
	if fresh then
		table.remove(entry.added, fresh)
	elseif not lineFor(entry.removed, name) then
		entry.removed[#entry.removed + 1] = name .. ": " .. old[name]
	end
end
table.sort(entry.added)
table.sort(entry.removed)
local bits = {}
if #entry.added > 0 then bits[#bits + 1] = count(#entry.added, "new command") end
if #entry.removed > 0 then bits[#bits + 1] = count(#entry.removed, "removed command") end
entry.title = #bits > 0 and table.concat(bits, " and ") or "Small changes"
if #entry.added == 0 then entry.added = nil end
if #entry.removed == 0 then entry.removed = nil end
if not (entry.added or entry.removed or entry.fixed or entry.changed) and log[1] == entry then table.remove(log, 1) end

writeLog(log)
writeSnap(cmds)
local init = fs.readFile("src/init.luau")
local synced = init:gsub('local _nv_version = "V[%d%.]+"', 'local _nv_version = "V' .. log[1].version .. '"', 1)
if synced ~= init then fs.writeFile("src/init.luau", synced) end
print("changelog: version " .. entry.version .. ", " .. entry.title)
