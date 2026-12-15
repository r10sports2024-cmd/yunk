return function(env)
local C = env.C
local _cs = env._cs
local createInstance = env.createInstance
local makeFloatingPanel = env.makeFloatingPanel
local makePanelTitleBar = env.makePanelTitleBar
local userInputService = env.userInputService
_cs.invisPanel = makeFloatingPanel(260, 158, 0.5, 0.75)
_cs.invisPanel.Name = "InvisiblePanel"

local invBar = makePanelTitleBar(_cs.invisPanel, "INVISIBLE", function() _cs.invisPanel.Visible = false end)
_cs.makePanelDraggable(_cs.invisPanel, invBar)

local INV_ROW_H = 48
local invGroup = _cs.nvPop.group(_cs.invisPanel, 18, 44, 224, INV_ROW_H * 2)
_cs.nvPop.line(invGroup, 56, INV_ROW_H, 224 - 56)

local invToggleBtn = createInstance("TextButton", {
  Parent = invGroup,
  Font = Enum.Font.GothamBold,
  TextSize = 13,
  TextColor3 = C.TEXT,
  Text = "Enable",
})
_cs.nvPop.rowButton(invToggleBtn, 0, 0, 224, INV_ROW_H)
_cs.nvPop.tile(invToggleBtn, "eyeoff", 14, 9, _cs.nvPop.TINT.purple)
_cs.nvPop.text(invToggleBtn, "Invisible", Enum.Font.GothamBold, 13, C.TEXT, 56, 8, 110, 16)
local invStateLbl = _cs.nvPop.text(invToggleBtn, "Others can see you", Enum.Font.GothamMedium, 11, _cs.nvPop.SUBTLE, 56, 25, 110, 14)
local invSwitchHost = createInstance("Frame", {
  Parent = invToggleBtn,
  BackgroundTransparency = 1,
  Size = UDim2.fromOffset(224, INV_ROW_H),
  ZIndex = 155,
})
local invSetSwitch = _cs.nvPop.switch(invSwitchHost, false)
invToggleBtn:GetPropertyChangedSignal("Text"):Connect(function()
	local on = tostring(invToggleBtn.Text):lower() == "disable"
	invSetSwitch(on, true)
	invStateLbl.Text = on and "Hidden from others" or "Others can see you"
end)
_cs.nvPop.press(invToggleBtn)

local invCurrentKey = nil
local invListeningKey = false

_cs.nvPop.tile(invGroup, "keyboard", 14, INV_ROW_H + 9)
_cs.nvPop.text(invGroup, "Keybind", Enum.Font.GothamBold, 13, C.TEXT, 56, INV_ROW_H + 8, 90, 16)
_cs.nvPop.text(invGroup, "Click, then press a key", Enum.Font.GothamMedium, 11, _cs.nvPop.SUBTLE, 56, INV_ROW_H + 25, 90, 14)

local invKbBtn = createInstance("TextButton", {
  Parent = invGroup,
  AnchorPoint = Vector2.new(1, 0.5),
  Size = UDim2.new(0, 66, 0, 28),
  Position = UDim2.new(1, -12, 0, INV_ROW_H + INV_ROW_H / 2),
  BackgroundTransparency = 0,
  BackgroundColor3 = _cs.nvPop.TINT.gray[1],
  Font = Enum.Font.GothamBold,
  TextSize = 12,
  TextColor3 = C.SUB,
  Text = invCurrentKey and invCurrentKey.Name or "None",
  TextXAlignment = Enum.TextXAlignment.Center,
  TextTruncate = Enum.TextTruncate.AtEnd,
  AutoButtonColor = false,
  BorderSizePixel = 0,
  ZIndex = 157,
})
createInstance("UICorner", { Parent = invKbBtn, CornerRadius = UDim.new(0, 14) })
do
	local rim = createInstance("UIStroke", {
		Parent = invKbBtn,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = Color3.new(1, 1, 1),
		Transparency = 0.9,
		Thickness = 1,
	})
end
_cs.nvPop.press(invKbBtn)

invKbBtn.MouseButton1Click:Connect(function()
	if invListeningKey then return end
	invListeningKey = true
	invKbBtn.Text = "..."
	invKbBtn.TextColor3 = C.SUB
	local cn
	cn = userInputService.InputBegan:Connect(function(ip, _gp)
		if ip.UserInputType == Enum.UserInputType.Keyboard then
			if ip.KeyCode == Enum.KeyCode.Backspace then return end
			invCurrentKey = ip.KeyCode
			invKbBtn.Text = ip.KeyCode.Name
			invKbBtn.TextColor3 = C.SUB
			invListeningKey = false
			cn:Disconnect()
		end
	end)
end)

_G._invToggleBtn = invToggleBtn
_G._invPanel = _cs.invisPanel

userInputService.InputBegan:Connect(function(ip, gp)
	if gp then return end
	if invListeningKey then return end
	if ip.UserInputType ~= Enum.UserInputType.Keyboard then return end
	if invCurrentKey and ip.KeyCode == invCurrentKey then
		if _G._invToggle then _G._invToggle() end
	end
end)
end
