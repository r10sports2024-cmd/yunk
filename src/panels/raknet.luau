return function(env)
local _cs = env._cs
local _nvL = env._nvL
local makeFloatingPanel = env.makeFloatingPanel
local makePanelTitleBar = env.makePanelTitleBar
	local function makeRkToggle(parent, yOff, label, default, callback)
		return (_G._nv_popKit.featureTile(parent, 18, yOff + 8, 224, 84, {
			tint = "orange", icon = "server", label = label, default = default, callback = callback,
		}))
	end

	local function _setup()
		_G._raknetPanel = makeFloatingPanel(260, 144, 0.5, 0.45)
		_G._raknetPanel.Name = "RaknetPanel"
		local rkBar = makePanelTitleBar(_G._raknetPanel, "RakNet", function() _G._raknetPanel.Visible = false end)
		_cs.makePanelDraggable(_G._raknetPanel, rkBar)
		local rkCard = _G._nv_popKit.body(_G._raknetPanel)

		local rkState = {
			on = false,
			mode = nil,
			hook = nil,
			ret = nil,
			target = 0x1B,
			offset = 1
		}

		local function getRk()
			local rk
			pcall(function() rk = raknet end)
			if not rk and type(getgenv) == "function" then pcall(function() rk = getgenv().raknet end) end
			return rk
		end

		local function getBuf()
			local buf
			pcall(function() buf = buffer end)
			if not buf and type(getgenv) == "function" then pcall(function() buf = getgenv().buffer end) end
			return buf
		end

		local function callHelper(rk, enabled)
			if type(rk) ~= "table" and type(rk) ~= "userdata" then return false, "raknet unavailable" end
			local helper
			pcall(function() helper = rk.desync end)
			if type(helper) ~= "function" then return false, "raknet.desync unavailable" end
			local ok, ret = pcall(helper, enabled)
			if ok and ret ~= false then return true, ret end
			local dotErr = ret
			local ok2, ret2 = pcall(function() return helper(rk, enabled) end)
			if ok2 and ret2 ~= false then return true, ret2 end
			return false, dotErr or ret2 or "raknet.desync failed"
		end

		local function writeDesync(buf, data, off)
			if type(buf) ~= "table" then return false, "buffer lib unavailable" end
			if not data then return false, "packet buffer unavailable" end
			if type(buf.writeu32) == "function" then
				local ok, err = pcall(buf.writeu32, data, off, 0xFFFFFFFF)
				if ok then return true end
				return false, err
			end
			if type(buf.writeu8) == "function" then
				for i = 0, 3 do
					local ok, err = pcall(buf.writeu8, data, off + i, 0xFF)
					if not ok then return false, err end
				end
				return true
			end
			return false, "writeu32/writeu8 unavailable"
		end

		local function disableHook(rk)
			rkState.on = false
			local cleaned = false
			if type(rkState.ret) == "function" then
				pcall(rkState.ret)
				cleaned = true
			elseif type(rkState.ret) == "table" or typeof(rkState.ret) == "RBXScriptConnection" or type(rkState.ret) == "userdata" then
				for _, n in {"Disconnect", "disconnect", "Destroy", "destroy", "Remove", "remove"} do
					local f
					pcall(function() f = rkState.ret[n] end)
					if type(f) == "function" then
						if pcall(function() f(rkState.ret) end) then cleaned = true break end
					end
				end
			end
			if not cleaned and (type(rk) == "table" or type(rk) == "userdata") and type(rk.remove_send_hook) == "function" and rkState.hook then
				pcall(function() rk.remove_send_hook(rkState.hook) end)
			end
			rkState.ret = nil
		end

		local function enableHook(rk)
			if type(rk) ~= "table" and type(rk) ~= "userdata" then return false, "raknet unavailable" end
			if type(rk.add_send_hook) ~= "function" then return false, "raknet.add_send_hook unavailable" end
			local buf = getBuf()
			if not buf then return false, "buffer unavailable" end
			if not rkState.hook then
				rkState.hook = function(packet)
					if not rkState.on or not packet then return end
					local _ok, _err = pcall(function()
						if packet.PacketId ~= rkState.target then return end
						local data = packet.AsBuffer
						local patched, _why = writeDesync(buf, data, rkState.offset)
						if patched and type(packet.SetData) == "function" then
							packet:SetData(data)
						end
					end)
				end
			end
			rkState.on = true
			local ok, ret = pcall(function() return rk.add_send_hook(rkState.hook) end)
			if not ok then rkState.on = false return false, ret end
			rkState.ret = ret
			return true, "hook added"
		end

		local function doRaknet(enabled, init)
			local rk = getRk()
			if enabled then
				local okHelper, msg = callHelper(rk, true)
				if okHelper then
					disableHook(rk)
					rkState.on = true
					rkState.mode = "helper"
					_nvL.notify("RakNet", "Desync enabled [raknet.desync]")
					return
				end
				local okHook, hookMsg = enableHook(rk)
				if okHook then
					rkState.on = true
					rkState.mode = "hook"
					_nvL.notify("RakNet", "Desync enabled [send hook]")
					return
				end
				_nvL.notify("RakNet", "Failed: " .. tostring(msg) .. " | Hook: " .. tostring(hookMsg))
			else
				if rkState.mode == "helper" or not rkState.mode then
					callHelper(rk, false)
				end
				disableHook(rk)
				rkState.on = false
				rkState.mode = nil
				if not init then _nvL.notify("RakNet", "Desync disabled") end
			end
		end

		local setRk = makeRkToggle(rkCard, 0, "RakNet Desync", false, function(v, init)
			doRaknet(v, init)
			if _G._nvMarkCmdToggle then _G._nvMarkCmdToggle("raknet", v) end
		end)
		_G._nvRaknetSetEnable = function(on, fire)
			if setRk then setRk(on, fire ~= false) end
		end
	end
	_setup()
	pcall(function() _nvL.applyThemeTo(_G._raknetPanel) end)
end
