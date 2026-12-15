return function(env)
local _nvL = env._nvL
local runService = env.runService
local userInputService = env.userInputService
_G._nvFC = _G._nvFC or {}
local fc = _G._nvFC
fc.FC_INPUT_PRIORITY = Enum.RenderPriority.Camera.Value + 1
fc.fcRunning = false
fc.fcCamera = workspace.CurrentCamera
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	local nc = workspace.CurrentCamera
	if nc ~= fc.fcCamera then fc.fcCamera = nc end
end)
fc.cameraPos = Vector3.new()
fc.cameraRot = Vector2.new()
fc.cameraFov = 70
do
	local FCSpring = {}
	FCSpring.__index = FCSpring
	function FCSpring.new(freq, pos)
		local s = setmetatable({}, FCSpring)
		s.f = freq  s.p = pos  s.v = pos * 0
		return s
	end
	function FCSpring:Update(dt, goal)
		local f = self.f * 2 * math.pi
		local p0, v0 = self.p, self.v
		local offset = goal - p0
		local decay = math.exp(-f * dt)
		self.p = goal + (v0 * dt - offset * (f * dt + 1)) * decay
		self.v = (f * dt * (offset * f - v0) + v0) * decay
		return self.p
	end
	function FCSpring:Reset(pos) self.p = pos  self.v = pos * 0 end
	fc.velSpring = FCSpring.new(5, Vector3.new())
	fc.panSpring = FCSpring.new(5, Vector2.new())
end
local fcInputModule = (function()
	local _m = {}
	local keyboard = {W=0,A=0,S=0,D=0,E=0,Q=0,Up=0,Down=0}
	local mouseDelta = Vector2.new()
	local NAV_KEYBOARD_SPEED = Vector3.new(1, 1, 1)
	local PAN_MOUSE_SPEED = Vector2.new(1, 1) * (math.pi / 64)
	local NAV_ADJ_SPEED = 0.75
	local NAV_SHIFT_MUL = 0.25
	local navSpeed = 1
	local cas = game:GetService("ContextActionService")

	local function fcKey(_, state, input)
		keyboard[input.KeyCode.Name] = state == Enum.UserInputState.Begin and 1 or 0
		return Enum.ContextActionResult.Sink
	end
	local function fcPanFn(_, _, input)
		local d = input.Delta
		mouseDelta = Vector2.new(-d.Y, -d.X)
		return Enum.ContextActionResult.Sink
	end
	local function fcZero(t) for k in t do t[k] = t[k] * 0 end end

	function _m.SetSpeed(v)    NAV_KEYBOARD_SPEED = Vector3.new(v, v, v) end
	function _m.GetSpeed()     return NAV_KEYBOARD_SPEED end
	function _m.Vel(dt)
		navSpeed = math.clamp(navSpeed + dt * (keyboard.Up - keyboard.Down) * NAV_ADJ_SPEED, 0.01, 4)
		local kv = Vector3.new(keyboard.D - keyboard.A, keyboard.E - keyboard.Q, keyboard.S - keyboard.W) * NAV_KEYBOARD_SPEED
		local shift = userInputService:IsKeyDown(Enum.KeyCode.LeftShift)
		return kv * (navSpeed * (shift and NAV_SHIFT_MUL or 1))
	end
	function _m.Pan(dt)
		local km = mouseDelta * PAN_MOUSE_SPEED
		mouseDelta = Vector2.new()
		return km
	end
	function _m.StartCapture()
		cas:BindActionAtPriority("NVFreecamKB", fcKey, false, fc.FC_INPUT_PRIORITY,
			Enum.KeyCode.W, Enum.KeyCode.A, Enum.KeyCode.S, Enum.KeyCode.D,
			Enum.KeyCode.E, Enum.KeyCode.Q, Enum.KeyCode.Up, Enum.KeyCode.Down)
		cas:BindActionAtPriority("NVFreecamMouse", fcPanFn, false, fc.FC_INPUT_PRIORITY,
			Enum.UserInputType.MouseMovement)
	end
	function _m.StopCapture()
		navSpeed = 1 ; fcZero(keyboard)
		mouseDelta = Vector2.new()
		cas:UnbindAction("NVFreecamKB") ; cas:UnbindAction("NVFreecamMouse")
	end
	return _m
end)()
local fcGetFocusDist = function(cf)
	local znear = 0.1
	local vp = fc.fcCamera.ViewportSize
	local projY = 2 * math.tan(math.rad(fc.cameraFov / 2))
	local projX = vp.X / vp.Y * projY
	local fx, fy, fz = cf.RightVector, cf.UpVector, cf.LookVector
	local minDist = 512
	for x = 0, 1, 0.5 do
		for y = 0, 1, 0.5 do
			local cx = (x - 0.5) * projX  local cy = (y - 0.5) * projY
			local offset = fx * cx - fy * cy + fz
			local origin = cf.Position + offset * znear
			local _, hit = workspace:FindPartOnRay(Ray.new(origin, offset.Unit * minDist))
			local dist = (hit - origin).Magnitude
			if minDist > dist then minDist = dist end
		end
	end
	return fz:Dot(fz) * minDist
end
local fcStep = function(dt)
	local vel = fc.velSpring:Update(dt, fcInputModule.Vel(dt))
	local pan = fc.panSpring:Update(dt, fcInputModule.Pan(dt))
	local zf = math.sqrt(math.tan(math.rad(70/2)) / math.tan(math.rad(fc.cameraFov/2)))
	fc.cameraRot = fc.cameraRot + pan * Vector2.new(0.75, 1) * 8 * (dt / zf)
	fc.cameraRot = Vector2.new(math.clamp(fc.cameraRot.X, -math.rad(90), math.rad(90)), fc.cameraRot.Y % (2*math.pi))
	local cf = CFrame.new(fc.cameraPos) * CFrame.fromOrientation(fc.cameraRot.X, fc.cameraRot.Y, 0) * CFrame.new(vel * Vector3.new(1,1,1) * 64 * dt)
	fc.cameraPos = cf.Position
	fc.fcCamera.CFrame = cf
	fc.fcCamera.Focus = cf * CFrame.new(0, 0, -fcGetFocusDist(cf))
	fc.fcCamera.FieldOfView = fc.cameraFov
end
_nvL.StartFreecam = function(startPos)
	if fc.fcRunning then _nvL.StopFreecam() end
	local startCF = startPos or fc.fcCamera.CFrame
	fc.cameraFov = fc.fcCamera.FieldOfView
	fc.cameraRot = Vector2.new()
	fc.cameraPos = startCF.Position
	fc.velSpring:Reset(Vector3.new())
	fc.panSpring:Reset(Vector2.new())
	local saved = _G._nv_fcSavedCamState or {}
	_G._nv_fcSavedCamState = saved
	saved.camType = fc.fcCamera.CameraType
	saved.camSubject = fc.fcCamera.CameraSubject
	saved.fov = fc.fcCamera.FieldOfView
	saved.mouseBehavior = userInputService.MouseBehavior
	saved.mouseIconEnabled = userInputService.MouseIconEnabled
	pcall(function()
		local hrpFC = _nvL.lp.Character and _nvL.lp.Character:FindFirstChild("HumanoidRootPart")
		if hrpFC then hrpFC.Anchored = true end
	end)
	fc.fcCamera.FieldOfView = 70
	fc.fcCamera.CameraType = Enum.CameraType.Custom
	userInputService.MouseIconEnabled = true
	userInputService.MouseBehavior = Enum.MouseBehavior.Default
	runService:BindToRenderStep("NVFreecam", Enum.RenderPriority.Camera.Value, fcStep)
	fcInputModule.StartCapture()
	fc.fcRunning = true
end
_nvL.StopFreecam = function()
	if not fc.fcRunning then return end
	fcInputModule.StopCapture()
	runService:UnbindFromRenderStep("NVFreecam")
	pcall(function()
		local hrpFC = _nvL.lp.Character and _nvL.lp.Character:FindFirstChild("HumanoidRootPart")
		if hrpFC then hrpFC.Anchored = false end
	end)
	pcall(function()
		local saved = _G._nv_fcSavedCamState or {}
		fc.fcCamera.FieldOfView = saved.fov or 70
		fc.fcCamera.CameraType = saved.camType or Enum.CameraType.Custom
		fc.fcCamera.CameraSubject = saved.camSubject or (_nvL.lp.Character and _nvL.lp.Character:FindFirstChildOfClass("Humanoid"))
		userInputService.MouseBehavior = saved.mouseBehavior or Enum.MouseBehavior.Default
		userInputService.MouseIconEnabled = saved.mouseIconEnabled ~= nil and saved.mouseIconEnabled or true
	end)
	fc.fcRunning = false
end
_G._nvFreecamInput = fcInputModule
end
