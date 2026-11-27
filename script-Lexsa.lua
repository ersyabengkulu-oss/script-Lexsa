local function ElysiumChannels()
	local env=type(getgenv)=="function"and getgenv()or _G
	local bridge=env.ElysiumDataBridge or _G.ElysiumDataBridge
	if not bridge or bridge.game~=game or bridge.workspace~=workspace then return nil end
	local view=bridge.channels
	if not view then view={};bridge.channels=view end
	for name,data in pairs(bridge.plots)do
		local key=tostring(name)
		if type(data)=="table"then
			local channel=view[key]
			if not channel then
				channel={Index=key}
				function channel:Get(field)return self.CacheTable[field]end
				view[key]=channel
			end
			channel.CacheTable=data
		end
	end
	for name in pairs(view)do
		if type(bridge.plots[name])~="table"then view[name]=nil end
	end
	_G.ElysiumSyncDiag="loader live channels"
	return view
end
local function ElysiumService(name)
	local env=type(getgenv)=="function"and getgenv()or _G
	local runtime=env.ElysiumRuntime or _G.ElysiumRuntime
	if runtime and runtime.game==game and runtime.workspace==workspace then
		return runtime.Service(name)
	end
	return game:FindFirstChildOfClass(name)or game:GetService(name)
end
if _G.ElysiumExtrasInstanceLoaded and _G.ElysiumExtrasLoadedGame==game and _G.ElysiumExtrasLoadedWorkspace==workspace then
	return
end
_G.ElysiumExtrasLoadedGame,_G.ElysiumExtrasLoadedWorkspace=game,workspace
_G.ElysiumExtrasInstanceLoaded=true
task.wait(0)
do
	local _p=ElysiumService("Players")
	local _w=os.clock()
	while not _p.LocalPlayer and os.clock()-_w<30 do
		task.wait()
	end
	if _p.LocalPlayer and LocalPlayer==nil then
		LocalPlayer=_p.LocalPlayer
	end
end
_G.ElysiumBootT0=_G.ElysiumBootT0 or(typeof(tick)=="function"and tick()or os.clock())
task.wait()
task.spawn(function()
	local speedFrame,speedLabel
	while true do
		task.wait(.1)
		local char=LocalPlayer.Character
		local hrp=char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then
			if speedFrame then
				pcall(function()
					speedFrame.Visible=false
				end)
			end
			continue
		end
		if not speedFrame then
			local sg=Instance.new("ScreenGui")
			sg.Name="ElysiumSpeedDisplay"
			sg.ResetOnSpawn=false
			sg.IgnoreGuiInset=true
			sg.DisplayOrder=9999
			sg:SetAttribute("TwilightFastLoadMenu",true)
				sg.Parent=LocalPlayer:FindFirstChild("PlayerGui")or LocalPlayer:WaitForChild("PlayerGui")
			speedFrame=Instance.new("Frame",sg)
			speedFrame.Size=UDim2.new(0,140,0,24)
			speedFrame.Position=UDim2.new(1,-150,1,-34)
			speedFrame.BackgroundColor3=Color3.fromRGB(0,0,0)
			speedFrame.BackgroundTransparency=.4
			speedFrame.BorderSizePixel=0
			speedLabel=Instance.new("TextLabel",speedFrame)
			speedLabel.Size=UDim2.new(1,-8,1,0)
			speedLabel.Position=UDim2.new(0,4,0,0)
			speedLabel.BackgroundTransparency=1
			speedLabel.TextColor3=Color3.fromRGB(255,255,255)
			speedLabel.Font=Enum.Font.GothamMedium
			speedLabel.TextSize=13
			speedLabel.TextXAlignment=Enum.TextXAlignment.Left
		end
		speedFrame.Visible=true
		local spd=hrp.Velocity.Magnitude
		speedLabel.Text=string.format("%.0f studs/s",spd)
	end
end)
do
	task.spawn(function()
		pcall(function()
			local RS=ElysiumService("ReplicatedStorage")
			local Packages=RS:WaitForChild("Packages",120)
			require(Packages:WaitForChild("Synchronizer",120))
			Packages:WaitForChild("Net",60)
			local Datas=RS:WaitForChild("Datas",60)
			require(Datas:WaitForChild("Animals",60))
			local Shared=RS:WaitForChild("Shared",60)
			require(Shared:WaitForChild("Animals",60))
			local Utils=RS:WaitForChild("Utils",30)
			require(Utils:WaitForChild("NumberUtils",30))
		end)
	end)
end
if not game:IsLoaded()then
	game.Loaded:Wait()
end
_G.ElysiumLoadedSecs=(typeof(tick)=="function"and tick()or os.clock())
	-(_G.ElysiumBootT0 or(typeof(tick)=="function"and tick()or os.clock()))
local __RS=ElysiumService("RunService")
function _adaptWait(state,costMs)
	local target=(costMs*10)/1000
	if target>.05 then
		target=.05
	end
	state.d=(state.d or 0)*.7+target*.3
	if state.d<.004 then
		__RS.Heartbeat:Wait()
	else
		task.wait(state.d)
	end
end
_G._ElysiumReady=false
_G._ElysiumScanFrozenUntil=0
function _scansFrozen()
	return os.clock()<(_G._ElysiumScanFrozenUntil or 0)
end
local Players=ElysiumService("Players")
local RunService=ElysiumService("RunService")
local UserInputService=ElysiumService("UserInputService")
local ReplicatedStorage=ElysiumService("ReplicatedStorage")
local TweenService=ElysiumService("TweenService")
local HttpService=ElysiumService("HttpService")
local Workspace=ElysiumService("Workspace")
local VirtualInputManager=ElysiumService("VirtualInputManager")
local GuiService=ElysiumService("GuiService")
local LocalPlayer=Players.LocalPlayer
do
	local _wL=os.clock()
	while not LocalPlayer and os.clock()-_wL<5 do
		task.wait()
		LocalPlayer=Players.LocalPlayer
	end
end
do
	local _GuiService=cloneref and cloneref(ElysiumService("GuiService"))or ElysiumService("GuiService")
	task.spawn(function()
		while true do
			pcall(function()
				_GuiService:ClearError()
			end)
			task.wait(.1)
		end
	end)
end
local PlayerGui=LocalPlayer:FindFirstChild("PlayerGui")or LocalPlayer:WaitForChild("PlayerGui",10)
do
	_G.__wsClearBoost=function()end
	_G.__wsApplyBoost=function()end
end
do
	local RESET_MAX_DURATION=.05
	local resetCooldown=false
	local resetThread=nil
	local currentCharacter=nil
	local resetSuccessful=false
	local stopResetSequence=false
	local cameraLocked=false
	local lockedCameraCFrame=nil
	local function StopResetSequence()
		stopResetSequence=true
		if resetThread then
			task.cancel(resetThread)
			resetThread=nil
		end
		resetCooldown=false
		currentCharacter=nil
		cameraLocked=false
		local character=LocalPlayer.Character
		if character then
			local humanoid=character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				pcall(function()
					humanoid.HipHeight=2
					local rootPart=character:FindFirstChild("HumanoidRootPart")
					if rootPart then
						rootPart.CanCollide=true
					end
					for _,part in ipairs(character:GetChildren())do
						if part:IsA("BasePart")and part.Name~="HumanoidRootPart"then
							part.CanCollide=true
						end
					end
				end)
			end
		end
	end
	local function instantReset()
		if resetCooldown then
			return
		end
		if _G.ElysiumSetInvisManual then
			pcall(_G.ElysiumSetInvisManual,false)
		end
		resetCooldown=true
		resetSuccessful=false
		stopResetSequence=false
		cameraLocked=false
		_G.AntiDieDisabled=true
		_G.Elysium_IsResetting=true
		if _G.ElysiumPrepareMovementReset then
			pcall(_G.ElysiumPrepareMovementReset)
		end
		_G.ElysiumTPStop=true
		_G.elysiumTPStop=true
		pcall(function()
			local char=LocalPlayer.Character
			local hum=char and char:FindFirstChildOfClass("Humanoid")
			if hum then
				hum:UnequipTools()
			end
			if char then
				local bp=LocalPlayer:FindFirstChild("Backpack")
				for _,t in ipairs(char:GetChildren())do
					if t:IsA("Tool")then
						if bp then
							t.Parent=bp
						else
							t:Destroy()
						end
					end
				end
			end
		end)
		local character=LocalPlayer.Character
		if not character then
			_G.AntiDieDisabled=false
			_G.Elysium_IsResetting=false
			resetCooldown=false
			return
		end
		local humanoid=character:FindFirstChildOfClass("Humanoid")
		if not humanoid then
			_G.AntiDieDisabled=false
			_G.Elysium_IsResetting=false
			resetCooldown=false
			return
		end
		pcall(function()
			humanoid.BreakJointsOnDeath=true
			humanoid.RequiresNeck=false
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Dead,true)
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Ragdoll,true)
			humanoid:SetStateEnabled(Enum.HumanoidStateType.FallingDown,true)
			humanoid:SetStateEnabled(Enum.HumanoidStateType.Physics,true)
		end)
		local camera=workspace.CurrentCamera
		if camera then
			lockedCameraCFrame=camera.CFrame
			cameraLocked=true
			camera.CFrame=lockedCameraCFrame
		end
		currentCharacter=character
		resetThread=task.spawn(function()
			local attempts=0
			local maxAttempts=40
			local originalHipHeight=humanoid.HipHeight
			while character and character.Parent and humanoid and humanoid.Health>0 and not stopResetSequence do
				if LocalPlayer.Character~=character then
					break
				end
				pcall(function()
					humanoid.HipHeight=1e30
					humanoid.AutoRotate=true
					local rootPart=character:FindFirstChild("HumanoidRootPart")
					if rootPart then
						rootPart.CanCollide=false
					end
					for _,part in ipairs(character:GetChildren())do
						if part:IsA("BasePart")and part.Name~="HumanoidRootPart"then
							part.CanCollide=false
						end
					end
				end)
				if
					not character
					or not character.Parent
					or not humanoid
					or humanoid.Health<=0
					or LocalPlayer.Character~=character
				then
					resetSuccessful=true
					break
				end
				attempts+=1
				if attempts>=maxAttempts then
					break
				end
				task.wait(RESET_MAX_DURATION)
			end
			if not resetSuccessful then
				if character and character.Parent and humanoid and humanoid.Health>0 then
					pcall(function()
						humanoid.Health=0
					end)
					task.wait(.1)
					if not character.Parent or humanoid.Health<=0 then
						resetSuccessful=true
					end
				end
			end
			if not resetSuccessful and character and character.Parent and humanoid then
				pcall(function()
					humanoid.HipHeight=originalHipHeight
					local rootPart=character:FindFirstChild("HumanoidRootPart")
					if rootPart then
						rootPart.CanCollide=true
					end
					for _,part in ipairs(character:GetChildren())do
						if part:IsA("BasePart")and part.Name~="HumanoidRootPart"then
							part.CanCollide=true
						end
					end
				end)
			end
			cameraLocked=false
			resetCooldown=false
			resetThread=nil
			currentCharacter=nil
			stopResetSequence=false
			_G.Elysium_IsResetting=false
			task.delay(2,function()
				if LocalPlayer.Character~=character then
					_G.AntiDieDisabled=false
				end
			end)
		end)
	end
	_G.Elysium_InstantReset=function()
		if type(_G.ElysiumInstantReset)=="function"then
			return _G.ElysiumInstantReset()
		end
		return instantReset()
	end
	_G.FrameResetLite={Reset=instantReset,Stop=StopResetSequence}
	LocalPlayer.CharacterAdded:Connect(function()
		StopResetSequence()
		_G.AntiDieDisabled=false
		_G.Elysium_IsResetting=false
	end)
	task.spawn(function()
		local camera=workspace.CurrentCamera
		while true do
			task.wait(.016)
			if cameraLocked and lockedCameraCFrame and camera then
				pcall(function()
					camera.CFrame=lockedCameraCFrame
				end)
			end
		end
	end)
end
local FileName="elysium_extras.runway-autobuy-test.json"
local DefaultConfig={
	UILocked=false,
	MenuKey="RightControl",
	ConfigKey="LeftControl",
	TeleportKey="T",
	CarpetSpeedKey="Q",
	CarpetTool="Flying Carpet",
	CarpetSpeed=180,
	InstantResetKey="R",
	InstantCloneKey="V",
	InfiniteJump=false,
	AntiRagdoll=true,
	XrayEnabled=false,
	ESPPlayerEnabled=false,
	ESPBaseOwnerEnabled=false,
	CarpetSpeedEnabled=false,
	AutoKickEnabled=false,
	ShowRoadBrainrots=false,
	AutoKickGuiX=false,
	AutoKickGuiY=false,
	AutoBuyEnabled=false,
	AutoBuyKey="K",
	AutoBuyRange=17,
	AntiFlashEnabled=false,
	AntiFlashKey="NONE",
	KickKey="NONE",
	InvisStealKey="NONE",
	FlashTeleportKey="NONE",
	BestTeleportKey="NONE",
	StopTeleportKey="NONE",
	FloatKey="B",
	FloatSpeed=40,
	NextTargetKey="Y",
	DropBrainrotKey="NONE",
	PlaceboScreenEnabled=true,
	PlaceboScreenSeconds=2.5,
	FOV=120,
	PrivateServerLink="",
	StealMode="Priority",
	StealHighest=false,
	StealPriority=true,
	StealNearest=false,
	AutoStealEnabled=true,
	AutoTPPriority=true,
	AutoTPFloor2FromFloor1=false,
	AutoTPOnSteal=true,
	InstantStealEnabled=true,
	AutoGrabRadius=95,
	AutoGrabCommitRange=10,
	AutoGrabEntryDelay=.3,
	AutoGrabHoldMaxTotal=20,
	AutoGrabUseFPP=true,
	InvisStealAngle=180,
	SinkSliderValue=7,
	AutoRecoverLagback=true,
	AutoInvisDuringSteal=false,
	InvisDelayEnabled=true,
	InvisDelayMs=1000,
	AvoidPlayersInvis=false,
	AvoidPlayersInvisRange=20,
	AvoidPlayersInvisSpeed=20,
	PriorityList=nil,
	StealTargetUID=nil,
	PriorityAlertEnabled=true,
	AlertSoundID="",
	ElysiumPositions={},
	Visibilities={["TP Settings"]=false,["Priority List"]=false},
	TpSettings={
		GrabbleTPSpeed=450,
		WalkTPSpeed=280,
		CloneDelayVal=.01,
		TpOnLoad=true,
		Tool="Flying Carpet",
		BrainrotCarpet=false,
		NearbyTPSpeed=350,
		NearbyTPRange=100,
		NearbyCloneDelay=.01,
		NearbyCloneRange=100,
		PostCloneWait=.1,
		PlatformF2Y=13.5,
		PlatformF3Y=15.5,
		TpDelay=0,
		SideEntryN=25,
		ShowTPPath=true,
		LightRoute=true,
		RiseSpeed=95,
		PathHeight=20,
		PathMinDist=100,
	},
	Positions={Main={X=.72,Y=.3}},
}
local function deepMerge(dst,src)
	for k,v in pairs(src)do
		if type(v)=="table"and type(dst[k])=="table"then
			deepMerge(dst[k],v)
		else
			dst[k]=v
		end
	end
end
local Config={}
deepMerge(Config,DefaultConfig)
local readConfigFile=FileName
if isfile and not isfile(FileName)and isfile("elysium_extras.json")then
	readConfigFile="elysium_extras.json"
end
if isfile and isfile(readConfigFile)then
	pcall(function()
		local ok,d=pcall(function()
			return HttpService:JSONDecode(readfile(readConfigFile))
		end)
		if ok and type(d)=="table"then
			deepMerge(Config,d)
		end
	end)
end
Config.CarpetSpeed=120
_G.GoonUseV2TP=Config.GoonUseV2TP==true
if Config.AutoInvisDuringSteal==nil then
	Config.AutoInvisDuringSteal=true
end
Config.InvisDelayEnabled=true
Config.InvisDelayMs=1000
Config.RunwayBuyMode="nearest"
Config.AntiFlashEnabled=false
Config.GoonUnwalkEnabled=false
Config.XrayEnabled=false
Config.CarpetSpeedEnabled=false
Config.MenuKey="NONE"
Config.FloatKey="NONE"
Config.FlashTeleportKey="NONE"
Config.BestTeleportKey="NONE"
Config.StopTeleportKey="NONE"
_G.GoonUnwalkEnabled=false
_G.AutoInvisDuringSteal=true
_G.JAF_InvisDelayEnabled=true
_G.JAF_InvisDelayMs=1000
if not Config.__cfgKeySplit then
	Config.__cfgKeySplit=true
	if Config.MenuKey=="LeftControl"or not Config.MenuKey then
		Config.MenuKey="RightControl"
	end
	if not Config.ConfigKey or Config.ConfigKey=="NONE"then
		Config.ConfigKey="LeftControl"
	end
end
local function SaveConfig()
	Config.iPadMode,Config.iPadScale=nil,nil
	Config.WalkSpeedKey,Config.WalkSpeedValue=nil,nil
	Config.WalkSpeedOnSteal,Config.WalkSpeedEnabled=nil,nil
	if writefile then
		pcall(function()
			writefile(FileName,HttpService:JSONEncode(Config))
		end)
	end
end
local optimizerRequest=(Config.OptimizerMode=="default"or Config.OptimizerMode=="aa")and Config.OptimizerMode
	or nil
local function selectOptimizerMode(mode)
	if mode~="default"and mode~="aa"then
		return
	end
	Config.OptimizerMode=mode
	optimizerRequest=mode
	if type(_G.ElysiumSetOptimizerMode)=="function"then
		_G.ElysiumSetOptimizerMode(mode)
		optimizerRequest=nil
		if _G.ElysiumSaveSettings then
			pcall(_G.ElysiumSaveSettings)
		end
	end
	pcall(SaveConfig)
end
task.spawn(function()
	while _G.ElysiumExtrasLoadedGame==game do
		if optimizerRequest and type(_G.ElysiumSetOptimizerMode)=="function"then
			selectOptimizerMode(optimizerRequest)
		end
		task.wait(.25)
	end
end)
do
	if _G.ElysiumRoadVisibilityController then
		_G.ElysiumRoadVisibilityController.Destroy()
	end
	local world=ElysiumService("Workspace")
	local connections={}
	local saved=setmetatable({},{__mode="k"})
	local function roadVisual(object)
		local at=object
		while at and at~=world do
			if at.Name=="RenderedMovingAnimals"then
				return true
			end
			at=at.Parent
		end
		return false
	end
	local function apply(object,visible)
		if object:IsA("BasePart")then
			object.LocalTransparencyModifier=visible and 0 or 1
		elseif object:IsA("BillboardGui")or object:IsA("SurfaceGui")then
			if saved[object]==nil then
				saved[object]=object.Enabled
			end
			object.Enabled=visible and saved[object]or false
		end
	end
	local function roadVisible()
		return Config.ShowRoadBrainrots==true and _G.ElysiumOptimizerMode~="default"
	end
	local appliedVisible=nil
	_G.ElysiumApplyRoadVisibility=function()
		local visible=roadVisible()
		appliedVisible=visible
		_G.ElysiumHideRoadBrainrots=not visible
		local folder=world:FindFirstChild("RenderedMovingAnimals")
		if folder then
			for _,object in ipairs(folder:GetDescendants())do
				apply(object,visible)
			end
		end
		if _G.ElysiumSyncRoadVisibilityButton then
			_G.ElysiumSyncRoadVisibilityButton(Config.ShowRoadBrainrots==true)
		end
	end
	_G.ElysiumSetRoadBrainrotsVisible=function(visible)
		Config.ShowRoadBrainrots=visible==true
		_G.ElysiumApplyRoadVisibility()
		pcall(SaveConfig)
		if visible==true and _G.ElysiumRoadBrainrotsKept~=true then
			pcall(function()
				ElysiumService("StarterGui"):SetCore("SendNotification",{
					Title="Road Brainrots",
					Text="Saved. Rejoin the server to see them.",
					Duration=5,
				})
			end)
		end
	end
	connections[#connections+1]=world.DescendantAdded:Connect(function(object)
		if roadVisual(object)then
			apply(object,roadVisible())
		end
	end)
	task.spawn(function()
		while _G.ElysiumExtrasLoadedGame==game and _G.ElysiumApplyRoadVisibility do
			task.wait(.25)
			if roadVisible()~=appliedVisible then
				pcall(_G.ElysiumApplyRoadVisibility)
			end
		end
	end)
	_G.ElysiumRoadVisibilityController={
		Destroy=function()
			_G.ElysiumApplyRoadVisibility=nil
			for _,connection in ipairs(connections)do
				connection:Disconnect()
			end
			local folder=world:FindFirstChild("RenderedMovingAnimals")
			if folder then
				for _,object in ipairs(folder:GetDescendants())do
					apply(object,true)
				end
			end
		end,
	}
	_G.ElysiumApplyRoadVisibility()
end
Config.LineToStealerEnabled=nil
Config.LaserMaxDistance=nil
task.defer(SaveConfig)
local player=LocalPlayer
local UIS=UserInputService
local panels={}
local Theme={
	Background=Color3.fromRGB(18,18,18),
	MainBackground=Color3.fromRGB(12,12,12),
	Panel=Color3.fromRGB(28,28,28),
	Row=Color3.fromRGB(35,35,35),
	RowHover=Color3.fromRGB(50,50,50),
	Accent=Color3.fromRGB(255,255,255),
	AccentLight=Color3.fromRGB(240,240,240),
	Green=Color3.fromRGB(211,211,211),
	Red=Color3.fromRGB(117,117,117),
	Text=Color3.fromRGB(240,240,240),
	Dim=Color3.fromRGB(140,140,140),
	Stroke=Color3.fromRGB(60,60,60),
	SoftButton=Color3.fromRGB(30,30,30),
	SoftButtonHover=Color3.fromRGB(50,50,50),
	SoftAccent=Color3.fromRGB(25,25,25),
	SoftAccentHover=Color3.fromRGB(40,40,40),
	ToggleOff=Color3.fromRGB(40,40,40),
	ToggleOff2=Color3.fromRGB(40,40,40),
	InputBg=Color3.fromRGB(15,15,15),
	SliderBg=Color3.fromRGB(45,45,45),
	Surface=Color3.fromRGB(22,22,22),
	SurfaceHighlight=Color3.fromRGB(38,38,38),
	Accent1=Color3.fromRGB(255,255,255),
	Accent2=Color3.fromRGB(220,220,220),
	TextPrimary=Color3.fromRGB(240,240,240),
	TextSecondary=Color3.fromRGB(140,140,140),
	Success=Color3.fromRGB(211,211,211),
	Error=Color3.fromRGB(117,117,117),
}
_G._ElysiumSliderDragging=false
local function savePanelPosition(name,frame)
	if not name then
		return
	end
	Config.ElysiumPositions=Config.ElysiumPositions or{}
	local p=frame.Position
	Config.ElysiumPositions[name]={version=2,xs=p.X.Scale,xo=p.X.Offset,ys=p.Y.Scale,yo=p.Y.Offset}
	SaveConfig()
end
local function MakeDraggable(handle,target,saveKey)
	local dragging,origin,startPosition,touch,oldBehavior
	local function point(input)
		if touch then
			return Vector2.new(input.Position.X,input.Position.Y)
		end
		return UIS:GetMouseLocation()
	end
	local function scale()
		local n,at=1,target.Parent
		while at and not at:IsA("ScreenGui")do
			for _,child in ipairs(at:GetChildren())do
				if child:IsA("UIScale")then
					n*=child.Scale
				end
			end
			at=at.Parent
		end
		return math.max(n,.01)
	end
	local function finish()
		if not dragging then
			return
		end
		dragging=false
		if oldBehavior then
			UIS.MouseBehavior=oldBehavior
			oldBehavior=nil
		end
		savePanelPosition(saveKey,target)
	end
	handle.Active=true
	handle.InputBegan:Connect(function(input)
		if Config.UILocked or _G._ElysiumSliderDragging or dragging then
			return
		end
		if
			input.UserInputType~=Enum.UserInputType.MouseButton1
			and input.UserInputType~=Enum.UserInputType.Touch
		then
			return
		end
		touch=input.UserInputType==Enum.UserInputType.Touch and input or nil
		origin=point(input)
		startPosition=target.Position
		dragging=true
		if not touch then
			oldBehavior=UIS.MouseBehavior
			UIS.MouseBehavior=Enum.MouseBehavior.Default
		end
	end)
	UIS.InputChanged:Connect(function(input)
		if not dragging then
			return
		end
		if Config.UILocked or not target.Parent then
			finish()
			return
		end
		if _G._ElysiumSliderDragging then
			return
		end
		if touch and input~=touch then
			return
		end
		if not touch and input.UserInputType~=Enum.UserInputType.MouseMovement then
			return
		end
		local delta=(point(input)-origin)/scale()
		target.Position=UDim2.new(
			startPosition.X.Scale,
			startPosition.X.Offset+delta.X,
			startPosition.Y.Scale,
			startPosition.Y.Offset+delta.Y
		)
	end)
	UIS.InputEnded:Connect(function(input)
		if touch and input==touch or not touch and input.UserInputType==Enum.UserInputType.MouseButton1 then
			finish()
		end
	end)
	UIS.WindowFocusReleased:Connect(finish)
end
local function MakeBottomDragHandle(target,saveKey)
	local handle=Instance.new("TextButton")
	handle.Name="BottomDragHandle"
	handle.Size=UDim2.new(1,-24,0,18)
	handle.Position=UDim2.new(0,12,1,-20)
	handle.BackgroundTransparency=.35
	handle.BackgroundColor3=Theme.SurfaceHighlight
	handle.BorderSizePixel=0
	handle.Text="•••"
	handle.TextColor3=Theme.Dim
	handle.TextSize=12
	handle.Font=Enum.Font.GothamBold
	handle.AutoButtonColor=false
	handle.Active=true
	handle.ZIndex=50
	handle.Parent=target
	corner(handle,6)
	MakeDraggable(handle,target,saveKey)
	return handle
end
local function applySavedPosition(name,frame)
	if not name or not frame then
		return
	end
	local d=Config.ElysiumPositions and Config.ElysiumPositions[name]
	if d then
		frame.Position=UDim2.new(d.xs or 0,d.xo or 0,d.ys or 0,d.yo or 0)
		return
	end
	local p=Config.Positions and Config.Positions[name]
	if p then
		local vp=workspace.CurrentCamera.ViewportSize
		frame.Position=UDim2.fromOffset(math.floor((p.X or 0)*vp.X),math.floor((p.Y or 0)*vp.Y))
	end
end
Config.StealMode="Priority"
Config.StealHighest=false
Config.StealPriority=true
Config.StealNearest=false
if Config.AutoStealEnabled==nil then
	Config.AutoStealEnabled=true
end
Config.SkipStolenTarget=nil
_G.ElysiumSkipStolenTarget=nil
_G.ElysiumIsBeingStolen=nil
if Config.AutoGrabRadius==nil or Config.AutoGrabRadius==60 then
	Config.AutoGrabRadius=95
end
if Config.AntiRagdoll==nil then
	Config.AntiRagdoll=true
end
if Config.AutoTPOnSteal==nil then
	Config.AutoTPOnSteal=true
end
Config.TpSettings=Config.TpSettings or{}
Config.TpSettings.TpOnLoad=true
if not Config.Positions then
	Config.Positions=DefaultConfig.Positions
end
if not Config.Visibilities then
	Config.Visibilities=DefaultConfig.Visibilities
end
for _,n in ipairs({"TP Settings","Priority List"})do
	if Config.Visibilities[n]==nil then
		Config.Visibilities[n]=DefaultConfig.Visibilities[n]
	end
end
do
	local setclip=(typeof(setclipboard)=="function"and setclipboard)
		or(typeof(toclipboard)=="function"and toclipboard)
		or(typeof(set_clipboard)=="function"and set_clipboard)
	local log=getgenv().__Elysium_KickLog or{}
	getgenv().__Elysium_KickLog=log
	local MAX=40
	local function push(line)
		log[#log+1]=string.format("[%.2f] %s",os.clock(),tostring(line))
		while#log>MAX do
			table.remove(log,1)
		end
		_G.__Elysium_LastAction=line
	end
	_G.Elysium_Trace=push
	local function dump(reason)
		local body="KICK/REMOOVE reason="
			..tostring(reason)
			.."\nLAST="
			..tostring(_G.__Elysium_LastAction)
			.."\n----\n"
			..table.concat(log,"\n")
		print("[Elysium_KICKTRACE]\n"..body)
		if setclip then
			pcall(setclip,body)
		end
	end
	_G.Elysium_DumpKickTrace=dump
	pcall(function()
		LocalPlayer.AncestryChanged:Connect(function(_,parent)
			if parent==nil then
				dump("AncestryChanged(nil)")
			end
		end)
	end)
end
local _xchan
local _class
local _lastSweep=0
local _dirty=true
local SWEEP_GAP=.5
local function _classTable()
	if _class then
		return _class
	end
	local packages=ElysiumService("ReplicatedStorage"):FindFirstChild("Packages")
	local sync=packages and packages:FindFirstChild("Synchronizer")
	local channel=sync and sync:FindFirstChild("Channel")
	if not channel or not channel:IsA("ModuleScript")then return nil end
	local ok,c=pcall(require,channel)
	if ok and type(c)=="table"then
		_class=c
	end
	return _class
end
local function _sweep()
	local cls=_classTable()
	if not cls or type(getgc)~="function"then
		_G.ElysiumSyncDiag=cls and"getgc unavailable"or"Channel class not found"
		return
	end
	_lastSweep=os.clock()
	_dirty=false
	local reg,n={},0
	local gc=getgc(true)
	for i=1,#gc do
		local v=gc[i]
		if type(v)=="table"and getmetatable(v)==cls then
			local idx=rawget(v,"Index")
			if idx~=nil then
				reg[idx]=v
				n=n+1
			end
		end
	end
	_xchan=reg
	_G.ElysiumSyncDiag=string.format("heap identity - %d channels",n)
end
local function _needsSweep()
	if not _xchan then
		return true
	end
	if _dirty then
		return true
	end
	local pl=workspace:FindFirstChild("Plots")
	if pl then
		for _,p in ipairs(pl:GetChildren())do
			if _xchan[p.Name]==nil then
				return true
			end
		end
	end
	return false
end
do
	local pl=workspace:FindFirstChild("Plots")
	if pl then
		pl.ChildAdded:Connect(function()
			_dirty=true
		end)
		pl.ChildRemoved:Connect(function()
			_dirty=true
		end)
	end
end
local function _chans()
	local live=ElysiumChannels()
	if live then return live end
	if _needsSweep()and(os.clock()-_lastSweep)>SWEEP_GAP then
		_sweep()
	end
	return _xchan
end
_G.ElysiumSyncAll=function()
	return _chans()
end
_G.ElysiumSyncGet=function(idx)
	local t=_chans()
	if not t or idx==nil then
		return nil
	end
	local ok,cd=pcall(rawget,t,idx)
	if ok and type(cd)=="table"then
		return cd
	end
	local ok2,cd2=pcall(function()
		return t[idx]
	end)
	if ok2 and type(cd2)=="table"then
		return cd2
	end
	return nil
end
_G._elysiumRawCT=function(plotName)
	local c=_G.ElysiumSyncGet(plotName)
	if not c then
		return nil
	end
	return rawget(c,"CacheTable")
end
_G.sProp=function(ch,key)
	if type(ch)~="table"or key==nil then
		return nil
	end
	local ct=rawget(ch,"CacheTable")
	if type(ct)~="table"then
		local okC,c2=pcall(function()
			return ch.CacheTable
		end)
		if okC and type(c2)=="table"then
			ct=c2
		end
	end
	if type(ct)~="table"then
		return nil
	end
	local v=rawget(ct,key)
	if v~=nil then
		return v
	end
	local okV,v2=pcall(function()
		return ct[key]
	end)
	if okV then
		return v2
	end
	return nil
end
local _AD,_MD,_TD
local function _data()
	if _AD then
		return true
	end
	local ok=pcall(function()
		local d=ElysiumService("ReplicatedStorage"):WaitForChild("Datas")
		_AD=require(d:WaitForChild("Animals"))
		_MD=require(d:WaitForChild("Mutations"))
		_TD=require(d:WaitForChild("Traits"))
	end)
	return ok and _AD~=nil
end
_G._elysiumGen=function(index,mutation,traits)
	if not _data()then
		return 0
	end
	local info=_AD[index]
	if not info or not info.Generation then
		return 0
	end
	local mult=1
	if mutation and mutation~="None"and mutation~=""then
		local m=_MD[mutation]
		if m and m.Modifier then
			mult=mult+m.Modifier
		end
	end
	if type(traits)=="table"then
		for _,tr in ipairs(traits)do
			local t=_TD[tr]
			if t and t.MultiplierModifier then
				mult=mult+t.MultiplierModifier
			end
		end
	end
	return info.Generation*mult
end
_G._elysiumAnimShim=setmetatable({
	GetGeneration=function(_,index,mutation,traits)
		return _G._elysiumGen(index,mutation,traits)
	end,
},{
	__index=function(_,k)
		local ok,real=pcall(function()
			return require(ElysiumService("ReplicatedStorage"):WaitForChild("Shared"):WaitForChild("Animals"))
		end)
		if ok and type(real)=="table"then
			return rawget(real,k)
		end
		return nil
	end,
})
_G.stealthGet=function(n)
	return _G.ElysiumSyncGet(n)
end
_G.SyncInt={_cache={},_data=nil}
_G.Elysium_ChannelGet=_G.sProp
_G.Elysium_GetPlotChannel=function(name)
	return _G.ElysiumSyncGet(tostring(name))
end
_G.Elysium_AllCachedChannels=function()
	return _G.ElysiumSyncAll()or{}
end
_G.Elysium_SynStatus=function()
	local t=_G.ElysiumSyncAll()
	local n=0
	if type(t)=="table"then
		for _ in pairs(t)do
			n=n+1
		end
	end
	return{hookedReq=true,hookedGet=(_xchan~=nil),channels=n}
end
task.spawn(function()
	local plots
	local t0=os.clock()
	repeat
		plots=Workspace:FindFirstChild("Plots")
		if not plots then
			task.wait(.05)
		end
	until plots or(os.clock()-t0)>25
	if not plots then
		return
	end
	local done,warmT0={},os.clock()
	while(os.clock()-warmT0)<15 do
		local kids=plots:GetChildren()
		local pending=false
		for _,plot in ipairs(kids)do
			if not done[plot.Name]then
				local ch=_G.ElysiumSyncGet and _G.ElysiumSyncGet(plot.Name)
				if ch then
					pcall(function()
						if ch.Get then
							ch:Get("AnimalList")
							ch:Get("Owner")
						end
					end)
					local al=_G.sProp and _G.sProp(ch,"AnimalList")
					if al~=nil then
						done[plot.Name]=true
					else
						pending=true
					end
				else
					pending=true
				end
			end
		end
		if not pending and#kids>0 then
			break
		end
		task.wait(.05)
	end
end)
task.spawn(function()
	if not Workspace.StreamingEnabled then
		return
	end
	local plots
	local t0=os.clock()
	repeat
		plots=Workspace:FindFirstChild("Plots")
		if not plots then
			task.wait(.1)
		end
	until plots or(os.clock()-t0)>25
	if not plots then
		return
	end
	local function plotPos(plot)
		local ok,pv=pcall(function()
			return plot:GetPivot().Position
		end)
		if ok and pv and pv.Magnitude>1 then
			return pv
		end
		if plot.PrimaryPart then
			return plot.PrimaryPart.Position
		end
		local bp=plot:FindFirstChildWhichIsA("BasePart",true)
		return bp and bp.Position or nil
	end
	local pending=0
	for _,plot in ipairs(plots:GetChildren())do
		local pos=plotPos(plot)
		if pos then
			pending=pending+1
			task.spawn(function()
				pcall(function()
					LocalPlayer:RequestStreamAroundAsync(pos)
				end)
				pending=pending-1
			end)
		end
	end
	local sw=os.clock()
	while pending>0 and os.clock()-sw<10 do
		task.wait(.05)
	end
end)
local oldElysium=PlayerGui:FindFirstChild("ElysiumPanels")or PlayerGui:FindFirstChild("ElysiumPanels")
if oldElysium then
	oldElysium:Destroy()
end
local gui_sg=Instance.new("ScreenGui")
gui_sg.Name="ElysiumPanels"
gui_sg.ResetOnSpawn=false
gui_sg.IgnoreGuiInset=true
gui_sg.DisplayOrder=100000000
gui_sg:SetAttribute("TwilightFastLoadMenu",true)
gui_sg.Parent=PlayerGui
local gui=Instance.new("Frame")
gui.Name="DetachedPanelsRoot"
gui.BackgroundTransparency=1
gui.Size=UDim2.new(1,0,1,0)
gui.Parent=gui_sg
local GlobalUIScaleVal=1.05
local function registerScreenGui(sg)
	local master=sg:FindFirstChild("Elysium_MasterFrame")
	if not master then
		master=Instance.new("Frame")
		master.Name="Elysium_MasterFrame"
		master.BackgroundTransparency=1
		master.BorderSizePixel=0
		master.Parent=sg
		local scaleObj=Instance.new("UIScale")
		scaleObj.Name="Elysium_GlobalScale"
		scaleObj.Parent=master
	end
	pcall(function()
		local scaleObj=master:FindFirstChild("Elysium_GlobalScale")
		if scaleObj then
			scaleObj.Scale=GlobalUIScaleVal
		end
		master.Size=UDim2.new(1/GlobalUIScaleVal,0,1/GlobalUIScaleVal,0)
	end)
	return master
end
registerScreenGui(gui_sg)
corner=function(o,r)
	local c=Instance.new("UICorner")
	c.CornerRadius=UDim.new(0,r or 8)
	c.Parent=o
	return c
end
tw=function(o,p,t)
	TweenService:Create(o,TweenInfo.new(t or .14,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),p):Play()
end
addOutline=function(f)
	local o=Instance.new("UIStroke")
	o.Color=Color3.fromRGB(60,60,60)
	o.Thickness=1
	o.Transparency=.3
	o.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
	o.Parent=f
	return o
end
makeDraggable=function(frame,handle,saveName)
	MakeDraggable(handle,frame,saveName)
end
makeResizable=function(frame,minSize,panelName)
	local h=Instance.new("TextButton")
	h.Size=UDim2.new(0,16,0,16)
	h.Position=UDim2.new(1,-16,1,-16)
	h.BackgroundTransparency=1
	h.Text="+"
	h.TextColor3=Theme.AccentLight or Color3.new(1,1,1)
	h.TextSize=12
	h.ZIndex=100
	h.Parent=frame
	local dragging,dragInput,dragStart,startSize=false,nil,nil,nil
	local function stopResize()
		if not dragging then
			return
		end
		dragging=false
		dragInput=nil
		if panelName then
			if not Config.sizes then
				Config.sizes={}
			end
			Config.sizes[panelName]={x=frame.Size.X.Offset,y=frame.Size.Y.Offset}
			SaveConfig()
		end
	end
	h.InputBegan:Connect(function(input)
		if Config.UILocked then
			return
		end
		if
			input.UserInputType==Enum.UserInputType.MouseButton1
			or input.UserInputType==Enum.UserInputType.Touch
		then
			dragging=true
			dragStart=input.Position
			startSize=frame.AbsoluteSize
			dragInput=input
			local conn
			conn=input.Changed:Connect(function()
				if input.UserInputState==Enum.UserInputState.End then
					if conn then
						conn:Disconnect()
					end
					stopResize()
				end
			end)
		end
	end)
	h.InputEnded:Connect(function(input)
		if
			input.UserInputType==Enum.UserInputType.MouseButton1
			or input.UserInputType==Enum.UserInputType.Touch
		then
			stopResize()
		end
	end)
	h.InputChanged:Connect(function(input)
		if
			input.UserInputType==Enum.UserInputType.MouseMovement
			or input.UserInputType==Enum.UserInputType.Touch
		then
			dragInput=input
		end
	end)
	UIS.InputEnded:Connect(function(input)
		if
			input.UserInputType==Enum.UserInputType.MouseButton1
			or input.UserInputType==Enum.UserInputType.Touch
		then
			stopResize()
		end
	end)
	UIS.InputChanged:Connect(function(input)
		if
			dragging
			and not Config.UILocked
			and(input==dragInput or input.UserInputType==Enum.UserInputType.MouseMovement)
		then
			local d=input.Position-dragStart
			local nx=math.max(minSize.X.Offset,startSize.X+d.X)
			local ny=math.max(minSize.Y.Offset,startSize.Y+d.Y)
			frame.Size=UDim2.new(0,nx,0,ny)
		end
	end)
end
function makeHeader(f,t,isMain)
	local h=Instance.new("TextButton")
	h.Size=UDim2.new(1,0,0,42)
	h.BackgroundTransparency=1
	h.Text=""
	h.AutoButtonColor=false
	h.Parent=f
	local parts={}
	for s in string.gmatch(t,"([^\n]+)")do
		table.insert(parts,s)
	end
	if isMain then
		local l=Instance.new("TextLabel")
		l.Size=UDim2.new(1,-50,0,24)
		l.Position=UDim2.new(0,13,0,8)
		l.BackgroundTransparency=1
		l.Text=parts[1]or"the isle"
		l.TextColor3=Theme.Text
		l.Font=Enum.Font.GothamBlack
		l.TextSize=16
		l.TextXAlignment=Enum.TextXAlignment.Left
		l.Active=false
		l.Parent=h
	else
		local l=Instance.new("TextLabel")
		l.Size=UDim2.new(1,-58,0,16)
		l.Position=UDim2.new(0,12,0,7)
		l.BackgroundTransparency=1
		l.Text=parts[1]or"the isle"
		l.TextColor3=Theme.Text
		l.Font=Enum.Font.GothamBlack
		l.TextSize=12
		l.TextXAlignment=Enum.TextXAlignment.Center
		l.Active=false
		l.Parent=h
		local s=Instance.new("TextLabel")
		s.Size=UDim2.new(1,-58,0,13)
		s.Position=UDim2.new(0,12,0,21)
		s.BackgroundTransparency=1
		s.Text=parts[2]or""
		s.TextColor3=Theme.Dim
		s.Font=Enum.Font.GothamMedium
		s.TextSize=10
		s.TextXAlignment=Enum.TextXAlignment.Center
		s.Active=false
		s.Parent=h
	end
	local d=Instance.new("Frame")
	d.Size=UDim2.new(1,-24,0,1)
	d.Position=UDim2.new(0,12,0,40)
	d.BackgroundColor3=Color3.fromRGB(60,60,60)
	d.BackgroundTransparency=isMain and .5 or .3
	d.BorderSizePixel=0
	d.Parent=f
	local collapseBtn=Instance.new("TextButton")
	collapseBtn.Size=UDim2.new(0,24,0,24)
	collapseBtn.Position=UDim2.new(1,-28,0,9)
	collapseBtn.BackgroundColor3=Theme.SoftButton
	collapseBtn.BackgroundTransparency=.3
	collapseBtn.Text="▼"
	collapseBtn.TextColor3=Theme.AccentLight
	collapseBtn.Font=Enum.Font.GothamBold
	collapseBtn.TextSize=10
	collapseBtn.AutoButtonColor=false
	collapseBtn.ZIndex=60
	collapseBtn.Parent=h
	corner(collapseBtn,5)
	local _panelCollapsed=false
	local _panelFullSize=f.Size
	collapseBtn.MouseButton1Click:Connect(function()
		_panelCollapsed=not _panelCollapsed
		if _panelCollapsed then
			_panelFullSize=f.Size
			for _,child in ipairs(f:GetChildren())do
				pcall(function()
					if child~=h then
						child.Visible=false
					end
				end)
			end
			f.Size=UDim2.new(_panelFullSize.X.Scale,_panelFullSize.X.Offset,0,42)
			collapseBtn.Text="▶"
		else
			f.Size=_panelFullSize
			for _,child in ipairs(f:GetChildren())do
				pcall(function()
					child.Visible=true
				end)
			end
			collapseBtn.Text="▼"
		end
	end)
	makeDraggable(f,h,t)
	return h
end
function makeQuickPanel(t,size,pos,saveKey)
	local f=Instance.new("Frame")
	f.Size=size
	f.Position=pos
	f.BackgroundColor3=Theme.Background
	f.BackgroundTransparency=.04
	f.BorderSizePixel=0
	f.ClipsDescendants=true
	f.Parent=gui
	f.Active=true
	corner(f,12)
	addOutline(f)
	makeHeader(f,t,false)
	MakeBottomDragHandle(f,saveKey or t)
	local body=Instance.new("ScrollingFrame")
	body.Size=UDim2.new(1,-12,1,-50)
	body.Position=UDim2.new(0,6,0,46)
	body.BackgroundTransparency=1
	body.BorderSizePixel=0
	body.ScrollBarThickness=3
	body.ScrollBarImageColor3=Theme.Accent
	body.CanvasSize=UDim2.new(0,0,0,0)
	body.Active=true
	body.Parent=f
	local lay=Instance.new("UIListLayout")
	lay.Padding=UDim.new(0,6)
	lay.Parent=body
	lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		body.CanvasSize=UDim2.new(0,0,0,lay.AbsoluteContentSize.Y+10)
	end)
	if Config.sizes and Config.sizes[t]then
		f.Size=UDim2.new(0,Config.sizes[t].x,0,Config.sizes[t].y)
	end
	makeResizable(f,UDim2.new(0,150,0,150),t)
	return f,body
end
function makeQuickButton(parent,text,callback,bg)
	local b=Instance.new("TextButton")
	b.Size=UDim2.new(1,-4,0,36)
	b.BackgroundColor3=bg or Theme.SoftButton
	b.BackgroundTransparency=.02
	b.Text=text
	b.TextColor3=Theme.Text
	b.Font=Enum.Font.GothamBold
	b.TextSize=13
	b.AutoButtonColor=false
	b.Parent=parent
	corner(b,6)
	b.MouseEnter:Connect(function()
		tw(b,{BackgroundColor3=bg or Theme.SoftButtonHover},.12)
	end)
	b.MouseLeave:Connect(function()
		tw(b,{BackgroundColor3=bg or Theme.SoftButton},.12)
	end)
	b.MouseButton1Click:Connect(function()
		if callback then
			callback()
		end
	end)
	return b
end
function makeQuickSlider(parent,text,min,max,default,callback,suffix,step)
	local holder=Instance.new("Frame")
	holder.Size=UDim2.new(1,-4,0,50)
	holder.BackgroundTransparency=1
	holder.Parent=parent
	step=step or .1
	local stepMult=math.max(1,math.floor((1/step)+.001))
	local function roundVal(v)
		return math.floor(v*stepMult+.5)/stepMult
	end
	local label=Instance.new("TextLabel")
	label.Size=UDim2.new(1,0,0,16)
	label.Position=UDim2.new(0,4,0,0)
	label.BackgroundTransparency=1
	label.Text=text..": "..tostring(roundVal(default))..(suffix or"")
	label.TextColor3=Theme.Text
	label.Font=Enum.Font.GothamMedium
	label.TextSize=10
	label.TextXAlignment=Enum.TextXAlignment.Left
	label.Parent=holder
	local bar=Instance.new("Frame")
	bar.Size=UDim2.new(1,-10,0,6)
	bar.Position=UDim2.new(0,4,0,26)
	bar.BackgroundColor3=Theme.SliderBg
	bar.BorderSizePixel=0
	bar.Parent=holder
	corner(bar,10)
	local fill=Instance.new("Frame")
	fill.Size=UDim2.new(math.clamp((default-min)/(max-min),0,1),0,1,0)
	fill.BackgroundColor3=Theme.Accent
	fill.BorderSizePixel=0
	fill.Parent=bar
	corner(fill,10)
	local knob=Instance.new("Frame")
	knob.Size=UDim2.new(0,14,0,14)
	knob.AnchorPoint=Vector2.new(.5,.5)
	knob.Position=UDim2.new(math.clamp((default-min)/(max-min),0,1),0,.5,0)
	knob.Name="AccentSliderKnob"
	knob.BackgroundColor3=Theme.Accent1
	knob.BorderSizePixel=0
	knob.Parent=bar
	corner(knob,20)
	local dragging=false
	local function update(x)
		local rel=math.clamp((x-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1)
		local v=roundVal(min+(max-min)*rel)
		fill.Size=UDim2.new(rel,0,1,0)
		knob.Position=UDim2.new(rel,0,.5,0)
		label.Text=text..": "..tostring(v)..(suffix or"")
		if callback then
			callback(v)
		end
	end
	bar.InputBegan:Connect(function(i)
		if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
			dragging=true
			_G._ElysiumSliderDragging=true
			update(i.Position.X)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
			dragging=false
			_G._ElysiumSliderDragging=false
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if
			dragging
			and(i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch)
		then
			update(i.Position.X)
		end
	end)
	local function setVal(v,silent)
		v=roundVal(math.clamp(v,min,max))
		local rel=(v-min)/(max-min)
		fill.Size=UDim2.new(rel,0,1,0)
		knob.Position=UDim2.new(rel,0,.5,0)
		label.Text=text..": "..tostring(v)..(suffix or"")
		if callback and not silent then
			callback(v)
		end
	end
	return{Set=setVal}
end
if false then
	task.spawn(function()
		local waitUntil=os.clock()+15
		while type(_G.ElysiumCamp)~="table"and os.clock()<waitUntil do
			task.wait(.1)
		end
		local panel,body=
			makeQuickPanel("CAMP\nBASE TARGET",UDim2.fromOffset(235,310),UDim2.new(0,20,.5,-155),"CAMP")
		panel.Name="ElysiumCampPanel"
		panels["CAMP"]=panel
		panel.Visible=Config.Visibilities["CAMP"]~=false
		local statusBtn=makeQuickButton(body,"CAMP: idle",function()
			local camp=_G.ElysiumCamp
			if camp and camp.active and type(camp.stop)=="function"then
				camp.stop()
			end
		end,Theme.Panel)
		statusBtn.Name="ElysiumCampStatus"
		statusBtn.TextSize=11
		local rows={}
		local function clearRows()
			for _,row in ipairs(rows)do
				pcall(function()
					row:Destroy()
				end)
			end
			table.clear(rows)
		end
		local function rebuild()
			clearRows()
			local list={}
			for _,plr in ipairs(Players:GetPlayers())do
				if plr~=LocalPlayer then
					list[#list+1]=plr
				end
			end
			table.sort(list,function(a,b)
				return(a.DisplayName or a.Name):lower()<(b.DisplayName or b.Name):lower()
			end)
			for _,plr in ipairs(list)do
				local label=plr.DisplayName==plr.Name and plr.Name or(plr.DisplayName.."  @"..plr.Name)
				local row=makeQuickButton(body,label,function()
					local camp=_G.ElysiumCamp
					if not camp then
						return
					end
					if camp.active and camp.target==plr.Name then
						if type(camp.stop)=="function"then
							camp.stop()
						end
					elseif type(camp.start)=="function"then
						local ok,why=camp.start(plr.Name)
						if not ok then
							pcall(function()
								ElysiumService("StarterGui"):SetCore("SendNotification",{
									Title="Base CAMP",
									Text=tostring(why or"failed"),
									Duration=4,
								})
							end)
						end
					end
				end)
				row.Name="ElysiumCampPlayer_"..plr.Name
				row.TextSize=11
				row.TextTruncate=Enum.TextTruncate.AtEnd
				row:SetAttribute("CampPlayer",plr.Name)
				rows[#rows+1]=row
			end
		end
		Players.PlayerAdded:Connect(function()
			task.defer(rebuild)
		end)
		Players.PlayerRemoving:Connect(function()
			task.defer(rebuild)
		end)
		rebuild()
		while panel.Parent do
			local camp=_G.ElysiumCamp
			local active=camp and camp.active
			statusBtn.Text=active and("STOP CAMP  •  "..tostring(camp.status or camp.target or"active"))
				or"CAMP: select a player"
			statusBtn.BackgroundColor3=active and Theme.Accent or Theme.Panel
			statusBtn.TextColor3=active and Color3.new(0,0,0)or Theme.Text
			for _,row in ipairs(rows)do
				local selected=active and row:GetAttribute("CampPlayer")==camp.target
				row.BackgroundColor3=selected and Theme.Accent or Theme.SoftButton
				row.TextColor3=selected and Color3.new(0,0,0)or Theme.Text
			end
			task.wait(.2)
		end
	end)
end
local runwayRuntime,runwayRuntimeBuilding
local function createRunwayAutoBuy()
	if runwayRuntime then
		return runwayRuntime
	end
	if runwayRuntimeBuilding then
		repeat
			task.wait(.03)
		until not runwayRuntimeBuilding
		if runwayRuntime then
			return runwayRuntime
		end
	end
	runwayRuntimeBuilding=true
	local function buildRuntime()
		local function identity(callback)
			return callback
		end
		local LPH_JIT_MAX=identity
		local LPH_NO_VIRTUALIZE=identity
		local module_factories={}
		local module_cache={}
		local module_loading={}
		local function bundle_require(module_id)
			module_id=module_id:gsub("^@libs/","@src/libs/")
			if module_cache[module_id]~=nil then
				return module_cache[module_id]
			end
			assert(not module_loading[module_id],"Circular standalone dependency: "..module_id)
			local factory=assert(module_factories[module_id],"Missing standalone dependency: "..module_id)
			module_loading[module_id]=true
			local ok,result=pcall(factory)
			module_loading[module_id]=nil
			if not ok then
				error(result,0)
			end
			module_cache[module_id]=result
			return result
		end
		module_factories["@src/standalone/auto_buy_runway_spam"]=function()
			local runway_tracker=bundle_require("@src/modules/shared/runway_tracker")
			local runway_util=bundle_require("@src/utils/runway")
			local debug_mode=bundle_require("@src/libs/debug_mode")
			local local_player=ElysiumService("Players").LocalPlayer
			local run_service=ElysiumService("RunService")
			local auto_buy={}
			local config={
				enabled=false,
				purchase_distance=20,
				spam_attempts=1,
				target_mode="highest_value",
				target_names={},
				follow=true,
				hover=9,
			}
			local connection,current_target,manual_target_uid,target_provider
			local follow_lock,follow_character,body_position
			local followProgress
			local navigation={}
			local recoveryTarget
			local exclusive,ownedTarget,lockedAnimal
			local resumeFollowAt,generation,stepBusy=0,0,false
			local followStepDt=1/60
			local stepThread,stepStarted
			local watchedHumanoid,stateConnection,removingConnection,ragdollConnection
			local recoveringStates={
				[Enum.HumanoidStateType.Physics]=true,
				[Enum.HumanoidStateType.Ragdoll]=true,
				[Enum.HumanoidStateType.FallingDown]=true,
				[Enum.HumanoidStateType.GettingUp]=true,
				[Enum.HumanoidStateType.PlatformStanding]=true,
			}
			local function isRagdolled(humanoid)
				local untilTime=tonumber(local_player:GetAttribute("RagdollEndTime"))or 0
				return untilTime>workspace:GetServerTimeNow()
					or(humanoid and(humanoid.PlatformStand or recoveringStates[humanoid:GetState()]))==true
			end
			local diagnostics={phase="off",tracked=0,attempts=0,sent=0}
			local function releaseFollow()
				local previous=navigation
				navigation={}
				if previous.humanoid and previous.humanoid.Parent then
					pcall(function()
						previous.humanoid:Move(Vector3.zero,false)
						if previous.humanoid.WalkSpeed==32 and previous.oldSpeed then
							previous.humanoid.WalkSpeed=previous.oldSpeed
						end
					end)
				end
				followProgress=nil
				if body_position then
					body_position:Destroy()
					body_position=nil
				end
				diagnostics.following=false
			end
			local function unlockFollow()
				recoveryTarget=nil
				follow_lock=nil
				follow_character=nil
				lockedAnimal=nil
				releaseFollow()
			end
			function auto_buy.suspend_follow(seconds,afterHit)
				if afterHit then
					recoveryTarget=follow_lock or(current_target and(current_target.uuid or current_target.uid))
				end
				generation+=1
				resumeFollowAt=math.max(resumeFollowAt,os.clock()+(seconds or .2))
				releaseFollow()
			end
			local function watchHumanoid(humanoid)
				if watchedHumanoid==humanoid then
					return
				end
				if stateConnection then
					stateConnection:Disconnect()
					stateConnection=nil
				end
				watchedHumanoid=humanoid
				if humanoid then
					stateConnection=humanoid.StateChanged:Connect(function()
						if config.enabled and isRagdolled(humanoid)then
							auto_buy.suspend_follow(.2,true)
							diagnostics.phase="paused_ragdoll"
						end
					end)
				end
			end
			local function pausedForRecovery(character,humanoid)
				if _G.Elysium_IsResetting or _G.__elysiumResetBusy then
					auto_buy.suspend_follow()
					diagnostics.phase="paused_reset"
					return true
				end
				if local_player.Character~=character or not humanoid or humanoid.Health<=0 then
					auto_buy.suspend_follow()
					diagnostics.phase="no_character"
					return true
				end
				if isRagdolled(humanoid)then
					auto_buy.suspend_follow(.2,true)
					diagnostics.phase="paused_ragdoll"
					return true
				end
				if os.clock()<resumeFollowAt then
					releaseFollow()
					diagnostics.phase="recovering_ragdoll"
					return true
				end
				return false
			end
			local function purchaseOwner(animal)
				local prompt=animal and animal.purchase_prompt
				if prompt and prompt.Parent then
				
... (211 KB left)
