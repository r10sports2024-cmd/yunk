-- Yunk auto-exec loader
-- Put this file in your executor's auto-execute folder (or add it in the
-- executor's Auto Execute list). It runs Yunk automatically on every inject.
-- The script loads itself again after teleports, so you don't need this to
-- re-run manually.

task.spawn(function()
	if not game:IsLoaded() then
		game.Loaded:Wait()
	end

	local URL = "https://raw.githubusercontent.com/r10sports2024-cmd/yunk/main/public/yunk.lua"

	local function loadYunk()
		local ok, src = pcall(function()
			return game:HttpGet(URL)
		end)
		if not ok or type(src) ~= "string" or #src < 100 then
			return false
		end
		local fn, err = loadstring(src)
		if not fn then
			warn("Yunk loader: " .. tostring(err))
			return false
		end
		local ran, runErr = pcall(fn)
		if not ran then
			warn("Yunk loader: " .. tostring(runErr))
			return false
		end
		return true
	end

	for attempt = 1, 4 do
		if loadYunk() then return end
		task.wait(attempt * 2)
	end
	warn("Yunk loader: could not download the script. Check your connection or the URL.")
end)
