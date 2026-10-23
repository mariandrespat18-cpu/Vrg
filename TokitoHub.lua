-- ============================================================
-- TOKITOHUB SINGLE-INSTANCE / TOGGLE FIX V4
-- Mantiene el arranque original y solo reemplaza versiones viejas.
-- ============================================================
local __TOKITO_ENV = getgenv()
local __TOKITO_COREGUI = game:GetService("CoreGui")
local __TOKITO_VERSION = 18
local __TOKITO_EXISTING = __TOKITO_COREGUI:FindFirstChild("TokitoHub")

if __TOKITO_EXISTING then
    local sameVersion = false
    pcall(function()
        sameVersion = __TOKITO_EXISTING:GetAttribute("TokitoToggleFixVersion") == __TOKITO_VERSION
    end)

    if sameVersion then
        pcall(function()
            if __TOKITO_EXISTING:IsA("ScreenGui") then
                __TOKITO_EXISTING.Enabled = true
            end
        end)
        __TOKITO_ENV.__TokitoHubActive = true
        __TOKITO_ENV.TokitoHub = true
        return
    end

    pcall(function()
        if type(__TOKITO_ENV.__TokitoHubCleanup) == "function" then
            __TOKITO_ENV.__TokitoHubCleanup()
        end
    end)

    pcall(function()
        __TOKITO_EXISTING:Destroy()
    end)
end

__TOKITO_ENV.__TokitoHubActive = true
__TOKITO_ENV.TokitoHub = true

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")
local CONFIG_FILE = "TokitoHubConfig.json"
local Config = {}

local function saveConfig()
	if not writefile then
		return
	end

	pcall(function()
		writefile(CONFIG_FILE, HttpService:JSONEncode(Config))
	end)
end

local function loadConfig()
	if not (isfile and readfile and isfile(CONFIG_FILE)) then
		return {}
	end

	local ok, data = pcall(function()
		return readfile(CONFIG_FILE)
	end)

	if not ok or type(data) ~= "string" then
		return {}
	end

	local ok2, decoded = pcall(function()
		return HttpService:JSONDecode(data)
	end)

	if ok2 and type(decoded) == "table" then
		return decoded
	end

	return {}
end

Config = loadConfig()

-- valor por defecto
if Config.SkipIntro == nil then
	Config.SkipIntro = false
end

local function shouldSkipIntro()
	return getgenv().TokitoHubSkipIntro == true or Config.SkipIntro == true
end

local ICON_URL = "https://raw.githubusercontent.com/mariandrespat18-cpu/Tokito-/main/file_00000000cbcc71f595c773a9e5cd4d90.png"

local function getIcon()
local path = "TokitoHubIcon.png"

local httpRequest = (syn and syn.request) or http_request or request  
if getcustomasset and isfile and writefile and httpRequest then  
	pcall(function()  
		if not isfile(path) then  
			local res = httpRequest({  
				Url = ICON_URL,  
				Method = "GET"  
			})  
			if res and res.Body then  
				writefile(path, res.Body)  
			end  
		end  
	end)  

	local okFile = pcall(function()  
		return isfile(path)  
	end)  

	if okFile and isfile(path) then  
		local okAsset, asset = pcall(function()  
			return getcustomasset(path)  
		end)  
		if okAsset and asset then  
			return asset  
		end  
	end  
end  

return ICON_URL

end

local ICON = getIcon()

local gui = Instance.new("ScreenGui")
gui.Name = "TokitoHub"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 1000000
pcall(function() gui:SetAttribute("TokitoToggleFixVersion", __TOKITO_VERSION) end)
gui.Parent = game:GetService("CoreGui")

-- Señal de vida de esta instancia. Permite distinguir una GUI actual
-- de una instancia vieja que quedó sin callbacks funcionales.
__TOKITO_ENV.__TokitoHubPing = function()
    return gui ~= nil and gui.Parent ~= nil
end

-- API local de reapertura: ejecutar el loader otra vez solo muestra
-- la misma instancia, sin crear otra copia del hub.
__TOKITO_ENV.__TokitoHubGui = gui
__TOKITO_ENV.__TokitoHubShow = function()
	pcall(function()
		if gui and gui.Parent then
			gui.Enabled = true
			if type(__TOKITO_ENV.__TokitoHubOpenVisual) == "function" then
				__TOKITO_ENV.__TokitoHubOpenVisual()
			end
		end
	end)
end

local splash = Instance.new("Frame")
splash.Name = "Splash"
splash.Size = UDim2.new(0, 320, 0, 120)
splash.Position = UDim2.new(0.5, -160, 0.18, 0)
splash.BackgroundColor3 = Color3.fromRGB(10, 18, 32)
splash.BorderSizePixel = 0
splash.Parent = gui
Instance.new("UICorner", splash).CornerRadius = UDim.new(0, 14)

local splashStroke = Instance.new("UIStroke")
splashStroke.Thickness = 2
splashStroke.Transparency = 0.05
splashStroke.Parent = splash

local splashGrad = Instance.new("UIGradient")
splashGrad.Rotation = 0
splashGrad.Color = ColorSequence.new({
ColorSequenceKeypoint.new(0.00, Color3.fromRGB(0, 85, 255)),
ColorSequenceKeypoint.new(0.25, Color3.fromRGB(0, 170, 255)),
ColorSequenceKeypoint.new(0.50, Color3.fromRGB(40, 120, 255)),
ColorSequenceKeypoint.new(0.75, Color3.fromRGB(80, 200, 255)),
ColorSequenceKeypoint.new(1.00, Color3.fromRGB(0, 85, 255)),
})
splashGrad.Parent = splash

local splashText = Instance.new("TextLabel")
splashText.BackgroundTransparency = 1
splashText.Size = UDim2.new(1, -20, 1, -20)
splashText.Position = UDim2.new(0, 10, 0, 10)
splashText.Text = "Script creado por Tokito"
splashText.TextColor3 = Color3.fromRGB(255, 255, 255)
splashText.Font = Enum.Font.GothamBold
splashText.TextSize = 24
splashText.TextWrapped = true
splashText.Parent = splash

local splashSub = Instance.new("TextLabel")
splashSub.BackgroundTransparency = 1
splashSub.Size = UDim2.new(1, -20, 0, 24)
splashSub.Position = UDim2.new(0, 10, 1, -32)
splashSub.Text = "Tokito Hub "
splashSub.TextColor3 = Color3.fromRGB(170, 220, 255)
splashSub.Font = Enum.Font.Gotham
splashSub.TextSize = 14
splashSub.Parent = splash

local function __TokitoBuildUI(gui, Config, saveConfig, UIS, TweenService, ICON)
local UI={}
local glow=Instance.new("Frame")
glow.Name="BorderGlow"
glow.Size=UDim2.new(0,416,0,281)
glow.Position=UDim2.new(0.5,-208,0.5,-140.5)
glow.BackgroundTransparency=1
glow.BorderSizePixel=0
glow.Parent=gui
Instance.new("UICorner",glow).CornerRadius=UDim.new(0,22)
local glowStroke=Instance.new("UIStroke",glow)
glowStroke.Thickness=6
glowStroke.Transparency=.82
glowStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
local glowGrad=Instance.new("UIGradient",glowStroke)

local border=Instance.new("Frame")
border.Name="Border"
border.Size=UDim2.new(0,400,0,265)
border.Position=UDim2.new(0.5,-200,0.5,-132.5)
border.BackgroundColor3=Color3.fromRGB(7,11,22)
border.BorderSizePixel=0
border.ClipsDescendants=true
border.Parent=gui
Instance.new("UICorner",border).CornerRadius=UDim.new(0,18)
local stroke=Instance.new("UIStroke",border)
stroke.Thickness=2.15
stroke.Transparency=.04
stroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
local grad=Instance.new("UIGradient",stroke)
grad.Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(0,95,255)),ColorSequenceKeypoint.new(.18,Color3.fromRGB(0,170,255)),ColorSequenceKeypoint.new(.36,Color3.fromRGB(90,220,255)),ColorSequenceKeypoint.new(.50,Color3.fromRGB(0,120,255)),ColorSequenceKeypoint.new(.70,Color3.fromRGB(70,160,255)),ColorSequenceKeypoint.new(.86,Color3.fromRGB(0,210,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(0,95,255))})
glowGrad.Color=grad.Color
local main=Instance.new("Frame",border)
main.Size=UDim2.new(1,-4,1,-4)
main.Position=UDim2.new(0,2,0,2)
main.BackgroundColor3=Color3.fromRGB(12,17,31)
main.BorderSizePixel=0
main.ClipsDescendants=true
Instance.new("UICorner",main).CornerRadius=UDim.new(0,16)
local mainGrad=Instance.new("UIGradient",main)
mainGrad.Rotation=90
mainGrad.Color=ColorSequence.new({
 ColorSequenceKeypoint.new(0,Color3.fromRGB(15,23,42)),
 ColorSequenceKeypoint.new(.45,Color3.fromRGB(10,16,30)),
 ColorSequenceKeypoint.new(1,Color3.fromRGB(7,12,24))
})

local top=Instance.new("Frame",main)
top.Size=UDim2.new(1,0,0,42)
local topStroke=Instance.new("UIStroke",top)
topStroke.Thickness=1
topStroke.Transparency=.55
topStroke.Color=Color3.fromRGB(70,180,255)
top.BackgroundColor3=Color3.fromRGB(16,25,44)
top.BorderSizePixel=0
top.Active=true
local topGrad=Instance.new("UIGradient",top)
topGrad.Rotation=0
topGrad.Color=ColorSequence.new({
 ColorSequenceKeypoint.new(0,Color3.fromRGB(17,31,54)),
 ColorSequenceKeypoint.new(.5,Color3.fromRGB(11,23,43)),
 ColorSequenceKeypoint.new(1,Color3.fromRGB(19,30,52))
})
local topGlow=Instance.new("Frame",top)
topGlow.Size=UDim2.new(1,0,0,2)
topGlow.Position=UDim2.new(0,0,1,-2)
topGlow.BackgroundColor3=Color3.fromRGB(0,170,255)
topGlow.BorderSizePixel=0
local topGlowGrad=Instance.new("UIGradient",topGlow)
topGlowGrad.Color=grad.Color
local title=Instance.new("TextLabel",top)
title.Size=UDim2.new(1,-210,1,0)
title.Position=UDim2.new(0,12,0,0)
title.BackgroundTransparency=1
title.Text="Tokito Hub"
title.TextColor3=Color3.fromRGB(255,255,255)
title.Font=Enum.Font.GothamBlack
title.TextSize=16
title.TextXAlignment=Enum.TextXAlignment.Left
local sub=Instance.new("TextLabel",top)
sub.Size=UDim2.new(0,170,1,0)
sub.Position=UDim2.new(0,104,0,0)
sub.BackgroundTransparency=1
sub.Text="CONTROL CENTER"
sub.TextColor3=Color3.fromRGB(105,180,255)
sub.Font=Enum.Font.Gotham
sub.TextSize=9
sub.TextXAlignment=Enum.TextXAlignment.Left
local close=Instance.new("TextButton",top)
close.Size=UDim2.new(0,24,0,22)
close.Position=UDim2.new(1,-28,0,8)
close.Text="X"
close.TextColor3=Color3.fromRGB(255,255,255)
close.Font=Enum.Font.GothamBold
close.TextSize=11
close.BackgroundColor3=Color3.fromRGB(70,32,54)
close.BorderSizePixel=0
Instance.new("UICorner",close).CornerRadius=UDim.new(0,8)
local closeStroke=Instance.new("UIStroke",close)
closeStroke.Thickness=1
closeStroke.Transparency=.35
closeStroke.Color=Color3.fromRGB(255,90,160)
local side=Instance.new("Frame",main)
local sideGlow=Instance.new("UIStroke",side)
sideGlow.Thickness=1
sideGlow.Transparency=.7
sideGlow.Color=Color3.fromRGB(0,160,255)
side.Size=UDim2.new(0,112,1,-52)
side.Position=UDim2.new(0,6,0,48)
side.BackgroundColor3=Color3.fromRGB(15,23,40)
side.BorderSizePixel=0
Instance.new("UICorner",side).CornerRadius=UDim.new(0,12)
local sideGrad=Instance.new("UIGradient",side)
sideGrad.Rotation=90
sideGrad.Color=ColorSequence.new({
 ColorSequenceKeypoint.new(0,Color3.fromRGB(18,29,50)),
 ColorSequenceKeypoint.new(1,Color3.fromRGB(10,18,33))
})
local sideTitle=Instance.new("TextLabel",side)
sideTitle.Size=UDim2.new(1,-12,0,24)
sideTitle.Position=UDim2.new(0,6,0,4)
sideTitle.BackgroundTransparency=1
sideTitle.Text="SECTIONS"
sideTitle.TextColor3=Color3.fromRGB(130,190,255)
sideTitle.Font=Enum.Font.GothamBold
sideTitle.TextSize=9
sideTitle.TextXAlignment=Enum.TextXAlignment.Left
local tabs=Instance.new("ScrollingFrame",side)
tabs.Size=UDim2.new(1,-8,1,-34)
tabs.Position=UDim2.new(0,4,0,30)
tabs.BackgroundTransparency=1
tabs.BorderSizePixel=0
tabs.ScrollBarThickness=2
tabs.ScrollBarImageColor3=Color3.fromRGB(60,180,255)
tabs.ScrollBarImageTransparency=.35
tabs.AutomaticCanvasSize=Enum.AutomaticSize.Y
tabs.CanvasSize=UDim2.new()
local tabLayout=Instance.new("UIListLayout",tabs)
tabLayout.Padding=UDim.new(0,4)
tabLayout.SortOrder=Enum.SortOrder.LayoutOrder
local content=Instance.new("Frame",main)
content.Size=UDim2.new(1,-128,1,-52)
content.Position=UDim2.new(0,122,0,48)
content.BackgroundColor3=Color3.fromRGB(10,15,27)
content.BorderSizePixel=0
Instance.new("UICorner",content).CornerRadius=UDim.new(0,12)
local contentStroke=Instance.new("UIStroke",content)
contentStroke.Thickness=1
contentStroke.Transparency=.58
contentStroke.Color=Color3.fromRGB(43,130,220)
local contentGrad=Instance.new("UIGradient",content)
contentGrad.Rotation=90
contentGrad.Color=ColorSequence.new({
 ColorSequenceKeypoint.new(0,Color3.fromRGB(12,20,36)),
 ColorSequenceKeypoint.new(.5,Color3.fromRGB(9,15,28)),
 ColorSequenceKeypoint.new(1,Color3.fromRGB(12,18,31))
})
local contentAccent=Instance.new("Frame",content)
contentAccent.Size=UDim2.new(0,2,0,52)
contentAccent.Position=UDim2.new(0,0,0,10)
contentAccent.BackgroundColor3=Color3.fromRGB(0,175,255)
contentAccent.BorderSizePixel=0
local contentAccentGrad=Instance.new("UIGradient",contentAccent)
contentAccentGrad.Color=ColorSequence.new({
 ColorSequenceKeypoint.new(0,Color3.fromRGB(0,75,255)),
 ColorSequenceKeypoint.new(.5,Color3.fromRGB(100,225,255)),
 ColorSequenceKeypoint.new(1,Color3.fromRGB(0,115,255))
})
local contentTopShade=Instance.new("Frame",content)
contentTopShade.Size=UDim2.new(1,-8,0,18)
contentTopShade.Position=UDim2.new(0,4,0,4)
contentTopShade.BackgroundColor3=Color3.fromRGB(12,18,32)
contentTopShade.BackgroundTransparency=.22
contentTopShade.BorderSizePixel=0
contentTopShade.ZIndex=2
local sections={}
local buttons={}
local order={"STEAL","PinPon","MUSICA","PERSONALIZACION","Toggles","VISUALES","TEXTURAS","OPTIMIZACIÓN","MOVILIDAD","UTILIDADES","GENERAL"}
local current="STEAL"

local function selectSection(name)
 if not sections[name] then return end
 current=name

 for n,p in pairs(sections) do
  p.Visible=(n==name)
 end

 for n,b in pairs(buttons) do
  local active=(n==name)
  b.BackgroundColor3=active and Color3.fromRGB(0,72,132) or Color3.fromRGB(10,27,49)
  b.TextColor3=active and Color3.fromRGB(255,255,255) or Color3.fromRGB(220,242,255)
  b.TextStrokeColor3=Color3.fromRGB(0,35,90)
  b.TextStrokeTransparency=active and .12 or .25

  local tabGradient=b:FindFirstChildOfClass("UIGradient")
  if tabGradient then
   tabGradient.Color=active and ColorSequence.new({
    ColorSequenceKeypoint.new(0,Color3.fromRGB(0,100,185)),
    ColorSequenceKeypoint.new(.5,Color3.fromRGB(0,62,125)),
    ColorSequenceKeypoint.new(1,Color3.fromRGB(0,38,88))
   }) or ColorSequence.new({
    ColorSequenceKeypoint.new(0,Color3.fromRGB(20,49,79)),
    ColorSequenceKeypoint.new(.5,Color3.fromRGB(12,32,57)),
    ColorSequenceKeypoint.new(1,Color3.fromRGB(8,22,41))
   })
  end

  local bs=b:FindFirstChild("RGBStroke")
  if bs then
   bs.Transparency=active and .035 or .22
   bs.Thickness=active and 2 or 1.45
  end

  local ac=b:FindFirstChild("RGBAccent")
  if ac then
   ac.BackgroundTransparency=active and .01 or .22
   local glow=ac:FindFirstChild("RGBGlow")
   if glow then glow.Transparency=active and .10 or .38 end
  end
 end
end

local function makeSection(name)
 local page=Instance.new("ScrollingFrame",content)
 page.Name=name
 page.ZIndex=3
 page.Size=UDim2.new(1,-12,1,-12)
 page.Position=UDim2.new(0,6,0,6)
 page.BackgroundTransparency=1
 page.BorderSizePixel=0
 page.ScrollBarThickness=2
 page.ScrollBarImageColor3=Color3.fromRGB(65,185,255)
 page.ScrollBarImageTransparency=.22
 page.ScrollingDirection=Enum.ScrollingDirection.Y
 page.AutomaticCanvasSize=Enum.AutomaticSize.Y
 page.CanvasSize=UDim2.new()
 page.Visible=false
 local pad=Instance.new("UIPadding",page)
 pad.PaddingTop=UDim.new(0,24);pad.PaddingBottom=UDim.new(0,8);pad.PaddingLeft=UDim.new(0,6);pad.PaddingRight=UDim.new(0,6)
 local lay=Instance.new("UIListLayout",page)
 lay.Padding=UDim.new(0,7)
 lay.SortOrder=Enum.SortOrder.LayoutOrder

 local tab=Instance.new("TextButton",tabs)
 tab.Name="Section_"..name
 tab.Size=UDim2.new(1,0,0,38)
 tab.Text=name
 tab.Font=Enum.Font.GothamBlack
 tab.TextSize=13
 tab.TextColor3=Color3.fromRGB(242,250,255)
 tab.TextStrokeColor3=Color3.fromRGB(0,38,88)
 tab.TextStrokeTransparency=.22
 tab.BackgroundColor3=Color3.fromRGB(12,31,55)
 tab.BorderSizePixel=0
 tab.AutoButtonColor=false
 Instance.new("UICorner",tab).CornerRadius=UDim.new(0,9)

 local tabStroke=Instance.new("UIStroke",tab)
 tabStroke.Name="RGBStroke"
 tabStroke.Thickness=1.45
 tabStroke.Transparency=.24
 tabStroke.Color=Color3.fromRGB(0,135,235)

 local tabGrad=Instance.new("UIGradient",tab)
 tabGrad.Rotation=0
 tabGrad.Color=ColorSequence.new({
  ColorSequenceKeypoint.new(0,Color3.fromRGB(20,53,86)),
  ColorSequenceKeypoint.new(.5,Color3.fromRGB(12,35,64)),
  ColorSequenceKeypoint.new(1,Color3.fromRGB(8,24,47))
 })

 local tabAccent=Instance.new("Frame",tab)
 tabAccent.Name="RGBAccent"
 tabAccent.Size=UDim2.new(0,3,1,-10)
 tabAccent.Position=UDim2.new(0,4,0,5)
 tabAccent.BackgroundColor3=Color3.fromRGB(0,145,255)
 tabAccent.BorderSizePixel=0
 tabAccent.BackgroundTransparency=.30
 tabAccent.ZIndex=2
 Instance.new("UICorner",tabAccent).CornerRadius=UDim.new(1,0)

 local accentGrad=Instance.new("UIGradient",tabAccent)
 accentGrad.Rotation=90
 accentGrad.Color=ColorSequence.new({
  ColorSequenceKeypoint.new(0,Color3.fromRGB(0,90,210)),
  ColorSequenceKeypoint.new(.5,Color3.fromRGB(30,205,255)),
  ColorSequenceKeypoint.new(1,Color3.fromRGB(0,115,255))
 })

 local accentGlow=Instance.new("UIStroke",tabAccent)
 accentGlow.Name="RGBGlow"
 accentGlow.Thickness=2
 accentGlow.Transparency=.52
 accentGlow.Color=Color3.fromRGB(0,155,255)

 sections[name]=page
 buttons[name]=tab

 tab.MouseButton1Click:Connect(function()
  selectSection(name)
 end)
end

for _,n in ipairs(order) do
 makeSection(n)
end

-- ============================================================
-- TOGGLES / INFO DE BOTONES FLOTANTES
-- ============================================================
local updateNoTurretSectionCard
local noTurretSectionStatus
local noTurretSectionButton

do
 local page = sections.Toggles
 if page then
  local intro = Instance.new("Frame", page)
  intro.Name = "FloatingTogglesOverview"
  intro.Size = UDim2.new(1, 0, 0, 70)
  intro.BackgroundColor3 = Color3.fromRGB(7, 23, 43)
  intro.BorderSizePixel = 0
  Instance.new("UICorner", intro).CornerRadius = UDim.new(0, 12)
  local introStroke = Instance.new("UIStroke", intro)
  introStroke.Thickness = 1.35
  introStroke.Color = Color3.fromRGB(0, 155, 240)
  introStroke.Transparency = 0.16
  local introGradient = Instance.new("UIGradient", intro)
  introGradient.Rotation = 0
  introGradient.Color = ColorSequence.new({
   ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 43, 76)),
   ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 18, 35))
  })
  local introTitle = Instance.new("TextLabel", intro)
  introTitle.BackgroundTransparency = 1
  introTitle.Position = UDim2.new(0, 14, 0, 9)
  introTitle.Size = UDim2.new(1, -24, 0, 19)
  introTitle.Text = "ACCESOS FLOTANTES"
  introTitle.TextColor3 = Color3.fromRGB(235, 249, 255)
  introTitle.Font = Enum.Font.GothamBlack
  introTitle.TextSize = 11
  introTitle.TextXAlignment = Enum.TextXAlignment.Left
  local introBody = Instance.new("TextLabel", intro)
  introBody.BackgroundTransparency = 1
  introBody.Position = UDim2.new(0, 14, 0, 30)
  introBody.Size = UDim2.new(1, -25, 0, 31)
  introBody.Text = "Activa y personaliza aquí los botones rápidos que puedes mover por la pantalla."
  introBody.TextColor3 = Color3.fromRGB(145, 194, 225)
  introBody.Font = Enum.Font.Gotham
  introBody.TextSize = 9
  introBody.TextWrapped = true
  introBody.TextXAlignment = Enum.TextXAlignment.Left
  introBody.TextYAlignment = Enum.TextYAlignment.Top

  local card = Instance.new("Frame", page)
  card.Name = "NoTurretToggleCard"
  card.Size = UDim2.new(1, 0, 0, 76)
  card.BackgroundColor3 = Color3.fromRGB(7, 23, 43)
  card.BorderSizePixel = 0
  Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)
  local cardStroke = Instance.new("UIStroke", card)
  cardStroke.Thickness = 1.35
  cardStroke.Color = Color3.fromRGB(0, 150, 235)
  cardStroke.Transparency = 0.18
  local cardGradient = Instance.new("UIGradient", card)
  cardGradient.Rotation = 0
  cardGradient.Color = ColorSequence.new({
   ColorSequenceKeypoint.new(0, Color3.fromRGB(9, 36, 65)),
   ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 17, 33))
  })
  local cardTitle = Instance.new("TextLabel", card)
  cardTitle.BackgroundTransparency = 1
  cardTitle.Position = UDim2.new(0, 14, 0, 9)
  cardTitle.Size = UDim2.new(1, -132, 0, 21)
  cardTitle.Text = "NO TORRETA"
  cardTitle.TextColor3 = Color3.fromRGB(245, 250, 255)
  cardTitle.Font = Enum.Font.GothamBlack
  cardTitle.TextSize = 12
  cardTitle.TextXAlignment = Enum.TextXAlignment.Left
  local cardSub = Instance.new("TextLabel", card)
  cardSub.BackgroundTransparency = 1
  cardSub.Position = UDim2.new(0, 14, 0, 32)
  cardSub.Size = UDim2.new(1, -132, 0, 30)
  cardSub.Text = "Activa Anti Torreta normal y muestra el botón flotante"
  cardSub.TextColor3 = Color3.fromRGB(135, 190, 225)
  cardSub.Font = Enum.Font.Gotham
  cardSub.TextSize = 8
  cardSub.TextWrapped = true
  cardSub.TextXAlignment = Enum.TextXAlignment.Left
  cardSub.TextYAlignment = Enum.TextYAlignment.Top
  noTurretSectionStatus = Instance.new("TextLabel", card)
  noTurretSectionStatus.BackgroundTransparency = 1
  noTurretSectionStatus.Position = UDim2.new(0, 14, 1, -23)
  noTurretSectionStatus.Size = UDim2.new(1, -140, 0, 15)
  noTurretSectionStatus.Text = "ESTADO: DESACTIVADO"
  noTurretSectionStatus.TextColor3 = Color3.fromRGB(145, 160, 180)
  noTurretSectionStatus.Font = Enum.Font.GothamBold
  noTurretSectionStatus.TextSize = 8
  noTurretSectionStatus.TextXAlignment = Enum.TextXAlignment.Left
  noTurretSectionButton = Instance.new("TextButton", card)
  noTurretSectionButton.Name = "NoTurretControl"
  noTurretSectionButton.Size = UDim2.fromOffset(102, 38)
  noTurretSectionButton.Position = UDim2.new(1, -113, 0.5, -19)
  noTurretSectionButton.BackgroundColor3 = Color3.fromRGB(13, 48, 76)
  noTurretSectionButton.BorderSizePixel = 0
  noTurretSectionButton.AutoButtonColor = false
  noTurretSectionButton.Text = "ACTIVAR"
  noTurretSectionButton.TextColor3 = Color3.fromRGB(239, 249, 255)
  noTurretSectionButton.Font = Enum.Font.GothamBlack
  noTurretSectionButton.TextSize = 9
  Instance.new("UICorner", noTurretSectionButton).CornerRadius = UDim.new(0, 9)
  local actionStroke = Instance.new("UIStroke", noTurretSectionButton)
  actionStroke.Thickness = 1.1
  actionStroke.Transparency = 0.15
  actionStroke.Color = Color3.fromRGB(0, 180, 255)

  updateNoTurretSectionCard = function(enabled)
   enabled = enabled == true
   if noTurretSectionStatus and noTurretSectionStatus.Parent then
    noTurretSectionStatus.Text = enabled and "ESTADO: ACTIVADO" or "ESTADO: DESACTIVADO"
    noTurretSectionStatus.TextColor3 = enabled and Color3.fromRGB(255, 108, 116) or Color3.fromRGB(145, 160, 180)
   end
   if noTurretSectionButton and noTurretSectionButton.Parent then
    noTurretSectionButton.Text = enabled and "DESACTIVAR" or "ACTIVAR"
    noTurretSectionButton.BackgroundColor3 = enabled and Color3.fromRGB(115, 27, 42) or Color3.fromRGB(13, 48, 76)
   end
  end
  noTurretSectionButton.Activated:Connect(function()
   local toggleFunction = __TOKITO_ENV.__TokitoToggleNoTurret
   if type(toggleFunction) == "function" then
    pcall(toggleFunction)
   end
  end)
  updateNoTurretSectionCard(false)
 end
end

-- Mostrar esta explicación solo una vez, durante cuatro segundos.
do
 local tab = buttons.Toggles
 if tab then
  tab.MouseButton1Click:Connect(function()
   if Config.TogglesIntroShown == true then return end
   Config.TogglesIntroShown = true
   saveConfig()

   local notice = Instance.new("Frame", gui)
   notice.Name = "TogglesFirstVisitNotice"
   notice.AnchorPoint = Vector2.new(0.5, 0)
   notice.Position = UDim2.new(0.5, 0, 0, 16)
   notice.Size = UDim2.fromOffset(306, 82)
   notice.BackgroundColor3 = Color3.fromRGB(5, 18, 34)
   notice.BackgroundTransparency = 0.04
   notice.BorderSizePixel = 0
   notice.ZIndex = 2000
   Instance.new("UICorner", notice).CornerRadius = UDim.new(0, 14)
   local noticeStroke = Instance.new("UIStroke", notice)
   noticeStroke.Thickness = 1.7
   noticeStroke.Color = Color3.fromRGB(0, 185, 255)
   noticeStroke.Transparency = 0.05
   local noticeGrad = Instance.new("UIGradient", notice)
   noticeGrad.Rotation = 0
   noticeGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(11, 48, 79)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 15, 30))
   })
   local noticeTitle = Instance.new("TextLabel", notice)
   noticeTitle.BackgroundTransparency = 1
   noticeTitle.Position = UDim2.new(0, 14, 0, 10)
   noticeTitle.Size = UDim2.new(1, -25, 0, 20)
   noticeTitle.Text = "SECCIÓN TOGGLES"
   noticeTitle.TextColor3 = Color3.fromRGB(242, 250, 255)
   noticeTitle.Font = Enum.Font.GothamBlack
   noticeTitle.TextSize = 12
   noticeTitle.TextXAlignment = Enum.TextXAlignment.Left
   noticeTitle.ZIndex = 2001
   local noticeBody = Instance.new("TextLabel", notice)
   noticeBody.BackgroundTransparency = 1
   noticeBody.Position = UDim2.new(0, 14, 0, 33)
   noticeBody.Size = UDim2.new(1, -26, 0, 36)
   noticeBody.Text = "Aquí están los botones flotantes de algunas opciones. Puedes activarlos, moverlos y personalizarlos."
   noticeBody.TextColor3 = Color3.fromRGB(165, 205, 232)
   noticeBody.Font = Enum.Font.GothamMedium
   noticeBody.TextSize = 9
   noticeBody.TextWrapped = true
   noticeBody.TextXAlignment = Enum.TextXAlignment.Left
   noticeBody.ZIndex = 2001
   notice.Position = UDim2.new(0.5, 0, 0, 6)
   notice.BackgroundTransparency = 0.2
   TweenService:Create(notice, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
    Position = UDim2.new(0.5, 0, 0, 16), BackgroundTransparency = 0.04
   }):Play()
   task.delay(3.65, function()
    if not notice or not notice.Parent then return end
    local fade = TweenService:Create(notice, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
     BackgroundTransparency = 1
    })
    pcall(function()
     TweenService:Create(noticeStroke, TweenInfo.new(0.3), {Transparency = 1}):Play()
    end)
    fade.Completed:Connect(function()
     if notice and notice.Parent then notice:Destroy() end
    end)
    fade:Play()
   end)
  end)
 end
end

-- ============================================================
-- PERSONALIZACION / LANDING CARD
-- ============================================================
local openDefenderCustomizer
local openNoTurretCustomizer

do
 local page=sections.PERSONALIZACION
 if page then
  local card=Instance.new("TextButton",page)
  card.Name="DefenderCustomizationCard"
  card.Size=UDim2.new(1,0,0,58)
  card.BackgroundColor3=Color3.fromRGB(10,31,58)
  card.BorderSizePixel=0
  card.AutoButtonColor=false
  card.Text=""
  Instance.new("UICorner",card).CornerRadius=UDim.new(0,11)

  local stroke=Instance.new("UIStroke",card)
  stroke.Name="PersonalizationBlueStroke"
  stroke.Thickness=1.5
  stroke.Transparency=.18
  stroke.Color=Color3.fromRGB(35,150,255)

  local grad=Instance.new("UIGradient",card)
  grad.Rotation=0
  grad.Color=ColorSequence.new({
   ColorSequenceKeypoint.new(0,Color3.fromRGB(10,38,73)),
   ColorSequenceKeypoint.new(.5,Color3.fromRGB(8,28,54)),
   ColorSequenceKeypoint.new(1,Color3.fromRGB(7,22,42))
  })

  local accent=Instance.new("Frame",card)
  accent.Size=UDim2.new(0,3,1,-14)
  accent.Position=UDim2.new(0,5,0,7)
  accent.BackgroundColor3=Color3.fromRGB(0,155,255)
  accent.BorderSizePixel=0
  Instance.new("UICorner",accent).CornerRadius=UDim.new(1,0)

  local title=Instance.new("TextLabel",card)
  title.BackgroundTransparency=1
  title.Size=UDim2.new(1,-82,0,20)
  title.Position=UDim2.new(0,16,0,7)
  title.Text="DEFENDER"
  title.TextColor3=Color3.fromRGB(242,248,255)
  title.Font=Enum.Font.GothamBold
  title.TextSize=12
  title.TextXAlignment=Enum.TextXAlignment.Left

  local subtitle=Instance.new("TextLabel",card)
  subtitle.BackgroundTransparency=1
  subtitle.Size=UDim2.new(1,-82,0,18)
  subtitle.Position=UDim2.new(0,16,0,29)
  subtitle.Text="Items • estilo del botón • tamaño"
  subtitle.TextColor3=Color3.fromRGB(135,190,235)
  subtitle.Font=Enum.Font.Gotham
  subtitle.TextSize=7
  subtitle.TextXAlignment=Enum.TextXAlignment.Left

  local arrow=Instance.new("TextLabel",card)
  arrow.BackgroundTransparency=1
  arrow.Size=UDim2.new(0,34,0,34)
  arrow.Position=UDim2.new(1,-41,0.5,-17)
  arrow.Text=">"
  arrow.TextColor3=Color3.fromRGB(85,190,255)
  arrow.Font=Enum.Font.GothamBold
  arrow.TextSize=19

  card.MouseEnter:Connect(function()
   TweenService:Create(card,TweenInfo.new(.14,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{BackgroundColor3=Color3.fromRGB(12,43,79)}):Play()
   TweenService:Create(stroke,TweenInfo.new(.14,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Transparency=.02,Thickness=2}):Play()
  end)
  card.MouseLeave:Connect(function()
   TweenService:Create(card,TweenInfo.new(.16,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{BackgroundColor3=Color3.fromRGB(10,31,58)}):Play()
   TweenService:Create(stroke,TweenInfo.new(.16,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Transparency=.18,Thickness=1.5}):Play()
  end)
  card.Activated:Connect(function()
   local opener = __TOKITO_ENV.__TokitoOpenDefenderCustomizer
   if type(opener) == "function" then
    pcall(opener)
   end
  end)

  local turretCard = Instance.new("TextButton", page)
  turretCard.Name = "NoTurretCustomizationCard"
  turretCard.Size = UDim2.new(1, 0, 0, 58)
  turretCard.BackgroundColor3 = Color3.fromRGB(28, 20, 39)
  turretCard.BorderSizePixel = 0
  turretCard.AutoButtonColor = false
  turretCard.Text = ""
  Instance.new("UICorner", turretCard).CornerRadius = UDim.new(0, 11)
  local turretStroke = Instance.new("UIStroke", turretCard)
  turretStroke.Thickness = 1.5
  turretStroke.Transparency = 0.18
  turretStroke.Color = Color3.fromRGB(255, 72, 93)
  local turretGrad = Instance.new("UIGradient", turretCard)
  turretGrad.Rotation = 0
  turretGrad.Color = ColorSequence.new({
   ColorSequenceKeypoint.new(0, Color3.fromRGB(55, 21, 39)),
   ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 14, 29))
  })
  local turretAccent = Instance.new("Frame", turretCard)
  turretAccent.Size = UDim2.new(0, 3, 1, -14)
  turretAccent.Position = UDim2.new(0, 5, 0, 7)
  turretAccent.BackgroundColor3 = Color3.fromRGB(255, 61, 85)
  turretAccent.BorderSizePixel = 0
  Instance.new("UICorner", turretAccent).CornerRadius = UDim.new(1, 0)
  local turretTitle = Instance.new("TextLabel", turretCard)
  turretTitle.BackgroundTransparency = 1
  turretTitle.Size = UDim2.new(1, -82, 0, 20)
  turretTitle.Position = UDim2.new(0, 16, 0, 7)
  turretTitle.Text = "NO TORRETA"
  turretTitle.TextColor3 = Color3.fromRGB(255, 245, 248)
  turretTitle.Font = Enum.Font.GothamBold
  turretTitle.TextSize = 12
  turretTitle.TextXAlignment = Enum.TextXAlignment.Left
  local turretSubtitle = Instance.new("TextLabel", turretCard)
  turretSubtitle.BackgroundTransparency = 1
  turretSubtitle.Size = UDim2.new(1, -82, 0, 18)
  turretSubtitle.Position = UDim2.new(0, 16, 0, 29)
  turretSubtitle.Text = "Forma • colores • tamaño • posición"
  turretSubtitle.TextColor3 = Color3.fromRGB(224, 158, 175)
  turretSubtitle.Font = Enum.Font.Gotham
  turretSubtitle.TextSize = 8
  turretSubtitle.TextXAlignment = Enum.TextXAlignment.Left
  local turretArrow = Instance.new("TextLabel", turretCard)
  turretArrow.BackgroundTransparency = 1
  turretArrow.Size = UDim2.fromOffset(34, 34)
  turretArrow.Position = UDim2.new(1, -41, 0.5, -17)
  turretArrow.Text = ">"
  turretArrow.TextColor3 = Color3.fromRGB(255, 105, 126)
  turretArrow.Font = Enum.Font.GothamBold
  turretArrow.TextSize = 19
  turretCard.MouseEnter:Connect(function()
   TweenService:Create(turretCard, TweenInfo.new(0.14, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(54, 22, 40)}):Play()
   TweenService:Create(turretStroke, TweenInfo.new(0.14, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Transparency = 0.02, Thickness = 2}):Play()
  end)
  turretCard.MouseLeave:Connect(function()
   TweenService:Create(turretCard, TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {BackgroundColor3 = Color3.fromRGB(28, 20, 39)}):Play()
   TweenService:Create(turretStroke, TweenInfo.new(0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Transparency = 0.18, Thickness = 1.5}):Play()
  end)
  turretCard.Activated:Connect(function()
   local opener = __TOKITO_ENV.__TokitoOpenNoTurretCustomizer
   if type(opener) == "function" then pcall(opener) end
  end)
 end
end

local sectionRgbConnection=RunService.RenderStepped:Connect(function()
 local pulse=(math.sin(tick()*2.2)+1)/2
 local darkA=Color3.fromRGB(0,82,185)
 local darkB=Color3.fromRGB(0,155,235)
 local darkC=Color3.fromRGB(75,220,255)
 local borderColor=darkA:Lerp(darkC,pulse)
 local accentColor=darkB:Lerp(darkC,pulse*.82)

 for _,n in ipairs(order) do
  local b=buttons[n]
  if b then
   local active=(n==current)

   local bs=b:FindFirstChild("RGBStroke")
   b.TextColor3=active and Color3.fromRGB(255,255,255) or Color3.fromRGB(220,242,255)
   b.TextStrokeColor3=Color3.fromRGB(0,24,70)
   b.TextStrokeTransparency=active and .10 or .24

   if bs then
    bs.Color=active and accentColor or borderColor
    bs.Transparency=active and .025 or .20
    bs.Thickness=active and 2 or 1.45
   end

   local ac=b:FindFirstChild("RGBAccent")
   if ac then
    ac.BackgroundColor3=active and darkC or darkB
    ac.BackgroundTransparency=active and .01 or .20

    local glow=ac:FindFirstChild("RGBGlow")
    if glow then
     glow.Color=active and accentColor or borderColor
     glow.Transparency=active and .08 or .36
    end
   end
  end
 end
end)

sections[current].Visible=true
buttons[current].BackgroundColor3=Color3.fromRGB(0,72,132)
buttons[current].TextColor3=Color3.fromRGB(255,255,255)
buttons[current].TextStrokeColor3=Color3.fromRGB(0,24,70)
buttons[current].TextStrokeTransparency=.10
local initialTabGradient=buttons[current]:FindFirstChildOfClass("UIGradient")
if initialTabGradient then
 initialTabGradient.Color=ColorSequence.new({
  ColorSequenceKeypoint.new(0,Color3.fromRGB(0,100,185)),
  ColorSequenceKeypoint.new(.5,Color3.fromRGB(0,62,125)),
  ColorSequenceKeypoint.new(1,Color3.fromRGB(0,38,88))
 })
end

local currentStroke=buttons[current]:FindFirstChild("RGBStroke")
if currentStroke then
 currentStroke.Transparency=.025
 currentStroke.Thickness=2
end

local currentAccent=buttons[current]:FindFirstChild("RGBAccent")
if currentAccent then
 currentAccent.BackgroundTransparency=.01
 local currentGlow=currentAccent:FindFirstChild("RGBGlow")
 if currentGlow then
  currentGlow.Transparency=.08
 end
end

-- ============================================================
-- BUSCADOR GLOBAL DE OPCIONES
-- Busca por coincidencia parcial y permite cambiar toggles desde los resultados sin navegar.
-- ============================================================
local searchEntries = {}
local registeredSearchRows = {}
local searchEntryByRow = {}
local searchItemSequence = 0
local searchInput
local searchResults
local searchResultList
local searchCountLabel
local searchEmptyLabel
local refreshSearchResults

local function normalizeSearchText(value)
 local textValue=string.lower(tostring(value or ""))
 textValue=textValue:gsub("á","a"):gsub("à","a"):gsub("ä","a"):gsub("â","a")
 textValue=textValue:gsub("é","e"):gsub("è","e"):gsub("ë","e"):gsub("ê","e")
 textValue=textValue:gsub("í","i"):gsub("ì","i"):gsub("ï","i"):gsub("î","i")
 textValue=textValue:gsub("ó","o"):gsub("ò","o"):gsub("ö","o"):gsub("ô","o")
 textValue=textValue:gsub("ú","u"):gsub("ù","u"):gsub("ü","u"):gsub("û","u")
 textValue=textValue:gsub("ñ","n")
 return textValue
end

local function compactSearchText(value)
 return normalizeSearchText(value):gsub("%s+",""):gsub("[^%w]","")
end

local function trimSearchText(value)
 return tostring(value or ""):match("^%s*(.-)%s*$") or ""
end

local function getSearchEntryName(entry)
 if entry.Label and entry.Label.Parent and trimSearchText(entry.Label.Text)~="" then
  return trimSearchText(entry.Label.Text)
 end
 if entry.Row and entry.Row.Parent and entry.Row:IsA("TextButton") and trimSearchText(entry.Row.Text)~="" then
  return trimSearchText(entry.Row.Text)
 end
 return trimSearchText(entry.Name)
end

local searchBar=Instance.new("Frame",content)
searchBar.Name="GlobalOptionSearch"
searchBar.Size=UDim2.new(1,-12,0,27)
searchBar.Position=UDim2.new(0,6,0,6)
searchBar.BackgroundColor3=Color3.fromRGB(8,24,43)
searchBar.BorderSizePixel=0
searchBar.ZIndex=60
Instance.new("UICorner",searchBar).CornerRadius=UDim.new(0,8)
local searchBarStroke=Instance.new("UIStroke",searchBar)
searchBarStroke.Thickness=1.25
searchBarStroke.Transparency=.18
searchBarStroke.Color=Color3.fromRGB(0,155,240)
local searchBarGradient=Instance.new("UIGradient",searchBar)
searchBarGradient.Color=ColorSequence.new({
 ColorSequenceKeypoint.new(0,Color3.fromRGB(14,35,59)),
 ColorSequenceKeypoint.new(.5,Color3.fromRGB(8,25,45)),
 ColorSequenceKeypoint.new(1,Color3.fromRGB(13,31,53))
})

searchInput=Instance.new("TextBox",searchBar)
searchInput.Name="SearchInput"
searchInput.Position=UDim2.new(0,12,0,0)
searchInput.Size=UDim2.new(1,-43,1,0)
searchInput.BackgroundTransparency=1
searchInput.BorderSizePixel=0
searchInput.ClearTextOnFocus=false
searchInput.Text=""
searchInput.PlaceholderText="Buscar opciones... (ej. au)"
searchInput.PlaceholderColor3=Color3.fromRGB(111,151,184)
searchInput.TextColor3=Color3.fromRGB(242,250,255)
searchInput.Font=Enum.Font.GothamMedium
searchInput.TextSize=10
searchInput.TextXAlignment=Enum.TextXAlignment.Left
searchInput.ZIndex=61

local searchClear=Instance.new("TextButton",searchBar)
searchClear.Name="ClearSearch"
searchClear.Size=UDim2.new(0,22,0,21)
searchClear.Position=UDim2.new(1,-26,0,3)
searchClear.BackgroundTransparency=1
searchClear.BorderSizePixel=0
searchClear.AutoButtonColor=false
searchClear.Text="×"
searchClear.TextColor3=Color3.fromRGB(105,190,230)
searchClear.Font=Enum.Font.GothamMedium
searchClear.TextSize=17
searchClear.ZIndex=62
searchClear.Visible=false

searchResults=Instance.new("Frame",content)
searchResults.Name="GlobalSearchResults"
searchResults.Position=UDim2.new(0,6,0,36)
searchResults.Size=UDim2.new(1,-12,1,-42)
searchResults.BackgroundColor3=Color3.fromRGB(7,15,28)
searchResults.BackgroundTransparency=.025
searchResults.BorderSizePixel=0
searchResults.Visible=false
searchResults.ZIndex=45
searchResults.ClipsDescendants=true
Instance.new("UICorner",searchResults).CornerRadius=UDim.new(0,9)
local searchResultsStroke=Instance.new("UIStroke",searchResults)
searchResultsStroke.Thickness=1.1
searchResultsStroke.Transparency=.25
searchResultsStroke.Color=Color3.fromRGB(0,125,205)

searchCountLabel=Instance.new("TextLabel",searchResults)
searchCountLabel.Name="SearchResultCount"
searchCountLabel.Position=UDim2.new(0,8,0,3)
searchCountLabel.Size=UDim2.new(1,-16,0,14)
searchCountLabel.BackgroundTransparency=1
searchCountLabel.Text="ESCRIBE PARA BUSCAR"
searchCountLabel.TextColor3=Color3.fromRGB(82,190,245)
searchCountLabel.Font=Enum.Font.GothamBold
searchCountLabel.TextSize=8
searchCountLabel.TextXAlignment=Enum.TextXAlignment.Left
searchCountLabel.ZIndex=46

searchResultList=Instance.new("ScrollingFrame",searchResults)
searchResultList.Name="SearchResultList"
searchResultList.Position=UDim2.new(0,4,0,19)
searchResultList.Size=UDim2.new(1,-8,1,-23)
searchResultList.BackgroundTransparency=1
searchResultList.BorderSizePixel=0
searchResultList.ScrollBarThickness=2
searchResultList.ScrollBarImageColor3=Color3.fromRGB(0,170,255)
searchResultList.ScrollBarImageTransparency=.15
searchResultList.AutomaticCanvasSize=Enum.AutomaticSize.Y
searchResultList.CanvasSize=UDim2.new()
searchResultList.ScrollingDirection=Enum.ScrollingDirection.Y
searchResultList.ZIndex=46
local searchResultLayout=Instance.new("UIListLayout",searchResultList)
searchResultLayout.Padding=UDim.new(0,4)
searchResultLayout.SortOrder=Enum.SortOrder.LayoutOrder
local searchResultPadding=Instance.new("UIPadding",searchResultList)
searchResultPadding.PaddingTop=UDim.new(0,2)
searchResultPadding.PaddingBottom=UDim.new(0,4)
searchResultPadding.PaddingLeft=UDim.new(0,2)
searchResultPadding.PaddingRight=UDim.new(0,3)

searchEmptyLabel=Instance.new("TextLabel",searchResultList)
searchEmptyLabel.Name="SearchEmptyState"
searchEmptyLabel.Size=UDim2.new(1,-4,0,52)
searchEmptyLabel.BackgroundTransparency=1
searchEmptyLabel.Text="NO SE ENCONTRARON OPCIONES"
searchEmptyLabel.TextColor3=Color3.fromRGB(124,150,179)
searchEmptyLabel.Font=Enum.Font.GothamBold
searchEmptyLabel.TextSize=9
searchEmptyLabel.TextWrapped=true
searchEmptyLabel.Visible=false
searchEmptyLabel.LayoutOrder=0
searchEmptyLabel.ZIndex=47

local function addSearchResult(entry, layoutOrder)
 local resultButton=Instance.new("TextButton")
 resultButton.Name="SearchResult"
 resultButton.Size=UDim2.new(1,-4,0,36)
 resultButton.BackgroundColor3=Color3.fromRGB(13,31,51)
 resultButton.BorderSizePixel=0
 resultButton.AutoButtonColor=false
 resultButton.Text=""
 resultButton.LayoutOrder=layoutOrder
 resultButton.ZIndex=47
 resultButton.Parent=searchResultList
 Instance.new("UICorner",resultButton).CornerRadius=UDim.new(0,7)
 local resultStroke=Instance.new("UIStroke",resultButton)
 resultStroke.Thickness=1
 resultStroke.Transparency=.48
 resultStroke.Color=Color3.fromRGB(25,102,156)

 local resultTitle=Instance.new("TextLabel",resultButton)
 resultTitle.Name="OptionName"
 resultTitle.Position=UDim2.new(0,8,0,2)
 resultTitle.Size=UDim2.new(1,-58,0,16)
 resultTitle.BackgroundTransparency=1
 resultTitle.Text=getSearchEntryName(entry)
 resultTitle.TextColor3=Color3.fromRGB(239,248,255)
 resultTitle.Font=Enum.Font.GothamBold
 resultTitle.TextSize=10
 resultTitle.TextXAlignment=Enum.TextXAlignment.Left
 resultTitle.TextTruncate=Enum.TextTruncate.AtEnd
 resultTitle.ZIndex=48

 local resultSection=Instance.new("TextLabel",resultButton)
 resultSection.Name="OptionSection"
 resultSection.Position=UDim2.new(0,8,0,18)
 resultSection.Size=UDim2.new(1,-54,0,12)
 resultSection.BackgroundTransparency=1
 resultSection.Text=string.upper(tostring(entry.Section or "GENERAL"))
 resultSection.TextColor3=Color3.fromRGB(91,174,222)
 resultSection.Font=Enum.Font.GothamMedium
 resultSection.TextSize=8
 resultSection.TextXAlignment=Enum.TextXAlignment.Left
 resultSection.TextTruncate=Enum.TextTruncate.AtEnd
 resultSection.ZIndex=48

 local isToggle=entry.Kind=="TOGGLE" and type(entry.Toggle)=="function"
 if isToggle then
  local enabled=false
  if type(entry.GetState)=="function" then
   local ok,value=pcall(entry.GetState)
   enabled=ok and value==true
  else
   enabled=Config[entry.ConfigKey or entry.Name]==true
  end

  local switch=Instance.new("Frame",resultButton)
  switch.Name="SearchSwitch"
  switch.Size=UDim2.new(0,31,0,16)
  switch.Position=UDim2.new(1,-39,0.5,-8)
  switch.BackgroundColor3=enabled and Color3.fromRGB(0,150,220) or Color3.fromRGB(43,56,73)
  switch.BorderSizePixel=0
  switch.ZIndex=48
  Instance.new("UICorner",switch).CornerRadius=UDim.new(1,0)
  local switchStroke=Instance.new("UIStroke",switch)
  switchStroke.Thickness=1
  switchStroke.Transparency=enabled and .12 or .38
  switchStroke.Color=enabled and Color3.fromRGB(75,220,255) or Color3.fromRGB(91,116,143)

  local switchDot=Instance.new("Frame",switch)
  switchDot.Name="Knob"
  switchDot.Size=UDim2.new(0,10,0,10)
  switchDot.Position=enabled and UDim2.new(1,-13,0.5,-5) or UDim2.new(0,3,0.5,-5)
  switchDot.BackgroundColor3=Color3.fromRGB(239,250,255)
  switchDot.BorderSizePixel=0
  switchDot.ZIndex=49
  Instance.new("UICorner",switchDot).CornerRadius=UDim.new(1,0)
 else
  local actionTag=Instance.new("TextLabel",resultButton)
  actionTag.Name="SearchActionType"
  actionTag.Size=UDim2.new(0,43,0,15)
  actionTag.Position=UDim2.new(1,-49,0,10)
  actionTag.BackgroundColor3=Color3.fromRGB(19,48,72)
  actionTag.BorderSizePixel=0
  actionTag.Font=Enum.Font.GothamBold
  actionTag.TextSize=7
  actionTag.Text=entry.Kind=="ACTION" and "EJECUTAR" or "CONTROL"
  actionTag.TextColor3=Color3.fromRGB(120,203,242)
  actionTag.ZIndex=48
  Instance.new("UICorner",actionTag).CornerRadius=UDim.new(0,5)
 end

 resultButton.MouseEnter:Connect(function()
  if resultButton.Parent then
   TweenService:Create(resultButton,TweenInfo.new(.12,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{
    BackgroundColor3=Color3.fromRGB(15,52,79)
   }):Play()
   TweenService:Create(resultStroke,TweenInfo.new(.12,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{
    Transparency=.12,
    Color=Color3.fromRGB(0,180,255)
   }):Play()
  end
 end)
 resultButton.MouseLeave:Connect(function()
  if resultButton.Parent then
   TweenService:Create(resultButton,TweenInfo.new(.14,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{
    BackgroundColor3=Color3.fromRGB(13,31,51)
   }):Play()
   TweenService:Create(resultStroke,TweenInfo.new(.14,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{
    Transparency=.48,
    Color=Color3.fromRGB(25,102,156)
   }):Play()
  end
 end)

 resultButton.Activated:Connect(function()
  if not entry.Row or not entry.Row.Parent then return end

  if entry.Kind=="TOGGLE" and type(entry.Toggle)=="function" then
   entry.Toggle()
  elseif entry.Kind=="ACTION" and type(entry.Action)=="function" then
   pcall(entry.Action)
  elseif entry.Kind=="CONTROL" then
   if entry.Row:IsA("GuiButton") then
    pcall(function() entry.Row:Activate() end)
   else
    local bestControl=nil
    for _,descendant in ipairs(entry.Row:GetDescendants()) do
     if descendant:IsA("GuiButton") and descendant.Visible then
      local controlName=string.lower(tostring(descendant.Name or ""))
      if controlName:find("togglehitbox",1,true) or controlName:find("togglebutton",1,true) or controlName=="toggle" or controlName=="switchbutton" then
       bestControl=descendant
       break
      end
     end
    end
    if bestControl then pcall(function() bestControl:Activate() end) end
   end
  end

  task.defer(function()
   if refreshSearchResults and searchInput and searchInput.Parent and searchInput.Text~="" then
    refreshSearchResults()
   end
  end)
 end)
end

refreshSearchResults=function()
 if Config["Buscador de opciones"]~=true then
  searchBar.Visible=false
  searchResults.Visible=false
  return
 end
 local rawQuery=trimSearchText(searchInput.Text)
 local query=normalizeSearchText(rawQuery)
 local queryCompact=compactSearchText(rawQuery)
 if query=="" or queryCompact=="" then
  searchResults.Visible=false
  return
 end

 local entries={}
 local knownRows={}
 for _,entry in ipairs(searchEntries) do
  if entry.Row and entry.Row.Parent and entry.Page and entry.Page.Parent then
   entries[#entries+1]=entry
   knownRows[entry.Row]=true
  end
 end

 -- También detecta controles construidos manualmente dentro de cada página,
 -- por ejemplo selectores que no usan createToggle/createButton.
 for _,sectionName in ipairs(order) do
  local page=sections[sectionName]
  if page then
   for _,object in ipairs(page:GetChildren()) do
    if object:IsA("GuiObject") and not knownRows[object] and (object:IsA("Frame") or object:IsA("TextButton") or object:IsA("TextBox")) then
     local displayName=""
     local displayLabel=nil
     if (object:IsA("TextButton") or object:IsA("TextBox")) and trimSearchText(object.Text)~="" then
      displayName=trimSearchText(object.Text)
     else
      local bestY=math.huge
      for _,descendant in ipairs(object:GetDescendants()) do
       if descendant:IsA("TextLabel") and trimSearchText(descendant.Text)~="" and descendant.TextSize>=8 then
        local labelY=descendant.AbsolutePosition.Y
        if labelY<bestY then
         bestY=labelY
         displayLabel=descendant
         displayName=trimSearchText(descendant.Text)
        end
       end
      end
     end
     if displayName~="" then
      local alias=object.Name
      if alias=="Frame" or alias=="TextButton" or alias=="TextBox" then alias="" end
      entries[#entries+1]={
       Name=displayName,
       Alias=alias,
       Section=sectionName,
       Page=page,
       Row=object,
       Label=displayLabel,
       Kind="CONTROL",
       Order=100000+#entries
      }
      knownRows[object]=true
     end
    end
   end
  end
 end

 local matches={}
 for _,entry in ipairs(entries) do
  local optionName=normalizeSearchText(getSearchEntryName(entry))
  local alias=normalizeSearchText(entry.Alias or "")
  local compactName=compactSearchText(optionName)
  local compactAlias=compactSearchText(alias)
  local score=nil

  if string.sub(optionName,1,#query)==query then
   score=1
  elseif alias~="" and string.sub(alias,1,#query)==query then
   score=2
  elseif string.find(optionName,query,1,true) then
   score=3
  elseif alias~="" and string.find(alias,query,1,true) then
   score=4
  elseif queryCompact~="" and string.sub(compactName,1,#queryCompact)==queryCompact then
   score=5
  elseif queryCompact~="" and string.find(compactName,queryCompact,1,true) then
   score=6
  elseif queryCompact~="" and compactAlias~="" and string.find(compactAlias,queryCompact,1,true) then
   score=7
  end

  if score then
   entry.SearchScore=score
   matches[#matches+1]=entry
  end
 end

 table.sort(matches,function(a,b)
  if a.SearchScore~=b.SearchScore then return a.SearchScore<b.SearchScore end
  if (a.Order or 0)~=(b.Order or 0) then return (a.Order or 0)<(b.Order or 0) end
  return getSearchEntryName(a)<getSearchEntryName(b)
 end)

 for _,child in ipairs(searchResultList:GetChildren()) do
  if child:IsA("GuiObject") and child~=searchEmptyLabel then
   child:Destroy()
  end
 end

 local count=#matches
 searchCountLabel.Text=count==1 and "1 COINCIDENCIA" or (tostring(count).." COINCIDENCIAS")
 searchEmptyLabel.Visible=count==0
 searchEmptyLabel.LayoutOrder=1
 searchResultList.CanvasPosition=Vector2.new(0,0)
 searchResults.Visible=true

 for index,entry in ipairs(matches) do
  addSearchResult(entry,index+1)
 end
end

UI.registerSearchItem=function(name,page,row,sectionName,label,kind)
 if not row or registeredSearchRows[row] then return end
 searchItemSequence=searchItemSequence+1
 registeredSearchRows[row]=true
 local entry={
  Name=tostring(name or ""),
  Alias=(row.Name~="TextButton" and row.Name~="Frame") and row.Name or "",
  Section=sectionName or (page and page.Name) or "GENERAL",
  Page=page,
  Row=row,
  Label=label,
  Kind=kind or "CONTROL",
  ConfigKey=tostring(name or ""),
  Order=searchItemSequence
 }
 table.insert(searchEntries,entry)
 searchEntryByRow[row]=entry
 if refreshSearchResults and searchInput and searchInput.Text~="" then
  refreshSearchResults()
 end
end

searchInput:GetPropertyChangedSignal("Text"):Connect(function()
 searchClear.Visible=searchInput.Text~=""
 if refreshSearchResults then refreshSearchResults() end
end)
searchClear.Activated:Connect(function()
 searchInput.Text=""
 pcall(function() searchInput:CaptureFocus() end)
end)
searchInput.Focused:Connect(function()
 TweenService:Create(searchBarStroke,TweenInfo.new(.12,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{
  Transparency=.02,
  Thickness=1.7,
  Color=Color3.fromRGB(55,210,255)
 }):Play()
end)
searchInput.FocusLost:Connect(function()
 TweenService:Create(searchBarStroke,TweenInfo.new(.16,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{
  Transparency=.18,
  Thickness=1.25,
  Color=Color3.fromRGB(0,155,240)
 }):Play()
end)

UI.setSearchEnabled=function(enabled)
 enabled=enabled==true
 searchBar.Visible=enabled
 if not enabled then
  if searchInput.Text~="" then searchInput.Text="" end
  searchResults.Visible=false
 else
  if searchInput.Text~="" then refreshSearchResults() end
 end
end

-- ============================================================
-- TEXTURAS / SKY THEME
-- Solo contiene los temas visuales tomados del script "p".
-- ============================================================
local currentSkyTheme = tostring(Config.SkyTheme or "Off")
local skySelectorLabel = nil
local CANDY_SKY_TAG = "TokiHubSkyTheme"
local candyOriginalLighting = nil
local CANDY_SKY_PRESETS = {
    ["Off"] = { kind = "off" },
    ["Night"] = { clock = 22, brightness = 2, ambient = {110,100,130}, outAmb = {120,110,140}, sky = {stars = 4000, moon = 18, sun = 0, moonTex = true}, atm = {dens = 0.45, color = {120,60,180}, decay = {60,20,100}, glare = 0.5, haze = 1.2} },
    ["Aurora"] = { clock = 14, brightness = 3, ambient = {150,120,150}, outAmb = {160,130,150}, atm = {dens = 0.55, color = {255,80,200}, decay = {255,20,150}, glare = 2.5, haze = 3}, clouds = {cover = 0.7, dens = 0.7, color = {255,240,250}} },
    ["Sunset"] = { clock = 17.2, brightness = 2.5, ambient = {170,120,100}, outAmb = {180,130,110}, sky = {stars = 0, sun = 25, moon = 0}, atm = {dens = 0.5, color = {255,130,60}, decay = {255,80,30}, glare = 2, haze = 2.5}, clouds = {cover = 0.55, dens = 0.55, color = {255,200,140}} },
    ["Galaxy"] = { clock = 0, brightness = 1.5, ambient = {70,60,100}, outAmb = {80,70,110}, sky = {stars = 10000, moon = 30, sun = 0}, atm = {dens = 0.15, color = {40,20,80}, decay = {20,10,50}, glare = 0.3, haze = 0.5} },
    ["Cyber"] = { clock = 21, brightness = 2.2, ambient = {90,130,170}, outAmb = {100,140,180}, sky = {stars = 2000, moon = 12}, atm = {dens = 0.4, color = {0,200,255}, decay = {150,0,255}, glare = 2, haze = 2}, clouds = {cover = 0.4, dens = 0.6, color = {100,200,255}} },
    ["Sakura"] = { clock = 11, brightness = 3.5, ambient = {170,150,160}, outAmb = {180,160,170}, sky = {sun = 8}, atm = {dens = 0.3, color = {255,200,220}, decay = {255,170,200}, glare = 1, haze = 1.5}, clouds = {cover = 0.6, dens = 0.4, color = {255,250,252}} },
    ["Pink Night"] = { clock = 23, brightness = 2.2, ambient = {120,60,110}, outAmb = {140,70,120}, sky = {stars = 5000, moon = 22, sun = 0, moonTex = true}, atm = {dens = 0.5, color = {255,80,180}, decay = {140,30,100}, glare = 0.7, haze = 1.4}, clouds = {cover = 0.3, dens = 0.5, color = {180,90,150}} },
    ["Blood Moon"] = { clock = 22.5, brightness = 1.6, ambient = {130,40,40}, outAmb = {150,50,50}, sky = {stars = 1500, moon = 28, sun = 0, moonTex = true}, atm = {dens = 0.6, color = {220,30,30}, decay = {120,10,10}, glare = 1.4, haze = 2}, clouds = {cover = 0.5, dens = 0.7, color = {120,30,30}} },
    ["Emerald Dawn"] = { clock = 6.5, brightness = 2.8, ambient = {130,170,140}, outAmb = {140,180,150}, sky = {sun = 18, moon = 0, stars = 0}, atm = {dens = 0.4, color = {80,200,140}, decay = {40,150,90}, glare = 1.8, haze = 2.2}, clouds = {cover = 0.5, dens = 0.5, color = {200,255,220}} },
    ["Volcanic"] = { clock = 19, brightness = 2, ambient = {180,80,40}, outAmb = {200,90,50}, sky = {stars = 200, sun = 12, moon = 0}, atm = {dens = 0.75, color = {255,60,0}, decay = {180,20,0}, glare = 3, haze = 3.5}, clouds = {cover = 0.8, dens = 0.9, color = {120,40,20}} },
    ["Arctic"] = { clock = 9, brightness = 3.2, ambient = {200,220,235}, outAmb = {210,230,245}, sky = {sun = 10, stars = 0, moon = 0}, atm = {dens = 0.3, color = {180,220,255}, decay = {140,200,240}, glare = 1.5, haze = 1.8}, clouds = {cover = 0.7, dens = 0.6, color = {250,253,255}} },
    ["Midnight Ocean"] = { clock = 1.5, brightness = 1.7, ambient = {60,90,130}, outAmb = {70,100,140}, sky = {stars = 6000, moon = 24, sun = 0, moonTex = true}, atm = {dens = 0.5, color = {20,60,140}, decay = {10,30,90}, glare = 0.6, haze = 1.5} },
    ["Vaporwave"] = { clock = 19.5, brightness = 2.4, ambient = {180,120,200}, outAmb = {190,130,210}, sky = {stars = 1000, moon = 14}, atm = {dens = 0.45, color = {255,100,220}, decay = {120,60,255}, glare = 2.2, haze = 2.4}, clouds = {cover = 0.5, dens = 0.55, color = {200,150,255}} },
    ["Toxic"] = { clock = 13, brightness = 2.5, ambient = {140,180,80}, outAmb = {150,190,90}, atm = {dens = 0.55, color = {100,220,40}, decay = {60,150,20}, glare = 1.8, haze = 2.6}, clouds = {cover = 0.65, dens = 0.7, color = {180,255,120}} },
    ["Solar Eclipse"] = { clock = 12, brightness = 0.9, ambient = {50,40,60}, outAmb = {60,50,70}, sky = {stars = 3500, sun = 22, moon = 0}, atm = {dens = 0.5, color = {255,140,40}, decay = {30,20,40}, glare = 2.8, haze = 1.8} },
    ["Hellscape"] = { clock = 18, brightness = 1.8, ambient = {200,60,30}, outAmb = {220,70,40}, sky = {stars = 100, sun = 30, moon = 0}, atm = {dens = 0.85, color = {255,30,0}, decay = {120,0,0}, glare = 3.5, haze = 4}, clouds = {cover = 0.95, dens = 0.95, color = {80,20,10}} },
    ["Heaven"] = { clock = 12, brightness = 4, ambient = {240,235,210}, outAmb = {250,245,220}, sky = {sun = 16, moon = 0, stars = 0}, atm = {dens = 0.25, color = {255,250,220}, decay = {255,240,200}, glare = 3, haze = 1.5}, clouds = {cover = 0.85, dens = 0.5, color = {255,255,255}} },
    ["Storm"] = { clock = 15, brightness = 1.4, ambient = {90,90,110}, outAmb = {100,100,120}, sky = {stars = 0, sun = 6, moon = 0}, atm = {dens = 0.65, color = {80,90,120}, decay = {40,50,80}, glare = 0.5, haze = 3}, clouds = {cover = 0.95, dens = 0.95, color = {60,65,80}} },
    ["Sunrise"] = { clock = 6.2, brightness = 2.8, ambient = {220,180,130}, outAmb = {230,190,140}, sky = {sun = 22, stars = 0, moon = 0}, atm = {dens = 0.45, color = {255,180,100}, decay = {255,140,80}, glare = 2.4, haze = 2.2}, clouds = {cover = 0.4, dens = 0.4, color = {255,220,180}} },
    ["Deep Space"] = { clock = 0, brightness = 1, ambient = {30,25,50}, outAmb = {40,35,60}, sky = {stars = 15000, moon = 0, sun = 0}, atm = {dens = 0.08, color = {15,5,40}, decay = {5,0,20}, glare = 0.2, haze = 0.3} },
    ["Lavender Dream"] = { clock = 18.5, brightness = 2.6, ambient = {180,160,220}, outAmb = {190,170,230}, sky = {stars = 800, moon = 16, sun = 0}, atm = {dens = 0.4, color = {200,160,255}, decay = {160,120,220}, glare = 1.4, haze = 1.8}, clouds = {cover = 0.55, dens = 0.5, color = {220,200,255}} },
    ["Inferno"] = { clock = 17.5, brightness = 2.2, ambient = {220,100,40}, outAmb = {235,110,50}, sky = {sun = 26, moon = 0, stars = 0}, atm = {dens = 0.6, color = {255,90,20}, decay = {200,40,0}, glare = 3, haze = 3.2}, clouds = {cover = 0.7, dens = 0.7, color = {200,80,40}} },
    ["Mint Sky"] = { clock = 10, brightness = 3.2, ambient = {180,230,210}, outAmb = {190,240,220}, sky = {sun = 10}, atm = {dens = 0.32, color = {150,255,210}, decay = {100,220,180}, glare = 1.6, haze = 1.6}, clouds = {cover = 0.55, dens = 0.45, color = {240,255,250}} },
}

local CANDY_SKY_ORDER = {
    {"Off","Off"}, {"Night","Night"}, {"Aurora","Aurora"}, {"Sunset","Sunset"},
    {"Galaxy","Galaxy"}, {"Cyber","Cyber"}, {"Sakura","Sakura"},
    {"Pink Night","Pink Night"}, {"Blood Moon","Blood Moon"},
    {"Emerald Dawn","Emerald Dawn"}, {"Volcanic","Volcanic"},
    {"Arctic","Arctic"}, {"Midnight Ocean","Midnight Ocean"},
    {"Vaporwave","Vaporwave"}, {"Toxic","Toxic"},
    {"Solar Eclipse","Solar Eclipse"}, {"Hellscape","Hellscape"},
    {"Heaven","Heaven"}, {"Storm","Storm"}, {"Sunrise","Sunrise"},
    {"Deep Space","Deep Space"}, {"Lavender Dream","Lavender Dream"},
    {"Inferno","Inferno"}, {"Mint Sky","Mint Sky"}
}
local function candySaveOriginalLighting()
    if candyOriginalLighting then return end
    candyOriginalLighting = {
        ClockTime = Lighting.ClockTime,
        OutdoorAmbient = Lighting.OutdoorAmbient,
        Ambient = Lighting.Ambient,
        Brightness = Lighting.Brightness,
        FogStart = Lighting.FogStart,
        FogEnd = Lighting.FogEnd,
        FogColor = Lighting.FogColor,
        ColorShift_Top = Lighting.ColorShift_Top,
        ColorShift_Bottom = Lighting.ColorShift_Bottom,
        GeographicLatitude = Lighting.GeographicLatitude,
        GlobalShadows = Lighting.GlobalShadows,
        LightingChildren = {},
        TerrainChildren = {}
    }
    for _, child in ipairs(Lighting:GetChildren()) do
        if child:IsA("Sky") or child:IsA("Atmosphere") then
            table.insert(candyOriginalLighting.LightingChildren, child:Clone())
        end
    end
    local terrain = workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        for _, child in ipairs(terrain:GetChildren()) do
            if child:IsA("Clouds") then
                table.insert(candyOriginalLighting.TerrainChildren, child:Clone())
            end
        end
    end
end

local function candyClearSky(removeAll)
    for _, child in ipairs(Lighting:GetChildren()) do
        if child:GetAttribute(CANDY_SKY_TAG) or (removeAll and (child:IsA("Sky") or child:IsA("Atmosphere"))) then
            pcall(function() child:Destroy() end)
        end
    end
    local terrain = workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        for _, child in ipairs(terrain:GetChildren()) do
            if child:GetAttribute(CANDY_SKY_TAG) or (removeAll and child:IsA("Clouds")) then
                pcall(function() child:Destroy() end)
            end
        end
    end
end

local function candyInstance(className, parent, props)
    local inst = Instance.new(className)
    inst:SetAttribute(CANDY_SKY_TAG, true)
    for k, v in pairs(props or {}) do pcall(function() inst[k] = v end) end
    inst.Parent = parent
    return inst
end

local function candyColor(rgb)
    return Color3.fromRGB(rgb[1], rgb[2], rgb[3])
end

local function CandyApplyCustomSky(mode)
    candySaveOriginalLighting()
    candyClearSky(true)
    local terrain = workspace:FindFirstChildOfClass("Terrain")
    local preset = CANDY_SKY_PRESETS[mode]
    if not preset or preset.kind == "off" then
        if candyOriginalLighting then
            for k, v in pairs(candyOriginalLighting) do
                if k ~= "LightingChildren" and k ~= "TerrainChildren" then
                    pcall(function() Lighting[k] = v end)
                end
            end
            for _, child in ipairs(candyOriginalLighting.LightingChildren or {}) do
                child:Clone().Parent = Lighting
            end
            local offTerrain = workspace:FindFirstChildOfClass("Terrain")
            if offTerrain then
                for _, child in ipairs(candyOriginalLighting.TerrainChildren or {}) do
                    child:Clone().Parent = offTerrain
                end
            end
        end
        currentSkyTheme = "Off"
        return
    end

    Lighting.FogStart = 0
    Lighting.FogEnd = 100000
    Lighting.FogColor = Color3.fromRGB(200,200,200)
    Lighting.ColorShift_Top = Color3.fromRGB(0,0,0)
    Lighting.ColorShift_Bottom = Color3.fromRGB(0,0,0)
    Lighting.GlobalShadows = true
    Lighting.ClockTime = preset.clock or 14
    Lighting.Brightness = preset.brightness or 2
    if preset.outAmb then Lighting.OutdoorAmbient = candyColor(preset.outAmb) end
    if preset.ambient then Lighting.Ambient = candyColor(preset.ambient) end

    if preset.sky then
        local skyProps = {}
        if preset.sky.stars then skyProps.StarCount = preset.sky.stars end
        if preset.sky.moon then skyProps.MoonAngularSize = preset.sky.moon end
        if preset.sky.sun then skyProps.SunAngularSize = preset.sky.sun end
        if preset.sky.moonTex then skyProps.MoonTextureId = "rbxasset://sky/moon.jpg" end
        candyInstance("Sky", Lighting, skyProps)
    end

    if preset.atm then
        candyInstance("Atmosphere", Lighting, {
            Density = preset.atm.dens or 0.3,
            Color = candyColor(preset.atm.color),
            Decay = candyColor(preset.atm.decay),
            Glare = preset.atm.glare or 1,
            Haze = preset.atm.haze or 1
        })
    end

    if preset.clouds and terrain then
        candyInstance("Clouds", terrain, {
            Cover = preset.clouds.cover or 0.5,
            Density = preset.clouds.dens or 0.5,
            Color = candyColor(preset.clouds.color)
        })
    end

    currentSkyTheme = mode
end



local function setSkyTheme(theme)
    currentSkyTheme = theme
    CandyApplyCustomSky(theme)
    if skySelectorLabel then
        skySelectorLabel.Text = theme
    end
    Config.SkyTheme = theme
    saveConfig()
end

local candySkyGuardConnection = Lighting.DescendantAdded:Connect(function(obj)
    if currentSkyTheme == "Off" then return end
    if obj:GetAttribute(CANDY_SKY_TAG) then return end
    task.defer(function()
        if currentSkyTheme == "Off" or not Lighting.Parent then return end
        local preset = CANDY_SKY_PRESETS[currentSkyTheme]
        if not preset then return end
        local needSky = preset.sky ~= nil
        local hasTaggedSky, hasTaggedAtmosphere = false, false
        for _, child in ipairs(Lighting:GetChildren()) do
            if child:IsA("Sky") and child:GetAttribute(CANDY_SKY_TAG) then hasTaggedSky = true end
            if child:IsA("Atmosphere") and child:GetAttribute(CANDY_SKY_TAG) then hasTaggedAtmosphere = true end
        end
        if (needSky and not hasTaggedSky) or (preset.atm and not hasTaggedAtmosphere) then
            CandyApplyCustomSky(currentSkyTheme)
        end
    end)
end)

local texturePage = sections.TEXTURAS
if texturePage then
    local row = Instance.new("Frame", texturePage)
    row.Name = "SkyThemeSelector"
    row.Size = UDim2.new(1,0,0,38)
    row.BackgroundColor3 = Color3.fromRGB(17,27,46)
    row.BorderSizePixel = 0
    Instance.new("UICorner", row).CornerRadius = UDim.new(0,9)

    local rowStroke = Instance.new("UIStroke", row)
    rowStroke.Thickness = 1
    rowStroke.Transparency = .68
    rowStroke.Color = Color3.fromRGB(53,117,184)

    local label = Instance.new("TextLabel", row)
    label.Size = UDim2.new(1,-175,1,0)
    label.Position = UDim2.new(0,10,0,0)
    label.BackgroundTransparency = 1
    label.Text = "Sky Theme"
    label.TextColor3 = Color3.fromRGB(245,248,255)
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 10
    label.TextXAlignment = Enum.TextXAlignment.Left

    local container = Instance.new("Frame", row)
    container.Size = UDim2.new(0,160,1,0)
    container.Position = UDim2.new(1,-168,0,0)
    container.BackgroundTransparency = 1

    local leftBtn = Instance.new("TextButton", container)
    leftBtn.Size = UDim2.new(0,32,0,26)
    leftBtn.Position = UDim2.new(0,0,.5,-13)
    leftBtn.BackgroundColor3 = Color3.fromRGB(10,42,80)
    leftBtn.BorderSizePixel = 0
    leftBtn.Text = "<"
    leftBtn.TextColor3 = Color3.fromRGB(235,248,255)
    leftBtn.Font = Enum.Font.GothamBlack
    leftBtn.TextSize = 13
    leftBtn.AutoButtonColor = false
    Instance.new("UICorner", leftBtn).CornerRadius = UDim.new(0,6)
    local leftStroke = Instance.new("UIStroke", leftBtn)
    leftStroke.Thickness = 1
    leftStroke.Transparency = .45
    leftStroke.Color = Color3.fromRGB(60,160,235)

    skySelectorLabel = Instance.new("TextLabel", container)
    skySelectorLabel.Size = UDim2.new(0,80,0,26)
    skySelectorLabel.Position = UDim2.new(.5,-40,.5,-13)
    skySelectorLabel.BackgroundTransparency = 1
    skySelectorLabel.Text = CANDY_SKY_PRESETS[currentSkyTheme] and currentSkyTheme or "Off"
    skySelectorLabel.TextColor3 = Color3.fromRGB(245,248,255)
    skySelectorLabel.Font = Enum.Font.GothamBlack
    skySelectorLabel.TextSize = 11
    skySelectorLabel.TextXAlignment = Enum.TextXAlignment.Center

    local rightBtn = Instance.new("TextButton", container)
    rightBtn.Size = UDim2.new(0,32,0,26)
    rightBtn.Position = UDim2.new(1,-32,.5,-13)
    rightBtn.BackgroundColor3 = Color3.fromRGB(10,42,80)
    rightBtn.BorderSizePixel = 0
    rightBtn.Text = ">"
    rightBtn.TextColor3 = Color3.fromRGB(235,248,255)
    rightBtn.Font = Enum.Font.GothamBlack
    rightBtn.TextSize = 13
    rightBtn.AutoButtonColor = false
    Instance.new("UICorner", rightBtn).CornerRadius = UDim.new(0,6)
    local rightStroke = Instance.new("UIStroke", rightBtn)
    rightStroke.Thickness = 1
    rightStroke.Transparency = .45
    rightStroke.Color = Color3.fromRGB(60,160,235)

    local function updateSkySelector(direction)
        local idx = 1
        for i,entry in ipairs(CANDY_SKY_ORDER) do
            if entry[2] == currentSkyTheme then idx = i; break end
        end
        local newIdx = idx + direction
        if newIdx < 1 then newIdx = #CANDY_SKY_ORDER end
        if newIdx > #CANDY_SKY_ORDER then newIdx = 1 end
        setSkyTheme(CANDY_SKY_ORDER[newIdx][2])
    end

    leftBtn.Activated:Connect(function() updateSkySelector(-1) end)
    rightBtn.Activated:Connect(function() updateSkySelector(1) end)
end

if CANDY_SKY_PRESETS[currentSkyTheme] == nil then
    currentSkyTheme = "Off"
end
Config.SkyTheme = currentSkyTheme
if skySelectorLabel and skySelectorLabel.Parent then
    skySelectorLabel.Text = currentSkyTheme
end
if currentSkyTheme ~= "Off" then
    task.defer(function()
        CandyApplyCustomSky(currentSkyTheme)
        if skySelectorLabel and skySelectorLabel.Parent then
            skySelectorLabel.Text = currentSkyTheme
        end
    end)
end

-- ============================================================
-- TOAST NOTIFICATIONS / MICRO-INTERACTIONS
-- ============================================================
local toastHolder = Instance.new("Frame")
toastHolder.Name = "ToastHolder"
toastHolder.Size = UDim2.new(0, 300, 0, 260)
toastHolder.Position = UDim2.new(1, -18, 1, -18)
toastHolder.AnchorPoint = Vector2.new(1, 1)
toastHolder.BackgroundTransparency = 1
toastHolder.BorderSizePixel = 0
toastHolder.ZIndex = 100
toastHolder.Parent = gui

local toastLayout = Instance.new("UIListLayout", toastHolder)
toastLayout.Padding = UDim.new(0, 7)
toastLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
toastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
toastLayout.SortOrder = Enum.SortOrder.LayoutOrder

local toastSerial = 0

local function showToast(titleText, bodyText, state)
 toastSerial += 1

 local toast = Instance.new("Frame")
 toast.Name = "Toast_" .. tostring(toastSerial)
 toast.Size = UDim2.new(0, 274, 0, 50)
 toast.BackgroundColor3 = Color3.fromRGB(10, 18, 31)
 toast.BackgroundTransparency = 0.05
 toast.BorderSizePixel = 0
 toast.ZIndex = 101
 toast.Parent = toastHolder
 Instance.new("UICorner", toast).CornerRadius = UDim.new(0, 11)

 local toastStroke = Instance.new("UIStroke", toast)
 toastStroke.Thickness = 1.15
 toastStroke.Transparency = .38
 toastStroke.Color = state and Color3.fromRGB(65, 220, 165) or Color3.fromRGB(245, 92, 112)

 local toastAccent = Instance.new("Frame", toast)
 toastAccent.Size = UDim2.new(0, 3, 1, -14)
 toastAccent.Position = UDim2.new(0, 6, 0, 7)
 toastAccent.BackgroundColor3 = state and Color3.fromRGB(55, 230, 160) or Color3.fromRGB(245, 80, 105)
 toastAccent.BorderSizePixel = 0
 toastAccent.ZIndex = 102
 Instance.new("UICorner", toastAccent).CornerRadius = UDim.new(1, 0)

 local toastDot = Instance.new("Frame", toast)
 toastDot.Size = UDim2.new(0, 18, 0, 18)
 toastDot.Position = UDim2.new(0, 18, .5, -9)
 toastDot.BackgroundColor3 = state and Color3.fromRGB(38, 205, 144) or Color3.fromRGB(210, 58, 84)
 toastDot.BackgroundTransparency = .12
 toastDot.BorderSizePixel = 0
 toastDot.ZIndex = 102
 Instance.new("UICorner", toastDot).CornerRadius = UDim.new(1, 0)

 local toastDotText = Instance.new("TextLabel", toastDot)
 toastDotText.Size = UDim2.new(1, 0, 1, 0)
 toastDotText.BackgroundTransparency = 1
 toastDotText.Text = state and "✓" or "×"
 toastDotText.TextColor3 = Color3.fromRGB(255, 255, 255)
 toastDotText.Font = Enum.Font.GothamBold
 toastDotText.TextSize = 11
 toastDotText.ZIndex = 103

 local toastTitle = Instance.new("TextLabel", toast)
 toastTitle.Size = UDim2.new(1, -92, 0, 17)
 toastTitle.Position = UDim2.new(0, 44, 0, 8)
 toastTitle.BackgroundTransparency = 1
 toastTitle.Text = tostring(titleText)
 toastTitle.TextColor3 = Color3.fromRGB(245, 249, 255)
 toastTitle.Font = Enum.Font.GothamBold
 toastTitle.TextSize = 11
 toastTitle.TextXAlignment = Enum.TextXAlignment.Left
 toastTitle.TextTruncate = Enum.TextTruncate.AtEnd
 toastTitle.ZIndex = 102

 local toastBody = Instance.new("TextLabel", toast)
 toastBody.Size = UDim2.new(1, -58, 0, 16)
 toastBody.Position = UDim2.new(0, 44, 0, 25)
 toastBody.BackgroundTransparency = 1
 toastBody.Text = tostring(bodyText)
 toastBody.TextColor3 = Color3.fromRGB(155, 176, 202)
 toastBody.Font = Enum.Font.GothamMedium
 toastBody.TextSize = 9
 toastBody.TextXAlignment = Enum.TextXAlignment.Left
 toastBody.TextTruncate = Enum.TextTruncate.AtEnd
 toastBody.ZIndex = 102

 local toastScale = Instance.new("UIScale", toast)
 toastScale.Scale = .92

 TweenService:Create(
  toast,
  TweenInfo.new(.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
  {BackgroundTransparency=.05}
 ):Play()
 TweenService:Create(
  toastScale,
  TweenInfo.new(.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
  {Scale=1}
 ):Play()

 task.delay(1.65, function()
  if not toast or not toast.Parent then
   return
  end

  local out = TweenService:Create(
   toastScale,
   TweenInfo.new(.18, Enum.EasingStyle.Quart, Enum.EasingDirection.In),
   {Scale=.92}
  )
  TweenService:Create(
   toast,
   TweenInfo.new(.18, Enum.EasingStyle.Quart, Enum.EasingDirection.In),
   {BackgroundTransparency=1}
  ):Play()
  out.Completed:Connect(function()
   if toast and toast.Parent then
    toast:Destroy()
   end
  end)
  out:Play()
 end)
end

local function classify(name)
 local n=string.lower(tostring(name))
 if n=="no torreta" then return "Toggles" end
 if n=="skip intro" then return "GENERAL" end
 if n=="auto comprar" or n=="comprar al instante" or n=="freeze" or n=="freeze (beta)" then return "PinPon" end
 if n=="anti gummy" or n=="anti boogie" or n=="anti paintball" or n=="aimbot" or n=="auto capa" or n=="auto paintball" then return "STEAL" end
 if n:find("fps") or n:find("booster") or n:find("anti lag") then return "OPTIMIZACIÓN" end
 if n:find("xray") or n:find("esp") then return "VISUALES" end
 if n:find("hold jump") or n:find("infinite jump") then return "STEAL" end
 if n=="finder" then return "STEAL" end
 if n:find("speed") or n:find("invisible") then return "MOVILIDAD" end
 if n:find("server") or n:find("rendimiento") or n:find("inventario") or n:find("kick boton") or n:find("reset") or n:find("comprar") or n:find("ap spammer") or n:find("ap circle") then return "UTILIDADES" end
 if n:find("autograb") or n:find("ragdoll") or n:find("freeze") or n:find("defender") or n:find("bee") or n:find("torreta") or n:find("steal") or n:find("best") or n:find("clone") or n:find("clon") or n:find("potion") or n:find("brainrot") or n:find("drop") or n:find("line to base") or n:find("auto kick") or n:find("rayo") then return "STEAL" end
 if n=="toki musica reproductor" then return "MUSICA" end
 return "GENERAL"
end
local function addHover(b)
 local scale = b:FindFirstChild("InteractionScale")
 if not scale then
  scale = Instance.new("UIScale")
  scale.Name = "InteractionScale"
  scale.Scale = 1
  scale.Parent = b
 end

 b.MouseEnter:Connect(function()
  TweenService:Create(
   b,
   TweenInfo.new(.12, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
   {BackgroundColor3=Color3.fromRGB(23,38,63)}
  ):Play()
  TweenService:Create(
   scale,
   TweenInfo.new(.12, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
   {Scale=1.018}
  ):Play()
 end)

 b.MouseLeave:Connect(function()
  TweenService:Create(
   b,
   TweenInfo.new(.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
   {BackgroundColor3=Color3.fromRGB(17,27,46)}
  ):Play()
  TweenService:Create(
   scale,
   TweenInfo.new(.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
   {Scale=1}
  ):Play()
 end)

 b.MouseButton1Down:Connect(function()
  TweenService:Create(
   scale,
   TweenInfo.new(.07, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
   {Scale=.965}
  ):Play()
 end)

 b.MouseButton1Up:Connect(function()
  TweenService:Create(
   scale,
   TweenInfo.new(.09, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
   {Scale=1.018}
  ):Play()
 end)
end

local function styleCompactButton(b, hoverColor, normalColor)
 b.AutoButtonColor = false
 local scale = b:FindFirstChild("InteractionScale")
 if not scale then
  scale = Instance.new("UIScale")
  scale.Name = "InteractionScale"
  scale.Scale = 1
  scale.Parent = b
 end

 b.MouseEnter:Connect(function()
  TweenService:Create(
   b,
   TweenInfo.new(.12, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
   {BackgroundColor3=hoverColor}
  ):Play()
  TweenService:Create(
   scale,
   TweenInfo.new(.12, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
   {Scale=1.06}
  ):Play()
 end)

 b.MouseLeave:Connect(function()
  TweenService:Create(
   b,
   TweenInfo.new(.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
   {BackgroundColor3=normalColor}
  ):Play()
  TweenService:Create(
   scale,
   TweenInfo.new(.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
   {Scale=1}
  ):Play()
 end)

 b.MouseButton1Down:Connect(function()
  TweenService:Create(
   scale,
   TweenInfo.new(.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
   {Scale=.91}
  ):Play()
 end)

 b.MouseButton1Up:Connect(function()
  TweenService:Create(
   scale,
   TweenInfo.new(.10, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
   {Scale=1.06}
  ):Play()
 end)
end

for _, b in pairs(buttons) do
 styleCompactButton(b, Color3.fromRGB(31,59,94), Color3.fromRGB(24,35,58))
end

local SoundService = game:GetService("SoundService")
local toggleNotificationSound = Instance.new("Sound")
toggleNotificationSound.Name = "TokitoToggleNotification"
toggleNotificationSound.SoundId = "rbxassetid://255881176"
toggleNotificationSound.Volume = 0.6
toggleNotificationSound.Looped = false
toggleNotificationSound.Parent = SoundService

local function playToggleNotificationSound()
 pcall(function()
  toggleNotificationSound:Stop()
  toggleNotificationSound.TimePosition = 0
  toggleNotificationSound:Play()
 end)
end

function UI.createToggle(name,callback)
 local sectionName=classify(name)
 local page=sections[sectionName] or sections.GENERAL
 if name=="Reset" then
  page=sections.STEAL
  sectionName="STEAL"
 end
 local row=Instance.new("TextButton",page)
 row.Size=UDim2.new(1,0,0,30)
 row.BackgroundColor3=Color3.fromRGB(17,27,46)
 row.BorderSizePixel=0
 row.Text=""
 row.Active=false
 row.Selectable=false
 row.AutoButtonColor=false
 Instance.new("UICorner",row).CornerRadius=UDim.new(0,9)
 local rowStroke=Instance.new("UIStroke",row)
 rowStroke.Thickness=1
 rowStroke.Transparency=.78
 rowStroke.Color=Color3.fromRGB(53,117,184)
 local rowGrad=Instance.new("UIGradient",row)
 rowGrad.Rotation=0
 rowGrad.Color=ColorSequence.new({
  ColorSequenceKeypoint.new(0,Color3.fromRGB(19,31,52)),
  ColorSequenceKeypoint.new(.5,Color3.fromRGB(15,26,45)),
  ColorSequenceKeypoint.new(1,Color3.fromRGB(19,31,52))
 })
 addHover(row)

 local label=Instance.new("TextLabel",row)
 label.Size=UDim2.new(1,-78,1,0)
 label.Position=UDim2.new(0,10,0,0)
 label.BackgroundTransparency=1
 label.Text=name
 label.TextColor3=Color3.fromRGB(245,248,255)
 label.Font=Enum.Font.GothamMedium
 label.TextSize=10
 label.TextXAlignment=Enum.TextXAlignment.Left
 label.Active=false
 UI.registerSearchItem(name,page,row,sectionName,label,"TOGGLE")

 local stateBadge=Instance.new("TextLabel",row)
 stateBadge.Name="StateBadge"
 stateBadge.Size=UDim2.new(0,28,0,16)
 stateBadge.Position=UDim2.new(1,-78,0.5,-8)
 stateBadge.BackgroundColor3=Color3.fromRGB(31,40,54)
 stateBadge.BorderSizePixel=0
 stateBadge.Text="OFF"
 stateBadge.TextColor3=Color3.fromRGB(126,142,164)
 stateBadge.Font=Enum.Font.GothamBold
 stateBadge.TextSize=8
 stateBadge.ZIndex=6
 Instance.new("UICorner",stateBadge).CornerRadius=UDim.new(0,6)
 local badgeStroke=Instance.new("UIStroke",stateBadge)
 badgeStroke.Thickness=1
 badgeStroke.Transparency=.55
 badgeStroke.Color=Color3.fromRGB(76,92,115)

 local sw=Instance.new("Frame",row)
 sw.Size=UDim2.new(0,34,0,17)
 sw.Position=UDim2.new(1,-44,0.5,-8.5)
 sw.BackgroundColor3=Color3.fromRGB(55,62,76)
 sw.BorderSizePixel=0
 sw.Active=false
 Instance.new("UICorner",sw).CornerRadius=UDim.new(1,0)
 local swStroke=Instance.new("UIStroke",sw)
 swStroke.Thickness=1
 swStroke.Transparency=.35
 swStroke.Color=Color3.fromRGB(100,170,225)

 local dot=Instance.new("Frame",sw)
 dot.Size=UDim2.new(0,13,0,13)
 dot.Position=UDim2.new(0,2,0.5,-6.5)
 dot.BackgroundColor3=Color3.fromRGB(235,240,248)
 dot.BorderSizePixel=0
 dot.Active=false
 Instance.new("UICorner",dot).CornerRadius=UDim.new(1,0)
 local dotStroke=Instance.new("UIStroke",dot)
 dotStroke.Thickness=1
 dotStroke.Transparency=.45
 dotStroke.Color=Color3.fromRGB(205,240,255)

 local state=Config[name]==true
 local function paint(animated)
  local onBg = state and Color3.fromRGB(0,170,255) or Color3.fromRGB(46,57,74)
  local onStroke = state and Color3.fromRGB(90,220,255) or Color3.fromRGB(76,105,136)
  local onDot = state and Color3.fromRGB(238,252,255) or Color3.fromRGB(218,228,240)
  local onBadge = state and Color3.fromRGB(27,73,66) or Color3.fromRGB(31,40,54)
  local onBadgeText = state and Color3.fromRGB(110,255,200) or Color3.fromRGB(126,142,164)
  local onBadgeStroke = state and Color3.fromRGB(62,208,163) or Color3.fromRGB(76,92,115)
  local targetDot = state and UDim2.new(1,-15,0.5,-6.5) or UDim2.new(0,2,0.5,-6.5)

  stateBadge.Text=state and "ON" or "OFF"
  if animated then
   local t = TweenInfo.new(.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
   TweenService:Create(sw, t, {BackgroundColor3=onBg}):Play()
   TweenService:Create(swStroke, t, {Color=onStroke, Transparency=state and .12 or .42, Thickness=state and 1.25 or 1}):Play()
   TweenService:Create(dot, t, {BackgroundColor3=onDot, Position=targetDot}):Play()
   TweenService:Create(stateBadge, t, {BackgroundColor3=onBadge, TextColor3=onBadgeText}):Play()
   TweenService:Create(badgeStroke, t, {Color=onBadgeStroke, Transparency=state and .22 or .55}):Play()
  else
   sw.BackgroundColor3=onBg
   swStroke.Color=onStroke
   swStroke.Transparency=state and .12 or .42
   swStroke.Thickness=state and 1.25 or 1
   dot.BackgroundColor3=onDot
   dot.Position=targetDot
   stateBadge.BackgroundColor3=onBadge
   stateBadge.TextColor3=onBadgeText
   badgeStroke.Color=onBadgeStroke
   badgeStroke.Transparency=state and .22 or .55
  end
 end
 paint(false)

 local locked=false
 local function toggle()
  if locked or not row.Parent then return end
  locked=true

  state=not state
  Config[name]=state
  saveConfig()
  paint(true)
  playToggleNotificationSound()
  showToast(state and "Opción activada" or "Opción desactivada", name, state)

  local ok,err=pcall(callback,state)
  if not ok and statusText and statusText.Parent then
   statusText.Text="ERROR • "..name
   task.delay(2,function()
    if statusText and statusText.Parent then statusText.Text="READY" end
   end)
  end

  task.delay(0.20,function()
   locked=false
  end)
 end

 local searchEntry=searchEntryByRow[row]
 if searchEntry then
  searchEntry.Toggle=toggle
  searchEntry.GetState=function() return state end
 end

 -- Área de clic/tap SOLO sobre el interruptor.
 -- Importante: NO debe cubrir toda la fila, porque un hitbox del 100%
 -- intercepta el gesto de arrastre y hace imposible desplazar el ScrollingFrame.
 local hit=Instance.new("TextButton",row)
 hit.Name="ToggleHitbox"
 hit.Size=UDim2.new(0,54,1,0)
 hit.Position=UDim2.new(1,-60,0,0)
 hit.BackgroundTransparency=1
 hit.BorderSizePixel=0
 hit.Text=""
 hit.TextTransparency=1
 hit.AutoButtonColor=false
 hit.Active=true
 hit.Selectable=false
 hit.ZIndex=50
 pcall(function() hit.Interactable=true end)

 -- Activated es intencional aquí: a diferencia de InputBegan, no dispara el
 -- toggle al comenzar un swipe. Eso permite deslizar el menú sin activar opciones.
 hit.Activated:Connect(toggle)

 hit.MouseEnter:Connect(function()
  TweenService:Create(rowStroke, TweenInfo.new(.10, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
   Transparency=.46,
   Color=Color3.fromRGB(75,168,235)
  }):Play()
 end)
 hit.MouseLeave:Connect(function()
  TweenService:Create(rowStroke, TweenInfo.new(.14, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
   Transparency=.78,
   Color=Color3.fromRGB(53,117,184)
  }):Play()
 end)
 hit.MouseButton1Down:Connect(function()
  local scale = row:FindFirstChild("InteractionScale")
  if scale then
   TweenService:Create(scale, TweenInfo.new(.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale=.975}):Play()
  end
 end)
 hit.MouseButton1Up:Connect(function()
  local scale = row:FindFirstChild("InteractionScale")
  if scale then
   TweenService:Create(scale, TweenInfo.new(.10, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Scale=1.018}):Play()
  end
 end)

 if state then
  task.defer(function() pcall(callback,true) end)
 end
end
function UI.createButton(name,callback)
 local sectionName=classify(name)
 local page=sections[sectionName] or sections.GENERAL
 local row=Instance.new("TextButton",page)
 row.Size=UDim2.new(1,0,0,30)
 row.BackgroundColor3=Color3.fromRGB(17,27,46)
 row.BorderSizePixel=0
 row.Text=name
 UI.registerSearchItem(name,page,row,sectionName,nil,"ACTION")
 local searchEntry=searchEntryByRow[row]
 if searchEntry then searchEntry.Action=callback end
 row.TextColor3=Color3.fromRGB(245,248,255)
 row.Font=Enum.Font.GothamMedium
 row.TextSize=12
 Instance.new("UICorner",row).CornerRadius=UDim.new(0,9)
 local rowStroke=Instance.new("UIStroke",row)
 rowStroke.Thickness=1
 rowStroke.Transparency=.78
 rowStroke.Color=Color3.fromRGB(53,117,184)
 local rowGrad=Instance.new("UIGradient",row)
 rowGrad.Rotation=0
 rowGrad.Color=ColorSequence.new({
  ColorSequenceKeypoint.new(0,Color3.fromRGB(19,31,52)),
  ColorSequenceKeypoint.new(.5,Color3.fromRGB(15,26,45)),
  ColorSequenceKeypoint.new(1,Color3.fromRGB(19,31,52))
 })
 addHover(row)
 row.MouseButton1Click:Connect(function() pcall(callback) end)
 return row
end
local mini=Instance.new("ImageButton",gui)
mini.Name="MiniButton"
mini.Size=UDim2.new(0,56,0,56)
mini.Position=UDim2.new(0,18,0,200)
mini.BackgroundColor3=Color3.fromRGB(10,20,36)
mini.BorderSizePixel=0
mini.Image=ICON or ""
mini.Visible=false
mini.Active=true
mini.AutoButtonColor=false
mini.Selectable=true
mini.ZIndex=1000000
pcall(function() mini.Interactable=true end)
Instance.new("UICorner",mini).CornerRadius=UDim.new(1,0)
local miniInner=Instance.new("UIStroke",mini)
miniInner.Thickness=1
miniInner.Transparency=.55
miniInner.Color=Color3.fromRGB(115,225,255)
local ms=Instance.new("UIStroke",mini);ms.Thickness=2
local mg=Instance.new("UIGradient",ms);mg.Color=grad.Color
local miniAnimScale = Instance.new("UIScale", mini)
miniAnimScale.Scale = 1
mini.Visible = false
mini.ZIndex = 1000000

local minimized=false
local minimizeBusy=false

local function setNormalGeometry()
 border.Size = normalBorderSize
 border.Position = normalBorderPosition
 glow.Size = normalGlowSize
 glow.Position = normalGlowPosition
end

local function animateChromeOpen()
 setNormalGeometry()
 border.Visible = true
 glow.Visible = true
 mini.Visible = false
 miniAnimScale.Scale = 1
end

local function animateChromeClose()
 setNormalGeometry()
 border.Visible = false
 glow.Visible = false
 mini.Visible = true
 miniAnimScale.Scale = 1
end

local function setMini(v)
 if minimizeBusy or minimized == v then
  return
 end

 minimizeBusy = true
 minimized = v

 setNormalGeometry()

 if v then
  border.Visible = false
  glow.Visible = false
  mini.Visible = true
  miniAnimScale.Scale = 1
 else
  mini.Visible = false
  border.Visible = true
  glow.Visible = true
  miniAnimScale.Scale = 1
 end

 minimizeBusy = false
end
local minBtn=Instance.new("TextButton",top)
minBtn.Size=UDim2.new(0,24,0,22)
minBtn.Position=UDim2.new(1,-58,0,8)
minBtn.BackgroundColor3=Color3.fromRGB(29,47,78)
minBtn.Text="—"
minBtn.TextColor3=Color3.fromRGB(255,255,255)
minBtn.Font=Enum.Font.GothamBold
minBtn.TextSize=15
minBtn.BorderSizePixel=0
Instance.new("UICorner",minBtn).CornerRadius=UDim.new(0,8)
local minStroke=Instance.new("UIStroke",minBtn)
minStroke.Thickness=1
minStroke.Transparency=.45
minStroke.Color=Color3.fromRGB(76,165,235)
styleCompactButton(minBtn, Color3.fromRGB(38,72,109), Color3.fromRGB(29,47,78))

mini.MouseEnter:Connect(function()
 TweenService:Create(mini, TweenInfo.new(.14, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
  BackgroundColor3=Color3.fromRGB(15,34,56)
 }):Play()
end)
mini.MouseLeave:Connect(function()
 TweenService:Create(mini, TweenInfo.new(.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
  BackgroundColor3=Color3.fromRGB(10,20,36)
 }):Play()
end)
mini.MouseButton1Down:Connect(function()
 TweenService:Create(miniAnimScale, TweenInfo.new(.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale=.88}):Play()
end)
mini.MouseButton1Up:Connect(function()
 TweenService:Create(miniAnimScale, TweenInfo.new(.12, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Scale=1}):Play()
end)

close.Activated:Connect(function()
 setMini(true)
end)

local function openFromMini()
 minimized = false
 minimizeBusy = false
 Config["UIScale"] = 1
 miniAnimScale.Scale = 1
 mini.Visible = false
 border.Size = normalBorderSize
 border.Position = normalBorderPosition
 glow.Size = normalGlowSize
 glow.Position = normalGlowPosition
 border.Visible = true
 glow.Visible = true
 gui.Enabled = true
end

minBtn.Activated:Connect(function() setMini(true) end)
styleCompactButton(close, Color3.fromRGB(92,39,70), Color3.fromRGB(70,32,54))

local function drag(handle,root)
 local dragging=false
 local start
 local pos
 handle.InputBegan:Connect(function(i)
  if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
   dragging=true;start=i.Position;pos=root.Position
  end
 end)
 handle.InputEnded:Connect(function(i)
  if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then dragging=false end
 end)
 UIS.InputChanged:Connect(function(i)
  if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then
   local d=i.Position-start
   root.Position=UDim2.new(pos.X.Scale,pos.X.Offset+d.X,pos.Y.Scale,pos.Y.Offset+d.Y)
   if root==border then
    local dx=(glow.AbsoluteSize.X-root.AbsoluteSize.X)/2
    local dy=(glow.AbsoluteSize.Y-root.AbsoluteSize.Y)/2
    glow.Position=UDim2.new(root.Position.X.Scale,root.Position.X.Offset-dx,root.Position.Y.Scale,root.Position.Y.Offset-dy)
    normalBorderPosition = root.Position
    normalGlowPosition = glow.Position
   end
  end
 end)
end
drag(top,border)

local miniDragging = false
local miniMoved = false
local miniStartInput = nil
local miniStartPosition = nil
local MINI_DRAG_THRESHOLD = 8

mini.InputBegan:Connect(function(input)
 if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
  miniDragging = true
  miniMoved = false
  miniStartInput = input.Position
  miniStartPosition = mini.Position
  miniAnimScale.Scale = 1
 end
end)

UIS.InputChanged:Connect(function(input)
 if not miniDragging then return end
 if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
 if not miniStartInput or not miniStartPosition then return end

 local delta = input.Position - miniStartInput
 if delta.Magnitude >= MINI_DRAG_THRESHOLD then
  miniMoved = true
 end

 mini.Position = UDim2.new(
  miniStartPosition.X.Scale,
  miniStartPosition.X.Offset + delta.X,
  miniStartPosition.Y.Scale,
  miniStartPosition.Y.Offset + delta.Y
 )
end)

UIS.InputEnded:Connect(function(input)
 if not miniDragging then return end
 if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end

 miniDragging = false
 miniAnimScale.Scale = 1

 local shouldOpen = not miniMoved
 miniMoved = false
 miniStartInput = nil
 miniStartPosition = nil

 if shouldOpen and minimized then
  openFromMini()
 end
end)
-- compact RGB decoration + size wheel
local decoLeft=Instance.new("Frame",main)
decoLeft.Size=UDim2.new(0,2,0,64)
decoLeft.Position=UDim2.new(0,2,0,52)
decoLeft.BackgroundColor3=Color3.fromRGB(0,190,255)
decoLeft.BorderSizePixel=0
local decoGrad=Instance.new("UIGradient",decoLeft)
decoGrad.Color=grad.Color
local glowDot=Instance.new("Frame",top)
glowDot.Size=UDim2.new(0,6,0,6)
glowDot.Position=UDim2.new(0,88,0.5,-3)
glowDot.BackgroundColor3=Color3.fromRGB(90,225,255)
glowDot.BorderSizePixel=0
Instance.new("UICorner",glowDot).CornerRadius=UDim.new(1,0)
local headerLine=Instance.new("Frame",top)
headerLine.Size=UDim2.new(0,72,0,1)
headerLine.Position=UDim2.new(0,12,1,-5)
headerLine.BackgroundColor3=Color3.fromRGB(70,185,255)
headerLine.BorderSizePixel=0
local headerLineGrad=Instance.new("UIGradient",headerLine)
headerLineGrad.Color=ColorSequence.new({
 ColorSequenceKeypoint.new(0,Color3.fromRGB(0,80,255)),
 ColorSequenceKeypoint.new(.55,Color3.fromRGB(95,220,255)),
 ColorSequenceKeypoint.new(1,Color3.fromRGB(0,130,255))
})
local statusDot=Instance.new("Frame",top)
statusDot.Size=UDim2.new(0,5,0,5)
statusDot.Position=UDim2.new(1,-118,0.5,-2.5)
statusDot.BackgroundColor3=Color3.fromRGB(90,220,255)
statusDot.BorderSizePixel=0
Instance.new("UICorner",statusDot).CornerRadius=UDim.new(1,0)
local statusText=Instance.new("TextLabel",top)
statusText.Size=UDim2.new(0,44,0,18)
statusText.Position=UDim2.new(1,-111,0.5,-9)
statusText.BackgroundTransparency=1
statusText.Text="READY"
statusText.TextColor3=Color3.fromRGB(150,205,255)
statusText.Font=Enum.Font.GothamMedium
statusText.TextSize=8
statusText.TextXAlignment=Enum.TextXAlignment.Left
local wheel=Instance.new("TextButton",top)
wheel.Name="SizeWheel"
wheel.Size=UDim2.new(0,24,0,24)
wheel.Position=UDim2.new(1,-88,0,7)
wheel.BackgroundColor3=Color3.fromRGB(18,42,72)
wheel.BorderSizePixel=0
wheel.Text="◉"
wheel.TextColor3=Color3.fromRGB(150,235,255)
wheel.Font=Enum.Font.GothamBold
wheel.TextSize=13
Instance.new("UICorner",wheel).CornerRadius=UDim.new(1,0)
local wheelStroke=Instance.new("UIStroke",wheel)
wheelStroke.Thickness=1.5
wheelStroke.Color=Color3.fromRGB(0,185,255)
local wheelGrad=Instance.new("UIGradient",wheelStroke)
wheelGrad.Color=grad.Color
local wheelInner=Instance.new("UIStroke",wheel)
wheelInner.Thickness=.7
wheelInner.Transparency=.55
wheelInner.Color=Color3.fromRGB(100,220,255)
local wheelPopup=Instance.new("Frame",gui)
wheelPopup.Size=UDim2.new(0,146,0,42)
wheelPopup.BackgroundColor3=Color3.fromRGB(8,16,30)
wheelPopup.BorderSizePixel=0
wheelPopup.Visible=false
wheelPopup.ZIndex=20
Instance.new("UICorner",wheelPopup).CornerRadius=UDim.new(0,10)
local popupStroke=Instance.new("UIStroke",wheelPopup)
popupStroke.Thickness=1
popupStroke.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
popupStroke.Color=Color3.fromRGB(45,150,245)
local popupTitle=Instance.new("TextLabel",wheelPopup)
popupTitle.Size=UDim2.new(0,42,1,0)
popupTitle.Position=UDim2.new(0,5,0,0)
popupTitle.BackgroundTransparency=1
popupTitle.Text="SIZE"
popupTitle.TextColor3=Color3.fromRGB(120,220,255)
popupTitle.Font=Enum.Font.GothamBold
popupTitle.TextSize=9
local track=Instance.new("Frame",wheelPopup)
track.Size=UDim2.new(0,82,0,5)
track.Position=UDim2.new(0,51,0.5,-2)
track.BackgroundColor3=Color3.fromRGB(40,62,88)
track.BorderSizePixel=0
Instance.new("UICorner",track).CornerRadius=UDim.new(1,0)
local fill=Instance.new("Frame",track)
fill.Size=UDim2.new(.48,0,1,0)
fill.BackgroundColor3=Color3.fromRGB(0,180,255)
fill.BorderSizePixel=0
Instance.new("UICorner",fill).CornerRadius=UDim.new(1,0)
local knob=Instance.new("TextButton",track)
knob.Size=UDim2.new(0,14,0,14)
knob.Position=UDim2.new(.48,-7,.5,-7)
knob.BackgroundColor3=Color3.fromRGB(220,250,255)
knob.Text=""
knob.BorderSizePixel=0
Instance.new("UICorner",knob).CornerRadius=UDim.new(1,0)
local scaleVal=1
local normalBorderSize = UDim2.new(0,400,0,265)
local normalBorderPosition = UDim2.new(0.5,-200,0.5,-132.5)
local normalGlowSize = UDim2.new(0,416,0,281)
local normalGlowPosition = UDim2.new(0.5,-208,0.5,-140.5)

Config["UIScale"]=1
wheel.Visible=false
wheel.Active=false
wheelPopup.Visible=false
wheelPopup.Active=false
-- Hub scale is permanently locked at 100%.
Config["UIScale"] = 1

border.Size=normalBorderSize
border.Position=normalBorderPosition
glow.Size=normalGlowSize
glow.Position=normalGlowPosition

local function finish()
 task.spawn(function()
  while gui.Parent do
   gui.Enabled = true
   mini.ZIndex = 1000000
   if minimized then
    border.Size = normalBorderSize
    glow.Size = normalGlowSize
    border.Visible = false
    glow.Visible = false
    mini.Visible = true
   else
    border.Size = normalBorderSize
    glow.Size = normalGlowSize
    border.Visible = true
    glow.Visible = true
    mini.Visible = false
   end
   grad.Rotation=(grad.Rotation+0.65)%360
   glowGrad.Rotation=(glowGrad.Rotation-0.45)%360
   mg.Rotation=(mg.Rotation-0.9)%360
   topGrad.Rotation=(topGrad.Rotation+0.22)%360
   topGlowGrad.Rotation=(topGlowGrad.Rotation+1.15)%360
   sideGrad.Offset=Vector2.new(0,math.sin(os.clock()*0.65)*0.025)
   contentGrad.Offset=Vector2.new(0,math.sin(os.clock()*0.8)*0.020)
   mainGrad.Offset=Vector2.new(0,math.sin(os.clock()*0.7)*0.035)
   decoGrad.Rotation=(decoGrad.Rotation-0.8)%360
   wheelGrad.Rotation=(wheelGrad.Rotation+1.1)%360
   headerLineGrad.Offset=Vector2.new((math.sin(os.clock()*0.9)*0.12),0)
   contentAccentGrad.Offset=Vector2.new((math.sin(os.clock()*0.75)*0.10),0)
   wheelStroke.Transparency=.20+.07*math.sin(os.clock()*2.3)
   statusDot.BackgroundTransparency=.05+.18*(0.5+0.5*math.sin(os.clock()*2.8))
   glowStroke.Transparency=.76+.055*math.sin(os.clock()*1.55)
   stroke.Transparency=.035+.018*(0.5+0.5*math.sin(os.clock()*1.25))
   contentStroke.Transparency=.54+.035*(0.5+0.5*math.sin(os.clock()*1.65))
   task.wait(.02)
  end
 end)
end
local function openVisual()
 if not gui or not gui.Parent then
  return
 end
 minimized=false
 minimizeBusy=false
 mini.Visible=false
 miniAnimScale.Scale=1
 border.Visible=true
 glow.Visible=true
 setNormalGeometry()
 gui.Enabled=true
 Config["UIScale"]=1
 border.Size = UDim2.new(0,400,0,265)
 glow.Size = UDim2.new(0,416,0,281)

 task.defer(function()
  if gui and gui.Parent then
   animateChromeOpen()
  end
 end)
end

UI.open=openVisual
UI.finish=finish
UI.border=border
UI.mini=mini
UI.setMini=setMini
UI.cleanup=function()
 pcall(function() toggleNotificationSound:Destroy() end)
 pcall(function()
  if sectionRgbConnection then
   sectionRgbConnection:Disconnect()
   sectionRgbConnection=nil
  end
 end)
end
__TOKITO_ENV.__TokitoHubOpenVisual = openVisual
return UI
end

local function createMenu()
local UI = __TokitoBuildUI(gui, Config, saveConfig, UIS, TweenService, ICON)
local createToggle = UI.createToggle
local createButton = UI.createButton
__TOKITO_ENV.__TokitoHubCleanup = UI.cleanup

if Config["Buscador de opciones"] == nil then
    Config["Buscador de opciones"] = true
    saveConfig()
end

UI.setSearchEnabled(Config["Buscador de opciones"] == true)

createToggle("Buscador de opciones", function(state)
    UI.setSearchEnabled(state)
end)

-- ============================================================
-- RESET TOGGLE / FLOATING BUTTON
-- Logica basada en el Reset del script "p".
-- ============================================================
local resetCooldown = false
local resetThread = nil
local currentResetChar = nil
local resetSuccessful = false
local stopResetSequence = false
local cameraLocked = false
local lockedCameraCFrame = nil
local resetFloatingButton = nil
local resetFloatingPos = nil

local function instaResetFast()
    if resetCooldown then return end
    resetCooldown = true
    resetSuccessful = false
    stopResetSequence = false
    cameraLocked = false

    local character = player.Character
    if not character then resetCooldown = false return end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    if not humanoid then resetCooldown = false return end

    local camera = workspace.CurrentCamera
    if camera then
        lockedCameraCFrame = camera.CFrame
        cameraLocked = true
        camera.CFrame = lockedCameraCFrame
    end

    currentResetChar = character
    local isRespawning = false

    resetThread = task.spawn(function()
        local attempts = 0
        local maxAttempts = 40
        local originalHipHeight = humanoid.HipHeight

        while character and character.Parent and humanoid and humanoid.Health > 0 and not isRespawning and not stopResetSequence do
            if player.Character ~= character then
                isRespawning = true
                break
            end

            pcall(function()
                humanoid.HipHeight = 1e30
                humanoid.AutoRotate = true

                local rootPart = character:FindFirstChild("HumanoidRootPart")
                if rootPart then
                    rootPart.CanCollide = false
                end

                for _, part in ipairs(character:GetChildren()) do
                    if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                        part.CanCollide = false
                    end
                end
            end)

            if not character or not character.Parent or not humanoid or humanoid.Health <= 0 or player.Character ~= character then
                resetSuccessful = true
                break
            end

            attempts = attempts + 1
            if attempts >= maxAttempts then break end
            task.wait(0.05)
        end

        if not resetSuccessful then
            if character and character.Parent and humanoid and humanoid.Health > 0 and not isRespawning then
                pcall(function()
                    humanoid.Health = 0
                end)
                task.wait(0.1)
                if not character.Parent or humanoid.Health <= 0 then
                    resetSuccessful = true
                end
            end
        end

        if not resetSuccessful and character and character.Parent and humanoid then
            pcall(function()
                humanoid.HipHeight = originalHipHeight
                local rootPart = character:FindFirstChild("HumanoidRootPart")
                if rootPart then
                    rootPart.CanCollide = true
                end
                for _, part in ipairs(character:GetChildren()) do
                    if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                        part.CanCollide = true
                    end
                end
            end)
        end

        cameraLocked = false
        resetCooldown = false
        resetThread = nil
        currentResetChar = nil
        stopResetSequence = false
    end)
end

local function instaReset()
    instaResetFast()
end

player.CharacterAdded:Connect(function()
    stopResetSequence = true
    if resetThread then
        task.cancel(resetThread)
        resetThread = nil
    end
    resetCooldown = false
    currentResetChar = nil
    cameraLocked = false
end)

task.spawn(function()
    local camera = workspace.CurrentCamera
    while true do
        task.wait(0.016)
        if cameraLocked and lockedCameraCFrame and camera then
            camera.CFrame = lockedCameraCFrame
        end
    end
end)

local function destroyResetFloatingButton()
    if resetFloatingButton then
        pcall(function() resetFloatingButton:Destroy() end)
        resetFloatingButton = nil
    end
    -- Al volver a activar el toggle, el R reaparece centrado.
    resetFloatingPos = nil
end

local function createResetFloatingButton()
    if resetFloatingButton then
        pcall(function() resetFloatingButton:Destroy() end)
        resetFloatingButton = nil
    end

    local panel = Instance.new("ScreenGui")
    panel.Name = "TokitoResetButton"
    panel.ResetOnSpawn = false
    panel.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    panel.DisplayOrder = 1000001
    pcall(function()
        if syn and syn.protect_gui then syn.protect_gui(panel) end
    end)
    if not pcall(function() panel.Parent = game:GetService("CoreGui") end) then
        panel.Parent = player:WaitForChild("PlayerGui")
    end

    local frame = Instance.new("Frame", panel)
    frame.Name = "ResetButton"
    frame.Size = UDim2.new(0, 34, 0, 34)
    if resetFloatingPos then
        frame.Position = UDim2.new(
            resetFloatingPos.XScale or 0.5,
            resetFloatingPos.XOffset or -17,
            resetFloatingPos.YScale or 0.5,
            resetFloatingPos.YOffset or -17
        )
    else
        frame.Position = UDim2.new(0.5, -17, 0.5, -17)
    end
    frame.BackgroundColor3 = Color3.fromRGB(5, 18, 38)
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.ZIndex = 50
    Instance.new("UICorner", frame).CornerRadius = UDim.new(1, 0)

    local stroke = Instance.new("UIStroke", frame)
    stroke.Name = "BlueBorder"
    stroke.Color = Color3.fromRGB(90, 175, 255)
    stroke.Thickness = 1.5
    stroke.Transparency = 0.18

    local label = Instance.new("TextLabel", frame)
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = "R"
    label.TextColor3 = Color3.fromRGB(190, 225, 255)
    label.Font = Enum.Font.GothamBlack
    label.TextSize = 15
    label.ZIndex = 51

    local scale = Instance.new("UIScale", frame)
    scale.Scale = 1

    local dragging = false
    local hasMoved = false
    local dragStart = nil
    local startPos = nil
    local DRAG_THRESHOLD = 6

    local function setPressed(state)
        local bg = state and Color3.fromRGB(35, 125, 220) or Color3.fromRGB(5, 18, 38)
        local tc = state and Color3.fromRGB(245, 252, 255) or Color3.fromRGB(190, 225, 255)
        local th = state and 2 or 1.5
        TweenService:Create(frame, TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            BackgroundColor3 = bg
        }):Play()
        TweenService:Create(label, TweenInfo.new(0.06, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
            TextColor3 = tc
        }):Play()
        stroke.Thickness = th
    end

    frame.MouseEnter:Connect(function()
        TweenService:Create(scale, TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 1.08}):Play()
    end)

    frame.MouseLeave:Connect(function()
        TweenService:Create(scale, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 1}):Play()
    end)

    frame.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            hasMoved = false
            dragStart = inp.Position
            startPos = frame.Position
            setPressed(true)
        end
    end)

    UIS.InputChanged:Connect(function(inp)
        if not dragging then return end
        if inp.UserInputType ~= Enum.UserInputType.MouseMovement and inp.UserInputType ~= Enum.UserInputType.Touch then return end
        if not dragStart or not startPos then return end

        local delta = inp.Position - dragStart
        if delta.Magnitude >= DRAG_THRESHOLD then
            hasMoved = true
        end
        if hasMoved then
            local cam = workspace.CurrentCamera
            local vp = cam and cam.ViewportSize or Vector2.new(1000, 1000)
            local size = frame.AbsoluteSize
            local xPx = startPos.X.Scale * vp.X + startPos.X.Offset + delta.X
            local yPx = startPos.Y.Scale * vp.Y + startPos.Y.Offset + delta.Y
            xPx = math.clamp(xPx, size.X / 2, vp.X - size.X / 2)
            yPx = math.clamp(yPx, size.Y / 2, vp.Y - size.Y / 2)
            frame.Position = UDim2.new(0, xPx, 0, yPx)
            stroke.Transparency = 0.02
        end
    end)

    frame.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            if dragging then
                if not hasMoved then
                    instaReset()
                else
                    resetFloatingPos = {
                        XScale = frame.Position.X.Scale,
                        XOffset = frame.Position.X.Offset,
                        YScale = frame.Position.Y.Scale,
                        YOffset = frame.Position.Y.Offset
                    }
                    Config["ResetFloatingPos"] = resetFloatingPos
                    saveConfig()
                end
                dragging = false
                hasMoved = false
                setPressed(false)
                stroke.Transparency = 0.18
            end
        end
    end)

    resetFloatingButton = panel
    return panel
end

local resetToggleInitialized = false
createToggle("Reset", function(state)
    if state then
        if resetToggleInitialized then
            resetFloatingPos = nil
            Config["ResetFloatingPos"] = nil
            saveConfig()
        else
            local saved = Config["ResetFloatingPos"]
            if type(saved) == "table" then
                resetFloatingPos = {
                    XScale = saved.XScale,
                    XOffset = saved.XOffset,
                    YScale = saved.YScale,
                    YOffset = saved.YOffset
                }
            end
        end
        createResetFloatingButton()
        resetToggleInitialized = true
    else
        Config["ResetFloatingPos"] = nil
        saveConfig()
        destroyResetFloatingButton()
        resetToggleInitialized = true
    end
end)

local antiLagEnabled = false  
local antiLagConn  
local savedLighting = nil  
local savedTerrainDecoration = nil  
local savedObjects = {}  

local function saveProp(obj, prop)  
	savedObjects[obj] = savedObjects[obj] or {}  
	if savedObjects[obj][prop] == nil then  
		local ok, val = pcall(function()  
			return obj[prop]  
		end)  
		if ok then  
			savedObjects[obj][prop] = val  
		end  
	end  
end  

local function restoreProp(obj, prop)  
	local data = savedObjects[obj]  
	if not data then return end  
	if data[prop] == nil then return end  
	pcall(function()  
		obj[prop] = data[prop]  
	end)  
end  

local function applyAntiLagObject(obj, state)  
	if state then  
		if obj:IsA("ParticleEmitter") then  
			saveProp(obj, "Enabled")  
			pcall(function() obj.Enabled = false end)  
		elseif obj:IsA("Smoke") then  
			saveProp(obj, "Enabled")  
			pcall(function() obj.Enabled = false end)  
		elseif obj:IsA("Fire") then  
			saveProp(obj, "Enabled")  
			pcall(function() obj.Enabled = false end)  
		elseif obj:IsA("Sparkles") then  
			saveProp(obj, "Enabled")  
			pcall(function() obj.Enabled = false end)  
		elseif obj:IsA("Beam") then  
			saveProp(obj, "Enabled")  
			pcall(function() obj.Enabled = false end)  
		elseif obj:IsA("Trail") then  
			saveProp(obj, "Enabled")  
			pcall(function() obj.Enabled = false end)  
		elseif obj:IsA("Highlight") then  
			saveProp(obj, "Enabled")  
			pcall(function() obj.Enabled = false end)  
		elseif obj:IsA("Light") then  
			saveProp(obj, "Enabled")  
			pcall(function() obj.Enabled = false end)  
		elseif obj:IsA("Decal") or obj:IsA("Texture") then  
			saveProp(obj, "Transparency")  
			pcall(function() obj.Transparency = 1 end)  
		elseif obj:IsA("BasePart") then  
			saveProp(obj, "CastShadow")  
			pcall(function() obj.CastShadow = false end)  
		elseif obj:IsA("PostEffect") then  
			saveProp(obj, "Enabled")  
			pcall(function() obj.Enabled = false end)  
		end  
	else  
		if obj:IsA("ParticleEmitter") then  
			restoreProp(obj, "Enabled")  
		elseif obj:IsA("Smoke") then  
			restoreProp(obj, "Enabled")  
		elseif obj:IsA("Fire") then  
			restoreProp(obj, "Enabled")  
		elseif obj:IsA("Sparkles") then  
			restoreProp(obj, "Enabled")  
		elseif obj:IsA("Beam") then  
			restoreProp(obj, "Enabled")  
		elseif obj:IsA("Trail") then  
			restoreProp(obj, "Enabled")  
		elseif obj:IsA("Highlight") then  
			restoreProp(obj, "Enabled")  
		elseif obj:IsA("Light") then  
			restoreProp(obj, "Enabled")  
		elseif obj:IsA("Decal") or obj:IsA("Texture") then  
			restoreProp(obj, "Transparency")  
		elseif obj:IsA("BasePart") then  
			restoreProp(obj, "CastShadow")  
		elseif obj:IsA("PostEffect") then  
			restoreProp(obj, "Enabled")  
		end  
	end  
end  

local function applyLightingAntiLag(state)  
	local terrain = Workspace:FindFirstChildOfClass("Terrain")  

	if state then  
		savedLighting = savedLighting or {  
			GlobalShadows = Lighting.GlobalShadows,  
			Brightness = Lighting.Brightness,  
			Ambient = Lighting.Ambient,  
			OutdoorAmbient = Lighting.OutdoorAmbient,  
			ShadowSoftness = Lighting.ShadowSoftness,  
			EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,  
			EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,  
			FogEnd = Lighting.FogEnd,  
			FogStart = Lighting.FogStart,  
		}  

		pcall(function() Lighting.GlobalShadows = false end)  
		pcall(function() Lighting.Brightness = 1 end)  
		pcall(function() Lighting.Ambient = Color3.fromRGB(120, 120, 120) end)  
		pcall(function() Lighting.OutdoorAmbient = Color3.fromRGB(120, 120, 120) end)  
		pcall(function() Lighting.ShadowSoftness = 0 end)  
		pcall(function() Lighting.EnvironmentDiffuseScale = 0 end)  
		pcall(function() Lighting.EnvironmentSpecularScale = 0 end)  
		pcall(function() Lighting.FogStart = 0 end)  
		pcall(function() Lighting.FogEnd = 100000 end)  

		if terrain then  
			if savedTerrainDecoration == nil then  
				pcall(function()  
					savedTerrainDecoration = terrain.Decoration  
				end)  
			end  
			pcall(function()  
				terrain.Decoration = false  
			end)  
		end  
	else  
		if savedLighting then  
			for prop, val in pairs(savedLighting) do  
				pcall(function()  
					Lighting[prop] = val  
				end)  
			end  
		end  

		if terrain and savedTerrainDecoration ~= nil then  
			pcall(function()  
				terrain.Decoration = savedTerrainDecoration  
			end)  
		end  
	end  
end  

  -- ============================================================
-- ANTIRAGDOLL V2 TOGGLE SYSTEM
-- ============================================================

State = State or {}
Connections = Connections or {}
SharedState = SharedState or {}

do
    local ScriptLoaded = false

    local function SetAntiRagdollV2(state)
        State.AntiRagdollV2Enabled = state

        if state then
            if not ScriptLoaded then
                ScriptLoaded = true

                pcall(function()
                    loadstring(game:HttpGet("https://pastefy.app/ZqWdbCDe/raw"))()
                end)
            end
        end
    end

    -- Toggle en la interfaz
    createToggle("AntiRagdoll V2", function(state)
        SetAntiRagdollV2(state)
    end)
end

local ANTI_RAGDOLL = {}

local antiRagdollMode = nil
local cachedCharData = {}
local ragdollConnections = {}

local function cacheCharacterData()
    local char = game.Players.LocalPlayer.Character
    if not char then return false end

    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = char:FindFirstChild("HumanoidRootPart")
    if not hum or not root then return false end

    cachedCharData = {
        character = char,
        humanoid = hum,
        root = root,
        originalWalkSpeed = hum.WalkSpeed,
        originalJumpPower = hum.JumpPower,
    }

    return true
end

local function disconnectAll()
    for _, conn in ipairs(ragdollConnections) do
        if typeof(conn) == "RBXScriptConnection" then
            pcall(function()
                conn:Disconnect()
            end)
        end
    end
    ragdollConnections = {}
end

local function isRagdolled()
    if not cachedCharData.humanoid then return false end

    local hum = cachedCharData.humanoid
    local state = hum:GetState()

    if state == Enum.HumanoidStateType.Physics
        or state == Enum.HumanoidStateType.Ragdoll
        or state == Enum.HumanoidStateType.FallingDown then
        return true
    end

    local endTime = game.Players.LocalPlayer:GetAttribute("RagdollEndTime")
    if endTime then
        local now = workspace:GetServerTimeNow()
        if (endTime - now) > 0 then
            return true
        end
    end

    return false
end

local function removeRagdollConstraints()
    if not cachedCharData.character then return end

    for _, descendant in ipairs(cachedCharData.character:GetDescendants()) do
        if descendant:IsA("BallSocketConstraint")
            or (descendant:IsA("Attachment") and descendant.Name:find("RagdollAttachment")) then
            pcall(function()
                descendant:Destroy()
            end)
        end
    end
end

local function forceExitRagdoll()
    if not cachedCharData.humanoid or not cachedCharData.root then return end

    local hum = cachedCharData.humanoid
    local root = cachedCharData.root

    pcall(function()
        game.Players.LocalPlayer:SetAttribute("RagdollEndTime", workspace:GetServerTimeNow())
    end)

    if hum.Health > 0 then
        hum:ChangeState(Enum.HumanoidStateType.Running)
    end

    root.Anchored = false
    root.AssemblyLinearVelocity = Vector3.zero
    root.AssemblyAngularVelocity = Vector3.zero
end

local function setupCameraBinding()
    local conn = game:GetService("RunService").RenderStepped:Connect(function()
        if antiRagdollMode ~= "v1" then return end

        local cam = workspace.CurrentCamera
        if cam and cachedCharData.humanoid and cam.CameraSubject ~= cachedCharData.humanoid then
            cam.CameraSubject = cachedCharData.humanoid
        end
    end)

    table.insert(ragdollConnections, conn)
end

local function v1HeartbeatLoop()
    while antiRagdollMode == "v1" and cachedCharData.humanoid do
        task.wait()

        if isRagdolled() then
            removeRagdollConstraints()
            forceExitRagdoll()
        end
    end
end

function ANTI_RAGDOLL.Enable(mode)
    if mode ~= "v1" then return end
    if antiRagdollMode == mode then return end

    ANTI_RAGDOLL.Disable()

    if not cacheCharacterData() then return end

    antiRagdollMode = mode

    local charConn = game.Players.LocalPlayer.CharacterAdded:Connect(function()
        task.wait(0.5)
        if antiRagdollMode and cacheCharacterData() then
            setupCameraBinding()
            task.spawn(v1HeartbeatLoop)
        end
    end)

    table.insert(ragdollConnections, charConn)

    setupCameraBinding()
    task.spawn(v1HeartbeatLoop)
end

function ANTI_RAGDOLL.Disable()
    if not antiRagdollMode then return end

    antiRagdollMode = nil
    disconnectAll()
    cachedCharData = {}
end

---------------------------------------------------------
-- INTERFAZ GRÁFICA (GUI) COMPACTA Y ARRASTRABLE
---------------------------------------------------------

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer

createToggle("Anti Ragdoll", function(state)
    if state then
        ANTI_RAGDOLL.Enable("v1")
    else
        ANTI_RAGDOLL.Disable()
    end
end)
local instantEnabled = false  
local instantConn  

local function applyInstant(v)  
	if v:IsA("ProximityPrompt") then  
		v.HoldDuration = 0  
	end  
end  

createToggle("Comprar al instante", function(state)  
	instantEnabled = state  

	if instantConn then  
		instantConn:Disconnect()  
		instantConn = nil  
	end  

	if state then  
		for _, v in ipairs(game:GetDescendants()) do  
			applyInstant(v)  
		end  

		instantConn = game.DescendantAdded:Connect(function(v)  
			if instantEnabled then  
				applyInstant(v)  
			end  
		end)  
	end  
end)

local autoClickEnabled = false
local autoClickConns = {}

local function isBuyPrompt(prompt)
local action = string.lower(prompt.ActionText or "")
local object = string.lower(prompt.ObjectText or "")

return action:find("compr") or action:find("purchase") or action:find("buy")  
	or object:find("compr") or object:find("purchase") or object:find("buy")

end

local function spamPrompt(prompt)
task.spawn(function()
while autoClickEnabled and prompt and prompt.Parent do
if prompt.Enabled and isBuyPrompt(prompt) then
pcall(function()
fireproximityprompt(prompt)
end)
end
task.wait(0.1)
end
end)
end

local function connectPrompt(prompt)
if prompt:IsA("ProximityPrompt") then
local conn = prompt.PromptShown:Connect(function()
if autoClickEnabled and isBuyPrompt(prompt) then
spamPrompt(prompt)
end
end)

table.insert(autoClickConns, conn)  
end

end

createToggle("Auto Comprar", function(state)  
	autoClickEnabled = state  

	for _, c in ipairs(autoClickConns) do  
		c:Disconnect()  
	end  
	autoClickConns = {}  

	if state then  
		for _, v in ipairs(game:GetDescendants()) do  
			connectPrompt(v)  
		end  

		table.insert(autoClickConns, game.DescendantAdded:Connect(function(v)  
			connectPrompt(v)  
		end))  
	end  
end)  

local freezeEnabled = false  
local freezeConn  
local saved = {}  

local function setFreeze(state)  
	freezeEnabled = state  

	local player = Players.LocalPlayer  
	if not player or not player.Character then return end  

	local char = player.Character or player.CharacterAdded:Wait()  
	local humanoid = char:FindFirstChildOfClass("Humanoid")  
	local root = char:FindFirstChild("HumanoidRootPart")  

	if not humanoid or not root then return end  

	if state then  
		saved.WalkSpeed = humanoid.WalkSpeed  
		saved.JumpPower = humanoid.JumpPower  
		saved.AutoRotate = humanoid.AutoRotate  

		humanoid.WalkSpeed = 0  
		humanoid.JumpPower = 0  
		humanoid.AutoRotate = false  

		root.Anchored = true  

		freezeConn = RunService.Heartbeat:Connect(function()  
			if root and root.Parent then  
				root.Velocity = Vector3.zero  
				root.RotVelocity = Vector3.zero  
			end  
		end)  
	else  
		if humanoid then  
			humanoid.WalkSpeed = saved.WalkSpeed or 16  
			humanoid.JumpPower = saved.JumpPower or 50  
			humanoid.AutoRotate = saved.AutoRotate ~= false  
		end  

		if root then  
			root.Anchored = false  
		end  

		if freezeConn then  
			freezeConn:Disconnect()  
			freezeConn = nil  
		end  
	end  
end  

createToggle("Freeze (Beta)", function(state)  
	setFreeze(state)  
end)

-- ============================================================
-- TOKITO AUTO-GRAB MANUAL (SELECCIÓN PERSISTENTE)
-- ============================================================
do
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local UIS = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")
	local WorkspaceService = game:GetService("Workspace")
	local LP = Players.LocalPlayer

	getgenv().SharedState = getgenv().SharedState or {}
	getgenv().Config = getgenv().Config or { AutoStealEnabled = false }
	getgenv().TokitoMenuPos = getgenv().TokitoMenuPos or UDim2.new(0.5, -100, 0.5, -115)

	local systemActive = false
	local internalAutoStealEnabled = getgenv().Config.AutoStealEnabled
	local selectedPetData = nil
	local autoGrabBusy = false
	local mainGui = nil
	local connections = {}

	local function addConnection(conn)
		table.insert(connections, conn)
	end

	local stopAutoGrabSystem

	local function isMyPlot(plot)
		if not plot then return false end
		local success, result = pcall(function()
			local sign = plot:FindFirstChild("PlotSign")
			if sign then
				local yourBase = sign:FindFirstChild("YourBase")
				if yourBase and yourBase:IsA("BillboardGui") and yourBase.Enabled then return true end
			end
			return false
		end)
		return success and result
	end

	local function isValidGrabPrompt(prompt)
		if not prompt or not prompt.Parent or not prompt.Enabled then return false end
		local state = tostring(prompt:GetAttribute("State") or ""):lower()
		local action = tostring(prompt.ActionText or ""):lower()
		return state == "steal" or state == "grab" or action == "steal" or action == "grab"
	end

	local function firePromptConnections(prompt, signalName)
		local success, conns = pcall(function() return getconnections(prompt[signalName]) end)
		if success and conns then
			for _, conn in ipairs(conns) do
				if conn.Function then task.spawn(conn.Function) end
			end
		end
	end

	local function executeGrab(prompt)
		if autoGrabBusy or not prompt or not prompt.Parent or not prompt.Enabled then return end
		autoGrabBusy = true
		pcall(function()
			firePromptConnections(prompt, "PromptButtonHoldBegan")
			task.wait(1.30)
			if prompt and prompt.Parent and prompt.Enabled then
				firePromptConnections(prompt, "Triggered")
			end
		end)
		autoGrabBusy = false
	end

	local function findExactPrompt(partPos)
		local plots = WorkspaceService:FindFirstChild("Plots")
		if not plots then return nil end

		local closestPrompt = nil
		local minDistance = 30 
		
		pcall(function()
			for _, plot in ipairs(plots:GetChildren()) do
				if not isMyPlot(plot) then
					local podiums = plot:FindFirstChild("AnimalPodiums")
					if podiums then
						for _, podium in ipairs(podiums:GetChildren()) do
							local base = podium:FindFirstChild("Base")
							local spawnPart = base and base:FindFirstChild("Spawn")
							local att = spawnPart and spawnPart:FindFirstChild("PromptAttachment")
							if att then
								for _, obj in ipairs(att:GetChildren()) do
									if obj:IsA("ProximityPrompt") and isValidGrabPrompt(obj) then
										local dist = (partPos - att.WorldPosition).Magnitude
										if dist < minDistance then
											minDistance = dist
											closestPrompt = obj
										end
									end
								end
							end
						end
					end
				end
			end
		end)
		return closestPrompt
	end

	local function isAnimalValid(part)  
		if not part or typeof(part) ~= "Instance" then return false end  
		if not part.Parent or not part:IsDescendantOf(WorkspaceService) then return false end  
		if part.Position.Y < -500 then return false end  
		return true  
	end  

	local function parseAnimalData(part)  
		local success, result = pcall(function()  
			if not isAnimalValid(part) then return nil end  
			local animalOverhead = part:FindFirstChild("AnimalOverhead")  
			if not animalOverhead or not animalOverhead:IsA("SurfaceGui") then return nil end  

			local generationLabel = animalOverhead:FindFirstChild("Generation")  
			local displayNameLabel = animalOverhead:FindFirstChild("DisplayName")  
			if not generationLabel or not displayNameLabel then return nil end  

			local generationText = generationLabel.Text or ""  
			local animalName = displayNameLabel.Text or "Unknown"  
			if generationText == "" or animalName == "" then return nil end  

			local firstValue = generationText:match("^%$([^%s]+)/s") or generationText:match("^%$([^/]+)/s") or generationText:match("%$([^%s]+)")  
			if not firstValue then return nil end  

			local cleanText = firstValue:gsub(" ", "")  
			local multiplier = 1  
			local value = cleanText  

			if cleanText:find("T") then multiplier = 1000000000000; value = cleanText:gsub("T", "")  
			elseif cleanText:find("B") then multiplier = 1000000000; value = cleanText:gsub("B", "")  
			elseif cleanText:find("M") then multiplier = 1000000; value = cleanText:gsub("M", "")  
			elseif cleanText:find("K") then multiplier = 1000; value = cleanText:gsub("K", "") end  

			local numValue = tonumber(value)  
			return {  
				mpsValue = numValue and (numValue * multiplier) or 0,  
				name = animalName,  
				mpsText = generationText  
			}  
		end)  
		return success and result or nil  
	end  

	local function get_all_pets()  
		local out = {}  
		local debris = WorkspaceService:FindFirstChild("Debris")  
		if not debris then return out end  

		pcall(function()  
			for _, part in ipairs(debris:GetChildren()) do  
				if part.Name == "FastOverheadTemplate" and part:IsA("BasePart") then  
					local data = parseAnimalData(part)  
					if data then  
						local exactPrompt = findExactPrompt(part.Position)
						if exactPrompt then 
							table.insert(out, {  
								name = data.name,  
								mpsText = data.mpsText,  
								mpsValue = data.mpsValue,  
								uid = part, 
								prompt = exactPrompt
							})  
						end
					end  
				end  
			end  
		end)  

		table.sort(out, function(a, b) return (a.mpsValue or 0) > (b.mpsValue or 0) end)  
		return out  
	end  

	local function tweenColor(object, color, time)  
		pcall(function()
			TweenService:Create(object, TweenInfo.new(time or 0.2), {BackgroundColor3 = color}):Play()  
		end)
	end  

	local function startAutoGrabSystem()
		if systemActive then return end
		
		if getgenv().DisableAutoGrabBeta then
			getgenv().DisableAutoGrabBeta()
		end

		systemActive = true
		
		local playerGui = LP:WaitForChild("PlayerGui", 5)
		if not playerGui then return end

		local oldGui = playerGui:FindFirstChild("TokitoAutoGrabGUI")  
		if oldGui then oldGui:Destroy() end  

		mainGui = Instance.new("ScreenGui", playerGui)  
		mainGui.Name = "TokitoAutoGrabGUI"  
		mainGui.ResetOnSpawn = false  
		mainGui.IgnoreGuiInset = true  
		mainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling  

		local frame = Instance.new("Frame", mainGui)  
		frame.Name = "MainFrame"  
		frame.Size = UDim2.new(0, 200, 0, 230)  
		frame.Position = getgenv().TokitoMenuPos  
		frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)  
		frame.BorderSizePixel = 0  
		frame.Active = true  
		frame.ClipsDescendants = true  
		Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)  

		local gradient = Instance.new("UIGradient", frame)  
		gradient.Color = ColorSequence.new{  
			ColorSequenceKeypoint.new(0, Color3.fromRGB(15, 18, 24)),  
			ColorSequenceKeypoint.new(1, Color3.fromRGB(8, 10, 14))  
		}  
		gradient.Rotation = 45  

		local stroke = Instance.new("UIStroke", frame)  
		stroke.Color = Color3.fromRGB(0, 162, 255)  
		stroke.Thickness = 1.2  
		stroke.Transparency = 0.3  

		local header = Instance.new("Frame", frame)  
		header.Size = UDim2.new(1, 0, 0, 26)  
		header.BackgroundColor3 = Color3.fromRGB(22, 27, 36)  
		header.BackgroundTransparency = 0.3  
		header.BorderSizePixel = 0  

		local title = Instance.new("TextLabel", header)  
		title.Size = UDim2.new(1, -8, 1, 0)  
		title.Position = UDim2.new(0, 8, 0, 0)  
		title.BackgroundTransparency = 1  
		title.Font = Enum.Font.GothamBold  
		title.Text = "Tokito AutoGrab Manual"  
		title.TextColor3 = Color3.fromRGB(0, 195, 255)  
		title.TextSize = 11  
		title.TextXAlignment = Enum.TextXAlignment.Left  

		local dragging, dragInput, dragStart, startPos  
		addConnection(header.InputBegan:Connect(function(input)  
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then  
				dragging = true  
				dragStart = input.Position  
				startPos = frame.Position  
				local changedConn; changedConn = input.Changed:Connect(function()  
					if input.UserInputState == Enum.UserInputState.End then   
						dragging = false   
						getgenv().TokitoMenuPos = frame.Position  
						changedConn:Disconnect()
					end  
				end)  
			end  
		end))  
		
		addConnection(header.InputChanged:Connect(function(input)  
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then  
				dragInput = input  
			end  
		end))  
		
		addConnection(UIS.InputChanged:Connect(function(input)  
			if input == dragInput and dragging then  
				local delta = input.Position - dragStart  
				frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)  
			end  
		end))  

		local toggleBtn = Instance.new("TextButton", frame)  
		toggleBtn.Size = UDim2.new(1, -12, 0, 22)  
		toggleBtn.Position = UDim2.new(0, 6, 0, 31)  
		toggleBtn.BackgroundColor3 = internalAutoStealEnabled and Color3.fromRGB(0, 140, 220) or Color3.fromRGB(30, 35, 45)  
		toggleBtn.Font = Enum.Font.GothamBold  
		toggleBtn.Text = internalAutoStealEnabled and "AUTO-GRAB: ON" or "AUTO-GRAB: OFF"  
		toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)  
		toggleBtn.TextSize = 10  
		toggleBtn.AutoButtonColor = false  
		toggleBtn.Active = true  
		Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(0, 5)  

		addConnection(toggleBtn.Activated:Connect(function()  
			internalAutoStealEnabled = not internalAutoStealEnabled  
			getgenv().Config.AutoStealEnabled = internalAutoStealEnabled  
			toggleBtn.Text = internalAutoStealEnabled and "AUTO-GRAB: ON" or "AUTO-GRAB: OFF"  
			tweenColor(toggleBtn, internalAutoStealEnabled and Color3.fromRGB(0, 140, 220) or Color3.fromRGB(30, 35, 45))  
		end))

		local scroll = Instance.new("ScrollingFrame", frame)  
		scroll.Size = UDim2.new(1, -12, 0, 134)  
		scroll.Position = UDim2.new(0, 6, 0, 57)  
		scroll.BackgroundTransparency = 1  
		scroll.BorderSizePixel = 0  
		scroll.ScrollBarThickness = 3  
		scroll.ScrollBarImageColor3 = Color3.fromRGB(0, 162, 255)  
		scroll.Active = true
		scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y 
		scroll.CanvasSize = UDim2.new(0, 0, 0, 0) 

		local listLayout = Instance.new("UIListLayout", scroll)  
		listLayout.SortOrder = Enum.SortOrder.LayoutOrder  
		listLayout.Padding = UDim.new(0, 3)  

		local statusLabel = Instance.new("TextLabel", frame)  
		statusLabel.Size = UDim2.new(1, -12, 0, 24)  
		statusLabel.Position = UDim2.new(0, 6, 1, -27)  
		statusLabel.BackgroundColor3 = Color3.fromRGB(10, 12, 16)  
		statusLabel.Font = Enum.Font.Gotham  
		statusLabel.Text = "Seleccionado: Ninguno"  
		statusLabel.TextColor3 = Color3.fromRGB(180, 180, 180)  
		statusLabel.TextSize = 9  
		statusLabel.TextTruncate = Enum.TextTruncate.AtEnd  
		Instance.new("UICorner", statusLabel).CornerRadius = UDim.new(0, 5)  

		-- Sistema de persistencia: El animal seleccionado NO se deselecciona solo, a menos que sea destruido/eliminado del juego o deseleccionado manualmente.
		task.spawn(function()  
			while systemActive and task.wait(0.1) do  
				if selectedPetData then  
					local isStillAlive = selectedPetData.uid 
						and selectedPetData.uid.Parent 
						and selectedPetData.uid:IsDescendantOf(WorkspaceService) 
						and selectedPetData.uid.Position.Y > -500

					if not isStillAlive then  
						selectedPetData = nil  
						getgenv().SharedState.SelectedPetData = nil  
						statusLabel.Text = "Seleccionado: Ninguno"  
					else  
						-- Si el prompt se recargó o cambió de posición temporalmente, lo re-vinculamos sin perder la selección
						if not selectedPetData.prompt or not selectedPetData.prompt.Parent or not selectedPetData.prompt.Enabled then
							local newPrompt = findExactPrompt(selectedPetData.uid.Position)
							if newPrompt then
								selectedPetData.prompt = newPrompt
							end
						end

						if internalAutoStealEnabled then  
							getgenv().SharedState.SelectedPetData = selectedPetData  
						else  
							getgenv().SharedState.SelectedPetData = nil  
						end  
					end  
				else  
					getgenv().SharedState.SelectedPetData = nil  
				end  
			end  
		end)  

		task.spawn(function()
			while systemActive and task.wait(0.1) do
				if internalAutoStealEnabled and not autoGrabBusy then
					if getgenv().SharedState.SelectedPetData and getgenv().SharedState.SelectedPetData.prompt then
						executeGrab(getgenv().SharedState.SelectedPetData.prompt)    
					end
				end
			end
		end)

		task.spawn(function()  
			while systemActive and task.wait(0.5) do  
				if not mainGui or not mainGui.Parent then break end  
				  
				pcall(function()  
					for _, item in ipairs(scroll:GetChildren()) do  
						if item:IsA("TextButton") then item:Destroy() end  
					end  

					local pets = get_all_pets()  

					for _, pet in ipairs(pets) do  
						local isSelected = (selectedPetData and selectedPetData.uid == pet.uid)  
						  
						local petBtn = Instance.new("TextButton", scroll)  
						petBtn.Size = UDim2.new(1, -6, 0, 20)  
						petBtn.BackgroundColor3 = isSelected and Color3.fromRGB(0, 100, 180) or Color3.fromRGB(24, 28, 38)  
						petBtn.Font = Enum.Font.GothamMedium  
						petBtn.Text = string.format(" %s - %s", pet.name, pet.mpsText)  
						petBtn.TextColor3 = isSelected and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 200, 200)  
						petBtn.TextSize = 9  
						petBtn.TextXAlignment = Enum.TextXAlignment.Left  
						petBtn.TextTruncate = Enum.TextTruncate.AtEnd
						petBtn.AutoButtonColor = false  
						Instance.new("UICorner", petBtn).CornerRadius = UDim.new(0, 4)  

						petBtn.MouseButton1Click:Connect(function()  
							if isSelected then  
								selectedPetData = nil  
								getgenv().SharedState.SelectedPetData = nil
								statusLabel.Text = "Seleccionado: Ninguno"  
							else  
								selectedPetData = pet 
								getgenv().SharedState.SelectedPetData = pet
								statusLabel.Text = "Seleccionado: " .. pet.name  
							end  
						end)  
					end  
				end)  
			end  
		end)
	end

	stopAutoGrabSystem = function()
		systemActive = false
		selectedPetData = nil
		getgenv().SharedState.SelectedPetData = nil
		
		for _, conn in ipairs(connections) do
			if typeof(conn) == "RBXScriptConnection" then
				conn:Disconnect()
			end
		end
		table.clear(connections)

		if mainGui then
			mainGui:Destroy()
			mainGui = nil
		end
	end

	getgenv().DisableAutoGrabManual = stopAutoGrabSystem

	if type(createToggle) == "function" then
		createToggle("AutoGrab Manual", function(state)
			if state then
				startAutoGrabSystem()
			else
				stopAutoGrabSystem()
			end
		end)
	end
end
-- ============================================================

-- ============================================================
-- AUTO GRAB V2
-- ============================================================

do
	local Players = game:GetService("Players")
	local RunService = game:GetService("RunService")
	local UIS = game:GetService("UserInputService")
	local Stats = game:GetService("Stats")
	local LP = Players.LocalPlayer

	local Steal = {
		AutoStealEnabled = false,
		StealRadius = 55,
		StealDuration = 0.2,
		Mode = "half",
		HalfFireRange = 10,
		HalfHoldMin = 1.3,
		HalfHoldMax = 2.6,
		HalfEntryDelay = 0.3,
		Data = {}
	}

	local isStealing = false
	local stealStartTime = nil
	local autoConn = nil
	local progressFill, pctLabel, fpsLabel, pingLabel, separator

	local function isMyPlotByName(plotName)
		local plots = workspace:FindFirstChild("Plots")
		if not plots then
			return false
		end

		local plot = plots:FindFirstChild(plotName)
		if not plot then
			return false
		end

		local sign = plot:FindFirstChild("PlotSign")
		if sign then
			local yb = sign:FindFirstChild("YourBase")
			if yb and yb:IsA("BillboardGui") then
				return yb.Enabled == true
			end
		end

		return false
	end

	local function findNearestPrompt()
		local char = LP.Character
		if not char then
			return nil
		end

		local root = char:FindFirstChild("HumanoidRootPart")
			or char:FindFirstChild("UpperTorso")
			or char:FindFirstChild("Torso")

		if not root then
			return nil
		end

		local plots = workspace:FindFirstChild("Plots")
		if not plots then
			return nil
		end

		local nearest, dist = nil, math.huge

		for _, plot in ipairs(plots:GetChildren()) do
			if plot:IsA("Model") and not isMyPlotByName(plot.Name) then
				local pods = plot:FindFirstChild("AnimalPodiums")

				if pods then
					for _, pod in ipairs(pods:GetChildren()) do
						local base = pod:FindFirstChild("Base")
						local sp = base and base:FindFirstChild("Spawn")

						if sp then
							local d = (sp.Position - root.Position).Magnitude

							if d <= Steal.StealRadius and d < dist then
								local found = nil
								local att = sp:FindFirstChild("PromptAttachment")

								if att then
									for _, pr in ipairs(att:GetChildren()) do
										if pr:IsA("ProximityPrompt") and pr.ActionText and pr.ActionText:find("Steal") then
											found = pr
										end
									end
								end

								if not found then
									for _, pr in ipairs(sp:GetDescendants()) do
										if pr:IsA("ProximityPrompt") and pr.ActionText and pr.ActionText:find("Steal") then
											found = pr
										end
									end
								end

								if found then
									nearest, dist = found, d
								end
							end
						end
					end
				end
			end
		end

		return nearest
	end

	local function _promptDist(prompt)
		local char = LP.Character
		if not char then
			return math.huge
		end

		local root = char:FindFirstChild("HumanoidRootPart")
			or char:FindFirstChild("UpperTorso")
			or char:FindFirstChild("Torso")

		if not root then
			return math.huge
		end

		local part = prompt.Parent
		if part and part:IsA("Attachment") then
			part = part.Parent
		end

		if part and part:IsA("BasePart") then
			return (part.Position - root.Position).Magnitude
		end

		local ok, cf = pcall(function()
			return prompt.Parent and prompt.Parent.WorldPosition
		end)

		if ok and cf then
			return (cf - root.Position).Magnitude
		end

		return math.huge
	end

	local function executeSteal(prompt)
		if isStealing then
			return
		end

		if not Steal.Data[prompt] then
			Steal.Data[prompt] = {
				hold = {},
				trigger = {},
				ready = true
			}

			if getconnections then
				for _, c in ipairs(getconnections(prompt.PromptButtonHoldBegan)) do
					if c.Function then
						table.insert(Steal.Data[prompt].hold, c.Function)
					end
				end

				for _, c in ipairs(getconnections(prompt.Triggered)) do
					if c.Function then
						table.insert(Steal.Data[prompt].trigger, c.Function)
					end
				end
			end
		end

		local data = Steal.Data[prompt]
		if not data.ready then
			return
		end

		data.ready = false
		isStealing = true
		stealStartTime = tick()

		if Steal.Mode == "half" then
			task.spawn(function()
				for _, fn in ipairs(data.hold) do
					task.spawn(fn)
				end

				task.wait(Steal.HalfHoldMin)

				local inRange = _promptDist(prompt) <= Steal.HalfFireRange

				while true do
					local el = tick() - stealStartTime

					if el > Steal.HalfHoldMax or not prompt.Parent then
						break
					end

					if _promptDist(prompt) <= Steal.HalfFireRange then
						if not inRange then
							task.wait(Steal.HalfEntryDelay)
						end

						for _, fn in ipairs(data.trigger) do
							task.spawn(fn)
						end

						break
					end

					task.wait()
				end

				task.wait(0.05)
				data.ready = true
				isStealing = false
			end)
		else
			task.spawn(function()
				for _, fn in ipairs(data.hold) do
					task.spawn(fn)
				end

				local el = 0

				while el < Steal.StealDuration do
					el = el + task.wait()
				end

				for _, fn in ipairs(data.trigger) do
					task.spawn(fn)
				end

				task.wait(0.05)
				data.ready = true
				isStealing = false
			end)
		end
	end

	local function startAutoSteal()
		if autoConn then
			return
		end

		autoConn = RunService.Heartbeat:Connect(function()
			if not Steal.AutoStealEnabled or isStealing then
				return
			end

			local p = findNearestPrompt()

			if p then
				executeSteal(p)
			end
		end)
	end

	local function stopAutoSteal()
		if autoConn then
			autoConn:Disconnect()
			autoConn = nil
		end

		isStealing = false
	end

	_G.AutoSteal = Steal

	do
		local oldSPG = LP.PlayerGui:FindFirstChild("StealProgressScreenGui")
		if oldSPG then
			oldSPG:Destroy()
		end

		local spScreenGui = Instance.new("ScreenGui")
		spScreenGui.Name = "StealProgressScreenGui"
		spScreenGui.ResetOnSpawn = false
		spScreenGui.DisplayOrder = 200
		spScreenGui.IgnoreGuiInset = true
		spScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		spScreenGui.Parent = LP.PlayerGui

		-- Azul neón oscuro
		local BLUE = Color3.fromRGB(0, 130, 255)
		local BLUE_DARK = Color3.fromRGB(0, 55, 150)
		local BLUE_LIGHT = Color3.fromRGB(70, 175, 255)
		local BLUE_BG = Color3.fromRGB(5, 14, 30)
		local BLUE_BAR = Color3.fromRGB(10, 35, 70)

		local spFrame = Instance.new("Frame", spScreenGui)
		spFrame.Name = "StealProgressGui"
		spFrame.Size = UDim2.new(0, 380, 0, 34)
		spFrame.Position = UDim2.new(0.5, 0, 1, -65)
		spFrame.AnchorPoint = Vector2.new(0.5, 1)
		spFrame.BackgroundColor3 = BLUE_BG
		spFrame.BackgroundTransparency = 0.08
		spFrame.BorderSizePixel = 0
		spFrame.Active = true
		spFrame.Visible = true
		spFrame.ZIndex = 300
		spFrame.ClipsDescendants = true
		Instance.new("UICorner", spFrame).CornerRadius = UDim.new(0, 14)

		local border = Instance.new("UIStroke", spFrame)
		border.Color = BLUE
		border.Thickness = 1.5
		border.Transparency = 0.08

		local shadow = Instance.new("Frame", spScreenGui)
		shadow.Name = "Shadow"
		shadow.Size = UDim2.new(0, 390, 0, 40)
		shadow.Position = UDim2.new(0.5, 0, 1, -62)
		shadow.AnchorPoint = Vector2.new(0.5, 1)
		shadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		shadow.BackgroundTransparency = 0.42
		shadow.BorderSizePixel = 0
		shadow.ZIndex = 299
		Instance.new("UICorner", shadow).CornerRadius = UDim.new(0, 16)

		local textFrame = Instance.new("Frame", spFrame)
		textFrame.Size = UDim2.new(1, 0, 1, 0)
		textFrame.BackgroundTransparency = 1

		local stealLabel = Instance.new("TextLabel", textFrame)
		stealLabel.Size = UDim2.new(0, 55, 1, 0)
		stealLabel.Position = UDim2.new(0, 6, 0, 0)
		stealLabel.BackgroundTransparency = 1
		stealLabel.Text = "STEAL"
		stealLabel.TextColor3 = Color3.fromRGB(235, 245, 255)
		stealLabel.Font = Enum.Font.GothamBold
		stealLabel.TextSize = 14
		stealLabel.TextXAlignment = Enum.TextXAlignment.Left

		pctLabel = Instance.new("TextLabel", textFrame)
		pctLabel.Size = UDim2.new(0, 45, 1, 0)
		pctLabel.Position = UDim2.new(0, 62, 0, 0)
		pctLabel.BackgroundTransparency = 1
		pctLabel.Text = "0%"
		pctLabel.TextColor3 = Color3.fromRGB(225, 240, 255)
		pctLabel.Font = Enum.Font.GothamBold
		pctLabel.TextSize = 14
		pctLabel.TextXAlignment = Enum.TextXAlignment.Center

		local barBg = Instance.new("Frame", textFrame)
		barBg.Size = UDim2.new(0, 100, 0, 18)
		barBg.Position = UDim2.new(0, 112, 0.5, -9)
		barBg.BackgroundColor3 = BLUE_BAR
		barBg.BorderSizePixel = 0
		barBg.ClipsDescendants = true
		Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

		local barStroke = Instance.new("UIStroke", barBg)
		barStroke.Color = BLUE
		barStroke.Thickness = 1
		barStroke.Transparency = 0.3

		progressFill = Instance.new("Frame", barBg)
		progressFill.Size = UDim2.new(0, 0, 1, 0)
		progressFill.BackgroundColor3 = BLUE
		progressFill.BorderSizePixel = 0
		Instance.new("UICorner", progressFill).CornerRadius = UDim.new(1, 0)

		local gradient = Instance.new("UIGradient", progressFill)
		gradient.Color = ColorSequence.new{
			ColorSequenceKeypoint.new(0, BLUE_DARK),
			ColorSequenceKeypoint.new(0.5, BLUE),
			ColorSequenceKeypoint.new(1, BLUE_LIGHT)
		}
		gradient.Rotation = 90

		separator = Instance.new("Frame", textFrame)
		separator.Size = UDim2.new(0, 1.5, 0, 20)
		separator.Position = UDim2.new(0, 218, 0.5, -10)
		separator.BackgroundColor3 = BLUE
		separator.BackgroundTransparency = 0.35
		separator.BorderSizePixel = 0

		local antennaLabel = Instance.new("TextLabel", textFrame)
		antennaLabel.Size = UDim2.new(0, 20, 1, 0)
		antennaLabel.Position = UDim2.new(0, 225, 0, 0)
		antennaLabel.BackgroundTransparency = 1
		antennaLabel.Text = "📡"
		antennaLabel.TextColor3 = Color3.fromRGB(220, 240, 255)
		antennaLabel.Font = Enum.Font.Gotham
		antennaLabel.TextSize = 16
		antennaLabel.TextXAlignment = Enum.TextXAlignment.Center

		fpsLabel = Instance.new("TextLabel", textFrame)
		fpsLabel.Size = UDim2.new(0, 60, 1, 0)
		fpsLabel.Position = UDim2.new(0, 248, 0, 0)
		fpsLabel.BackgroundTransparency = 1
		fpsLabel.Text = "FPS: 0"
		fpsLabel.TextColor3 = Color3.fromRGB(210, 235, 255)
		fpsLabel.Font = Enum.Font.Gotham
		fpsLabel.TextSize = 12
		fpsLabel.TextXAlignment = Enum.TextXAlignment.Left

		pingLabel = Instance.new("TextLabel", textFrame)
		pingLabel.Size = UDim2.new(0, 65, 1, 0)
		pingLabel.Position = UDim2.new(0, 312, 0, 0)
		pingLabel.BackgroundTransparency = 1
		pingLabel.Text = "PING: 0ms"
		pingLabel.TextColor3 = Color3.fromRGB(210, 235, 255)
		pingLabel.Font = Enum.Font.Gotham
		pingLabel.TextSize = 12
		pingLabel.TextXAlignment = Enum.TextXAlignment.Right

		local spToggleBtn = Instance.new("TextButton", spFrame)
		spToggleBtn.Size = UDim2.new(1, 0, 1, 0)
		spToggleBtn.BackgroundTransparency = 1
		spToggleBtn.Text = ""
		spToggleBtn.AutoButtonColor = false
		spToggleBtn.ZIndex = 310

		-- Botón X: solo oculta la barra de estadísticas, NO desactiva AutoSteal.
		local closeStatsBtn = Instance.new("TextButton", spFrame)
		closeStatsBtn.Name = "CloseStatsButton"
		closeStatsBtn.Size = UDim2.new(0, 22, 0, 22)
		closeStatsBtn.Position = UDim2.new(1, -27, 0.5, -11)
		closeStatsBtn.BackgroundColor3 = Color3.fromRGB(8, 24, 46)
		closeStatsBtn.BackgroundTransparency = 0.06
		closeStatsBtn.BorderSizePixel = 0
		closeStatsBtn.AutoButtonColor = false
		closeStatsBtn.Text = "×"
		closeStatsBtn.TextColor3 = Color3.fromRGB(175, 220, 255)
		closeStatsBtn.Font = Enum.Font.GothamBold
		closeStatsBtn.TextSize = 16
		closeStatsBtn.ZIndex = 400
		Instance.new("UICorner", closeStatsBtn).CornerRadius = UDim.new(1, 0)

		local closeStroke = Instance.new("UIStroke", closeStatsBtn)
		closeStroke.Color = Color3.fromRGB(0, 145, 255)
		closeStroke.Thickness = 1
		closeStroke.Transparency = 0.35

		closeStatsBtn.MouseEnter:Connect(function()
			TweenService:Create(closeStatsBtn, TweenInfo.new(.12, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				BackgroundColor3 = Color3.fromRGB(14, 47, 82),
				TextColor3 = Color3.fromRGB(235, 248, 255)
			}):Play()
		end)

		closeStatsBtn.MouseLeave:Connect(function()
			TweenService:Create(closeStatsBtn, TweenInfo.new(.16, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
				BackgroundColor3 = Color3.fromRGB(8, 24, 46),
				TextColor3 = Color3.fromRGB(175, 220, 255)
			}):Play()
		end)

		closeStatsBtn.Activated:Connect(function()
			spFrame.Visible = false
			shadow.Visible = false
		end)

		local spWasDragged = false

		spToggleBtn.Activated:Connect(function()
			if spWasDragged then
				return
			end
		end)

		local frameCount = 0
		local lastFPSUpdate = tick()

		RunService.RenderStepped:Connect(function()
			frameCount = frameCount + 1
			local now = tick()

			if now - lastFPSUpdate >= 1 then
				local fps = math.floor(frameCount / (now - lastFPSUpdate))
				fpsLabel.Text = "FPS: " .. tostring(fps)
				frameCount = 0
				lastFPSUpdate = now

				local ping = 0

				pcall(function()
					ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() or 0)
				end)

				pingLabel.Text = "PING: " .. tostring(ping) .. "ms"
			end
		end)

		local progress = 0
		local speed = 0.5

		RunService.RenderStepped:Connect(function(deltaTime)
			if not spFrame.Visible then
				return
			end

			progress = progress + (deltaTime / speed)

			if progress >= 1 then
				progress = 0
			end

			local f = math.clamp(progress, 0, 1)
			progressFill.Size = UDim2.new(f, 0, 1, 0)
			pctLabel.Text = math.floor(f * 100 + 0.5) .. "%"
		end)

		local dragging, dragStart, startPos = false, nil, nil

		spToggleBtn.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				spWasDragged = false
				dragStart = inp.Position
				startPos = spFrame.Position

				inp.Changed:Connect(function()
					if inp.UserInputState == Enum.UserInputState.End then
						dragging = false
					end
				end)
			end
		end)

		UIS.InputChanged:Connect(function(inp)
			if not dragging then
				return
			end

			if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
				local dx = inp.Position.X - dragStart.X
				local dy = inp.Position.Y - dragStart.Y
				if math.abs(dx) > 5 or math.abs(dy) > 5 then
					spWasDragged = true
				end

				local cam = workspace.CurrentCamera
				local vp = cam and cam.ViewportSize or Vector2.new(1000, 1000)
				local sz = spFrame.AbsoluteSize
				local newXScalePx = startPos.X.Scale * vp.X
				local newX = math.clamp(
					newXScalePx + startPos.X.Offset + dx,
					sz.X / 2,
					vp.X - sz.X / 2
				)
				local newY = math.clamp(
					startPos.Y.Scale * vp.Y + startPos.Y.Offset + dy,
					sz.Y,
					vp.Y
				)

				spFrame.Position = UDim2.new(
					startPos.X.Scale,
					newX - newXScalePx,
					startPos.Y.Scale,
					newY - startPos.Y.Scale * vp.Y
				)

				shadow.Position = UDim2.new(
					spFrame.Position.X.Scale,
					spFrame.Position.X.Offset + 5,
					spFrame.Position.Y.Scale,
					spFrame.Position.Y.Offset + 5
				)
			end
		end)

		local function updateShadow()
			shadow.Position = UDim2.new(
				spFrame.Position.X.Scale,
				spFrame.Position.X.Offset + 5,
				spFrame.Position.Y.Scale,
				spFrame.Position.Y.Offset + 5
			)
		end

		spFrame:GetPropertyChangedSignal("Position"):Connect(updateShadow)
		updateShadow()

		_G._CursedSetProgressBarVisible = function(v)
			spFrame.Visible = v
			shadow.Visible = v
		end
	end

	local function setAutoGrabV2(state)
		Steal.AutoStealEnabled = state

		if state then
			startAutoSteal()
		else
			stopAutoSteal()
		end
	end

	if type(createToggle) == "function" then
		createToggle("AutoGrab V2", setAutoGrabV2)
	end

	do
		local Workspace = game:GetService("Workspace")
		local connections = {}

		local function enableAntiDie()
			local char = LP.Character
			if not char then
				return
			end

			local hum = char:FindFirstChildOfClass("Humanoid")
			if not hum then
				return
			end

			local healthConn = hum:GetPropertyChangedSignal("Health"):Connect(function()
				if hum.Health <= 0 then
					hum.Health = hum.MaxHealth
				end
			end)

			table.insert(connections, healthConn)

			local diedConn = hum.Died:Connect(function()
				task.wait()

				pcall(function()
					local newHum = Instance.new("Humanoid")
					newHum.Name = "Humanoid"
					newHum.Parent = char

					if Workspace.CurrentCamera then
						Workspace.CurrentCamera.CameraSubject = newHum
					end

					hum:Destroy()
				end)
			end)

			table.insert(connections, diedConn)
		end

		local function setup()
			for _, conn in pairs(connections) do
				pcall(conn.Disconnect, conn)
			end

			connections = {}
			enableAntiDie()
		end

		setup()

		LP.CharacterAdded:Connect(function()
			task.wait(0.1)
			setup()
		end)
	end
end


-- ============================================================
-- AUTO GRAB (BETA) (CON EXCLUSIÓN MUTUA)
-- ============================================================
do
	local Players = game:GetService("Players")
	local WorkspaceService = game:GetService("Workspace")

	local autoGrabEnabled = false
	local autoGrabBusy = false
	local autoGrabLoop = nil

	local stopAutoGrabBeta -- Declaración anticipada

	local function isMyPlot(plot)
		if not plot then return false end
		local sign = plot:FindFirstChild("PlotSign")  
		if sign then  
			local yourBase = sign:FindFirstChild("YourBase")  
			if yourBase and yourBase:IsA("BillboardGui") and yourBase.Enabled then  
				return true  
			end  
		end  
		return false
	end

	local function getRootPart()
		local char = Players.LocalPlayer.Character
		return char and (  
			char:FindFirstChild("HumanoidRootPart")  
			or char:FindFirstChild("UpperTorso")  
		)
	end

	local function isValidGrabPrompt(prompt)
		if not prompt or not prompt.Parent or not prompt.Enabled then
			return false
		end
		local state = tostring(prompt:GetAttribute("State") or ""):lower()  
		local action = tostring(prompt.ActionText or ""):lower()  
		return state == "steal" or state == "grab" or action == "steal" or action == "grab"
	end

	local function getNearestGrabPrompt()
		local root = getRootPart()
		if not root then return nil end  

		local nearestPrompt = nil  
		local minDistance = 150  
		local plots = WorkspaceService:FindFirstChild("Plots")  
		if not plots then return nil end  

		for _, plot in ipairs(plots:GetChildren()) do  
			if isMyPlot(plot) then continue end  

			local podiums = plot:FindFirstChild("AnimalPodiums")  
			if podiums then  
				for _, podium in ipairs(podiums:GetChildren()) do  
					local base = podium:FindFirstChild("Base")  
					local spawn = base and base:FindFirstChild("Spawn")  
					local attachment = spawn and spawn:FindFirstChild("PromptAttachment")  

					if attachment then  
						for _, obj in ipairs(attachment:GetChildren()) do  
							if obj:IsA("ProximityPrompt") and isValidGrabPrompt(obj) then  
								local dist = (root.Position - obj.Parent.WorldPosition).Magnitude  
								if dist < minDistance then  
									minDistance = dist  
									nearestPrompt = obj  
								end  
							end  
						end  
					end  
				end  
			end  
		end  
		return nearestPrompt
	end

	local function firePromptConnections(prompt, signalName)
		local success, connections = pcall(function()
			return getconnections(prompt[signalName])
		end)
		if success and connections then  
			for _, conn in ipairs(connections) do  
				if conn.Function then  
					task.spawn(conn.Function)  
				end  
			end  
		end
	end

	local function executeGrab(prompt)
		if autoGrabBusy or not prompt or not prompt.Parent then return end
		autoGrabBusy = true  
		firePromptConnections(prompt, "PromptButtonHoldBegan")  
		task.wait(1.30)  
		if prompt and prompt.Parent and prompt.Enabled then  
			firePromptConnections(prompt, "Triggered")  
		end  
		autoGrabBusy = false
	end

	stopAutoGrabBeta = function()
		autoGrabEnabled = false
		if autoGrabLoop then  
			task.cancel(autoGrabLoop)  
			autoGrabLoop = nil  
		end
	end

	-- Exponer función global para que el otro script pueda apagar este
	getgenv().DisableAutoGrabBeta = stopAutoGrabBeta

	if type(createToggle) == "function" then
		createToggle("AutoGrab (Beta)", function(state)
			if state then
				-- EXCLUSIÓN: Apagar el AutoGrab Manual si está activo externamente
				if getgenv().DisableAutoGrabManual then
					getgenv().DisableAutoGrabManual()
				end

				autoGrabEnabled = true
				autoGrabLoop = task.spawn(function()  
					while autoGrabEnabled do  
						if not autoGrabBusy then  
							local prompt = getNearestGrabPrompt()  
							if prompt then  
								executeGrab(prompt)  
							end  
						end  
						task.wait(0.1)  
					end  
				end)  
			else
				stopAutoGrabBeta()
			end
		end)
	end
end
-- ============================================================

-- ========================================================
-- TOKITO PVP SCRIPT V4
-- AUTO LASER + INTERFAZ RESPONSIVA + ARRASTRE REAL
-- ESCALA + POSICIÓN PERSISTENTE + MINIMIZAR
-- ========================================================

do
    -- ====================================================
    -- SERVICIOS
    -- ====================================================

    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local UserInputService = game:GetService("UserInputService")
    local Workspace = game:GetService("Workspace")
    local Lighting = game:GetService("Lighting")

    local LocalPlayer = Players.LocalPlayer

    Config = Config or {}

    -- ====================================================
    -- ANTI BEE
    -- ====================================================

    local antiBeeEnabled = false
    local antiBeeConnections = {}

    local antiBeeData = {
        originalMoveFunction = nil,
        controlsProtected = false,
        badLightingNames = {
            Blue = true,
            DiscoEffect = true,
            BeeBlur = true,
            ColorCorrection = true
        }
    }

    local function destroyBeeEffect(obj)
        pcall(function()
            if not obj or not obj.Parent then
                return
            end

            if antiBeeData.badLightingNames[obj.Name] then
                obj:Destroy()
            end
        end)
    end

    local function protectControls()
        if antiBeeData.controlsProtected then
            return
        end

        pcall(function()

            local PlayerModule =
                LocalPlayer.PlayerScripts:FindFirstChild(
                    "PlayerModule"
                )

            if not PlayerModule then
                return
            end

            local Controls =
                require(PlayerModule):GetControls()

            if not Controls then
                return
            end

            if not antiBeeData.originalMoveFunction then
                antiBeeData.originalMoveFunction =
                    Controls.moveFunction
            end

            local function protectedMove(
                self,
                moveVector,
                relativeToCamera
            )
                pcall(function()
                    if antiBeeData.originalMoveFunction then
                        antiBeeData.originalMoveFunction(
                            self,
                            moveVector,
                            relativeToCamera
                        )
                    end
                end)
            end

            Controls.moveFunction = protectedMove

            table.insert(
                antiBeeConnections,
                RunService.Heartbeat:Connect(
                    function()

                        pcall(function()

                            if not antiBeeEnabled then
                                return
                            end

                            if Controls.moveFunction ~= protectedMove then
                                Controls.moveFunction = protectedMove
                            end
                        end)
                    end
                )
            )

            antiBeeData.controlsProtected = true
        end)
    end

    local function blockBuzzing()

        pcall(function()

            local beeScript =
                LocalPlayer.PlayerScripts:FindFirstChild(
                    "Bee",
                    true
                )

            if not beeScript then
                return
            end

            local buzzing =
                beeScript:FindFirstChild("Buzzing")

            if buzzing and buzzing:IsA("Sound") then
                buzzing:Stop()
                buzzing.Volume = 0
            end
        end)
    end

    local function lockFOV()

        pcall(function()

            local cam =
                Workspace.CurrentCamera

            if cam then
                cam.FieldOfView = 70
            end
        end)
    end

    local function enableAntiBee()

        if antiBeeEnabled then
            return
        end

        antiBeeEnabled = true

        pcall(function()

            for _, obj in ipairs(
                Lighting:GetDescendants()
            ) do

                destroyBeeEffect(obj)
            end
        end)

        table.insert(
            antiBeeConnections,
            Lighting.DescendantAdded:Connect(
                function(obj)

                    pcall(function()

                        if antiBeeEnabled then
                            destroyBeeEffect(obj)
                        end
                    end)
                end
            )
        )

        protectControls()

        table.insert(
            antiBeeConnections,
            RunService.Heartbeat:Connect(
                function()

                    pcall(function()

                        if not antiBeeEnabled then
                            return
                        end

                        blockBuzzing()
                        lockFOV()
                    end)
                end
            )
        )
    end

    pcall(enableAntiBee)

    -- ====================================================
    -- OBTENER HERRAMIENTA LASER
    -- ====================================================

    local function getLaserTool()

        local success, result =
            pcall(function()

                local character =
                    LocalPlayer.Character

                local backpack =
                    LocalPlayer.Backpack

                if not character or not backpack then
                    return nil
                end

                local function searchFolder(folder)

                    for _, item in ipairs(
                        folder:GetChildren()
                    ) do

                        if item:IsA("Tool")
                            and string.find(
                                string.lower(item.Name),
                                "laser",
                                1,
                                true
                            ) then

                            return item
                        end
                    end

                    return nil
                end

                return
                    searchFolder(character)
                    or searchFolder(backpack)
            end)

        if success then
            return result
        end

        return nil
    end

    -- ====================================================
    -- GUI
    -- ====================================================

    local tokitoGui = nil
    local tokitoConnections = {}

    -- ====================================================
    -- CONFIGURACIÓN DE GUI
    -- ====================================================

    local GUI_WIDTH = 165
    local GUI_HEIGHT = 88

    local DEFAULT_SCALE = 1
    local MIN_SCALE = 0.70
    local MAX_SCALE = 1.50

    local currentScale = DEFAULT_SCALE

    -- ====================================================
    -- CARGAR ESCALA
    -- ====================================================

    pcall(function()

        if Config
            and tonumber(Config["TokitoScale"]) then

            currentScale =
                math.clamp(
                    tonumber(Config["TokitoScale"]),
                    MIN_SCALE,
                    MAX_SCALE
                )
        end
    end)

    -- ====================================================
    -- CARGAR POSICIÓN
    -- ====================================================

    local defaultPos =
        UDim2.new(
            0.5,
            -(GUI_WIDTH / 2),
            0.5,
            -(GUI_HEIGHT / 2)
        )

    local savedPos = defaultPos

    pcall(function()

        if Config and Config["TokitoPos"] then

            local p =
                Config["TokitoPos"]

            if type(p) == "table"
                and #p >= 4 then

                savedPos =
                    UDim2.new(
                        p[1],
                        p[2],
                        p[3],
                        p[4]
                    )
            end
        end
    end)

    -- ====================================================
    -- GUARDAR POSICIÓN
    -- ====================================================

    local function saveTokitoPosition(position)

        pcall(function()

            if Config then

                Config["TokitoPos"] = {
                    position.X.Scale,
                    position.X.Offset,
                    position.Y.Scale,
                    position.Y.Offset
                }

                if saveConfig then
                    saveConfig()
                end
            end
        end)
    end

    -- ====================================================
    -- GUARDAR ESCALA
    -- ====================================================

    local function saveTokitoScale(scale)

        pcall(function()

            if Config then

                Config["TokitoScale"] =
                    math.clamp(
                        scale,
                        MIN_SCALE,
                        MAX_SCALE
                    )

                if saveConfig then
                    saveConfig()
                end
            end
        end)
    end

    -- ====================================================
    -- CREAR GUI
    -- ====================================================

    local function createTokitoGui()

        -- ==================================================
        -- LIMPIAR ANTERIOR
        -- ==================================================

        pcall(function()

            if tokitoGui then
                tokitoGui:Destroy()
                tokitoGui = nil
            end

            for _, conn in ipairs(
                tokitoConnections
            ) do

                if conn then
                    conn:Disconnect()
                end
            end

            tokitoConnections = {}
        end)

        -- ==================================================
        -- SCREEN GUI
        -- ==================================================

        local ScreenGui =
            Instance.new("ScreenGui")

        ScreenGui.Name =
            "TokitoPvPGUI"

        ScreenGui.ResetOnSpawn = false
        ScreenGui.IgnoreGuiInset = true
        ScreenGui.ZIndexBehavior =
            Enum.ZIndexBehavior.Sibling

        local parentSuccess, coreGuiResult =
            pcall(function()

                return
                    gethui()
                    or game:GetService("CoreGui")
            end)

        ScreenGui.Parent =
            parentSuccess
            and coreGuiResult
            or game:GetService("CoreGui")

        tokitoGui = ScreenGui

        -- ==================================================
        -- MAIN FRAME
        -- ==================================================

        local MainFrame =
            Instance.new("Frame")

        MainFrame.Name =
            "MainFrame"

        MainFrame.Size =
            UDim2.new(
                0,
                GUI_WIDTH,
                0,
                GUI_HEIGHT
            )

        MainFrame.Position =
            savedPos

        MainFrame.BackgroundColor3 =
            Color3.fromRGB(
                9,
                13,
                20
            )

        MainFrame.BackgroundTransparency =
            0.03

        MainFrame.BorderSizePixel = 0
        MainFrame.ClipsDescendants = false
        MainFrame.Active = true

        MainFrame.Parent =
            ScreenGui

        -- ==================================================
        -- ESCALA
        -- ==================================================

        local UIScale =
            Instance.new("UIScale")

        UIScale.Name =
            "ResponsiveScale"

        UIScale.Scale =
            currentScale

        UIScale.Parent =
            MainFrame

        -- ==================================================
        -- SOMBRA
        -- ==================================================

        local Shadow =
            Instance.new("ImageLabel")

        Shadow.Name =
            "Shadow"

        Shadow.AnchorPoint =
            Vector2.new(0.5, 0.5)

        Shadow.Position =
            UDim2.new(
                0.5,
                0,
                0.5,
                4
            )

        Shadow.Size =
            UDim2.new(
                0,
                GUI_WIDTH + 30,
                0,
                GUI_HEIGHT + 30
            )

        Shadow.BackgroundTransparency = 1

        Shadow.Image =
            "rbxassetid://1316045217"

        Shadow.ImageColor3 =
            Color3.fromRGB(
                0,
                0,
                0
            )

        Shadow.ImageTransparency = 0.35

        Shadow.ScaleType =
            Enum.ScaleType.Slice

        Shadow.SliceCenter =
            Rect.new(
                10,
                10,
                118,
                118
            )

        Shadow.ZIndex = 0

        Shadow.Parent =
            MainFrame

        -- ==================================================
        -- CORNER
        -- ==================================================

        local MainCorner =
            Instance.new("UICorner")

        MainCorner.CornerRadius =
            UDim.new(
                0,
                12
            )

        MainCorner.Parent =
            MainFrame

        -- ==================================================
        -- GRADIENT
        -- ==================================================

        local MainGradient =
            Instance.new("UIGradient")

        MainGradient.Color =
            ColorSequence.new({

                ColorSequenceKeypoint.new(
                    0,
                    Color3.fromRGB(
                        16,
                        23,
                        34
                    )
                ),

                ColorSequenceKeypoint.new(
                    0.5,
                    Color3.fromRGB(
                        9,
                        14,
                        22
                    )
                ),

                ColorSequenceKeypoint.new(
                    1,
                    Color3.fromRGB(
                        6,
                        9,
                        15
                    )
                )
            })

        MainGradient.Rotation = 90
        MainGradient.Parent = MainFrame

        -- ==================================================
        -- BORDE
        -- ==================================================

        local UIStroke =
            Instance.new("UIStroke")

        UIStroke.Thickness = 1.5
        UIStroke.Transparency = 0.15

        UIStroke.Color =
            Color3.fromRGB(
                0,
                170,
                255
            )

        UIStroke.Parent =
            MainFrame

        -- ==================================================
        -- CABECERA
        -- ==================================================

        local Header =
            Instance.new("Frame")

        Header.Name =
            "Header"

        Header.Size =
            UDim2.new(
                1,
                -10,
                0,
                30
            )

        Header.Position =
            UDim2.new(
                0,
                5,
                0,
                4
            )

        Header.BackgroundTransparency = 1
        Header.Parent =
            MainFrame

        -- ==================================================
        -- ZONA DE ARRASTRE
        -- ==================================================

        local DragHandle =
            Instance.new("TextButton")

        DragHandle.Name =
            "DragHandle"

        DragHandle.Size =
            UDim2.new(
                1,
                -50,
                1,
                0
            )

        DragHandle.Position =
            UDim2.new(
                0,
                0,
                0,
                0
            )

        DragHandle.BackgroundTransparency = 1
        DragHandle.BorderSizePixel = 0

        DragHandle.Text = ""
        DragHandle.AutoButtonColor = false

        DragHandle.Active = true
        DragHandle.Selectable = false
        DragHandle.ZIndex = 40

        DragHandle.Parent =
            Header

        -- ==================================================
        -- ICONO
        -- ==================================================

        local Icon =
            Instance.new("TextLabel")

        Icon.Size =
            UDim2.new(
                0,
                25,
                0,
                25
            )

        Icon.Position =
            UDim2.new(
                0,
                0,
                0,
                0
            )

        Icon.BackgroundColor3 =
            Color3.fromRGB(
                0,
                95,
                160
            )

        Icon.BackgroundTransparency =
            0.15

        Icon.Text = "⚡"

        Icon.TextColor3 =
            Color3.fromRGB(
                255,
                255,
                255
            )

        Icon.Font =
            Enum.Font.GothamBold

        Icon.TextSize = 13
        Icon.ZIndex = 41

        Icon.Parent =
            Header

        local IconCorner =
            Instance.new("UICorner")

        IconCorner.CornerRadius =
            UDim.new(
                0,
                7
            )

        IconCorner.Parent =
            Icon

        -- ==================================================
        -- TÍTULO
        -- ==================================================

        local Title =
            Instance.new("TextLabel")

        Title.Size =
            UDim2.new(
                1,
                -90,
                0,
                16
            )

        Title.Position =
            UDim2.new(
                0,
                32,
                0,
                1
            )

        Title.BackgroundTransparency = 1

        Title.Text =
            "AUTO LASER"

        Title.TextColor3 =
            Color3.fromRGB(
                235,
                245,
                255
            )

        Title.Font =
            Enum.Font.GothamBold

        Title.TextSize = 11
        Title.TextXAlignment =
            Enum.TextXAlignment.Left

        Title.ZIndex = 41

        Title.Parent =
            Header

        -- ==================================================
        -- SUBTÍTULO
        -- ==================================================

        local Subtitle =
            Instance.new("TextLabel")

        Subtitle.Size =
            UDim2.new(
                1,
                -90,
                0,
                12
            )

        Subtitle.Position =
            UDim2.new(
                0,
                32,
                0,
                16
            )

        Subtitle.BackgroundTransparency = 1

        Subtitle.Text =
            "CONTROL DEL LASER"

        Subtitle.TextColor3 =
            Color3.fromRGB(
                105,
                125,
                145
            )

        Subtitle.Font =
            Enum.Font.GothamMedium

        Subtitle.TextSize = 7

        Subtitle.TextXAlignment =
            Enum.TextXAlignment.Left

        Subtitle.ZIndex = 41

        Subtitle.Parent =
            Header

        -- ==================================================
        -- CONFIGURACIÓN
        -- ==================================================

        local SettingsBtn =
            Instance.new("TextButton")

        SettingsBtn.Name =
            "Settings"

        SettingsBtn.Size =
            UDim2.new(
                0,
                22,
                0,
                22
            )

        SettingsBtn.Position =
            UDim2.new(
                1,
                -48,
                0,
                1
            )

        SettingsBtn.BackgroundColor3 =
            Color3.fromRGB(
                18,
                28,
                40
            )

        SettingsBtn.Text = "⚙"

        SettingsBtn.TextColor3 =
            Color3.fromRGB(
                0,
                190,
                255
            )

        SettingsBtn.Font =
            Enum.Font.GothamBold

        SettingsBtn.TextSize = 13
        SettingsBtn.AutoButtonColor = false
        SettingsBtn.ZIndex = 60
        SettingsBtn.Parent = Header

        local SettingsCorner =
            Instance.new("UICorner")

        SettingsCorner.CornerRadius =
            UDim.new(
                0,
                7
            )

        SettingsCorner.Parent =
            SettingsBtn

        -- ==================================================
        -- MINIMIZAR
        -- ==================================================

        local MinimizeBtn =
            Instance.new("TextButton")

        MinimizeBtn.Name =
            "Minimize"

        MinimizeBtn.Size =
            UDim2.new(
                0,
                22,
                0,
                22
            )

        MinimizeBtn.Position =
            UDim2.new(
                1,
                -23,
                0,
                1
            )

        MinimizeBtn.BackgroundColor3 =
            Color3.fromRGB(
                18,
                28,
                40
            )

        MinimizeBtn.Text = "—"

        MinimizeBtn.TextColor3 =
            Color3.fromRGB(
                150,
                180,
                200
            )

        MinimizeBtn.Font =
            Enum.Font.GothamBold

        MinimizeBtn.TextSize = 11
        MinimizeBtn.AutoButtonColor = false
        MinimizeBtn.ZIndex = 60
        MinimizeBtn.Parent = Header

        local MinCorner =
            Instance.new("UICorner")

        MinCorner.CornerRadius =
            UDim.new(
                0,
                7
            )

        MinCorner.Parent =
            MinimizeBtn

        -- ==================================================
        -- ESTADO
        -- ==================================================

        local Status =
            Instance.new("TextLabel")

        Status.Size =
            UDim2.new(
                1,
                -20,
                0,
                14
            )

        Status.Position =
            UDim2.new(
                0,
                10,
                0,
                34
            )

        Status.BackgroundTransparency = 1

        Status.Text =
            "● LASER DESACTIVADO"

        Status.TextColor3 =
            Color3.fromRGB(
                120,
                145,
                165
            )

        Status.Font =
            Enum.Font.GothamMedium

        Status.TextSize = 8
        Status.TextXAlignment =
            Enum.TextXAlignment.Left

        Status.Parent =
            MainFrame

        -- ==================================================
        -- BOTÓN LASER
        -- ==================================================

        local LaserButton =
            Instance.new("TextButton")

        LaserButton.Name =
            "LaserButton"

        LaserButton.Size =
            UDim2.new(
                1,
                -20,
                0,
                31
            )

        LaserButton.Position =
            UDim2.new(
                0,
                10,
                0,
                51
            )

        LaserButton.BackgroundColor3 =
            Color3.fromRGB(
                18,
                28,
                43
            )

        LaserButton.BorderSizePixel = 0

        LaserButton.Text =
            "ACTIVAR LASER"

        LaserButton.TextColor3 =
            Color3.fromRGB(
                220,
                230,
                240
            )

        LaserButton.Font =
            Enum.Font.GothamBold

        LaserButton.TextSize = 10
        LaserButton.AutoButtonColor = false

        LaserButton.Parent =
            MainFrame

        local LaserCorner =
            Instance.new("UICorner")

        LaserCorner.CornerRadius =
            UDim.new(
                0,
                8
            )

        LaserCorner.Parent =
            LaserButton

        local LaserStroke =
            Instance.new("UIStroke")

        LaserStroke.Thickness = 1
        LaserStroke.Transparency = 0.25

        LaserStroke.Color =
            Color3.fromRGB(
                0,
                110,
                180
            )

        LaserStroke.Parent =
            LaserButton

        -- ==================================================
        -- PANEL DE CONFIGURACIÓN
        -- ==================================================

        local SettingsFrame =
            Instance.new("Frame")

        SettingsFrame.Name =
            "SettingsFrame"

        SettingsFrame.Size =
            UDim2.new(
                0,
                210,
                0,
                145
            )

        SettingsFrame.Position =
            UDim2.new(
                0,
                -20,
                0,
                95
            )

        SettingsFrame.BackgroundColor3 =
            Color3.fromRGB(
                8,
                13,
                20
            )

        SettingsFrame.BorderSizePixel = 0
        SettingsFrame.Visible = false
        SettingsFrame.ZIndex = 20

        SettingsFrame.Parent =
            MainFrame

        local SettingsFrameCorner =
            Instance.new("UICorner")

        SettingsFrameCorner.CornerRadius =
            UDim.new(
                0,
                11
            )

        SettingsFrameCorner.Parent =
            SettingsFrame

        local SettingsFrameStroke =
            Instance.new("UIStroke")

        SettingsFrameStroke.Color =
            Color3.fromRGB(
                0,
                150,
                220
            )

        SettingsFrameStroke.Thickness = 1.2
        SettingsFrameStroke.Parent =
            SettingsFrame

        -- ==================================================
        -- TÍTULO CONFIG
        -- ==================================================

        local SettingsTitle =
            Instance.new("TextLabel")

        SettingsTitle.Size =
            UDim2.new(
                1,
                -20,
                0,
                20
            )

        SettingsTitle.Position =
            UDim2.new(
                0,
                10,
                0,
                8
            )

        SettingsTitle.BackgroundTransparency = 1

        SettingsTitle.Text =
            "⚙  CONFIGURACIÓN"

        SettingsTitle.TextColor3 =
            Color3.fromRGB(
                0,
                210,
                255
            )

        SettingsTitle.Font =
            Enum.Font.GothamBold

        SettingsTitle.TextSize = 10
        SettingsTitle.TextXAlignment =
            Enum.TextXAlignment.Left

        SettingsTitle.ZIndex = 21
        SettingsTitle.Parent =
            SettingsFrame

        -- ==================================================
        -- TEXTO DE ESCALA
        -- ==================================================

        local ScaleLabel =
            Instance.new("TextLabel")

        ScaleLabel.Size =
            UDim2.new(
                1,
                -20,
                0,
                20
            )

        ScaleLabel.Position =
            UDim2.new(
                0,
                10,
                0,
                34
            )

        ScaleLabel.BackgroundTransparency = 1

        ScaleLabel.TextColor3 =
            Color3.fromRGB(
                200,
                215,
                230
            )

        ScaleLabel.Font =
            Enum.Font.GothamMedium

        ScaleLabel.TextSize = 9
        ScaleLabel.TextXAlignment =
            Enum.TextXAlignment.Left

        ScaleLabel.ZIndex = 21
        ScaleLabel.Parent =
            SettingsFrame

        -- ==================================================
        -- SLIDER
        -- ==================================================

        local Slider =
            Instance.new("Frame")

        Slider.Name =
            "ScaleSlider"

        Slider.Size =
            UDim2.new(
                1,
                -40,
                0,
                7
            )

        Slider.Position =
            UDim2.new(
                0,
                20,
                0,
                61
            )

        Slider.BackgroundColor3 =
            Color3.fromRGB(
                27,
                39,
                52
            )

        Slider.BorderSizePixel = 0
        Slider.ZIndex = 21

        Slider.Parent =
            SettingsFrame

        local SliderCorner =
            Instance.new("UICorner")

        SliderCorner.CornerRadius =
            UDim.new(
                1,
                0
            )

        SliderCorner.Parent =
            Slider

        local SliderFill =
            Instance.new("Frame")

        SliderFill.Size =
            UDim2.new(
                0.5,
                0,
                1,
                0
            )

        SliderFill.BackgroundColor3 =
            Color3.fromRGB(
                0,
                175,
                255
            )

        SliderFill.BorderSizePixel = 0
        SliderFill.ZIndex = 22

        SliderFill.Parent =
            Slider

        local SliderFillCorner =
            Instance.new("UICorner")

        SliderFillCorner.CornerRadius =
            UDim.new(
                1,
                0
            )

        SliderFillCorner.Parent =
            SliderFill

        local SliderKnob =
            Instance.new("TextButton")

        SliderKnob.Size =
            UDim2.new(
                0,
                17,
                0,
                17
            )

        SliderKnob.AnchorPoint =
            Vector2.new(
                0.5,
                0.5
            )

        SliderKnob.Position =
            UDim2.new(
                0.5,
                0,
                0.5,
                0
            )

        SliderKnob.BackgroundColor3 =
            Color3.fromRGB(
                0,
                215,
                255
            )

        SliderKnob.Text = ""
        SliderKnob.AutoButtonColor = false
        SliderKnob.ZIndex = 23
        SliderKnob.Parent =
            Slider

        local SliderKnobCorner =
            Instance.new("UICorner")

        SliderKnobCorner.CornerRadius =
            UDim.new(
                1,
                0
            )

        SliderKnobCorner.Parent =
            SliderKnob

        -- ==================================================
        -- BOTONES DE ESCALA
        -- ==================================================

        local MinusButton =
            Instance.new("TextButton")

        MinusButton.Size =
            UDim2.new(
                0,
                40,
                0,
                27
            )

        MinusButton.Position =
            UDim2.new(
                0,
                15,
                0,
                91
            )

        MinusButton.BackgroundColor3 =
            Color3.fromRGB(
                17,
                27,
                38
            )

        MinusButton.Text = "−"

        MinusButton.TextColor3 =
            Color3.fromRGB(
                220,
                230,
                240
            )

        MinusButton.Font =
            Enum.Font.GothamBold

        MinusButton.TextSize = 16
        MinusButton.ZIndex = 21

        MinusButton.Parent =
            SettingsFrame

        local MinusCorner =
            Instance.new("UICorner")

        MinusCorner.CornerRadius =
            UDim.new(
                0,
                7
            )

        MinusCorner.Parent =
            MinusButton

        local ResetButton =
            Instance.new("TextButton")

        ResetButton.Size =
            UDim2.new(
                0,
                70,
                0,
                27
            )

        ResetButton.Position =
            UDim2.new(
                0.5,
                -35,
                0,
                91
            )

        ResetButton.BackgroundColor3 =
            Color3.fromRGB(
                17,
                27,
                38
            )

        ResetButton.Text =
            "REINICIAR"

        ResetButton.TextColor3 =
            Color3.fromRGB(
                120,
                190,
                220
            )

        ResetButton.Font =
            Enum.Font.GothamBold

        ResetButton.TextSize = 8
        ResetButton.ZIndex = 21

        ResetButton.Parent =
            SettingsFrame

        local ResetCorner =
            Instance.new("UICorner")

        ResetCorner.CornerRadius =
            UDim.new(
                0,
                7
            )

        ResetCorner.Parent =
            ResetButton

        local PlusButton =
            Instance.new("TextButton")

        PlusButton.Size =
            UDim2.new(
                0,
                40,
                0,
                27
            )

        PlusButton.Position =
            UDim2.new(
                1,
                -55,
                0,
                91
            )

        PlusButton.BackgroundColor3 =
            Color3.fromRGB(
                17,
                27,
                38
            )

        PlusButton.Text = "+"

        PlusButton.TextColor3 =
            Color3.fromRGB(
                220,
                230,
                240
            )

        PlusButton.Font =
            Enum.Font.GothamBold

        PlusButton.TextSize = 16
        PlusButton.ZIndex = 21

        PlusButton.Parent =
            SettingsFrame

        local PlusCorner =
            Instance.new("UICorner")

        PlusCorner.CornerRadius =
            UDim.new(
                0,
                7
            )

        PlusCorner.Parent =
            PlusButton

        -- ==================================================
        -- ESCALA
        -- ==================================================

        local function updateScale(
            value,
            shouldSave
        )

            value = tonumber(value)

            if not value then
                return
            end

            value = math.clamp(
                value,
                MIN_SCALE,
                MAX_SCALE
            )

            currentScale = value

            UIScale.Scale =
                currentScale

            local percentage =
                math.floor(
                    currentScale * 100 + 0.5
                )

            ScaleLabel.Text =
                "Tamaño de interfaz: "
                .. percentage
                .. "%"

            local alpha =
                (
                    currentScale
                    - MIN_SCALE
                )
                /
                (
                    MAX_SCALE
                    - MIN_SCALE
                )

            SliderFill.Size =
                UDim2.new(
                    alpha,
                    0,
                    1,
                    0
                )

            SliderKnob.Position =
                UDim2.new(
                    alpha,
                    0,
                    0.5,
                    0
                )

            if shouldSave then
                saveTokitoScale(
                    currentScale
                )
            end
        end

        updateScale(
            currentScale,
            false
        )

        -- ==================================================
        -- SLIDER
        -- ==================================================

        local function updateSlider(x)

            local left =
                Slider.AbsolutePosition.X

            local width =
                Slider.AbsoluteSize.X

            if width <= 0 then
                return
            end

            local alpha =
                math.clamp(
                    (x - left) / width,
                    0,
                    1
                )

            local newScale =
                MIN_SCALE
                +
                (
                    MAX_SCALE - MIN_SCALE
                )
                * alpha

            updateScale(
                newScale,
                true
            )
        end

        SliderKnob.InputBegan:Connect(
            function(input)

                if input.UserInputType ==
                    Enum.UserInputType.MouseButton1
                    or input.UserInputType ==
                    Enum.UserInputType.Touch then

                    sliderDragging = true
                end
            end
        )

        Slider.InputBegan:Connect(
            function(input)

                if input.UserInputType ==
                    Enum.UserInputType.MouseButton1
                    or input.UserInputType ==
                    Enum.UserInputType.Touch then

                    sliderDragging = true

                    updateSlider(
                        input.Position.X
                    )
                end
            end
        )

        table.insert(
            tokitoConnections,
            UserInputService.InputChanged:Connect(
                function(input)

                    if not sliderDragging then
                        return
                    end

                    if input.UserInputType ==
                        Enum.UserInputType.MouseMovement
                        or input.UserInputType ==
                        Enum.UserInputType.Touch then

                        updateSlider(
                            input.Position.X
                        )
                    end
                end
            )
        )

        table.insert(
            tokitoConnections,
            UserInputService.InputEnded:Connect(
                function(input)

                    if input.UserInputType ==
                        Enum.UserInputType.MouseButton1
                        or input.UserInputType ==
                        Enum.UserInputType.Touch then

                        sliderDragging = false
                    end
                end
            )
        )

        MinusButton.MouseButton1Click:Connect(
            function()

                updateScale(
                    currentScale - 0.05,
                    true
                )
            end
        )

        PlusButton.MouseButton1Click:Connect(
            function()

                updateScale(
                    currentScale + 0.05,
                    true
                )
            end
        )

        ResetButton.MouseButton1Click:Connect(
            function()

                updateScale(
                    DEFAULT_SCALE,
                    true
                )
            end
        )

        -- ==================================================
        -- ABRIR CONFIGURACIÓN
        -- ==================================================

        local settingsOpen = false

        SettingsBtn.MouseButton1Click:Connect(
            function()

                settingsOpen =
                    not settingsOpen

                SettingsFrame.Visible =
                    settingsOpen

                if settingsOpen then

                    SettingsBtn.BackgroundColor3 =
                        Color3.fromRGB(
                            0,
                            75,
                            115
                        )

                    SettingsBtn.TextColor3 =
                        Color3.fromRGB(
                            255,
                            255,
                            255
                        )

                else

                    SettingsBtn.BackgroundColor3 =
                        Color3.fromRGB(
                            18,
                            28,
                            40
                        )

                    SettingsBtn.TextColor3 =
                        Color3.fromRGB(
                            0,
                            190,
                            255
                        )
                end
            end
        )

        -- ==================================================
        -- MINIMIZAR
        -- ==================================================

        local minimized = false

        MinimizeBtn.MouseButton1Click:Connect(
            function()

                minimized =
                    not minimized

                settingsOpen = false
                SettingsFrame.Visible = false

                if minimized then

                    MainFrame:TweenSize(
                        UDim2.new(
                            0,
                            GUI_WIDTH,
                            0,
                            42
                        ),
                        "Out",
                        "Quad",
                        0.2,
                        true
                    )

                    Status.Visible = false
                    LaserButton.Visible = false

                    MinimizeBtn.Text = "+"

                else

                    MainFrame:TweenSize(
                        UDim2.new(
                            0,
                            GUI_WIDTH,
                            0,
                            GUI_HEIGHT
                        ),
                        "Out",
                        "Quad",
                        0.2,
                        true
                    )

                    task.delay(
                        0.06,
                        function()

                            if tokitoGui
                                and not minimized then

                                Status.Visible = true
                                LaserButton.Visible = true
                            end
                        end
                    )

                    MinimizeBtn.Text = "—"
                end
            end
        )

        -- ==================================================
        -- ARRASTRE REAL
        -- ==================================================

        local dragging = false
        local dragStart = nil
        local startPosition = nil
        local activeDragInput = nil

        DragHandle.InputBegan:Connect(
            function(input)

                if sliderDragging then
                    return
                end

                if input.UserInputType ==
                    Enum.UserInputType.MouseButton1
                    or input.UserInputType ==
                    Enum.UserInputType.Touch then

                    dragging = true

                    dragStart =
                        input.Position

                    startPosition =
                        MainFrame.Position

                    activeDragInput =
                        input
                end
            end
        )

        table.insert(
            tokitoConnections,
            UserInputService.InputChanged:Connect(
                function(input)

                    if not dragging then
                        return
                    end

                    if input.UserInputType ==
                        Enum.UserInputType.MouseMovement then

                        local delta =
                            input.Position
                            -
                            dragStart

                        MainFrame.Position =
                            UDim2.new(
                                startPosition.X.Scale,
                                startPosition.X.Offset + delta.X,

                                startPosition.Y.Scale,
                                startPosition.Y.Offset + delta.Y
                            )
                    end
                end
            )
        )

        table.insert(
            tokitoConnections,
            UserInputService.TouchMoved:Connect(
                function(
                    touch,
                    gameProcessed
                )

                    if not dragging then
                        return
                    end

                    if touch ~= activeDragInput then
                        return
                    end

                    local delta =
                        touch.Position
                        -
                        dragStart

                    MainFrame.Position =
                        UDim2.new(
                            startPosition.X.Scale,
                            startPosition.X.Offset + delta.X,

                            startPosition.Y.Scale,
                            startPosition.Y.Offset + delta.Y
                        )
                end
            )
        )

        table.insert(
            tokitoConnections,
            UserInputService.InputEnded:Connect(
                function(input)

                    if input.UserInputType ==
                        Enum.UserInputType.MouseButton1
                        or input.UserInputType ==
                        Enum.UserInputType.Touch then

                        if input.UserInputType ==
                            Enum.UserInputType.Touch
                            and activeDragInput
                            and input ~= activeDragInput then

                            return
                        end

                        if dragging then

                            dragging = false
                            activeDragInput = nil

                            saveTokitoPosition(
                                MainFrame.Position
                            )
                        end
                    end
                end
            )
        )

        -- ==================================================
        -- LASER
        -- ==================================================

        local laserActive = false
        local laserThread = nil

        local function setLaserVisual(active)

            if active then

                LaserButton.BackgroundColor3 =
                    Color3.fromRGB(
                        0,
                        170,
                        255
                    )

                LaserButton.TextColor3 =
                    Color3.fromRGB(
                        0,
                        0,
                        0
                    )

                LaserButton.Text =
                    "LASER ACTIVO"

                LaserStroke.Color =
                    Color3.fromRGB(
                        0,
                        220,
                        255
                    )

                Status.Text =
                    "● LASER ACTIVO"

                Status.TextColor3 =
                    Color3.fromRGB(
                        0,
                        220,
                        255
                    )

            else

                LaserButton.BackgroundColor3 =
                    Color3.fromRGB(
                        18,
                        28,
                        43
                    )

                LaserButton.TextColor3 =
                    Color3.fromRGB(
                        220,
                        230,
                        240
                    )

                LaserButton.Text =
                    "ACTIVAR LASER"

                LaserStroke.Color =
                    Color3.fromRGB(
                        0,
                        110,
                        180
                    )

                Status.Text =
                    "● LASER DESACTIVADO"

                Status.TextColor3 =
                    Color3.fromRGB(
                        120,
                        145,
                        165
                    )
            end
        end

        LaserButton.MouseButton1Click:Connect(
            function()

                pcall(function()

                    laserActive =
                        not laserActive

                    if laserActive then

                        local tool =
                            getLaserTool()

                        if not tool then

                            laserActive = false
                            setLaserVisual(false)

                            Status.Text =
                                "● LASER NO ENCONTRADO"

                            Status.TextColor3 =
                                Color3.fromRGB(
                                    255,
                                    90,
                                    90
                                )

                            task.delay(
                                1.5,
                                function()

                                    if tokitoGui
                                        and not laserActive then

                                        setLaserVisual(false)
                                    end
                                end
                            )

                            return
                        end

                        setLaserVisual(true)

                        local character =
                            LocalPlayer.Character

                        local humanoid =
                            character
                            and character:FindFirstChild(
                                "Humanoid"
                            )

                        if humanoid then
                            humanoid:EquipTool(tool)
                        end

                        if laserThread then
                            return
                        end

                        laserThread =
                            task.spawn(
                                function()

                                    while laserActive do

                                        local ok =
                                            pcall(
                                                function()

                                                    if not tool
                                                        or tool.Parent
                                                        ~= LocalPlayer.Character then

                                                        laserActive = false
                                                        return
                                                    end

                                                    tool:Activate()
                                                end
                                            )

                                        if not ok
                                            or not laserActive then

                                            break
                                        end

                                        task.wait(0.02)
                                    end

                                    laserThread = nil

                                    if tokitoGui
                                        and not laserActive then

                                        setLaserVisual(false)
                                    end
                                end
                            )

                    else

                        laserActive = false

                        setLaserVisual(false)
                    end
                end)
            end
        )

        -- ==================================================
        -- ANIMACIONES
        -- ==================================================

        MainFrame.Size =
            UDim2.new(
                0,
                0,
                0,
                0
            )

        MainFrame.BackgroundTransparency =
            1

        Title.TextTransparency = 1
        Subtitle.TextTransparency = 1
        Status.TextTransparency = 1
        Icon.TextTransparency = 1

        LaserButton.TextTransparency = 1
        LaserButton.BackgroundTransparency = 1

        Shadow.ImageTransparency = 1
        UIStroke.Transparency = 1

        MainFrame:TweenSize(
            UDim2.new(
                0,
                GUI_WIDTH,
                0,
                GUI_HEIGHT
            ),
            "Out",
            "Back",
            0.35,
            true
        )

        TweenService:Create(
            MainFrame,
            TweenInfo.new(
                0.3,
                Enum.EasingStyle.Quad,
                Enum.EasingDirection.Out
            ),
            {
                BackgroundTransparency = 0.03
            }
        ):Play()

        task.delay(
            0.06,
            function()

                if not tokitoGui then
                    return
                end

                local fade =
                    TweenInfo.new(
                        0.2,
                        Enum.EasingStyle.Quad,
                        Enum.EasingDirection.Out
                    )

                TweenService:Create(
                    Shadow,
                    fade,
                    {
                        ImageTransparency = 0.35
                    }
                ):Play()

                TweenService:Create(
                    UIStroke,
                    fade,
                    {
                        Transparency = 0.15
                    }
                ):Play()

                TweenService:Create(
                    Icon,
                    fade,
                    {
                        TextTransparency = 0
                    }
                ):Play()

                TweenService:Create(
                    Title,
                    fade,
                    {
                        TextTransparency = 0
                    }
                ):Play()

                TweenService:Create(
                    Subtitle,
                    fade,
                    {
                        TextTransparency = 0
                    }
                ):Play()

                TweenService:Create(
                    Status,
                    fade,
                    {
                        TextTransparency = 0
                    }
                ):Play()

                TweenService:Create(
                    LaserButton,
                    fade,
                    {
                        BackgroundTransparency = 0,
                        TextTransparency = 0
                    }
                ):Play()
            end
        )

        -- ==================================================
        -- ANIMACIÓN RGB
        -- ==================================================

        table.insert(
            tokitoConnections,
            RunService.RenderStepped:Connect(
                function()

                    pcall(function()

                        if not ScreenGui.Parent then
                            return
                        end

                        local t =
                            tick() * 2

                        local blueShade =
                            Color3.fromHSV(
                                0.55
                                    + (
                                        math.sin(t)
                                        * 0.05
                                    ),
                                1,
                                1
                            )

                        UIStroke.Color =
                            blueShade

                        if laserActive then

                            LaserStroke.Color =
                                blueShade

                        else

                            LaserStroke.Color =
                                Color3.fromRGB(
                                    0,
                                    110,
                                    180
                                )
                        end

                        Title.TextColor3 =
                            blueShade
                    end)
                end
            )
        )
    end

    -- ====================================================
    -- DESTRUIR GUI
    -- ====================================================

    local function destroyTokitoGui()

        pcall(function()

            for _, conn in ipairs(
                tokitoConnections
            ) do

                if conn then
                    conn:Disconnect()
                end
            end

            tokitoConnections = {}

            if tokitoGui then
                tokitoGui:Destroy()
                tokitoGui = nil
            end
        end)
    end

    -- ====================================================
    -- TOGGLE
    -- ====================================================

    if createToggle then

        createToggle(
            "Auto Spam Laser (Se ocupa tener activo aimbot)",
            function(state)

                if state then
                    createTokitoGui()
                else
                    destroyTokitoGui()
                end
            end
        )
    end
end


-- ============================================================
-- FLYING CARPET SPEED UI NEON FIXED (Con Minimizar)
-- ============================================================

State = State or {}
Connections = Connections or {}
SharedState = SharedState or {}
Config = Config or { TpSettings = { Tool = "Flying Carpet" } }

do

    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local CoreGui = game:GetService("CoreGui")
    local UserInputService = game:GetService("UserInputService")

    local LocalPlayer = Players.LocalPlayer


    local Gui = Instance.new("ScreenGui")
    Gui.Name = "CarpetSpeedUI"
    Gui.ResetOnSpawn = false


    pcall(function()
        Gui.Parent = CoreGui
    end)

    if not Gui.Parent then
        Gui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end

    -- Posición segura por defecto (Centro de la pantalla)
    local defaultPos = UDim2.new(0.5, -90, 0.5, -50)
    local framePos = defaultPos

    if Config["CarpetPos"] then
        local p = Config["CarpetPos"]
        if type(p) == "table" and #p >= 4 then
            framePos = UDim2.new(p[1], p[2], p[3], p[4])
        end
    end

    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(0,180,0,100)
    Frame.Position = framePos
    Frame.BackgroundColor3 = Color3.fromRGB(15,15,20)
    Frame.BorderSizePixel = 0
    Frame.Visible = false
    Frame.Active = true
    -- Quitamos Frame.Draggable = true para usar el arrastre personalizado que guarda la pos
    Frame.ClipsDescendants = true -- Necesario para que no sobresalgan los botones al minimizar
    Frame.Parent = Gui


    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0,8)
    Corner.Parent = Frame


    local Stroke = Instance.new("UIStroke")
    Stroke.Color = Color3.fromRGB(0,200,255)
    Stroke.Thickness = 2
    Stroke.Parent = Frame



    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1,0,0,25)
    Title.BackgroundTransparency = 1
    Title.Text = "Alfombra Speed"
    Title.TextColor3 = Color3.fromRGB(0,255,255)
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 14
    Title.Parent = Frame


    -- Botón de Minimizar
    local MinBtn = Instance.new("TextButton")
    MinBtn.Size = UDim2.new(0, 25, 0, 25)
    MinBtn.Position = UDim2.new(1, -25, 0, 0)
    MinBtn.BackgroundTransparency = 1
    MinBtn.Text = "-"
    MinBtn.TextColor3 = Color3.fromRGB(0, 255, 255)
    MinBtn.Font = Enum.Font.GothamBold
    MinBtn.TextSize = 18
    MinBtn.Parent = Frame



    local Status = Instance.new("TextLabel")
    Status.Size = UDim2.new(1,0,0,25)
    Status.Position = UDim2.new(0,0,0,25)
    Status.BackgroundTransparency = 1
    Status.Text = "Estado: OFF"
    Status.TextColor3 = Color3.fromRGB(255,50,50)
    Status.Parent = Frame



    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(0,120,0,30)
    Button.Position = UDim2.new(0.5,-60,0,60)
    Button.BackgroundColor3 = Color3.fromRGB(20,20,25)
    Button.Text = " ENCENDER ON "
    Button.TextColor3 = Color3.fromRGB(0,255,0)
    Button.Parent = Frame


    local ButtonStroke = Instance.new("UIStroke")
    ButtonStroke.Color = Color3.fromRGB(0,255,0)
    ButtonStroke.Parent = Button


    -- Lógica de Minimizar
    local isMinimized = false
    MinBtn.MouseButton1Click:Connect(function()
        isMinimized = not isMinimized
        if isMinimized then
            MinBtn.Text = "+"
            Frame.Size = UDim2.new(0, 180, 0, 25)
        else
            MinBtn.Text = "-"
            Frame.Size = UDim2.new(0, 180, 0, 100)
        end
    end)


    -- ================= LOGICA DE ARRASTRE Y GUARDADO =================
    local dragging = false
    local dragStart
    local startPos
    local dragInput

    local function updateDrag(input)
        local delta = input.Position - dragStart
        Frame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end

    Frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = Frame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    Config["CarpetPos"] = {Frame.Position.X.Scale, Frame.Position.X.Offset, Frame.Position.Y.Scale, Frame.Position.Y.Offset}
                    if saveConfig then saveConfig() end
                end
            end)
        end
    end)

    Frame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            updateDrag(input)
        end
    end)
    -- ================= FIN DE LOGICA DE ARRASTRE =================


    local Enabled = false

    local function SetSpeed(state)

        Enabled = state
        State.carpetSpeedEnabled = state


        if Connections.carpetSpeedConnection then
            Connections.carpetSpeedConnection:Disconnect()
            Connections.carpetSpeedConnection = nil
        end



        if not state then

            Status.Text = "Estado: OFF"
            Status.TextColor3 = Color3.fromRGB(255,50,50)

            Button.Text = "ENCENDER ON"
            Button.TextColor3 = Color3.fromRGB(0,255,0)
            ButtonStroke.Color = Color3.fromRGB(0,255,0)

            return
        end



        Status.Text = "Estado: ON"
        Status.TextColor3 = Color3.fromRGB(0,255,255)

        Button.Text = "APAGAR OFF"
        Button.TextColor3 = Color3.fromRGB(255,50,50)
        ButtonStroke.Color = Color3.fromRGB(255,50,50)



        Connections.carpetSpeedConnection =
        RunService.Heartbeat:Connect(function()


            local Character = LocalPlayer.Character
            if not Character then return end


            local Humanoid = Character:FindFirstChildOfClass("Humanoid")
            local Root = Character:FindFirstChild("HumanoidRootPart")

            if not Humanoid or not Root then return end



            local ToolName = "Flying Carpet"

            local Tool = Character:FindFirstChild(ToolName)



            if not Tool then

                local BackpackTool =
                LocalPlayer.Backpack:FindFirstChild(ToolName)

                if BackpackTool then
                    Humanoid:EquipTool(BackpackTool)
                    Tool = BackpackTool
                end

            end



            if Tool then

                local Direction = Humanoid.MoveDirection


                if Direction.Magnitude > 0 then

                    Root.AssemblyLinearVelocity =
                    Vector3.new(
                        Direction.X * 140,
                        Root.AssemblyLinearVelocity.Y,
                        Direction.Z * 140
                    )

                end

            end


        end)

    end




    Button.MouseButton1Click:Connect(function()
        SetSpeed(not Enabled)
    end)



    createToggle("Alfombra Speed", function(state)

        Frame.Visible = state

        if not state then
            SetSpeed(false)
            
            -- Resetea la posición al apagar el toggle
            Config["CarpetPos"] = nil
            if saveConfig then saveConfig() end
            Frame.Position = defaultPos
        end

    end)

end

-- skip intro
createToggle("Skip Intro", function(state)
	Config.SkipIntro = state
	saveConfig()
end)

-- ============================================================
-- STEAL FLOOR TOGGLE SYSTEM
-- ============================================================

State = State or {}
Connections = Connections or {}
SharedState = SharedState or {}

do
    local ScriptLoaded = false

    local function SetStealFloor(state)
        State.StealFloorEnabled = state

        if state then
            -- Cargar el script una sola vez
            if not ScriptLoaded then
                ScriptLoaded = true

                pcall(function()
                    loadstring(game:HttpGet(
                        "https://raw.githubusercontent.com/mariandrespat18-cpu/Vrg/refs/heads/main/Stfl"
                    ))()
                end)
            end
        end
    end

    -- Toggle en la interfaz del hub
    createToggle("Steal Floor", function(state)
        SetStealFloor(state)
    end)
end

-- ============================================================
-- TOKI MUSICA REPRODUCTOR
-- ============================================================
do
    local function SetTokiMusic(state)
        if not state then
            return
        end

        pcall(function()
            loadstring(game:HttpGet("https://raw.githubusercontent.com/mariandrespat18-cpu/Vrg/refs/heads/main/M"))()
        end)
    end

    createToggle("Toki musica reproductor", function(state)
        SetTokiMusic(state)
    end)
end

-- ============================================================
-- FINDER TOGGLE SYSTEM
-- ============================================================
do
    local FinderLoaded = false

    local function SetFinder(state)
        if state and not FinderLoaded then
            FinderLoaded = true
            pcall(function()
                loadstring(game:HttpGet(""))()
            end)
        end
    end

    createToggle("Finder (No funciona)", function(state)
        SetFinder(state)
    end)
end


-- ============================================================
--  + ANTI GUMMY + ANTI BOOGIE + ANTI PAINTBALL
-- ============================================================
do
    local StealCleanPlayers = game:GetService("Players")
    local StealCleanRunService = game:GetService("RunService")
    local StealCleanUserInputService = game:GetService("UserInputService")
    local StealCleanLighting = game:GetService("Lighting")
    local StealCleanReplicatedStorage = game:GetService("ReplicatedStorage")

    local StealCleanLP = StealCleanPlayers.LocalPlayer

    local StealCleanAntiGummy = false
    local StealCleanAntiBoogie = false
    local StealCleanAntiPaintball = false
    local StealCleanAimEnabled = false
    local StealCleanAutoCapeEnabled = false
    local StealCleanAutoPaintballEnabled = false

    local StealCleanAutoFireLast = {
        ["Laser Cape"] = 0,
        ["Paintball Gun"] = 0
    }

    local StealCleanAutoFireInterval = 0.16

    local StealCleanAimTools = {
        ["Web Slinger"] = true,
        ["Paintball Gun"] = true,
        ["Laser Cape"] = true
    }

    -- Jugador que este sistema nunca debe seleccionar como objetivo.
    -- Esto afecta Aimbot, Web Slinger, Laser Cape y Auto Paintball,
    -- porque todos usan StealCleanGetBestEnemy().
    local StealCleanExcludedPlayerNames = {
        ["Tokito_2025Muichiro"] = true
    }

    local StealCleanCustomAimMode = false
    local StealCleanCustomAimTarget = nil
    local StealCleanAimCustomGui = nil
    local StealCleanAimCustomMinimized = false

    local function StealCleanIsExcludedPlayer(targetPlayer)
        return targetPlayer ~= nil
            and StealCleanExcludedPlayerNames[targetPlayer.Name] == true
    end

    local StealCleanHookedTools = {}
    local StealCleanPlayerMouse
    local StealCleanLastAimCheck = 0
    local StealCleanPaintballMain
    local StealCleanPaintballAddedConnection
    local StealCleanPaintballPlayerGuiConnection
    local StealCleanCharacterConnection
    local StealCleanHeartbeatConnection
    local StealCleanPaintballScanTaskStarted = false

    local function StealCleanResetTools()
        local char = StealCleanLP.Character
        if not char then
            return
        end

        pcall(function()
            StealCleanLP:SetAttribute("BlockTools", false)
            StealCleanLP:SetAttribute("Web", false)
            char:SetAttribute("BackpackReady", true)
        end)
    end

    local function StealCleanClearBoogieEffect()
        for _, obj in ipairs(StealCleanLighting:GetChildren()) do
            if obj.Name == "DiscoEffect" then
                pcall(function()
                    obj:Destroy()
                end)
            end
        end

        local controllers = StealCleanReplicatedStorage:FindFirstChild("Controllers")
        if not controllers then
            return
        end

        local controller = controllers:FindFirstChild("BoogieBombController")
        if not controller then
            return
        end

        local boom = controller:FindFirstChild("BOOM")
        if boom then
            pcall(function()
                boom:Stop()
            end)
        end
    end

    local function StealCleanGetMainHud()
        local playerGui = StealCleanLP:FindFirstChild("PlayerGui")
        return playerGui and playerGui:FindFirstChild("Main")
    end

    local function StealCleanIsPaintballSplat(obj)
        local main = StealCleanGetMainHud()

        if not StealCleanAntiPaintball or not main or obj.Parent ~= main then
            return false
        end

        if not obj:IsA("ImageLabel") and not obj:IsA("ImageButton") then
            return false
        end

        if obj:GetAttribute("__RYXPaintballIgnore") then
            return false
        end

        if obj:GetAttribute("__TokitoPaintballShrunk") then
            return false
        end

        return math.abs(obj.Rotation) > 0.01
    end

    local function StealCleanRemovePaintballSplat(obj)
        if not StealCleanIsPaintballSplat(obj) then
            return
        end

        obj:SetAttribute("__TokitoPaintballOriginalSize", obj.Size)
        obj:SetAttribute("__TokitoPaintballShrunk", true)
        obj.Size = UDim2.fromOffset(6, 6)
    end

    local function StealCleanRestorePaintballs()
        local main = StealCleanGetMainHud()
        if not main then
            return
        end

        for _, obj in ipairs(main:GetChildren()) do
            pcall(function()
                local original = obj:GetAttribute("__TokitoPaintballOriginalSize")
                if original then
                    obj.Size = original
                    obj:SetAttribute("__TokitoPaintballOriginalSize", nil)
                    obj:SetAttribute("__TokitoPaintballShrunk", nil)
                end
            end)
        end
    end

    local function StealCleanScanPaintball()
        if not StealCleanAntiPaintball then
            return
        end

        local main = StealCleanGetMainHud()
        if not main then
            return
        end

        for _, obj in ipairs(main:GetChildren()) do
            pcall(StealCleanRemovePaintballSplat, obj)
        end
    end

    local function StealCleanHookPaintballGui()
        local playerGui = StealCleanLP:FindFirstChild("PlayerGui")
        if not playerGui then
            return
        end

        local function hookMain(main)
            if not main then
                return
            end

            if main:GetAttribute("__TokitoPaintballHooked") then
                StealCleanPaintballMain = main
                return
            end

            main:SetAttribute("__TokitoPaintballHooked", true)
            StealCleanPaintballMain = main

            StealCleanPaintballAddedConnection = main.ChildAdded:Connect(function(obj)
                task.defer(function()
                    if StealCleanAntiPaintball then
                        pcall(StealCleanRemovePaintballSplat, obj)
                    end
                end)
            end)
        end

        hookMain(playerGui:FindFirstChild("Main"))

        if not StealCleanPaintballPlayerGuiConnection then
            StealCleanPaintballPlayerGuiConnection = playerGui.ChildAdded:Connect(function(obj)
                if obj.Name == "Main" then
                    task.defer(function()
                        hookMain(obj)
                    end)
                end
            end)
        end
    end

    local function StealCleanClearEffects()
        if StealCleanAntiGummy then
            StealCleanResetTools()
        end

        if StealCleanAntiBoogie then
            StealCleanClearBoogieEffect()
        end
    end

    local function StealCleanGetPlayerMouse()
        if StealCleanPlayerMouse then
            return StealCleanPlayerMouse
        end

        local packages = StealCleanReplicatedStorage:FindFirstChild("Packages")
        if not packages then
            return nil
        end

        pcall(function()
            local module = packages:FindFirstChild("PlayerMouse")
            if module then
                StealCleanPlayerMouse = require(module)
            end
        end)

        return StealCleanPlayerMouse
    end

    local function StealCleanGetBestEnemy()
        local char = StealCleanLP.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        local camera = workspace.CurrentCamera

        if not root or not camera then
            return nil
        end

        if StealCleanCustomAimMode then
            local selected = StealCleanCustomAimTarget
            if not selected or selected == StealCleanLP or not selected.Parent
                or StealCleanIsExcludedPlayer(selected) then
                return nil
            end
            local selectedCharacter = selected.Character
            local selectedRoot = selectedCharacter and selectedCharacter:FindFirstChild("HumanoidRootPart")
            local selectedHumanoid = selectedCharacter and selectedCharacter:FindFirstChildOfClass("Humanoid")
            if selectedRoot and selectedHumanoid and selectedHumanoid.Health > 0
                and (selectedRoot.Position - root.Position).Magnitude <= 500 then
                return selectedRoot
            end
            return nil
        end

        local bestTarget
        local bestScore = math.huge
        local cameraPosition = camera.CFrame.Position
        local cameraDirection = camera.CFrame.LookVector

        for _, player in ipairs(StealCleanPlayers:GetPlayers()) do
            if player ~= StealCleanLP
                and not StealCleanIsExcludedPlayer(player)
                and player.Character then
                local targetRoot = player.Character:FindFirstChild("HumanoidRootPart")
                local humanoid = player.Character:FindFirstChildOfClass("Humanoid")

                if targetRoot and humanoid and humanoid.Health > 0 then
                    local distance = (targetRoot.Position - root.Position).Magnitude

                    if distance <= 500 then
                        local direction = targetRoot.Position - cameraPosition

                        if direction.Magnitude > 0.01 then
                            local dot = cameraDirection:Dot(direction.Unit)
                            local angle = math.deg(math.acos(math.clamp(dot, -1, 1)))
                            local score = distance

                            if angle > 200 then
                                score = score + 1000
                            end

                            if score < bestScore then
                                bestScore = score
                                bestTarget = targetRoot
                            end
                        end
                    end
                end
            end
        end

        return bestTarget
    end

    local function StealCleanAimAtBestEnemy()
        if not StealCleanAimEnabled then
            return
        end

        local mouse = StealCleanGetPlayerMouse()
        if not mouse then
            return
        end

        local target = StealCleanGetBestEnemy()
        if not target or not target.Parent then
            return
        end

        local targetPlayer = StealCleanPlayers:GetPlayerFromCharacter(target.Parent)
        if StealCleanIsExcludedPlayer(targetPlayer) then
            return
        end

        local velocity = target.AssemblyLinearVelocity or Vector3.zero
        local predictedPosition = target.Position + velocity * 0.1

        pcall(function()
            mouse.Hit = CFrame.new(predictedPosition)
            mouse.Target = target
        end)
    end

    local function StealCleanHookTool(tool)
        if not tool or StealCleanHookedTools[tool] or not StealCleanAimTools[tool.Name] then
            return
        end

        StealCleanHookedTools[tool] = true

        tool.Activated:Connect(function()
            if StealCleanAimEnabled then
                pcall(StealCleanAimAtBestEnemy)
            end
        end)

        tool.Equipped:Connect(function()
            task.wait(0.1)

            if not StealCleanAimEnabled then
                return
            end

            pcall(StealCleanAimAtBestEnemy)
        end)
    end

    local function StealCleanWatchTools(parent)
        if not parent then
            return
        end

        for _, obj in ipairs(parent:GetChildren()) do
            if obj:IsA("Tool") and StealCleanAimTools[obj.Name] then
                StealCleanHookTool(obj)
            end
        end

        parent.ChildAdded:Connect(function(obj)
            task.wait(0.05)
            if obj:IsA("Tool") and StealCleanAimTools[obj.Name] then
                StealCleanHookTool(obj)
            end
        end)
    end

    local function StealCleanSetupAim()
        local backpack = StealCleanLP:FindFirstChild("Backpack")
        if backpack then
            StealCleanWatchTools(backpack)
        end

        if StealCleanLP.Character then
            StealCleanWatchTools(StealCleanLP.Character)
        end
    end

    local function StealCleanAutoFireTool(toolName)
        local now = tick()

        if now - (StealCleanAutoFireLast[toolName] or 0) < StealCleanAutoFireInterval then
            return
        end

        local character = StealCleanLP.Character
        if not character then
            return
        end

        local tool = character:FindFirstChild(toolName)
        if not tool or not tool:IsA("Tool") then
            return
        end

        local target = StealCleanGetBestEnemy()
        if not target or not target.Parent then
            return
        end

        local targetPlayer = StealCleanPlayers:GetPlayerFromCharacter(target.Parent)
        if StealCleanIsExcludedPlayer(targetPlayer) then
            return
        end

        local root = character:FindFirstChild("HumanoidRootPart")
        if not root then
            return
        end

        if (target.Position - root.Position).Magnitude > 100 then
            return
        end

        local mouse = StealCleanGetPlayerMouse()
        if not mouse then
            return
        end

        local velocity = target.AssemblyLinearVelocity or Vector3.zero
        local predictedPosition = target.Position + velocity * 0.1

        pcall(function()
            mouse.Hit = CFrame.new(predictedPosition)
            mouse.Target = target
            tool:Activate()
        end)

        StealCleanAutoFireLast[toolName] = now
    end

    local function StealCleanSetAutoCape(state)
        StealCleanAutoCapeEnabled = state
        if state then
            StealCleanSetupAim()
        end
    end

    local function StealCleanSetAutoPaintball(state)
        StealCleanAutoPaintballEnabled = state
        if state then
            StealCleanSetupAim()
        end
    end

    local function StealCleanSetAntiGummy(state)
        StealCleanAntiGummy = state
        if state then
            StealCleanResetTools()
        end
    end

    local function StealCleanSetAntiBoogie(state)
        StealCleanAntiBoogie = state
        if state then
            StealCleanClearBoogieEffect()
        end
    end

    local function StealCleanSetAntiPaintball(state)
        StealCleanAntiPaintball = state
        StealCleanHookPaintballGui()

        if state then
            StealCleanScanPaintball()
        else
            StealCleanRestorePaintballs()
        end
    end

    local function StealCleanSetAim(state)
        StealCleanAimEnabled = state
        if state then
            StealCleanSetupAim()
        end
    end

    if not StealCleanHeartbeatConnection then
        StealCleanHeartbeatConnection = StealCleanRunService.Heartbeat:Connect(function()
            pcall(StealCleanClearEffects)
        end)
    end

    if not StealCleanPaintballScanTaskStarted then
        StealCleanPaintballScanTaskStarted = true
        task.spawn(function()
            while task.wait(0.25) do
                if StealCleanAntiPaintball then
                    pcall(StealCleanScanPaintball)
                end
            end
        end)
    end

    StealCleanHookPaintballGui()
    StealCleanSetupAim()

    if not StealCleanCharacterConnection then
        StealCleanCharacterConnection = StealCleanLP.CharacterAdded:Connect(function(character)
            task.wait(0.2)

            if StealCleanAntiGummy then
                pcall(StealCleanResetTools)
            end

            if StealCleanAntiPaintball then
                pcall(StealCleanHookPaintballGui)
            end

            if StealCleanAimEnabled then
                pcall(StealCleanWatchTools, character)

                local backpack = StealCleanLP:FindFirstChild("Backpack")
                if backpack then
                    pcall(StealCleanWatchTools, backpack)
                end
            end
        end)
    end

    StealCleanRunService.RenderStepped:Connect(function()
        local now = tick()

        if StealCleanAimEnabled then
            if now - StealCleanLastAimCheck > 0.1 then
                StealCleanLastAimCheck = now
                pcall(StealCleanGetBestEnemy)
            end

            if StealCleanUserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                pcall(StealCleanAimAtBestEnemy)
            end
        end

        if StealCleanAutoCapeEnabled then
            pcall(StealCleanAutoFireTool, "Laser Cape")
        end

        if StealCleanAutoPaintballEnabled then
            pcall(StealCleanAutoFireTool, "Paintball Gun")
        end
    end)

    createToggle("Anti Gummy", function(state)
        StealCleanSetAntiGummy(state)
    end)

    createToggle("Anti Boogie", function(state)
        StealCleanSetAntiBoogie(state)
    end)

    createToggle("Anti Paintball", function(state)
        StealCleanSetAntiPaintball(state)
    end)

    local function StealCleanCreateAimCustomMenu()
        if StealCleanAimCustomGui and StealCleanAimCustomGui.Parent then
            StealCleanAimCustomGui.Enabled = true
            return
        end

        StealCleanCustomAimMode = true
        local gui = Instance.new("ScreenGui")
        gui.Name = "TokitoAimCustom"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.DisplayOrder = 1000002
        pcall(function() gui.Parent = game:GetService("CoreGui") end)
        if not gui.Parent then gui.Parent = StealCleanLP:WaitForChild("PlayerGui") end
        StealCleanAimCustomGui = gui

        local shadow = Instance.new("Frame")
        shadow.Name = "AimCustomShadow"
        shadow.Size = UDim2.fromOffset(326, 386)
        shadow.Position = UDim2.new(0.5, -163, 0.5, -193)
        shadow.BackgroundColor3 = Color3.fromRGB(0, 4, 12)
        shadow.BackgroundTransparency = 0.22
        shadow.BorderSizePixel = 0
        shadow.Parent = gui
        Instance.new("UICorner", shadow).CornerRadius = UDim.new(0, 22)

        local frame = Instance.new("Frame")
        frame.Name = "Main"
        frame.Size = UDim2.fromOffset(320, 380)
        frame.Position = UDim2.new(0.5, -160, 0.5, -190)
        frame.BackgroundColor3 = Color3.fromRGB(5, 12, 25)
        frame.BorderSizePixel = 0
        frame.ClipsDescendants = true
        frame.Parent = gui
        Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 19)
        local frameGradient = Instance.new("UIGradient", frame)
        frameGradient.Rotation = 90
        frameGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(12, 29, 52)),
            ColorSequenceKeypoint.new(0.52, Color3.fromRGB(5, 13, 28)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(3, 8, 19))
        })
        local stroke = Instance.new("UIStroke", frame)
        stroke.Thickness = 1.8
        stroke.Color = Color3.fromRGB(0, 170, 255)
        stroke.Transparency = 0.04
        local gradient = Instance.new("UIGradient", stroke)
        gradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 90, 255)),
            ColorSequenceKeypoint.new(0.28, Color3.fromRGB(0, 215, 255)),
            ColorSequenceKeypoint.new(0.52, Color3.fromRGB(104, 150, 255)),
            ColorSequenceKeypoint.new(0.78, Color3.fromRGB(0, 215, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 90, 255))
        })
        local innerStroke = Instance.new("UIStroke", frame)
        innerStroke.Thickness = 0.7
        innerStroke.Transparency = 0.62
        innerStroke.Color = Color3.fromRGB(111, 205, 255)

        local header = Instance.new("Frame")
        header.Size = UDim2.new(1, 0, 0, 56)
        header.BackgroundColor3 = Color3.fromRGB(8, 27, 50)
        header.BorderSizePixel = 0
        header.Parent = frame
        Instance.new("UICorner", header).CornerRadius = UDim.new(0, 18)
        local headerGradient = Instance.new("UIGradient", header)
        headerGradient.Rotation = 0
        headerGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(8, 67, 116)),
            ColorSequenceKeypoint.new(0.48, Color3.fromRGB(10, 39, 73)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 22, 45))
        })
        local headerAccent = Instance.new("Frame", header)
        headerAccent.Size = UDim2.new(1, -26, 0, 2)
        headerAccent.Position = UDim2.new(0, 13, 1, -2)
        headerAccent.BackgroundColor3 = Color3.fromRGB(0, 186, 255)
        headerAccent.BorderSizePixel = 0
        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, -112, 0, 24)
        title.Position = UDim2.fromOffset(14, 5)
        title.BackgroundTransparency = 1
        title.Text = "AIM CUSTOM"
        title.TextColor3 = Color3.fromRGB(230, 248, 255)
        title.Font = Enum.Font.GothamBlack
        title.TextSize = 16
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Parent = header
        local titleSubtitle = Instance.new("TextLabel")
        titleSubtitle.Size = UDim2.new(1, -112, 0, 15)
        titleSubtitle.Position = UDim2.fromOffset(14, 30)
        titleSubtitle.BackgroundTransparency = 1
        titleSubtitle.Text = "CONTROL DE OBJETIVO"
        titleSubtitle.TextColor3 = Color3.fromRGB(117, 200, 239)
        titleSubtitle.Font = Enum.Font.GothamMedium
        titleSubtitle.TextSize = 8
        titleSubtitle.TextXAlignment = Enum.TextXAlignment.Left
        titleSubtitle.Parent = header

        local minimize = Instance.new("TextButton")
        minimize.Size = UDim2.fromOffset(32, 32)
        minimize.Position = UDim2.new(1, -76, 0, 12)
        minimize.Text = "—"
        minimize.Font = Enum.Font.GothamBlack
        minimize.TextSize = 17
        minimize.TextColor3 = Color3.fromRGB(230, 248, 255)
        minimize.BackgroundColor3 = Color3.fromRGB(8, 60, 96)
        minimize.BorderSizePixel = 0
        minimize.AutoButtonColor = false
        minimize.Parent = header
        Instance.new("UICorner", minimize).CornerRadius = UDim.new(0, 10)
        local minimizeStroke = Instance.new("UIStroke", minimize)
        minimizeStroke.Thickness = 1
        minimizeStroke.Transparency = 0.24
        minimizeStroke.Color = Color3.fromRGB(0, 190, 255)
        local close = Instance.new("TextButton")
        close.Size = UDim2.fromOffset(32, 32)
        close.Position = UDim2.new(1, -38, 0, 12)
        close.Text = "×"
        close.Font = Enum.Font.GothamBlack
        close.TextSize = 20
        close.TextColor3 = Color3.fromRGB(255, 255, 255)
        close.BackgroundColor3 = Color3.fromRGB(75, 23, 42)
        close.BorderSizePixel = 0
        close.AutoButtonColor = false
        close.Parent = header
        Instance.new("UICorner", close).CornerRadius = UDim.new(0, 10)
        local closeStroke = Instance.new("UIStroke", close)
        closeStroke.Thickness = 1
        closeStroke.Transparency = 0.25
        closeStroke.Color = Color3.fromRGB(255, 81, 123)

        local status = Instance.new("TextLabel")
        status.Size = UDim2.new(1, -26, 0, 38)
        status.Position = UDim2.fromOffset(13, 64)
        status.BackgroundColor3 = Color3.fromRGB(7, 22, 40)
        status.BorderSizePixel = 0
        status.TextColor3 = Color3.fromRGB(210, 237, 255)
        status.Font = Enum.Font.GothamMedium
        status.TextSize = 10
        status.TextWrapped = true
        status.Text = "Selecciona un jugador para fijar el objetivo. Toca de nuevo para deseleccionar."
        status.Parent = frame
        Instance.new("UICorner", status).CornerRadius = UDim.new(0, 10)
        local statusStroke = Instance.new("UIStroke", status)
        statusStroke.Thickness = 0.8
        statusStroke.Transparency = 0.55
        statusStroke.Color = Color3.fromRGB(46, 115, 167)

        local list = Instance.new("ScrollingFrame")
        list.Name = "PlayerList"
        list.Size = UDim2.new(1, -26, 1, -122)
        list.Position = UDim2.fromOffset(13, 111)
        list.BackgroundColor3 = Color3.fromRGB(4, 14, 27)
        list.BorderSizePixel = 0
        list.ScrollBarThickness = 3
        list.ScrollBarImageColor3 = Color3.fromRGB(0, 195, 255)
        list.AutomaticCanvasSize = Enum.AutomaticSize.Y
        list.CanvasSize = UDim2.new()
        list.ScrollingDirection = Enum.ScrollingDirection.Y
        list.Parent = frame
        Instance.new("UICorner", list).CornerRadius = UDim.new(0, 12)
        local listStroke = Instance.new("UIStroke", list)
        listStroke.Thickness = 0.8
        listStroke.Transparency = 0.57
        listStroke.Color = Color3.fromRGB(29, 99, 151)
        local padding = Instance.new("UIPadding", list)
        padding.PaddingTop = UDim.new(0, 7)
        padding.PaddingBottom = UDim.new(0, 7)
        padding.PaddingLeft = UDim.new(0, 7)
        padding.PaddingRight = UDim.new(0, 7)
        local layout = Instance.new("UIListLayout", list)
        layout.Padding = UDim.new(0, 6)
        layout.SortOrder = Enum.SortOrder.LayoutOrder

        local function refreshStatus()
            if StealCleanCustomAimTarget and StealCleanCustomAimTarget.Parent then
                status.Text = "OBJETIVO: " .. StealCleanCustomAimTarget.Name .. "  •  Toca otra vez para desactivar"
                status.TextColor3 = Color3.fromRGB(100, 255, 210)
            else
                StealCleanCustomAimTarget = nil
                status.Text = "SIN OBJETIVO  •  El Aim Custom está desactivado"
                status.TextColor3 = Color3.fromRGB(210, 237, 255)
            end
        end

        local function refreshPlayers()
            for _, child in ipairs(list:GetChildren()) do
                if child:IsA("TextButton") then child:Destroy() end
            end
            local players = StealCleanPlayers:GetPlayers()
            table.sort(players, function(a, b) return a.Name:lower() < b.Name:lower() end)
            for _, targetPlayer in ipairs(players) do
                if targetPlayer ~= StealCleanLP and not StealCleanIsExcludedPlayer(targetPlayer) then
                    local row = Instance.new("TextButton")
                    row.Name = "Player_" .. targetPlayer.Name
                    row.Size = UDim2.new(1, -2, 0, 56)
                    row.BackgroundColor3 = targetPlayer == StealCleanCustomAimTarget and Color3.fromRGB(0, 73, 105) or Color3.fromRGB(10, 29, 49)
                    row.BorderSizePixel = 0
                    row.AutoButtonColor = false
                    row.Text = ""
                    row.Parent = list
                    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 11)
                    local rowStroke = Instance.new("UIStroke", row)
                    rowStroke.Thickness = targetPlayer == StealCleanCustomAimTarget and 1.7 or 0.8
                    rowStroke.Color = targetPlayer == StealCleanCustomAimTarget and Color3.fromRGB(0, 225, 255) or Color3.fromRGB(30, 86, 126)
                    rowStroke.Transparency = targetPlayer == StealCleanCustomAimTarget and 0.05 or 0.35
                    local username = Instance.new("TextLabel")
                    username.Size = UDim2.new(1, -18, 0, 25)
                    username.Position = UDim2.fromOffset(10, 4)
                    username.BackgroundTransparency = 1
                    username.Text = targetPlayer.Name
                    username.TextColor3 = Color3.fromRGB(245, 250, 255)
                    username.Font = Enum.Font.GothamBold
                    username.TextSize = 13
                    username.TextXAlignment = Enum.TextXAlignment.Left
                    username.TextTruncate = Enum.TextTruncate.AtEnd
                    username.Parent = row
                    local character = Instance.new("TextLabel")
                    character.Size = UDim2.new(1, -18, 0, 17)
                    character.Position = UDim2.fromOffset(10, 29)
                    character.BackgroundTransparency = 1
                    character.Text = "Personaje: " .. ((targetPlayer.Character and targetPlayer.Character.Name) or "Sin personaje")
                    character.TextColor3 = Color3.fromRGB(100, 190, 235)
                    character.Font = Enum.Font.Gotham
                    character.TextSize = 10
                    character.TextXAlignment = Enum.TextXAlignment.Left
                    character.TextTruncate = Enum.TextTruncate.AtEnd
                    character.Parent = row
                    row.Activated:Connect(function()
                        if StealCleanIsExcludedPlayer(targetPlayer) then return end
                        if StealCleanCustomAimTarget == targetPlayer then
                            StealCleanCustomAimTarget = nil
                        else
                            StealCleanCustomAimTarget = targetPlayer
                        end
                        refreshPlayers()
                        refreshStatus()
                    end)
                end
            end
            refreshStatus()
        end

        local dragging, dragStart, startPos
        header.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = frame.Position
            end
        end)
        header.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end
        end)
        StealCleanUserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - dragStart
                frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
                shadow.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X - 3, startPos.Y.Scale, startPos.Y.Offset + delta.Y - 3)
            end
        end)
        minimize.Activated:Connect(function()
            StealCleanAimCustomMinimized = not StealCleanAimCustomMinimized
            list.Visible = not StealCleanAimCustomMinimized
            status.Visible = not StealCleanAimCustomMinimized
            frame.Size = StealCleanAimCustomMinimized and UDim2.fromOffset(320, 56) or UDim2.fromOffset(320, 380)
            shadow.Visible = not StealCleanAimCustomMinimized
            titleSubtitle.Visible = not StealCleanAimCustomMinimized
            minimize.Text = StealCleanAimCustomMinimized and "+" or "—"
        end)
        close.Activated:Connect(function()
            gui.Enabled = false
        end)
        StealCleanPlayers.PlayerAdded:Connect(function() task.defer(refreshPlayers) end)
        StealCleanPlayers.PlayerRemoving:Connect(function(leaving)
            if StealCleanCustomAimTarget == leaving then StealCleanCustomAimTarget = nil end
            task.defer(refreshPlayers)
        end)
        refreshPlayers()
    end

    createToggle("Aim Custom", function(state)
        if state then
            StealCleanCreateAimCustomMenu()
        elseif StealCleanAimCustomGui then
            StealCleanAimCustomGui.Enabled = false
        end
    end)

    createToggle("Aimbot", function(state)
        StealCleanSetAim(state)
    end)

    createToggle("Auto Capa", function(state)
        StealCleanSetAutoCape(state)
    end)

    createToggle("Auto Paintball", function(state)
        StealCleanSetAutoPaintball(state)
    end)
end

-- ============================================================
-- AUTO KICK AL ROBAR TOGGLE SYSTEM
-- ============================================================

State = State or {}
Connections = Connections or {}
SharedState = SharedState or {}

do
    local ScriptLoaded = false

    local function SetAutoKickAlRobar(state)
        State.AutoKickAlRobarEnabled = state

        if state then
            -- Cargar el script una sola vez
            if not ScriptLoaded then
                ScriptLoaded = true

                pcall(function()
                    loadstring(game:HttpGet(
                        "https://raw.githubusercontent.com/mariandrespat18-cpu/Vrg/refs/heads/main/Atk"
                    ))()
                end)
            end
        end
    end

    -- Toggle en la interfaz del hub
    createToggle("Auto Kick Al Robar", function(state)
        SetAutoKickAlRobar(state)
    end)
end
-- ============================================================
-- TP TO BEST TOGGLE SYSTEM
-- ============================================================

State = State or {}
Connections = Connections or {}
SharedState = SharedState or {}

do
    local ScriptLoaded = false -- Evita volver a descargar el script si ya se ejecutó

    local function SetTpToBest(state)
        State.TpToBestEnabled = state

        if state then
            -- Si el toggle se activa y es la primera vez, ejecutamos el loadstring
            if not ScriptLoaded then
                ScriptLoaded = true
                
                -- Ejecutamos el script externo de forma segura
                pcall(function()
                    loadstring(game:HttpGet("https://raw.githubusercontent.com/mariandrespat18-cpu/Vrg/refs/heads/main/u.lua"))()
                end)
            end
            
            -- Opcional: Si el script 'u.lua' usa una variable global para funcionar, 
            -- puedes activarla aquí. Ejemplo:
            -- getgenv().AutoTp = true

        else
            -- Si el toggle se apaga
            
            -- Opcional: Desactiva la variable global de 'u.lua' para detenerlo
            -- getgenv().AutoTp = false
        end
    end

    -- Creamos el toggle en la interfaz de tu hub
    createToggle("Tp To Best", function(state)
        SetTpToBest(state)
    end)
end
-- ============================================================
-- TOKITO AUTO RNG TOGGLE SYSTEM
-- ============================================================

State = State or {}
Connections = Connections or {}
SharedState = SharedState or {}

do
    local ScriptLoaded = false

    local function SetTokitoAutoRNG(state)
        State.TokitoAutoRNGEnabled = state

        if state then
            if not ScriptLoaded then
                ScriptLoaded = true

                pcall(function()
                    loadstring(game:HttpGet("https://raw.githubusercontent.com/mariandrespat18-cpu/Vrg/refs/heads/main/R"))()
                end)
            end
        end
    end

    -- Toggle en la interfaz
    createToggle("Tokito Auto RNG", function(state)
        SetTokitoAutoRNG(state)
    end)
end
-- ============================================================
-- INVENTARIO CUSTOM TOGGLE SYSTEM
-- ============================================================

State = State or {}
Connections = Connections or {}
SharedState = SharedState or {}

do
    local ScriptLoaded = false

    local function SetInventarioCustom(state)
        State.InventarioCustomEnabled = state

        if state then
            -- Cargar el inventario una sola vez
            if not ScriptLoaded then
                ScriptLoaded = true

                pcall(function()
                    loadstring(game:HttpGet(
                        "https://raw.githubusercontent.com/mariandrespat18-cpu/Vrg/refs/heads/main/inv.lua"
                    ))()
                end)
            end
        end
    end

    -- Toggle en la interfaz del hub
    createToggle("Inventario Custom", function(state)
        SetInventarioCustom(state)
    end)
end
-- ============================================================
-- AP SPAMMER TOGGLE SYSTEM
-- ============================================================

State = State or {}
Connections = Connections or {}
SharedState = SharedState or {}

do
    local ScriptLoaded = false
    local apEnhancerConnections = {}
    local apPulseConnection = nil
    local apStyledGui = nil

    local AP_SPAMMER_URL =
        "https://raw.githubusercontent.com/mariandrespat18-cpu/Vrg/refs/heads/main/as"

    local AP_BLUE = Color3.fromRGB(0, 150, 255)
    local AP_CYAN = Color3.fromRGB(55, 220, 255)
    local AP_WHITE = Color3.fromRGB(247, 252, 255)
    local AP_DARK = Color3.fromRGB(3, 14, 31)

    local function disconnectAPEnhancer()
        for _, connection in ipairs(apEnhancerConnections) do
            pcall(function() connection:Disconnect() end)
        end
        table.clear(apEnhancerConnections)
        if apPulseConnection then
            pcall(function() apPulseConnection:Disconnect() end)
            apPulseConnection = nil
        end
        apStyledGui = nil
    end

    local function styleAPSpammerRow(row)
        if not row or not row.Parent or not row:IsA("TextButton") then
            return
        end

        local commandOrder = {
            ["🚀"] = 0,
            ["🏃"] = 1,
            ["🔒"] = 2,
            ["🎈"] = 3
        }

        row.BackgroundColor3 = Color3.fromRGB(7, 31, 60)
        row.AutoButtonColor = false
        row.ClipsDescendants = false

        local rowStroke = row:FindFirstChildOfClass("UIStroke")
        if rowStroke then
            rowStroke.Color = AP_BLUE
            rowStroke.Thickness = 1.15
            rowStroke.Transparency = 0.18
        end

        local rowGradient = row:FindFirstChild("TokitoAPRowGradient")
        if not rowGradient then
            rowGradient = Instance.new("UIGradient")
            rowGradient.Name = "TokitoAPRowGradient"
            rowGradient.Rotation = 0
            rowGradient.Parent = row
        end
        rowGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(14, 47, 82)),
            ColorSequenceKeypoint.new(0.55, Color3.fromRGB(8, 30, 58)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(4, 19, 40))
        })

        local nameLabel = nil
        local indexLabel = nil
        for _, child in ipairs(row:GetChildren()) do
            if child:IsA("TextLabel") then
                if child.Position.Y.Offset <= 3 then
                    if not nameLabel then nameLabel = child end
                else
                    indexLabel = child
                end
            end
        end

        if nameLabel then
            nameLabel.Position = UDim2.new(0, 34, 0, 1)
            nameLabel.Size = UDim2.new(1, -78, 0, 12)
            nameLabel.Font = Enum.Font.GothamBold
            nameLabel.TextSize = 10
            nameLabel.TextColor3 = AP_WHITE
            nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 20, 50)
            nameLabel.TextStrokeTransparency = 0.42
            nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
            nameLabel.ZIndex = row.ZIndex + 1
        end

        if indexLabel then
            indexLabel.Position = UDim2.new(1, -41, 0, 1)
            indexLabel.Size = UDim2.fromOffset(36, 12)
            indexLabel.Font = Enum.Font.GothamBold
            indexLabel.TextSize = 9
            indexLabel.TextColor3 = Color3.fromRGB(255, 221, 100)
            indexLabel.TextStrokeColor3 = Color3.fromRGB(30, 24, 8)
            indexLabel.TextStrokeTransparency = 0.42
            indexLabel.TextXAlignment = Enum.TextXAlignment.Right
            indexLabel.ZIndex = row.ZIndex + 1
        end

        for _, child in ipairs(row:GetChildren()) do
            if child:IsA("TextButton") and child ~= row then
                local emojiLabel = child:FindFirstChildWhichIsA("TextLabel")
                local emoji = emojiLabel and emojiLabel.Text or ""
                local orderIndex = commandOrder[emoji]
                if orderIndex ~= nil then
                    child.Name = "TokitoAPCommand_" .. ({"Rocket", "Ragdoll", "Jail", "Balloon"})[orderIndex + 1]
                    child.Size = UDim2.fromOffset(24, 21)
                    child.Position = UDim2.new(0, 30 + orderIndex * 26, 0, 12)
                    child.BackgroundColor3 = Color3.fromRGB(5, 49, 91)
                    child.BackgroundTransparency = 0.02
                    child.BorderSizePixel = 0
                    child.AutoButtonColor = false
                    child.Active = true
                    child.Selectable = false
                    child.ZIndex = row.ZIndex + 5

                    local corner = child:FindFirstChildOfClass("UICorner")
                    if not corner then
                        corner = Instance.new("UICorner")
                        corner.CornerRadius = UDim.new(0, 6)
                        corner.Parent = child
                    else
                        corner.CornerRadius = UDim.new(0, 6)
                    end

                    local iconStroke = child:FindFirstChildOfClass("UIStroke")
                    if not iconStroke then
                        iconStroke = Instance.new("UIStroke")
                        iconStroke.Parent = child
                    end
                    iconStroke.Color = emoji == "🎈" and AP_CYAN or AP_BLUE
                    iconStroke.Thickness = emoji == "🎈" and 1.55 or 1.15
                    iconStroke.Transparency = 0.06

                    if emojiLabel then
                        emojiLabel.Size = UDim2.fromScale(1, 1)
                        emojiLabel.Position = UDim2.fromScale(0, 0)
                        emojiLabel.BackgroundTransparency = 1
                        emojiLabel.TextSize = 14
                        emojiLabel.Font = Enum.Font.GothamBold
                        emojiLabel.TextColor3 = AP_WHITE
                        emojiLabel.TextStrokeColor3 = Color3.fromRGB(0, 25, 60)
                        emojiLabel.TextStrokeTransparency = 0.28
                        emojiLabel.TextXAlignment = Enum.TextXAlignment.Center
                        emojiLabel.TextYAlignment = Enum.TextYAlignment.Center
                        emojiLabel.ZIndex = child.ZIndex + 1
                    end
                end
            end
        end
    end

    local function enhanceAPSpammerUI()
        local playerGui = player and player:FindFirstChildOfClass("PlayerGui")
        local screenGui = playerGui and playerGui:FindFirstChild("Internal_AP_System")
        if not screenGui then
            return false
        end

        if apStyledGui == screenGui and screenGui.Parent then
            return true
        end

        disconnectAPEnhancer()
        apStyledGui = screenGui

        local main = nil
        for _, child in ipairs(screenGui:GetChildren()) do
            if child:IsA("Frame") then
                main = child
                break
            end
        end
        if not main then
            apStyledGui = nil
            return false
        end

        main.BackgroundColor3 = AP_DARK
        main.BorderSizePixel = 0
        local mainCorner = main:FindFirstChildOfClass("UICorner")
        if mainCorner then mainCorner.CornerRadius = UDim.new(0, 9) end

        local mainStroke = main:FindFirstChildOfClass("UIStroke")
        if mainStroke then
            mainStroke.Color = AP_BLUE
            mainStroke.Thickness = 1.65
            mainStroke.Transparency = 0.04
        end

        local mainGradient = main:FindFirstChildOfClass("UIGradient")
        if mainGradient then
            mainGradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(11, 54, 99)),
                ColorSequenceKeypoint.new(0.48, Color3.fromRGB(5, 28, 57)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(3, 13, 30))
            })
            mainGradient.Rotation = 90
        end

        local header = nil
        for _, descendant in ipairs(main:GetDescendants()) do
            if descendant:IsA("TextLabel") and descendant.Text == "AP Spammer" then
                header = descendant.Parent
                descendant.TextColor3 = AP_WHITE
                descendant.TextSize = 13
                descendant.Font = Enum.Font.GothamBlack
                descendant.TextStrokeColor3 = Color3.fromRGB(0, 30, 75)
                descendant.TextStrokeTransparency = 0.25
            end
        end

        local headerStroke = nil
        local headerGradient = nil
        if header and header:IsA("TextButton") then
            header.BackgroundColor3 = Color3.fromRGB(0, 83, 160)
            header.BorderSizePixel = 0
            header.AutoButtonColor = false
            headerStroke = header:FindFirstChildOfClass("UIStroke")
            if headerStroke then
                headerStroke.Color = AP_CYAN
                headerStroke.Thickness = 1.45
                headerStroke.Transparency = 0.03
            end
            headerGradient = header:FindFirstChildOfClass("UIGradient")
            if headerGradient then
                headerGradient.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 153, 255)),
                    ColorSequenceKeypoint.new(0.48, Color3.fromRGB(0, 93, 199)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 42, 96))
                })
                headerGradient.Rotation = 0
            end

            for _, child in ipairs(header:GetChildren()) do
                if child:IsA("TextLabel") and (child.Text == "▼" or child.Text == "▲") then
                    child.TextColor3 = AP_CYAN
                    child.TextSize = 12
                    child.TextStrokeColor3 = Color3.fromRGB(0, 25, 60)
                    child.TextStrokeTransparency = 0.2
                elseif child:IsA("TextButton") and child.Text == "👑" then
                    child.BackgroundColor3 = Color3.fromRGB(0, 124, 220)
                    child.TextColor3 = AP_WHITE
                    child.TextSize = 13
                    child.Font = Enum.Font.GothamBlack
                    child.ZIndex = header.ZIndex + 4
                    local crownStroke = child:FindFirstChildOfClass("UIStroke")
                    if crownStroke then
                        crownStroke.Color = AP_CYAN
                        crownStroke.Thickness = 1.3
                        crownStroke.Transparency = 0.04
                    end
                end
            end
        end

        local container = nil
        for _, child in ipairs(main:GetChildren()) do
            if child:IsA("Frame") and child ~= main then
                if child:FindFirstChildWhichIsA("ScrollingFrame") then
                    container = child
                    break
                end
            end
        end

        local playerList = nil
        if container then
            container.BackgroundColor3 = Color3.fromRGB(3, 17, 38)
            local containerStroke = container:FindFirstChildOfClass("UIStroke")
            if containerStroke then
                containerStroke.Color = AP_BLUE
                containerStroke.Thickness = 1.2
                containerStroke.Transparency = 0.12
            end
            playerList = container:FindFirstChildWhichIsA("ScrollingFrame")
            if playerList then
                playerList.ScrollBarThickness = 4
                playerList.ScrollBarImageColor3 = AP_CYAN
                playerList.ScrollBarImageTransparency = 0.04
            end

            for _, child in ipairs(container:GetChildren()) do
                if child:IsA("TextButton") and child.Text == "" then
                    child.BackgroundColor3 = Color3.fromRGB(7, 44, 82)
                    child.AutoButtonColor = false
                    local optionStroke = child:FindFirstChildOfClass("UIStroke")
                    if optionStroke then
                        optionStroke.Color = AP_BLUE
                        optionStroke.Thickness = 1.15
                        optionStroke.Transparency = 0.12
                    end
                    for _, label in ipairs(child:GetChildren()) do
                        if label:IsA("TextLabel") then
                            if label.Text == "Admin Panel Reversa" then
                                label.TextColor3 = AP_WHITE
                                label.TextSize = 10
                                label.Font = Enum.Font.GothamBold
                                label.TextStrokeColor3 = Color3.fromRGB(0, 23, 54)
                                label.TextStrokeTransparency = 0.35
                            elseif label.Text == "✓" then
                                label.TextColor3 = AP_CYAN
                                label.TextSize = 13
                            end
                        end
                    end
                end
            end
        end

        if playerList then
            for _, row in ipairs(playerList:GetChildren()) do
                if row:IsA("TextButton") then
                    styleAPSpammerRow(row)
                end
            end
            table.insert(apEnhancerConnections, playerList.ChildAdded:Connect(function(row)
                task.defer(function()
                    if row and row.Parent == playerList then
                        styleAPSpammerRow(row)
                    end
                end)
            end))
        end

        apPulseConnection = RunService.RenderStepped:Connect(function()
            if not screenGui.Parent or apStyledGui ~= screenGui then
                disconnectAPEnhancer()
                return
            end
            local pulse = (math.sin(os.clock() * 2.1) + 1) * 0.5
            local neon = AP_BLUE:Lerp(AP_CYAN, pulse)
            if mainStroke and mainStroke.Parent then
                mainStroke.Color = neon
            end
            if headerStroke and headerStroke.Parent then
                headerStroke.Color = AP_CYAN:Lerp(AP_BLUE, pulse * 0.55)
            end
            if headerGradient and headerGradient.Parent then
                headerGradient.Offset = Vector2.new(math.sin(os.clock() * 0.5) * 0.08, 0)
            end
        end)
        return true
    end

    local function scheduleAPSpammerEnhancement()
        task.spawn(function()
            for _ = 1, 30 do
                if enhanceAPSpammerUI() then
                    return
                end
                task.wait(0.1)
            end
        end)
    end

    local function SetAPSpammer(state)
        State.APSpammerEnabled = state

        if state then
            if not ScriptLoaded then
                ScriptLoaded = true
                pcall(function()
                    loadstring(game:HttpGet(AP_SPAMMER_URL))()
                end)
            end
            scheduleAPSpammerEnhancement()
        else
            State.APSpammerEnabled = false
        end
    end

    createToggle("AP Spammer", function(state)
        SetAPSpammer(state)
    end)
end
-- ============================================================
-- AP CIRCLE TOGGLE SYSTEM
-- ============================================================

State = State or {}
Connections = Connections or {}
SharedState = SharedState or {}

do
    local ScriptLoaded = false

    local AP_CIRCLE_URL =
        "https://raw.githubusercontent.com/mariandrespat18-cpu/Vrg/refs/heads/main/ac"

    local function SetAPCircle(state)
        State.APCircleEnabled = state

        if state and not ScriptLoaded then
            ScriptLoaded = true

            pcall(function()
                loadstring(game:HttpGet(AP_CIRCLE_URL))()
            end)
        end
    end

    createToggle("AP Circle", function(state)
        SetAPCircle(state)
    end)
end

-- ============================================================
--  CLONAR TOGGLE SYSTEM
-- ============================================================

State = State or {}

do
    local ScriptLoaded = false

    local function SetClone(state)
        State.CloneEnabled = state
        getgenv().CloneEnabled = state

        if state then
            if not ScriptLoaded then
                ScriptLoaded = true

                pcall(function()
                    loadstring(game:HttpGet("https://raw.githubusercontent.com/mariandrespat18-cpu/Vrg/refs/heads/main/Cl"))()
                end)
            end
        end
    end

    createToggle("Clonarse", function(state)
        SetClone(state)
    end)
end
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

State = State or {}

local fileName = "RayoPosition.txt"

-- ============================================================
-- CONFIGURACIÓN FLASH TP
-- ============================================================

local busy = false
local DELAY = 0.03

local function flash()
    local char = LocalPlayer.Character
    local backpack = LocalPlayer:FindFirstChild("Backpack")

    if not char or not backpack then
        return
    end

    local tool =
        char:FindFirstChild("Flash Teleport")
        or backpack:FindFirstChild("Flash Teleport")

    local humanoid = char:FindFirstChildOfClass("Humanoid")

    if not tool or not humanoid then
        return
    end

    pcall(function()
        if tool.Parent ~= char then
            humanoid:EquipTool(tool)
            task.wait()
        end

        if tool.Parent == char then
            tool:Activate()
        end
    end)
end

local function once()
    -- No ejecutar si Rayo está desactivado
    if not State.RayoEnabled then
        return
    end

    if busy then
        return
    end

    busy = true

    task.spawn(function()
        flash()
        task.wait(DELAY)
        busy = false
    end)
end

-- ============================================================
-- CARGAR POSICIÓN
-- ============================================================

local savedX, savedY = 30, 40

if isfile and isfile(fileName) and readfile then
    local data = readfile(fileName)
    local x, y = data:match("([^,]+),([^,]+)")

    if x and y then
        savedX = tonumber(x) or savedX
        savedY = tonumber(y) or savedY
    end
end

-- ============================================================
-- GUI
-- ============================================================

-- ============================================================
-- GUI
-- Estilo RGB oscuro premium, mismo tamaño 60x30
-- ============================================================

local RayoTweenService = game:GetService("TweenService")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RayoUI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = PlayerGui

-- Mantiene exactamente el tamaño original: 60x30
local button = Instance.new("TextButton")
button.Name = "RayoButton"
button.Text = ""
button.Size = UDim2.new(0, 60, 0, 30)
button.Position = UDim2.new(1, savedX, 0.5, savedY)
button.AnchorPoint = Vector2.new(1, 0.5)

button.BackgroundColor3 = Color3.fromRGB(5, 12, 25)
button.BackgroundTransparency = 0
button.TextColor3 = Color3.fromRGB(255, 255, 255)
button.Font = Enum.Font.GothamBold
button.TextSize = 11
button.AutoButtonColor = false
button.ClipsDescendants = true
button.Active = true
button.ZIndex = 10
button.Parent = screenGui

local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(0, 9)
buttonCorner.Parent = button

-- ============================================================
-- SOMBRA EXTERIOR
-- ============================================================

local shadow = Instance.new("Frame")
shadow.Name = "RayoShadow"
shadow.AnchorPoint = button.AnchorPoint
shadow.Size = button.Size
shadow.Position = UDim2.new(
    button.Position.X.Scale,
    button.Position.X.Offset + 1,
    button.Position.Y.Scale,
    button.Position.Y.Offset + 3
)
shadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
shadow.BackgroundTransparency = 0.48
shadow.BorderSizePixel = 0
shadow.ZIndex = 8
shadow.Active = false
shadow.Visible = button.Visible
shadow.Parent = screenGui

local shadowCorner = Instance.new("UICorner")
shadowCorner.CornerRadius = UDim.new(0, 9)
shadowCorner.Parent = shadow

-- ============================================================
-- BORDE RGB
-- ============================================================

local stroke = Instance.new("UIStroke")
stroke.Name = "RGBStroke"
stroke.Thickness = 1.35
stroke.Transparency = 0.04
stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
stroke.LineJoinMode = Enum.LineJoinMode.Round
stroke.ZIndex = 11
stroke.Parent = button

local strokeGradient = Instance.new("UIGradient")
strokeGradient.Name = "RGBGradient"
strokeGradient.Rotation = 0
strokeGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(0, 168, 255)),
    ColorSequenceKeypoint.new(0.24, Color3.fromRGB(58, 105, 255)),
    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(136, 75, 255)),
    ColorSequenceKeypoint.new(0.76, Color3.fromRGB(245, 74, 214)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(0, 224, 255))
})
strokeGradient.Parent = stroke

-- ============================================================
-- FONDO AZUL MUY OSCURO
-- ============================================================

local backgroundGradient = Instance.new("UIGradient")
backgroundGradient.Name = "DarkBlueGradient"
backgroundGradient.Rotation = 135
backgroundGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(10, 29, 53)),
    ColorSequenceKeypoint.new(0.28, Color3.fromRGB(8, 22, 42)),
    ColorSequenceKeypoint.new(0.55, Color3.fromRGB(7, 17, 34)),
    ColorSequenceKeypoint.new(0.78, Color3.fromRGB(13, 15, 42)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(23, 10, 47))
})
backgroundGradient.Parent = button

-- ============================================================
-- HALO RGB INTERIOR
-- ============================================================

local inner = Instance.new("Frame")
inner.Name = "InnerGlow"
inner.Size = UDim2.new(1, -4, 1, -4)
inner.Position = UDim2.new(0, 2, 0, 2)
inner.BackgroundColor3 = Color3.fromRGB(49, 160, 255)
inner.BackgroundTransparency = 0.95
inner.BorderSizePixel = 0
inner.ZIndex = 11
inner.Active = false
inner.Parent = button

local innerCorner = Instance.new("UICorner")
innerCorner.CornerRadius = UDim.new(0, 6)
innerCorner.Parent = inner

local innerGradient = Instance.new("UIGradient")
innerGradient.Name = "InnerRGB"
innerGradient.Rotation = 0
innerGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(0, 210, 255)),
    ColorSequenceKeypoint.new(0.32, Color3.fromRGB(40, 130, 255)),
    ColorSequenceKeypoint.new(0.58, Color3.fromRGB(140, 70, 255)),
    ColorSequenceKeypoint.new(0.82, Color3.fromRGB(255, 70, 210)),
    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(0, 190, 255))
})
innerGradient.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0.00, 0.80),
    NumberSequenceKeypoint.new(0.42, 0.95),
    NumberSequenceKeypoint.new(1.00, 0.82)
})
innerGradient.Parent = inner

-- ============================================================
-- PUNTO DE ESTADO
-- A la derecha, separado del texto
-- ============================================================

local dot = Instance.new("Frame")
dot.Name = "StatusDot"
dot.Size = UDim2.new(0, 4, 0, 4)
dot.Position = UDim2.new(1, -9, 0.5, -2)
dot.BackgroundColor3 = Color3.fromRGB(0, 221, 255)
dot.BorderSizePixel = 0
dot.ZIndex = 13
dot.Active = false
dot.Parent = button

local dotCorner = Instance.new("UICorner")
dotCorner.CornerRadius = UDim.new(1, 0)
dotCorner.Parent = dot

local dotStroke = Instance.new("UIStroke")
dotStroke.Thickness = 1
dotStroke.Transparency = 0.18
dotStroke.Color = Color3.fromRGB(175, 242, 255)
dotStroke.Parent = dot

-- ============================================================
-- TEXTO: CAPA INDEPENDIENTE, CENTRADA Y MUY LEGIBLE
-- ============================================================

local textLabel = Instance.new("TextLabel")
textLabel.Name = "RayoText"
textLabel.BackgroundTransparency = 1
textLabel.BorderSizePixel = 0
textLabel.Size = UDim2.new(1, -10, 1, 0)
textLabel.Position = UDim2.new(0.5, 0, 0.5, 0)
textLabel.AnchorPoint = Vector2.new(0.5, 0.5)
textLabel.Text = "RAYO"
textLabel.TextColor3 = Color3.fromRGB(248, 253, 255)
textLabel.TextTransparency = 0
textLabel.TextStrokeColor3 = Color3.fromRGB(0, 5, 15)
textLabel.TextStrokeTransparency = 0.18
textLabel.Font = Enum.Font.GothamBold
textLabel.TextSize = 11
textLabel.TextXAlignment = Enum.TextXAlignment.Center
textLabel.TextYAlignment = Enum.TextYAlignment.Center
textLabel.ZIndex = 20
textLabel.Active = false
textLabel.Parent = button

local textGradient = Instance.new("UIGradient")
textGradient.Name = "TextGradient"
textGradient.Rotation = 90
textGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(225, 248, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(175, 225, 255))
})
textGradient.Parent = textLabel

-- ============================================================
-- SINCRONIZAR SOMBRA
-- ============================================================

local function updateShadow()
    if shadow and shadow.Parent then
        shadow.Position = UDim2.new(
            button.Position.X.Scale,
            button.Position.X.Offset + 1,
            button.Position.Y.Scale,
            button.Position.Y.Offset + 3
        )
    end
end

-- ============================================================
-- CLICK = FLASH TP
-- ============================================================

button.Activated:Connect(function()
    once()
end)

-- ============================================================
-- ARRASTRAR BOTÓN
-- ============================================================

local dragging = false
local dragInput
local dragStart
local startPos

button.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPos = button.Position
    end
end)

button.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then

        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart

        button.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )

        updateShadow()
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        if dragging then
            dragging = false

            local x = button.Position.X.Offset
            local y = button.Position.Y.Offset

            if writefile then
                pcall(function()
                    writefile(
                        fileName,
                        tostring(x) .. "," .. tostring(y)
                    )
                end)
            end

            updateShadow()
        end
    end
end)

-- ============================================================
-- ANIMACIÓN RGB SUAVE
-- ============================================================

task.spawn(function()
    while button and button.Parent do
        local tween = RayoTweenService:Create(
            strokeGradient,
            TweenInfo.new(
                2.8,
                Enum.EasingStyle.Sine,
                Enum.EasingDirection.InOut
            ),
            {
                Offset = Vector2.new(1.15, 0)
            }
        )

        tween:Play()
        tween.Completed:Wait()

        if not button or not button.Parent then
            break
        end

        strokeGradient.Offset = Vector2.new(-1.15, 0)
    end
end)

task.spawn(function()
    while button and button.Parent do
        local tween = RayoTweenService:Create(
            innerGradient,
            TweenInfo.new(
                3.6,
                Enum.EasingStyle.Sine,
                Enum.EasingDirection.InOut
            ),
            {
                Offset = Vector2.new(-0.75, 0)
            }
        )

        tween:Play()
        tween.Completed:Wait()

        if not button or not button.Parent then
            break
        end

        innerGradient.Offset = Vector2.new(0.75, 0)
    end
end)

-- ============================================================
-- HOVER / PRESS
-- ============================================================

local normalStrokeColor = Color3.fromRGB(88, 210, 255)
local activeStrokeColor = Color3.fromRGB(150, 108, 255)

button.MouseEnter:Connect(function()
    RayoTweenService:Create(
        button,
        TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {
            BackgroundTransparency = 0.035
        }
    ):Play()

    RayoTweenService:Create(
        textLabel,
        TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {
            TextColor3 = Color3.fromRGB(255, 255, 255)
        }
    ):Play()

    RayoTweenService:Create(
        stroke,
        TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {
            Thickness = 1.7
        }
    ):Play()

    RayoTweenService:Create(
        dot,
        TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {
            BackgroundColor3 = Color3.fromRGB(105, 238, 255)
        }
    ):Play()
end)

button.MouseLeave:Connect(function()
    RayoTweenService:Create(
        button,
        TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {
            BackgroundTransparency = 0
        }
    ):Play()

    RayoTweenService:Create(
        textLabel,
        TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {
            TextColor3 = Color3.fromRGB(248, 253, 255)
        }
    ):Play()

    RayoTweenService:Create(
        stroke,
        TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {
            Thickness = 1.35
        }
    ):Play()

    RayoTweenService:Create(
        dot,
        TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {
            BackgroundColor3 = Color3.fromRGB(0, 221, 255)
        }
    ):Play()
end)

button.MouseButton1Down:Connect(function()
    RayoTweenService:Create(
        button,
        TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {
            BackgroundTransparency = 0.10
        }
    ):Play()

    RayoTweenService:Create(
        stroke,
        TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {
            Thickness = 1.8,
            Color = activeStrokeColor
        }
    ):Play()
end)

button.MouseButton1Up:Connect(function()
    RayoTweenService:Create(
        button,
        TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {
            BackgroundTransparency = 0.035
        }
    ):Play()

    RayoTweenService:Create(
        stroke,
        TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        {
            Thickness = 1.7,
            Color = normalStrokeColor
        }
    ):Play()
end)

-- ============================================================
-- RAYO TOGGLE SYSTEM
-- ============================================================

do
    local function SetRayo(state)
        State.RayoEnabled = state
        getgenv().RayoEnabled = state

        -- Mostrar / ocultar botón y su sombra
        button.Visible = state
        shadow.Visible = state
    end

    createToggle("Rayo Rayito Rayoso", function(state)
        SetRayo(state)
    end)
end
-- ============================================================
-- TOKITO HUB - INICIALIZACIÓN GLOBAL SEGURA
-- ============================================================

State = State or {}
Connections = Connections or {}
SharedState = SharedState or {}
Config = Config or {}

-- ============================================================
-- TOKITO ESP BEST
-- BRAINROT MANAGER - PROFESSIONAL UI EDITION
-- ============================================================

do

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer

-- ========================================================
-- CONFIGURACIÓN VISUAL
-- ========================================================

local COLORS = {

Background = Color3.fromRGB(8, 11, 18),    
Panel = Color3.fromRGB(12, 17, 27),    
Panel2 = Color3.fromRGB(16, 22, 34),    
Panel3 = Color3.fromRGB(20, 28, 42),    

Primary = Color3.fromRGB(0, 174, 255),    
PrimaryDark = Color3.fromRGB(0, 110, 205),    
PrimarySoft = Color3.fromRGB(88, 205, 255),    

Success = Color3.fromRGB(45, 221, 144),    
SuccessSoft = Color3.fromRGB(120, 255, 190),    

Danger = Color3.fromRGB(245, 70, 88),    
DangerDark = Color3.fromRGB(150, 35, 50),    

Warning = Color3.fromRGB(255, 193, 76),    

Text = Color3.fromRGB(245, 248, 255),    
TextSoft = Color3.fromRGB(170, 181, 200),    
TextMuted = Color3.fromRGB(105, 118, 140),    

Border = Color3.fromRGB(39, 51, 71),    
BorderSoft = Color3.fromRGB(31, 42, 59),    

Black = Color3.fromRGB(0, 0, 0)

}

local TWEEN_FAST =
TweenInfo.new(
0.12,
Enum.EasingStyle.Quart,
Enum.EasingDirection.Out
)

local TWEEN_NORMAL =
TweenInfo.new(
0.22,
Enum.EasingStyle.Quart,
Enum.EasingDirection.Out
)

local TWEEN_SMOOTH =
TweenInfo.new(
0.30,
Enum.EasingStyle.Quint,
Enum.EasingDirection.Out
)

-- ========================================================
-- ESTADO DEL ESP
-- ========================================================

local ignoredAnimals =
ignoredAnimals
or setmetatable({}, {__mode = "k"})

local animalESPEnabled = false

local espObjects =
espObjects
or {}

local animalESPCache =
animalESPCache
or {}

local animalESPThreshold = 0

local bestAnimalPart = nil
local bestAnimalValue = 0
local bestAnimalName = "Unknown"
local bestAnimalGenerationText = ""

local currentBeam = nil
local currentAttachments = {}

-- ========================================================
-- GUI STATE
-- ========================================================

local brainrotGui = nil
local launcherButton = nil

local mainWindow = nil
local mainScale = nil

local blacklistWindow = nil
local blacklistScale = nil

local bestNameLabel = nil
local bestValueLabel = nil
local bestGenerationLabel = nil
local statusLabel = nil
local hiddenCountLabel = nil
local enabledDot = nil

local blacklistSearch = nil
local blacklistList = nil
local blacklistCountLabel = nil
local blacklistEmptyLabel = nil

local menuOpen = false
local blacklistOpen = false

local guiConnections = {}

-- ========================================================
-- DECLARACIONES ANTICIPADAS
-- ========================================================

local clearAllESP
local updateBrainrotMenu
local rebuildBestAnimal
local createESPForPart
local startAnimalESP
local stopAnimalESP
local refreshESPAfterBlacklistChange

-- ========================================================
-- BLACKLIST
-- ========================================================

local BLACKLIST_SOURCE_URL =
"https://raw.githubusercontent.com/mariandrespat18-cpu/Vrg/refs/heads/main/br.txt"

local blacklistBrainrots = {}
local blacklistBrainrotNames = {}

local blacklistSourceLoaded = false
local blacklistLoading = false

-- ========================================================
-- UTILIDADES GUI
-- ========================================================

local function safeTween(object, tweenInfo, properties)

if not object then    
	return    
end    

pcall(function()    

	if object.Parent then    

		TweenService:Create(    
			object,    
			tweenInfo,    
			properties    
		):Play()    

	end    

end)

end

local function addCorner(object, radius)

local corner =    
	Instance.new("UICorner")    

corner.CornerRadius =    
	UDim.new(    
		0,    
		radius or 10    
	)    

corner.Parent = object    

return corner

end

local function addStroke(
object,
color,
thickness,
transparency
)

local stroke =    
	Instance.new("UIStroke")    

stroke.Color =    
	color or COLORS.Border    

stroke.Thickness =    
	thickness or 1    

stroke.Transparency =    
	transparency or 0    

stroke.Parent = object    

return stroke

end

local function addGradient(
object,
colorA,
colorB,
rotation
)

local gradient =    
	Instance.new("UIGradient")    

gradient.Color =    
	ColorSequence.new({    

		ColorSequenceKeypoint.new(    
			0,    
			colorA    
		),    

		ColorSequenceKeypoint.new(    
			1,    
			colorB    
		)    

	})    

gradient.Rotation =    
	rotation or 90    

gradient.Parent = object    

return gradient

end

local function createTextLabel(parent)

local label =    
	Instance.new(    
		"TextLabel"    
	)    

label.BackgroundTransparency = 1    
label.TextColor3 = COLORS.Text    
label.Font =    
	Enum.Font.GothamMedium    
label.TextSize = 12    
label.TextXAlignment =    
	Enum.TextXAlignment.Left    
label.Parent = parent    

return label

end

local function styleButton(button)

button.AutoButtonColor = false    
button.BorderSizePixel = 0    

addCorner(button, 9)    

local scale =    
	Instance.new("UIScale")    

scale.Scale = 1    
scale.Parent = button    

button.MouseEnter:Connect(function()    

	safeTween(    
		scale,    
		TWEEN_FAST,    
		{Scale = 1.025}    
	)    

end)    

button.MouseLeave:Connect(function()    

	safeTween(    
		scale,    
		TWEEN_FAST,    
		{Scale = 1}    
	)    

end)    

button.MouseButton1Down:Connect(function()    

	safeTween(    
		scale,    
		TWEEN_FAST,    
		{Scale = 0.97}    
	)    

end)    

button.MouseButton1Up:Connect(function()    

	safeTween(    
		scale,    
		TWEEN_FAST,    
		{Scale = 1.025}    
	)    

end)    

return scale

end

local function registerGuiConnection(connection)

if connection then    
	table.insert(    
		guiConnections,    
		connection    
	)    
end    

return connection

end

local function disconnectGuiConnections()

for _, connection in ipairs(    
	guiConnections    
) do    

	if typeof(connection)    
		== "RBXScriptConnection" then    

		pcall(function()    
			connection:Disconnect()    
		end)    

	end    

end    

table.clear(    
	guiConnections    
)

end

-- ========================================================
-- DRAG PROFESIONAL
-- ========================================================

local function makeDraggable(
handle,
object
)

local dragging = false    
local dragStart = nil    
local startPosition = nil    
local dragInput = nil    

registerGuiConnection(    
	handle.InputBegan:Connect(    
		function(input)    

			if input.UserInputType    
				== Enum.UserInputType.MouseButton1    
				or input.UserInputType    
				== Enum.UserInputType.Touch then    

				dragging = true    

				dragStart =    
					input.Position    

				startPosition =    
					object.Position    

				input.Changed:Connect(    
					function()    

						if input.UserInputState    
							== Enum.UserInputState.End then    

							dragging = false    

						end    

					end    
				)    

			end    

		end    
	)    
)    

registerGuiConnection(    
	handle.InputChanged:Connect(    
		function(input)    

			if input.UserInputType    
				== Enum.UserInputType.MouseMovement    
				or input.UserInputType    
				== Enum.UserInputType.Touch then    

				dragInput = input    

			end    

		end    
	)    
)    

registerGuiConnection(    
	UIS.InputChanged:Connect(    
		function(input)    

			if not dragging    
				or input ~= dragInput    
				or not object.Parent then    

				return    

			end    

			local delta =    
				input.Position    
				-    
				dragStart    

			object.Position =    
				UDim2.new(    
					startPosition.X.Scale,    
					startPosition.X.Offset + delta.X,    
					startPosition.Y.Scale,    
					startPosition.Y.Offset + delta.Y    
				)    

		end    
	)    
)

end

-- ========================================================
-- NORMALIZAR NOMBRE
-- ========================================================

local function normalizeBrainrotName(name)

return tostring(name or "")    
	:lower()    
	:gsub("%s+", " ")    
	:gsub("^%s+", "")    
	:gsub("%s+$", "")

end

-- ========================================================
-- LOAD BLACKLIST
-- ========================================================

local function loadSavedBrainrotBlacklist()

pcall(function()    

	if type(Config) ~= "table" then    
		return    
	end    

	local saved =    
		Config["BrainrotBlacklist"]    

	if type(saved) ~= "table" then    
		return    
	end    

	for _, name in pairs(saved) do    

		if type(name) == "string" then    

			local normalized =    
				normalizeBrainrotName(    
					name    
				)    

			if normalized ~= "" then    

				blacklistBrainrots[    
					normalized    
				] = true    

			end    

		end    

	end    

end)

end

loadSavedBrainrotBlacklist()

-- ========================================================
-- SAVE BLACKLIST
-- ========================================================

local function saveBrainrotBlacklist()

pcall(function()    

	if type(Config) ~= "table" then    
		return    
	end    

	local saved = {}    

	for normalizedName, state in pairs(    
		blacklistBrainrots    
	) do    

		if state == true    
			and type(normalizedName)    
			== "string"    
			and normalizedName ~= "" then    

			table.insert(    
				saved,    
				normalizedName    
			)    

		end    

	end    

	table.sort(saved)    

	Config["BrainrotBlacklist"] =    
		saved    

	if type(saveConfig)    
		== "function" then    

		pcall(saveConfig)    

	end    

end)

end

-- ========================================================
-- CHECK BLACKLIST
-- ========================================================

local function isBrainrotBlacklisted(name)

local normalized =    
	normalizeBrainrotName(name)    

if normalized == "" then    
	return false    
end    

return    
	blacklistBrainrots[    
		normalized    
	]    
	== true

end

-- ========================================================
-- REMOTE BLACKLIST
-- ========================================================

local function loadBlacklistBrainrotNames()

if blacklistSourceLoaded then    
	return true    
end    

if blacklistLoading then    
	return false    
end    

blacklistLoading = true    

local response = nil    
local success = false    

pcall(function()    

	response =    
		game:HttpGet(    
			BLACKLIST_SOURCE_URL,    
			true    
		)    

	if response    
		and tostring(response) ~= "" then    

		success = true    

	end    

end)    

if not success then    

	pcall(function()    

		local HttpService =    
			game:GetService(    
				"HttpService"    
			)    

		response =    
			HttpService:GetAsync(    
				BLACKLIST_SOURCE_URL    
			)    

		if response    
			and tostring(response) ~= "" then    

			success = true    

		end    

	end)    

end    

if not success then    

	blacklistLoading = false    
	return false    

end    

table.clear(    
	blacklistBrainrotNames    
)    

local seen = {}    

for line in tostring(    
	response    
):gmatch("[^\r\n]+") do    

	line =    
		line:gsub(    
			"^%s+",    
			""    
		)    

	line =    
		line:gsub(    
			"%s+$",    
			""    
		)    

	if line ~= "" then    

		local normalized =    
			normalizeBrainrotName(    
				line    
			)    

		if normalized ~= ""    
			and not seen[normalized] then    

			seen[normalized] = true    

			table.insert(    
				blacklistBrainrotNames,    
				line    
			)    

		end    

	end    

end    

table.sort(    
	blacklistBrainrotNames,    
	function(a, b)    

		return    
			normalizeBrainrotName(a)    
			<    
			normalizeBrainrotName(b)    

	end    
)    

blacklistSourceLoaded =    
	#blacklistBrainrotNames > 0    

blacklistLoading = false    

return blacklistSourceLoaded

end

-- ========================================================
-- BLACKLIST COUNT
-- ========================================================

local function getBlacklistCount()

local count = 0    

for _, state in pairs(    
	blacklistBrainrots    
) do    

	if state == true then    
		count += 1    
	end    

end    

return count

end

-- ========================================================
-- BLACKLIST SEARCH
-- ========================================================

local function getFilteredBlacklistNames(
searchText
)

loadBlacklistBrainrotNames()    

local search =    
	normalizeBrainrotName(    
		searchText    
	)    

local results = {}    

for index, name in ipairs(    
	blacklistBrainrotNames    
) do    

	local normalized =    
		normalizeBrainrotName(    
			name    
		)    

	local matchStart =    
		normalized:find(    
			search,    
			1,    
			true    
		)    

	if search == ""    
		or matchStart then    

		local score = 0    

		if search == "" then    

			score = 500    

		elseif normalized == search then    

			score = 10000    

		elseif normalized:sub(    
			1,    
			#search    
		) == search then    

			score = 9000    

		else    

			local words = {}    

			for word in normalized:gmatch(    
				"%S+"    
			) do    

				table.insert(    
					words,    
					word    
				)    

			end    

			for _, word in ipairs(    
				words    
			) do    

				if word:sub(    
					1,    
					#search    
				) == search then    

					score =    
						math.max(    
							score,    
							8000    
						)    

				end    

			end    

			if score == 0 then    

				score =    
					7000    
					-    
					matchStart    

			end    

		end    

		table.insert(    
			results,    
			{    
				name = name,    
				index = index,    
				matchScore = score    
			}    
		)    

	end    

end    

table.sort(    
	results,    
	function(a, b)    

		if a.matchScore    
			~=    
			b.matchScore then    

			return    
				a.matchScore    
				>    
				b.matchScore    

		end    

		return    
			a.index    
			<    
			b.index    

	end    
)    

return results

end

-- ========================================================
-- PARSE ANIMAL
-- ========================================================

local function parseAnimalData(part)

local success, result =    
	pcall(function()    

		if not part    
			or not part.Parent    
			or not part:IsDescendantOf(    
				Workspace    
			) then    

			return nil    

		end    

		local overhead =    
			part:FindFirstChild(    
				"AnimalOverhead"    
			)    

		if not overhead    
			or not overhead:IsA(    
				"SurfaceGui"    
			) then    

			return nil    

		end    

		local generationLabel =    
			overhead:FindFirstChild(    
				"Generation"    
			)    

		local displayNameLabel =    
			overhead:FindFirstChild(    
				"DisplayName"    
			)    

		if not generationLabel    
			or not displayNameLabel then    

			return nil    

		end    

		local generationText =    
			tostring(    
				generationLabel.Text    
				or ""    
			)    

		local animalName =    
			tostring(    
				displayNameLabel.Text    
				or ""    
			)    

		if generationText == ""    
			or animalName == "" then    

			return nil    

		end    

		local firstValue =    
			generationText:match(    
				"^%$([^%s]+)/s"    
			)    

		if not firstValue then    

			firstValue =    
				generationText:match(    
					"^%$([^/]+)/s"    
				)    

		end    

		if not firstValue then    
			return nil    
		end    

		local cleanText =    
			firstValue:gsub(    
				"%s+",    
				""    
			)    

		local multiplier = 1    

		if cleanText:find("T") then    

			multiplier =    
				1000000000000    

			cleanText =    
				cleanText:gsub(    
					"T",    
					""    
				)    

		elseif cleanText:find("B") then    

			multiplier =    
				1000000000    

			cleanText =    
				cleanText:gsub(    
					"B",    
					""    
				)    

		elseif cleanText:find("M") then    

			multiplier =    
				1000000    

			cleanText =    
				cleanText:gsub(    
					"M",    
					""    
				)    

		elseif cleanText:find("K") then    

			multiplier =    
				1000    

			cleanText =    
				cleanText:gsub(    
					"K",    
					""    
				)    

		end    

		local numberValue =    
			tonumber(    
				cleanText    
			)    

		if not numberValue then    
			return nil    
		end    

		return {    

			value =    
				numberValue    
				*    
				multiplier,    

			name =    
				animalName,    

			generation =    
				generationText    

		}    

	end)    

if success then    
	return result    
end    

return nil

end

-- ========================================================
-- FORMAT VALUE
-- ========================================================

local function formatBrainrotValue(value)

if not value or value <= 0 then    
	return "$0/s"    
end    

if value >=    
	1000000000000 then    

	return string.format(    
		"$%.2fT/s",    
		value /    
		1000000000000    
	)    

elseif value >=    
	1000000000 then    

	return string.format(    
		"$%.2fB/s",    
		value /    
		1000000000    
	)    

elseif value >=    
	1000000 then    

	return string.format(    
		"$%.2fM/s",    
		value /    
		1000000    
	)    

elseif value >=    
	1000 then    

	return string.format(    
		"$%.2fK/s",    
		value /    
		1000    
	)    

end    

return string.format(    
	"$%d/s",    
	math.floor(value)    
)

end

-- ========================================================
-- CLEAR ESP
-- ========================================================

clearAllESP = function()

for _, object in ipairs(    
	espObjects    
) do    

	if object then    

		pcall(function()    
			object:Destroy()    
		end)    

	end    

end    

table.clear(    
	espObjects    
)    

if currentBeam then    

	pcall(function()    
		currentBeam:Destroy()    
	end)    

	currentBeam = nil    

end    

for _, attachment in pairs(    
	currentAttachments    
) do    

	pcall(function()    
		attachment:Destroy()    
	end)    

end    

table.clear(    
	currentAttachments    
)

end

-- ========================================================
-- CREATE BEAM
-- ========================================================

local function createBeam(part)

if not part    
	or not part.Parent then    
	return    
end    

clearAllESP()    

local character =    
	LocalPlayer.Character    

if not character then    
	return    
end    

local hrp =    
	character:FindFirstChild(    
		"HumanoidRootPart"    
	)    

if not hrp then    
	return    
end    

local attachment0 =    
	Instance.new(    
		"Attachment"    
	)    

attachment0.Name =    
	"TokitoESP_PlayerAttachment"    

attachment0.Parent =    
	hrp    

local attachment1 =    
	Instance.new(    
		"Attachment"    
	)    

attachment1.Name =    
	"TokitoESP_TargetAttachment"    

attachment1.Parent =    
	part    

local beam =    
	Instance.new(    
		"Beam"    
	)    

beam.Name =    
	"TokitoESP_Beam"    

beam.Attachment0 =    
	attachment0    

beam.Attachment1 =    
	attachment1    

beam.Width0 = 0.4    
beam.Width1 = 0.4    
beam.FaceCamera = true    
beam.LightEmission = 1    
beam.Brightness = 5    

beam.Color =    
	ColorSequence.new(    
		Color3.fromRGB(    
			0,    
			255,    
			120    
		)    
	)    

beam.Parent =    
	hrp    

currentBeam =    
	beam    

currentAttachments = {    
	attachment0,    
	attachment1    
}

end

-- ========================================================
-- CREATE ESP
-- ========================================================

createESPForPart = function(part)

if not animalESPEnabled then    
	return    
end    

if not part    
	or not part.Parent    
	or not part:IsDescendantOf(    
		Workspace    
	) then    
	return    
end    

if ignoredAnimals[part] then    
	return    
end    

local data =    
	parseAnimalData(part)    

if not data then    
	return    
end    

if data.value <    
	animalESPThreshold then    
	return    
end    

if isBrainrotBlacklisted(    
	data.name    
) then    
	return    
end    

if bestAnimalPart    
	and bestAnimalPart ~= part    
	and data.value <    
		bestAnimalValue then    
	return    
end    

-- Solamente destruimos los objetos ESP anteriores.    
-- No destruimos conexiones ni otros elementos del hub.    
for _, object in ipairs(    
	espObjects    
) do    

	if object then    

		pcall(function()    
			object:Destroy()    
		end)    

	end    

end    

table.clear(    
	espObjects    
)    

if currentBeam then    

	pcall(function()    
		currentBeam:Destroy()    
	end)    

	currentBeam = nil    

end    

for _, attachment in pairs(    
	currentAttachments    
) do    

	pcall(function()    
		attachment:Destroy()    
	end)    

end    

table.clear(    
	currentAttachments    
)    

bestAnimalPart =    
	part    

bestAnimalValue =    
	data.value    

bestAnimalName =    
	data.name    

bestAnimalGenerationText =    
	data.generation    

local billboard =    
	Instance.new(    
		"BillboardGui"    
	)    

billboard.Name =    
	"TokitoBestESP"    

billboard.Adornee =    
	part    

billboard.Size =    
	UDim2.new(    
		0,    
		260,    
		0,    
		70   
	)    

billboard.StudsOffset =    
	Vector3.new(    
		0,    
		-3,    
		0    
	)    

billboard.AlwaysOnTop =    
	true    

billboard.MaxDistance =    
	math.huge    

billboard.Parent =    
	part    

local nameLabel =
	Instance.new(
		"TextLabel"
	)

nameLabel.Size =
	UDim2.new(
		1,
		0,
		0,
		30
	)

nameLabel.Position =
	UDim2.new(
		0,
		0,
		0,
		0
	)

nameLabel.BackgroundTransparency =
	1

nameLabel.Text =
	data.name

nameLabel.TextColor3 =
	Color3.fromRGB(
		255,
		255,
		255
	)

nameLabel.TextStrokeTransparency =
	0

nameLabel.TextStrokeColor3 =
	Color3.fromRGB(
		0,
		0,
		0
	)

nameLabel.Font =
	Enum.Font.GothamBold

nameLabel.TextSize =
	24

nameLabel.Parent =
	billboard

local generationLabel =
	Instance.new(
		"TextLabel"
	)

generationLabel.Size =
	UDim2.new(
		1,
		0,
		0,
		30
	)

generationLabel.Position =
	UDim2.new(
		0,
		0,
		0,
		30
	)

generationLabel.BackgroundTransparency =
	1

generationLabel.Text =
	data.generation

generationLabel.TextColor3 =
	Color3.fromRGB(
		0,
		255,
		120
	)

generationLabel.TextStrokeTransparency =
	0

generationLabel.TextStrokeColor3 =
	Color3.fromRGB(
		0,
		0,
		0
	)

generationLabel.Font =
	Enum.Font.GothamBold

generationLabel.TextSize =
	22

generationLabel.Parent =
	billboard

animalESPCache[part] =    
	billboard    

table.insert(    
	espObjects,    
	billboard    
)    

-- Beam separado para evitar que clearAllESP    
-- destruya el Billboard recién creado.    
local character =    
	LocalPlayer.Character    

local hrp =    
	character    
	and character:FindFirstChild(    
		"HumanoidRootPart"    
	)    

if hrp then    

	local attachment0 =    
		Instance.new(    
			"Attachment"    
		)    

	attachment0.Name =    
		"TokitoESP_PlayerAttachment"    

	attachment0.Parent =    
		hrp    

	local attachment1 =    
		Instance.new(    
			"Attachment"    
		)    

	attachment1.Name =    
		"TokitoESP_TargetAttachment"    

	attachment1.Parent =    
		part    

	local beam =    
		Instance.new(    
			"Beam"    
		)    

	beam.Name =    
		"TokitoESP_Beam"    

	beam.Attachment0 =    
		attachment0    

	beam.Attachment1 =    
		attachment1    

	beam.Width0 =    
		0.4    

	beam.Width1 =    
		0.4    

	beam.FaceCamera =    
		true    

	beam.LightEmission =    
		1    

	beam.Brightness =    
		5    

	beam.Color =    
		ColorSequence.new(    
			COLORS.Success    
		)    

	beam.Parent =    
		hrp    

	currentBeam =    
		beam    

	currentAttachments = {    
		attachment0,    
		attachment1    
	}    

end    

updateBrainrotMenu()

end

-- ========================================================
-- REBUILD BEST
-- ========================================================

rebuildBestAnimal =
function(debris)

if not debris    
		or not animalESPEnabled then    

		return    

	end    

	local bestPart =    
		nil    

	local bestValue =    
		0    

	local bestName =    
		"Unknown"    

	local bestGen =    
		""    

	for _, part in ipairs(    
		debris:GetChildren()    
	) do    

		if part.Name ==    
			"FastOverheadTemplate"    
			and part:IsA(    
				"BasePart"    
			) then    

			if not ignoredAnimals[    
				part    
			] then    

				local data =    
					parseAnimalData(    
						part    
					)    

				if data    
					and data.value >=    
						animalESPThreshold    
					and not isBrainrotBlacklisted(    
						data.name    
					) then    

					if data.value >    
						bestValue then    

						bestValue =    
							data.value    

						bestPart =    
							part    

						bestName =    
							data.name    

						bestGen =    
							data.generation    

					end    

				end    

			end    

		end    

	end    

	-- Limpiar solamente el ESP 3D actual.    
	if bestAnimalPart ~= bestPart then    
		clearAllESP()    
	end    

	bestAnimalPart =    
		bestPart    

	bestAnimalValue =    
		bestValue    

	bestAnimalName =    
		bestName    

	bestAnimalGenerationText =    
		bestGen    

	if bestPart then    

		createESPForPart(    
			bestPart    
		)    

	else    

		clearAllESP()    

		updateBrainrotMenu()    

	end    

end

-- ========================================================
-- UPDATE MAIN UI
-- ========================================================

updateBrainrotMenu =
function()

if not mainWindow    
		or not mainWindow.Parent then    

		return    

	end    

	local found =    
		bestAnimalPart    
		and bestAnimalPart.Parent    

	if found then    

		bestNameLabel.Text =    
			tostring(    
				bestAnimalName    
			)    

		bestValueLabel.Text =    
			formatBrainrotValue(    
				bestAnimalValue    
			)    

		bestGenerationLabel.Text =    
			bestAnimalGenerationText    

		statusLabel.Text =    
			"TARGET DETECTADO"    

		statusLabel.TextColor3 =    
			COLORS.Success    

		enabledDot.BackgroundColor3 =    
			COLORS.Success    

	else    

		bestNameLabel.Text =    
			"Ninguno detectado"    

		bestValueLabel.Text =    
			"$0/s"    

		bestGenerationLabel.Text =    
			"Esperando brainrots..."    

		statusLabel.Text =    
			"BUSCANDO..."    

		statusLabel.TextColor3 =    
			COLORS.Warning    

		enabledDot.BackgroundColor3 =    
			COLORS.Warning    

	end    

	local hidden =    
		0    

	for _ in pairs(    
		ignoredAnimals    
	) do    
		hidden += 1    
	end    

	hiddenCountLabel.Text =    
		tostring(    
			hidden    
		)    
		..    
		" ocultados"    

end

-- ========================================================
-- HIDE CURRENT
-- ========================================================

local function hideCurrentBestBrainrot()

if not bestAnimalPart    
	or not bestAnimalPart.Parent then    

	return    

end    

ignoredAnimals[    
	bestAnimalPart    
] = {    
	name =    
		bestAnimalName,    

	value =    
		bestAnimalValue,    

	generation =    
		bestAnimalGenerationText    
}    

local debris =    
	Workspace:FindFirstChild(    
		"Debris"    
	)    

if debris then    

	rebuildBestAnimal(    
		debris    
	)    

else    

	clearAllESP()    

	bestAnimalPart = nil    
	bestAnimalValue = 0    
	bestAnimalName = "Unknown"    
	bestAnimalGenerationText = ""    

	updateBrainrotMenu()    

end

end

-- ========================================================
-- SHOW ALL
-- ========================================================

local function showAllBrainrots()

table.clear(    
	ignoredAnimals    
)    

local debris =    
	Workspace:FindFirstChild(    
		"Debris"    
	)    

if debris then    

	rebuildBestAnimal(    
		debris    
	)    

else    

	clearAllESP()    

	bestAnimalPart = nil    
	bestAnimalValue = 0    
	bestAnimalName = "Unknown"    
	bestAnimalGenerationText = ""    

	updateBrainrotMenu()    

end

end

-- ========================================================
-- CREATE MAIN GUI
-- ========================================================

local function createMainGUI()

if brainrotGui    
	and brainrotGui.Parent then    

	return    

end    

brainrotGui =    
	Instance.new(    
		"ScreenGui"    
	)    

brainrotGui.Name =    
	"TokitoBrainrotESP"    

brainrotGui.ResetOnSpawn =    
	false    

brainrotGui.IgnoreGuiInset =    
	true    

brainrotGui.ZIndexBehavior =    
	Enum.ZIndexBehavior.Sibling    

pcall(function()    
	brainrotGui.Parent =    
		gethui()    
end)    

if not brainrotGui.Parent then    

	brainrotGui.Parent =    
		game:GetService(    
			"CoreGui"    
		)    

end    

-- ====================================================    
-- MAIN WINDOW    
-- ====================================================    

mainWindow =    
	Instance.new(    
		"Frame"    
	)    

mainWindow.Name =    
	"Manager"    

mainWindow.AnchorPoint =    
	Vector2.new(    
		0.5,    
		0.5    
	)    

mainWindow.Position =    
	UDim2.new(    
		0.5,    
		0,    
		0.5,    
		0    
	)    

mainWindow.Size =    
	UDim2.new(    
		0,    
		390,    
		0,    
		295    
	)    

mainWindow.BackgroundColor3 =    
	COLORS.Background    

mainWindow.BorderSizePixel =    
	0    

mainWindow.Visible =    
	false    

mainWindow.Parent =    
	brainrotGui    

addCorner(    
	mainWindow,    
	16    
)    

addStroke(    
	mainWindow,    
	COLORS.Border,    
	1.2,    
	0.15    
)    

addGradient(    
	mainWindow,    
	Color3.fromRGB(    
		13,    
		19,    
		30    
	),    
	Color3.fromRGB(    
		7,    
		11,    
		18    
	),    
	90    
)    

mainScale =    
	Instance.new(    
		"UIScale"    
	)    

mainScale.Scale =    
	0.92    

mainScale.Parent =    
	mainWindow    

-- ====================================================    
-- HEADER    
-- ====================================================    

local header =    
	Instance.new(    
		"Frame"    
	)    

header.Size =    
	UDim2.new(    
		1,    
		0,    
		0,    
		62    
	)    

header.BackgroundColor3 =    
	COLORS.Panel2    

header.BorderSizePixel =    
	0    

header.Parent =    
	mainWindow    

addCorner(    
	header,    
	16    
)    

local headerBottom =    
	Instance.new(    
		"Frame"    
	)    

headerBottom.Size =    
	UDim2.new(    
		1,    
		0,    
		0,    
		14    
	)    

headerBottom.Position =    
	UDim2.new(    
		0,    
		0,    
		1,    
		-14    
	)    

headerBottom.BackgroundColor3 =    
	COLORS.Panel2    

headerBottom.BorderSizePixel =    
	0    

headerBottom.Parent =    
	header    

local accent =    
	Instance.new(    
		"Frame"    
	)    

accent.Size =    
	UDim2.new(    
		0,    
		4,    
		0,    
		32    
	)    

accent.Position =    
	UDim2.new(    
		0,    
		16,    
		0.5,    
		-16    
	)    

accent.BackgroundColor3 =    
	COLORS.Primary    

accent.BorderSizePixel =    
	0    

accent.Parent =    
	header    

addCorner(    
	accent,    
	3    
)    

local title =    
	createTextLabel(    
		header    
	)    

title.Size =    
	UDim2.new(    
		1,    
		-100,    
		0,    
		25    
	)    

title.Position =    
	UDim2.new(    
		0,    
		30,    
		0,    
		10    
	)    

title.Text =    
	"Brainrot Manager"    

title.Font =    
	Enum.Font.GothamBold    

title.TextSize =    
	17    

local subtitle =    
	createTextLabel(    
		header    
	)    

subtitle.Size =    
	UDim2.new(    
		1,    
		-100,    
		0,    
		20    
	)    

subtitle.Position =    
	UDim2.new(    
		0,    
		30,    
		0,    
		33    
	)    

subtitle.Text =    
	"ESP Best  •  Tracking inteligente"    

subtitle.Font =    
	Enum.Font.Gotham    

subtitle.TextSize =    
	10    

subtitle.TextColor3 =    
	COLORS.TextMuted    

-- Close    

local closeButton =    
	Instance.new(    
		"TextButton"    
	)    

closeButton.Size =    
	UDim2.new(    
		0,    
		30,    
		0,    
		30    
	)    

closeButton.Position =    
	UDim2.new(    
		1,    
		-43,    
		0,    
		16    
	)    

closeButton.BackgroundColor3 =    
	Color3.fromRGB(    
		30,    
		39,    
		54    
	)    

closeButton.Text =    
	"×"    

closeButton.TextColor3 =    
	COLORS.TextSoft    

closeButton.Font =    
	Enum.Font.GothamBold    

closeButton.TextSize =    
	18    

closeButton.Parent =    
	header    

styleButton(    
	closeButton    
)    

closeButton.MouseButton1Click:Connect(    
	function()    

		menuOpen = false    

		safeTween(    
			mainScale,    
			TWEEN_NORMAL,    
			{Scale = 0.92}    
		)    

		task.delay(    
			0.20,    
			function()    

				if mainWindow then    
					mainWindow.Visible =    
						false    
				end    

			end    
		)    

	end    
)    

makeDraggable(    
	header,    
	mainWindow    
)    

-- ====================================================    
-- STATUS CARD    
-- ====================================================    

local statusCard =    
	Instance.new(    
		"Frame"    
	)    

statusCard.Size =    
	UDim2.new(    
		1,    
		-32,    
		0,    
		66    
	)    

statusCard.Position =    
	UDim2.new(    
		0,    
		16,    
		0,    
		76    
	)    

statusCard.BackgroundColor3 =    
	COLORS.Panel2    

statusCard.BorderSizePixel =    
	0    

statusCard.Parent =    
	mainWindow    

addCorner(    
	statusCard,    
	12    
)    

addStroke(    
	statusCard,    
	COLORS.BorderSoft,    
	1,    
	0.2    
)    

enabledDot =    
	Instance.new(    
		"Frame"    
	)    

enabledDot.Size =    
	UDim2.new(    
		0,    
		9,    
		0,    
		9    
	)    

enabledDot.Position =    
	UDim2.new(    
		0,    
		14,    
		0,    
		15    
	)    

enabledDot.BackgroundColor3 =    
	COLORS.Success    

enabledDot.BorderSizePixel =    
	0    

enabledDot.Parent =    
	statusCard    

addCorner(    
	enabledDot,    
	5    
)    

statusLabel =    
	createTextLabel(    
		statusCard    
	)    

statusLabel.Size =    
	UDim2.new(    
		1,    
		-42,    
		0,    
		18    
	)    

statusLabel.Position =    
	UDim2.new(    
		0,    
		31,    
		0,    
		10    
	)    

statusLabel.Text =    
	"BUSCANDO..."    

statusLabel.TextColor3 =    
	COLORS.Success    

statusLabel.Font =    
	Enum.Font.GothamBold    

statusLabel.TextSize =    
	10    

local statusInfo =    
	createTextLabel(    
		statusCard    
	)    

statusInfo.Size =    
	UDim2.new(    
		1,    
		-42,    
		0,    
		25    
	)    

statusInfo.Position =    
	UDim2.new(    
		0,    
		31,    
		0,    
		28    
	)    

statusInfo.Text =    
	"El ESP está buscando el brainrot de mayor valor"    

statusInfo.TextColor3 =    
	COLORS.TextMuted    

statusInfo.Font =    
	Enum.Font.Gotham    

statusInfo.TextSize =    
	9    

-- ====================================================    
-- BEST CARD    
-- ====================================================    

local bestCard =    
	Instance.new(    
		"Frame"    
	)    

bestCard.Size =    
	UDim2.new(    
		1,    
		-32,    
		0,    
		82    
	)    

bestCard.Position =    
	UDim2.new(    
		0,    
		16,    
		0,    
		150    
	)    

bestCard.BackgroundColor3 =    
	Color3.fromRGB(    
		10,    
		27,    
		29    
	)    

bestCard.BorderSizePixel =    
	0    

bestCard.Parent =    
	mainWindow    

addCorner(    
	bestCard,    
	12    
)    

local bestStroke =    
	addStroke(    
		bestCard,    
		COLORS.Success,    
		1,    
		0.35    
	)    

local bestAccent =    
	Instance.new(    
		"Frame"    
	)    

bestAccent.Size =    
	UDim2.new(    
		0,    
		4,    
		1,    
		-20    
	)    

bestAccent.Position =    
	UDim2.new(    
		0,    
		10,    
		0,    
		10    
	)    

bestAccent.BackgroundColor3 =    
	COLORS.Success    

bestAccent.BorderSizePixel =    
	0    

bestAccent.Parent =    
	bestCard    

addCorner(    
	bestAccent,    
	3    
)    

local bestCaption =    
	createTextLabel(    
		bestCard    
	)    

bestCaption.Size =    
	UDim2.new(    
		0.48,    
		0,    
		0,    
		15    
	)    

bestCaption.Position =    
	UDim2.new(    
		0,    
		24,    
		0,    
		10    
	)    

bestCaption.Text =    
	"BEST DETECTADO"    

bestCaption.TextColor3 =    
	COLORS.SuccessSoft    

bestCaption.Font =    
	Enum.Font.GothamBold    

bestCaption.TextSize =    
	9    

bestNameLabel =    
	createTextLabel(    
		bestCard    
	)    

bestNameLabel.Size =    
	UDim2.new(    
		0.62,    
		0,    
		0,    
		25    
	)    

bestNameLabel.Position =    
	UDim2.new(    
		0,    
		24,    
		0,    
		27    
	)    

bestNameLabel.Text =    
	"Ninguno detectado"    

bestNameLabel.Font =    
	Enum.Font.GothamBold    

bestNameLabel.TextSize =    
	15    

bestNameLabel.TextTruncate =    
	Enum.TextTruncate.AtEnd    

bestValueLabel =    
	createTextLabel(    
		bestCard    
	)    

bestValueLabel.Size =    
	UDim2.new(    
		0.35,    
		-18,    
		0,    
		25    
	)    

bestValueLabel.Position =    
	UDim2.new(    
		0.65,    
		0,    
		0,    
		23    
	)    

bestValueLabel.Text =    
	"$0/s"    

bestValueLabel.TextColor3 =    
	COLORS.SuccessSoft    

bestValueLabel.Font =    
	Enum.Font.GothamBlack    

bestValueLabel.TextSize =    
	16    

bestValueLabel.TextXAlignment =    
	Enum.TextXAlignment.Right    

bestGenerationLabel =    
	createTextLabel(    
		bestCard    
	)    

bestGenerationLabel.Size =    
	UDim2.new(    
		1,    
		-42,    
		0,    
		17    
	)    

bestGenerationLabel.Position =    
	UDim2.new(    
		0,    
		24,    
		0,    
		53    
	)    

bestGenerationLabel.Text =    
	"Esperando datos..."    

bestGenerationLabel.TextColor3 =    
	COLORS.TextMuted    

bestGenerationLabel.Font =    
	Enum.Font.Gotham    

bestGenerationLabel.TextSize =    
	9    

-- ====================================================    
-- FOOTER ACTIONS    
-- ====================================================    

local footer =    
	Instance.new(    
		"Frame"    
	)    

footer.Size =    
	UDim2.new(    
		1,    
		-32,    
		0,    
		42    
	)    

footer.Position =    
	UDim2.new(    
		0,    
		16,    
		1,    
		-50    
	)    

footer.BackgroundTransparency =    
	1    

footer.Parent =    
	mainWindow    

local hideButton =    
	Instance.new(    
		"TextButton"    
	)    

hideButton.Size =    
	UDim2.new(    
		0.27,    
		0,    
		1,    
		0    
	)    

hideButton.BackgroundColor3 =    
	COLORS.Panel3    

hideButton.Text =    
	"Ocultar"    

hideButton.TextColor3 =    
	COLORS.Text    

hideButton.Font =    
	Enum.Font.GothamBold    

hideButton.TextSize =    
	10    

hideButton.Parent =    
	footer    

styleButton(    
	hideButton    
)    

addStroke(    
	hideButton,    
	COLORS.Border,    
	1,    
	0.25    
)    

hideButton.MouseButton1Click:Connect(    
	hideCurrentBestBrainrot    
)    

local showButton =    
	Instance.new(    
		"TextButton"    
	)    

showButton.Size =    
	UDim2.new(    
		0.27,    
		0,    
		1,    
		0    
	)    

showButton.Position =    
	UDim2.new(    
		0.29,    
		0,    
		0,    
		0    
	)    

showButton.BackgroundColor3 =    
	COLORS.Panel3    

showButton.Text =    
	"Mostrar todos"    

showButton.TextColor3 =    
	COLORS.Text    

showButton.Font =    
	Enum.Font.GothamBold    

showButton.TextSize =    
	10    

showButton.Parent =    
	footer    

styleButton(    
	showButton    
)    

addStroke(    
	showButton,    
	COLORS.Border,    
	1,    
	0.25    
)    

showButton.MouseButton1Click:Connect(    
	showAllBrainrots    
)    

local blacklistButton =    
	Instance.new(    
		"TextButton"    
	)    

blacklistButton.Size =    
	UDim2.new(    
		0.40,    
		0,    
		1,    
		0    
	)    

blacklistButton.Position =    
	UDim2.new(    
		0.58,    
		0,    
		0,    
		0    
	)    

blacklistButton.BackgroundColor3 =    
	COLORS.DangerDark    

blacklistButton.Text =    
	"Blacklist"    

blacklistButton.TextColor3 =    
	COLORS.Text    

blacklistButton.Font =    
	Enum.Font.GothamBold    

blacklistButton.TextSize =    
	10    

blacklistButton.Parent =    
	footer    

styleButton(    
	blacklistButton    
)    

addStroke(    
	blacklistButton,    
	COLORS.Danger,    
	1,    
	0.25    
)    

blacklistButton.MouseButton1Click:Connect(    
	function()    

		if not blacklistWindow then    

			-- se crea abajo    
			-- mediante la función definida después    

		end    

		-- función forward-safe    
		if _G.TokitoOpenBrainrotBlacklist then    
			_G.TokitoOpenBrainrotBlacklist()    
		end    

	end    
)    

hiddenCountLabel =    
	createTextLabel(    
		mainWindow    
	)    

hiddenCountLabel.Size =    
	UDim2.new(    
		0,    
		100,    
		0,    
		14    
	)    

hiddenCountLabel.Position =    
	UDim2.new(    
		1,    
		-116,    
		0,    
		126    
	)    

hiddenCountLabel.Text =    
	"0 ocultados"    

hiddenCountLabel.TextColor3 =    
	COLORS.TextMuted    

hiddenCountLabel.Font =    
	Enum.Font.Gotham    

hiddenCountLabel.TextSize =    
	9    

hiddenCountLabel.TextXAlignment =    
	Enum.TextXAlignment.Right

end

-- ========================================================
-- OPEN/CLOSE MAIN
-- ========================================================

local function openMainGUI()

if not brainrotGui    
	or not mainWindow then    

	return    

end    

if menuOpen then    
	return    
end    

menuOpen = true    

mainWindow.Visible =    
	true    

mainScale.Scale =    
	0.90    

safeTween(    
	mainScale,    
	TWEEN_SMOOTH,    
	{Scale = 1}    
)    

updateBrainrotMenu()

end

local function closeMainGUI()

if not mainWindow then    
	return    
end    

menuOpen = false    

safeTween(    
	mainScale,    
	TWEEN_NORMAL,    
	{Scale = 0.92}    
)    

task.delay(    
	0.22,    
	function()    

		if not menuOpen    
			and mainWindow then    

			mainWindow.Visible =    
				false    

		end    

	end    
)

end

-- ========================================================
-- BLACKLIST WINDOW
-- ========================================================

local function updateBlacklistMenu()

if not blacklistList    
	or not blacklistList.Parent then    

	return    

end    

for _, child in ipairs(    
	blacklistList:GetChildren()    
) do    

	if child:IsA("Frame") then    
		child:Destroy()    
	end    

end    

loadBlacklistBrainrotNames()    

local results =    
	getFilteredBlacklistNames(    
		blacklistSearch    
		and blacklistSearch.Text    
		or ""    
	)    

if #results == 0 then    

	if blacklistEmptyLabel then    
		blacklistEmptyLabel.Visible =    
			true    
	end    

else    

	if blacklistEmptyLabel then    
		blacklistEmptyLabel.Visible =    
			false    
	end    

end    

for index, result in ipairs(    
	results    
) do    

	local name =    
		result.name    

	local normalized =    
		normalizeBrainrotName(    
			name    
		)    

	local selected =    
		blacklistBrainrots[    
			normalized    
		] == true    

	local row =    
		Instance.new(    
			"Frame"    
		)    

	row.Name =    
		"Entry_" ..    
		tostring(index)    

	row.Size =    
		UDim2.new(    
			1,    
			-10,    
			0,    
			44    
		)    

	row.BackgroundColor3 =    
		selected    
		and Color3.fromRGB(    
			50,    
			24,    
			30    
		)    
		or COLORS.Panel2    

	row.BorderSizePixel =    
		0    

	row.Parent =    
		blacklistList    

	addCorner(    
		row,    
		9    
	)    

	local rowStroke =    
		addStroke(    
			row,    
			selected    
			and COLORS.Danger    
			or COLORS.Border,    
			1,    
			selected    
			and 0.25    
			or 0.65    
		)    

	local nameButton =    
		Instance.new(    
			"TextButton"    
		)    

	nameButton.Size =    
		UDim2.new(    
			1,    
			-52,    
			1,    
			0    
		)    

	nameButton.BackgroundTransparency =    
		1    

	nameButton.Text =    
		tostring(name)    

	nameButton.TextColor3 =    
		COLORS.Text    

	nameButton.TextXAlignment =    
		Enum.TextXAlignment.Left    

	nameButton.Font =    
		Enum.Font.GothamMedium    

	nameButton.TextSize =    
		11    

	nameButton.TextTruncate =    
		Enum.TextTruncate.AtEnd    

	nameButton.Parent =    
		row    

	local textPadding =    
		Instance.new(    
			"UIPadding"    
		)    

	textPadding.PaddingLeft =    
		UDim.new(    
			0,    
			12    
		)    

	textPadding.Parent =    
		nameButton    

	local check =    
		Instance.new(    
			"TextButton"    
		)    

	check.Size =    
		UDim2.new(    
			0,    
			32,    
			0,    
			32    
		)    

	check.Position =    
		UDim2.new(    
			1,    
			-40,    
			0.5,    
			-16    
		)    

	check.BackgroundColor3 =    
		selected    
		and Color3.fromRGB(    
			96,    
			27,    
			36    
		)    
		or COLORS.Panel3    

	check.Text =    
		selected    
		and "✓"    
		or ""    

	check.TextColor3 =    
		selected    
		and Color3.fromRGB(    
			255,    
			110,    
			120    
		)    
		or COLORS.TextMuted    

	check.Font =    
		Enum.Font.GothamBlack    

	check.TextSize =    
		15    

	check.AutoButtonColor =    
		false    

	check.Parent =    
		row    

	addCorner(    
		check,    
		8    
	)    

	local function toggleBlacklist()    

		if blacklistBrainrots[    
			normalized    
		] == true then    

			blacklistBrainrots[    
				normalized    
			] = nil    

		else    

			blacklistBrainrots[    
				normalized    
			] = true    

		end    

		saveBrainrotBlacklist()    
		updateBlacklistMenu()    
		refreshESPAfterBlacklistChange()    

	end    

	nameButton.MouseButton1Click:Connect(    
		toggleBlacklist    
	)    

	check.MouseButton1Click:Connect(    
		toggleBlacklist    
	)    

	nameButton.MouseEnter:Connect(    
		function()    

			safeTween(    
				row,    
				TWEEN_FAST,    
				{    
					BackgroundColor3 =    
						selected    
						and Color3.fromRGB(    
							60,    
							28,    
							36    
						)    
						or COLORS.Panel3    
				}    
			)    

		end    
	)    

	nameButton.MouseLeave:Connect(    
		function()    

			safeTween(    
				row,    
				TWEEN_FAST,    
				{    
					BackgroundColor3 =    
						selected    
						and Color3.fromRGB(    
							50,    
							24,    
							30    
						)    
						or COLORS.Panel2    
				}    
			)    

		end    
	)    

	rowStroke.Transparency =    
		selected    
		and 0.25    
		or 0.65    

end    

if blacklistCountLabel then    

	blacklistCountLabel.Text =    
		tostring(    
			getBlacklistCount()    
		)    
		..    
		" excluidos  •  "    
		..    
		tostring(    
			#blacklistBrainrotNames    
		)    
		..    
		" disponibles"    

end

end

local function createBlacklistGUI()

if blacklistWindow    
	and blacklistWindow.Parent then    

	blacklistOpen = true    
	blacklistWindow.Visible =    
		true    

	blacklistScale.Scale =    
		0.94    

	safeTween(    
		blacklistScale,    
		TWEEN_SMOOTH,    
		{Scale = 1}    
	)    

	updateBlacklistMenu()    

	return    

end    

loadBlacklistBrainrotNames()    

blacklistWindow =    
	Instance.new(    
		"Frame"    
	)    

blacklistWindow.Name =    
	"BlacklistWindow"    

blacklistWindow.AnchorPoint =    
	Vector2.new(    
		0.5,    
		0.5    
	)    

blacklistWindow.Position =    
	UDim2.new(    
		0.5,    
		0,    
		0.5,    
		0    
	)    

blacklistWindow.Size =    
	UDim2.new(    
		0,    
		400,    
		0,    
		430    
	)    

blacklistWindow.BackgroundColor3 =    
	COLORS.Background    

blacklistWindow.BorderSizePixel =    
	0    

blacklistWindow.Parent =    
	brainrotGui    

addCorner(    
	blacklistWindow,    
	16    
)    

addStroke(    
	blacklistWindow,    
	COLORS.Danger,    
	1.2,    
	0.38    
)    

blacklistScale =    
	Instance.new(    
		"UIScale"    
	)    

blacklistScale.Scale =    
	0.94    

blacklistScale.Parent =    
	blacklistWindow    

-- HEADER    

local header =    
	Instance.new(    
		"Frame"    
	)    

header.Size =    
	UDim2.new(    
		1,    
		0,    
		0,    
		64    
	)    

header.BackgroundColor3 =    
	Color3.fromRGB(    
		32,    
		19,    
		26    
	)    

header.BorderSizePixel =    
	0    

header.Parent =    
	blacklistWindow    

addCorner(    
	header,    
	16    
)    

local accent =    
	Instance.new(    
		"Frame"    
	)    

accent.Size =    
	UDim2.new(    
		0,    
		4,    
		0,    
		34    
	)    

accent.Position =    
	UDim2.new(    
		0,    
		16,    
		0.5,    
		-17    
	)    

accent.BackgroundColor3 =    
	COLORS.Danger    

accent.BorderSizePixel =    
	0    

accent.Parent =    
	header    

addCorner(    
	accent,    
	3    
)    

local title =    
	createTextLabel(    
		header    
	)    

title.Size =    
	UDim2.new(    
		1,    
		-90,    
		0,    
		25    
	)    

title.Position =    
	UDim2.new(    
		0,    
		30,    
		0,    
		10    
	)    

title.Text =    
	"Blacklist"    

title.Font =    
	Enum.Font.GothamBold    

title.TextSize =    
	17    

local subtitle =    
	createTextLabel(    
		header    
	)    

subtitle.Size =    
	UDim2.new(    
		1,    
		-90,    
		0,    
		20    
	)    

subtitle.Position =    
	UDim2.new(    
		0,    
		30,    
		0,    
		34    
	)    

subtitle.Text =    
	"Excluye brainrots del ESP Best"    

subtitle.TextColor3 =    
	COLORS.TextMuted    

subtitle.Font =    
	Enum.Font.Gotham    

subtitle.TextSize =    
	10    

local close =    
	Instance.new(    
		"TextButton"    
	)    

close.Size =    
	UDim2.new(    
		0,    
		30,    
		0,    
		30    
	)    

close.Position =    
	UDim2.new(    
		1,    
		-43,    
		0,    
		17    
	)    

close.BackgroundColor3 =    
	Color3.fromRGB(    
		55,    
		27,    
		35    
	)    

close.Text =    
	"×"    

close.TextColor3 =    
	COLORS.Text    

close.Font =    
	Enum.Font.GothamBold    

close.TextSize =    
	18    

close.Parent =    
	header    

styleButton(    
	close    
)    

close.MouseButton1Click:Connect(    
	function()    

		blacklistOpen = false    

		safeTween(    
			blacklistScale,    
			TWEEN_NORMAL,    
			{Scale = 0.94}    
		)    

		task.delay(    
			0.20,    
			function()    

				if not blacklistOpen    
					and blacklistWindow then    

					blacklistWindow.Visible =    
						false    

				end    

			end    
		)    

	end    
)    

makeDraggable(    
	header,    
	blacklistWindow    
)    

-- SEARCH HOLDER    

local searchHolder =    
	Instance.new(    
		"Frame"    
	)    

searchHolder.Size =    
	UDim2.new(    
		1,    
		-32,    
		0,    
		42    
	)    

searchHolder.Position =    
	UDim2.new(    
		0,    
		16,    
		0,    
		78    
	)    

searchHolder.BackgroundColor3 =    
	COLORS.Panel2    

searchHolder.BorderSizePixel =    
	0    

searchHolder.Parent =    
	blacklistWindow    

addCorner(    
	searchHolder,    
	10    
)    

addStroke(    
	searchHolder,    
	COLORS.Border,    
	1,    
	0.3    
)    

local searchIcon =    
	createTextLabel(    
		searchHolder    
	)    

searchIcon.Size =    
	UDim2.new(    
		0,    
		35,    
		1,    
		0    
	)    

searchIcon.Position =    
	UDim2.new(    
		0,    
		7,    
		0,    
		0    
	)    

searchIcon.Text =    
	"⌕"    

searchIcon.TextColor3 =    
	COLORS.Danger    

searchIcon.Font =    
	Enum.Font.GothamBlack    

searchIcon.TextSize =    
	20    

searchIcon.TextXAlignment =    
	Enum.TextXAlignment.Center    

blacklistSearch =    
	Instance.new(    
		"TextBox"    
	)    

blacklistSearch.Size =    
	UDim2.new(    
		1,    
		-50,    
		1,    
		0    
	)    

blacklistSearch.Position =    
	UDim2.new(    
		0,    
		43,    
		0,    
		0    
	)    

blacklistSearch.BackgroundTransparency =    
	1    

blacklistSearch.ClearTextOnFocus =    
	false    

blacklistSearch.TextColor3 =    
	COLORS.Text    

blacklistSearch.PlaceholderColor3 =    
	COLORS.TextMuted    

blacklistSearch.PlaceholderText =    
	"Buscar brainrot..."    

blacklistSearch.Text =    
	""    

blacklistSearch.TextSize =    
	11    

blacklistSearch.Font =    
	Enum.Font.GothamMedium    

blacklistSearch.TextXAlignment =    
	Enum.TextXAlignment.Left    

blacklistSearch.Parent =    
	searchHolder    

blacklistSearch:GetPropertyChangedSignal(    
	"Text"    
):Connect(    
	updateBlacklistMenu    
)    

-- COUNT    

blacklistCountLabel =    
	createTextLabel(    
		blacklistWindow    
	)    

blacklistCountLabel.Size =    
	UDim2.new(    
		1,    
		-32,    
		0,    
		20    
	)    

blacklistCountLabel.Position =    
	UDim2.new(    
		0,    
		16,    
		0,    
		128    
	)    

blacklistCountLabel.Text =    
	"Cargando..."    

blacklistCountLabel.TextColor3 =    
	COLORS.TextMuted    

blacklistCountLabel.Font =    
	Enum.Font.GothamMedium    

blacklistCountLabel.TextSize =    
	9    

-- LIST    

blacklistList =    
	Instance.new(    
		"ScrollingFrame"    
	)    

blacklistList.Name =    
	"Entries"    

blacklistList.Size =    
	UDim2.new(    
		1,    
		-32,    
		0,    
		246    
	)    

blacklistList.Position =    
	UDim2.new(    
		0,    
		16,    
		0,    
		153    
	)    

blacklistList.BackgroundColor3 =    
	Color3.fromRGB(    
		9,    
		14,    
		22    
	)    

blacklistList.BorderSizePixel =    
	0    

blacklistList.ScrollBarThickness =    
	4    

blacklistList.ScrollBarImageColor3 =    
	COLORS.Danger    

blacklistList.AutomaticCanvasSize =    
	Enum.AutomaticSize.Y    

blacklistList.CanvasSize =    
	UDim2.new(    
		0,    
		0,    
		0,    
		0    
	)    

blacklistList.ScrollingDirection =    
	Enum.ScrollingDirection.Y    

blacklistList.Parent =    
	blacklistWindow    

addCorner(    
	blacklistList,    
	11    
)    

local listPadding =    
	Instance.new(    
		"UIPadding"    
	)    

listPadding.PaddingTop =    
	UDim.new(    
		0,    
		6    
	)    

listPadding.PaddingBottom =    
	UDim.new(    
		0,    
		6    
	)    

listPadding.PaddingLeft =    
	UDim.new(    
		0,    
		5    
	)    

listPadding.PaddingRight =    
	UDim.new(    
		0,    
		5    
	)    

listPadding.Parent =    
	blacklistList    

local layout =    
	Instance.new(    
		"UIListLayout"    
	)    

layout.SortOrder =    
	Enum.SortOrder.LayoutOrder    

layout.Padding =    
	UDim.new(    
		0,    
		5    
	)    

layout.Parent =    
	blacklistList    

blacklistEmptyLabel =    
	createTextLabel(    
		blacklistList    
	)    

blacklistEmptyLabel.Size =    
	UDim2.new(    
		1,    
		-20,    
		0,    
		80    
	)    

blacklistEmptyLabel.Text =    
	"No se encontraron brainrots"    

blacklistEmptyLabel.TextColor3 =    
	COLORS.TextMuted    

blacklistEmptyLabel.Font =    
	Enum.Font.GothamMedium    

blacklistEmptyLabel.TextSize =    
	11    

blacklistEmptyLabel.TextXAlignment =    
	Enum.TextXAlignment.Center    

blacklistEmptyLabel.TextYAlignment =    
	Enum.TextYAlignment.Center    

blacklistEmptyLabel.Visible =    
	false    

-- FOOTER    

local footer =    
	createTextLabel(    
		blacklistWindow    
	)    

footer.Size =    
	UDim2.new(    
		1,    
		-32,    
		0,    
		20    
	)    

footer.Position =    
	UDim2.new(    
		0,    
		16,    
		1,    
		-28    
	)    

footer.Text =    
	"Pulsa un elemento para excluirlo del ESP"    

footer.TextColor3 =    
	COLORS.TextMuted    

footer.Font =    
	Enum.Font.Gotham    

footer.TextSize =    
	9    

footer.TextXAlignment =    
	Enum.TextXAlignment.Center    

updateBlacklistMenu()

end

-- ========================================================
-- REFRESH ESP AFTER BLACKLIST
-- ========================================================

refreshESPAfterBlacklistChange =
function()

if not animalESPEnabled then    

		updateBrainrotMenu()    

		return    

	end    

	local debris =    
		Workspace:FindFirstChild(    
			"Debris"    
		)    

	if debris then    

		pcall(function()    

			rebuildBestAnimal(    
				debris    
			)    

		end)    

	else    

		clearAllESP()    

		bestAnimalPart = nil    
		bestAnimalValue = 0    
		bestAnimalName = "Unknown"    
		bestAnimalGenerationText = ""    

		updateBrainrotMenu()    

	end    

end

-- ========================================================
-- GLOBAL BLACKLIST OPENER
-- ========================================================

_G.TokitoOpenBrainrotBlacklist =
function()

if not blacklistWindow    
		or not blacklistWindow.Parent then    

		createBlacklistGUI()    

	else    

		blacklistOpen = true    
		blacklistWindow.Visible =    
			true    

		blacklistScale.Scale =    
			0.94    

		safeTween(    
			blacklistScale,    
			TWEEN_SMOOTH,    
			{Scale = 1}    
		)    

		updateBlacklistMenu()    

	end    

end

-- ========================================================
-- CREATE LAUNCHER
-- ========================================================

local function createLauncher()

if launcherButton    
	and launcherButton.Parent then    

	return    

end    

launcherButton =    
	Instance.new(    
		"TextButton"    
	)    

launcherButton.Name =    
	"BrainrotLauncher"    

launcherButton.AnchorPoint =    
	Vector2.new(    
		0,    
		0    
	)    

launcherButton.Position =    
	UDim2.new(    
		0,    
		18,    
		0,    
		240    
	)    

launcherButton.Size =    
	UDim2.new(    
		0,    
		54,    
		0,    
		54    
	)    

launcherButton.BackgroundColor3 =    
	COLORS.Panel    

launcherButton.BorderSizePixel =    
	0    

launcherButton.Text =    
	""    

launcherButton.AutoButtonColor =    
	false    

launcherButton.Parent =    
	brainrotGui    

addCorner(    
	launcherButton,    
	16    
)    

local stroke =    
	addStroke(    
		launcherButton,    
		COLORS.Primary,    
		1.5,    
		0.15    
	)    

local gradient =    
	addGradient(    
		launcherButton,    
		Color3.fromRGB(    
			0,    
			98,    
			175    
		),    
		Color3.fromRGB(    
			8,    
			31,    
			56    
		),    
		135    
	)    

local icon =    
	createTextLabel(    
		launcherButton    
	)    

icon.Size =    
	UDim2.new(    
		1,    
		0,    
		0,    
		24    
	)    

icon.Position =    
	UDim2.new(    
		0,    
		0,    
		0,    
		5    
	)    

icon.Text =    
	"BR"    

icon.Font =    
	Enum.Font.GothamBlack    

icon.TextSize =    
	17    

icon.TextColor3 =    
	COLORS.Text    

icon.TextXAlignment =    
	Enum.TextXAlignment.Center    

local miniText =    
	createTextLabel(    
		launcherButton    
	)    

miniText.Size =    
	UDim2.new(    
		1,    
		0,    
		0,    
		15    
	)    

miniText.Position =    
	UDim2.new(    
		0,    
		0,    
		0,    
		31    
	)    

miniText.Text =    
	"ESP"    

miniText.Font =    
	Enum.Font.GothamBold    

miniText.TextSize =    
	8    

miniText.TextColor3 =    
	COLORS.PrimarySoft    

miniText.TextXAlignment =    
	Enum.TextXAlignment.Center    

local launcherScale =    
	Instance.new(    
		"UIScale"    
	)    

launcherScale.Scale =    
	1    

launcherScale.Parent =    
	launcherButton    

launcherButton.MouseEnter:Connect(    
	function()    

		safeTween(    
			launcherScale,    
			TWEEN_FAST,    
			{Scale = 1.06}    
		)    

		safeTween(    
			stroke,    
			TWEEN_FAST,    
			{    
				Transparency = 0    
			}    
		)    

	end    
)    

launcherButton.MouseLeave:Connect(    
	function()    

		safeTween(    
			launcherScale,    
			TWEEN_FAST,    
			{Scale = 1}    
		)    

		safeTween(    
			stroke,    
			TWEEN_FAST,    
			{    
				Transparency = 0.15    
			}    
		)    

	end    
)    

launcherButton.MouseButton1Click:Connect(    
	function()    

		if menuOpen then    
			closeMainGUI()    
		else    
			openMainGUI()    
		end    

	end    
)    

-- Animación muy ligera del gradiente    
task.spawn(    
	function()    

		while launcherButton    
			and launcherButton.Parent do    

			gradient.Rotation =    
				(    
					gradient.Rotation    
					+ 0.25    
				)    
				% 360    

			task.wait(0.03)    

		end    

	end    
)    

makeDraggable(    
	launcherButton,    
	launcherButton    
)

end

-- ========================================================
-- START ESP
-- ========================================================

startAnimalESP =
function()

if animalESPEnabled then    
		return    
	end    

	Connections =    
		Connections    
		or {}    

	animalESPEnabled =    
		true    

	createMainGUI()    

	createLauncher()    

	local debris =    
		Workspace:FindFirstChild(    
			"Debris"    
		)    

	if not debris then    

		updateBrainrotMenu()    

		return    

	end    

	pcall(function()    

		rebuildBestAnimal(    
			debris    
		)    

	end)    

	if Connections.animalESPAdded then    

		pcall(function()    

			Connections    
				.animalESPAdded    
				:Disconnect()    

		end)    

		Connections.animalESPAdded =    
			nil    

	end    

	if Connections.animalESPRemoved then    

		pcall(function()    

			Connections    
				.animalESPRemoved    
				:Disconnect()    

		end)    

		Connections.animalESPRemoved =    
			nil    

	end    

	Connections.animalESPAdded =    
		debris.ChildAdded:Connect(    
			function(part)    

				if not animalESPEnabled then    
					return    
				end    

				if part.Name ~=    
					"FastOverheadTemplate"    
					or not part:IsA(    
						"BasePart"    
					) then    

					return    

				end    

				task.delay(    
					0.12,    
					function()    

						if not animalESPEnabled    
							or not part.Parent then    

							return    

						end    

						pcall(function()    

							rebuildBestAnimal(    
								debris    
							)    

						end)    

					end    
				)    

			end    
		)    

	Connections.animalESPRemoved =    
		debris.ChildRemoved:Connect(    
			function(part)    

				if animalESPCache[    
					part    
				] then    

					pcall(function()    

						animalESPCache[    
							part    
						]:Destroy()    

					end)    

					animalESPCache[    
						part    
					] = nil    

				end    

				if part ==    
					bestAnimalPart then    

					task.defer(    
						function()    

							if animalESPEnabled then    

								pcall(function()    

									rebuildBestAnimal(    
										debris    
									)    

								end)    

							end    

						end    
					)    

				end    

				updateBrainrotMenu()    

			end    
		)    

	updateBrainrotMenu()    

end

-- ========================================================
-- STOP ESP
-- ========================================================

stopAnimalESP =
function()

animalESPEnabled =    
		false    

	clearAllESP()    

	table.clear(    
		animalESPCache    
	)    

	bestAnimalPart = nil    
	bestAnimalValue = 0    
	bestAnimalName = "Unknown"    
	bestAnimalGenerationText = ""    

	if Connections.animalESPAdded then    

		pcall(function()    

			Connections    
				.animalESPAdded    
				:Disconnect()    

		end)    

		Connections.animalESPAdded =    
			nil    

	end    

	if Connections.animalESPRemoved then    

		pcall(function()    

			Connections    
				.animalESPRemoved    
				:Disconnect()    

		end)    

		Connections.animalESPRemoved =    
			nil    

	end    

	menuOpen = false    

	if mainWindow then    
		mainWindow.Visible =    
			false    
	end    

	blacklistOpen = false    

	if blacklistWindow then    
		blacklistWindow.Visible =    
			false    
	end    

	if launcherButton then    

		launcherButton.Visible =    
			false    

	end    

end

-- ========================================================
-- CREATE ALL UI FIRST
-- ========================================================

createMainGUI()
createBlacklistGUI()
createLauncher()

-- Inicialmente ocultas
if mainWindow then
mainWindow.Visible = false
end

if blacklistWindow then
blacklistWindow.Visible = false
end

if launcherButton then
launcherButton.Visible =
animalESPEnabled
end

-- ========================================================
-- TOGGLE
-- ========================================================

if type(createToggle)
== "function" then

createToggle(    
	"Esp Best",    
	function(state)    

		pcall(function()    

			if state then    

				if launcherButton then    
					launcherButton.Visible =    
						true    
				end    

				startAnimalESP()    

			else    

				stopAnimalESP()    

			end    

		end)    

	end    
)

end

end

-- ========================================================
-- DEFENDER
-- Compact floating button + responsive customizer.
-- Minimalista: negro + texto blanco, arrastre libre.
-- Circular: muestra únicamente "D".
-- Color configurable + RGB visual sutil.
-- ========================================================

do
    local LocalPlayer = Players.LocalPlayer
    local UserInputService = game:GetService("UserInputService")
    local RunService = game:GetService("RunService")
    local TweenService = game:GetService("TweenService")
    local Workspace = game:GetService("Workspace")

    local defenderGui = nil
    local defenderConnections = {}
    local defenderBusy = false
    local defenderQueued = false

    local ITEM_DELAY = 0.03

    local DEFENDER_DEFAULT_ITEMS = {
        "All Seeing Sentry",
        "BeeHive",
        "Attack Doge",
        "Subspace Mine"
    }

    local function copyStringList(source)
        local out = {}
        local seen = {}
        if type(source) ~= "table" then
            return out
        end
        for _, value in ipairs(source) do
            if type(value) == "string" and value ~= "" and not seen[value] then
                seen[value] = true
                table.insert(out, value)
            end
        end
        return out
    end

    local defenderItems = type(Config["DefenderItems"]) == "table"
        and copyStringList(Config["DefenderItems"])
        or copyStringList(DEFENDER_DEFAULT_ITEMS)

    local defenderStyle = Config["DefenderStyle"] == "Minimal"
        and "Minimal"
        or "Professional"

    local defenderShape = "Rounded"
    local validDefenderShapes = {Rounded = true, Soft = true, Square = true, Circle = true, Pill = true, Oval = true}
    if type(Config["DefenderShape"]) == "string" and validDefenderShapes[Config["DefenderShape"]] then
        defenderShape = Config["DefenderShape"]
    elseif Config["DefenderShape"] == "Round" then
        defenderShape = "Rounded"
    end

    local function isValidDefenderScale(value)
        return type(value) == "number"
            and value == value
            and value > 0
            and value < math.huge
            and value > -math.huge
    end

    local DEFENDER_DEFAULTS_VERSION = 3
    local defenderScale = tonumber(Config["DefenderScale"])
    if Config["DefenderDefaultsVersion"] ~= DEFENDER_DEFAULTS_VERSION then
        defenderScale = 1 -- 100% por defecto para esta versión
        Config["DefenderScale"] = 1
        Config["DefenderDefaultsVersion"] = DEFENDER_DEFAULTS_VERSION
        if saveConfig then saveConfig() end
    elseif not isValidDefenderScale(defenderScale) then
        defenderScale = 1
    end

    local defenderBorderEnabled = Config["DefenderBorderEnabled"] ~= false
    local defenderBorderThickness = tonumber(Config["DefenderBorderThickness"]) or 1.6
    if not isValidDefenderScale(defenderBorderThickness) then
        defenderBorderThickness = 1.6
    end

    local defenderAccentEnabled = Config["DefenderAccentEnabled"] ~= false

    local defenderText = tostring(Config["DefenderText"] or "DEFENDER")
    if defenderText == "" then
        defenderText = "DEFENDER"
    end
    defenderText = string.sub(defenderText:gsub("[%c]", ""), 1, 18)
    if defenderText == "" then
        defenderText = "DEFENDER"
    end

    local DEFENDER_TEXT_VISIBILITY_VERSION = 1
    if Config["DefenderTextVisibilityVersion"] ~= DEFENDER_TEXT_VISIBILITY_VERSION then
        local previousTextSize = tonumber(Config["DefenderTextSize"])
        if not previousTextSize or previousTextSize ~= previousTextSize or previousTextSize < 12 or previousTextSize == math.huge then
            Config["DefenderTextSize"] = 12
        end
        Config["DefenderTextVisibilityVersion"] = DEFENDER_TEXT_VISIBILITY_VERSION
        if saveConfig then saveConfig() end
    end

    local defenderTextSize = tonumber(Config["DefenderTextSize"]) or 12
    if defenderTextSize ~= defenderTextSize or defenderTextSize <= 0 or defenderTextSize == math.huge then
        defenderTextSize = 12
    end
    defenderTextSize = math.clamp(defenderTextSize, 6, 30)

    local defenderTextColor = Color3.fromRGB(255, 255, 255)
    do
        local c = Config["DefenderTextColor"]
        if type(c) == "table" and #c >= 3 then
            local r, g, b = tonumber(c[1]), tonumber(c[2]), tonumber(c[3])
            if r and g and b then
                defenderTextColor = Color3.fromRGB(
                    math.clamp(math.floor(r + 0.5), 0, 255),
                    math.clamp(math.floor(g + 0.5), 0, 255),
                    math.clamp(math.floor(b + 0.5), 0, 255)
                )
            end
        end
    end

    local defenderColor = Color3.fromRGB(0, 170, 255)
    do
        local c = Config["DefenderColor"]
        if type(c) == "table" and #c >= 3 then
            local r, g, b = tonumber(c[1]), tonumber(c[2]), tonumber(c[3])
            if r and g and b then
                defenderColor = Color3.fromRGB(
                    math.clamp(math.floor(r + 0.5), 0, 255),
                    math.clamp(math.floor(g + 0.5), 0, 255),
                    math.clamp(math.floor(b + 0.5), 0, 255)
                )
            end
        end
    end

    -- Minimalista conserva las preferencias de forma, tamaño, borde y texto.
    local defenderVisualActive = false

    local defenderPosition = UDim2.fromScale(0.5, 0.5)
    do
        local pos = Config["DefenderPos"]
        if type(pos) == "table" and #pos >= 4 then
            if Config["DefenderPosAnchor"] == "Center" then
                defenderPosition = UDim2.new(pos[1], pos[2], pos[3], pos[4])
            else
                -- Migración de versiones antiguas: guardaban esquina superior izquierda.
                defenderPosition = UDim2.new(pos[1], pos[2] + 68, pos[3], pos[4] + 22)
                Config["DefenderPosAnchor"] = "Center"
                if saveConfig then saveConfig() end
            end
        end
    end

    local defenderVisual = {}
    local defenderCustomizerGui = nil
    local defenderCustomizerWindow = nil
    local defenderCustomizerConnections = {}

    local function persistDefenderSettings()
        Config["DefenderItems"] = copyStringList(defenderItems)
        Config["DefenderStyle"] = defenderStyle
        Config["DefenderScale"] = defenderScale
        Config["DefenderShape"] = defenderShape
        Config["DefenderBorderEnabled"] = defenderBorderEnabled
        Config["DefenderBorderThickness"] = defenderBorderThickness
        Config["DefenderAccentEnabled"] = defenderAccentEnabled
        Config["DefenderText"] = defenderText
        Config["DefenderTextSize"] = defenderTextSize
        Config["DefenderTextColor"] = {
            math.floor(defenderTextColor.R * 255 + 0.5),
            math.floor(defenderTextColor.G * 255 + 0.5),
            math.floor(defenderTextColor.B * 255 + 0.5)
        }
        Config["DefenderColor"] = {
            math.floor(defenderColor.R * 255 + 0.5),
            math.floor(defenderColor.G * 255 + 0.5),
            math.floor(defenderColor.B * 255 + 0.5)
        }
        if saveConfig then
            saveConfig()
        end
    end

    local function saveDefenderPosition(position)
        Config["DefenderPos"] = {
            position.X.Scale,
            position.X.Offset,
            position.Y.Scale,
            position.Y.Offset
        }
        Config["DefenderPosAnchor"] = "Center"
        if saveConfig then saveConfig() end
    end

    local function hasDefenderItemConfigured(itemName)
        for _, configuredName in ipairs(defenderItems) do
            if configuredName == itemName then
                return true
            end
        end
        return false
    end

    local function getDetectedDefenderItems()
        local found, seen = {}, {}
        local backpack = LocalPlayer:FindFirstChild("Backpack")
        local character = LocalPlayer.Character

        for _, container in ipairs({character, backpack}) do
            if container then
                for _, obj in ipairs(container:GetChildren()) do
                    if obj:IsA("Tool") and obj.Name ~= "" and not seen[obj.Name] then
                        seen[obj.Name] = true
                        table.insert(found, obj.Name)
                    end
                end
            end
        end

        table.sort(found, function(a, b)
            return string.lower(a) < string.lower(b)
        end)
        return found
    end

    local function addDefenderConfiguredItem(itemName)
        if type(itemName) ~= "string" or itemName == "" or hasDefenderItemConfigured(itemName) then
            return false
        end
        table.insert(defenderItems, itemName)
        persistDefenderSettings()
        return true
    end

    local function removeDefenderConfiguredItem(index)
        if type(index) ~= "number" or not defenderItems[index] then
            return false
        end
        table.remove(defenderItems, index)
        persistDefenderSettings()
        return true
    end

    local DEFENDER_FIND_RETRIES = 18
    local DEFENDER_FIND_DELAY = 0.055
    local DEFENDER_EQUIP_RETRIES = 8
    local DEFENDER_EQUIP_DELAY = 0.075
    local DEFENDER_ACTIVATE_RETRIES = 3
    local DEFENDER_ACTIVATE_DELAY = 0.055

    local function getDefenderItem(itemName)
        if type(itemName) ~= "string" or itemName == "" then
            return nil
        end

        local character = LocalPlayer.Character
        local backpack = LocalPlayer:FindFirstChild("Backpack")

        -- Primero Character: si ya está equipado no hacemos un EquipTool
        -- innecesario que pueda interrumpir una activación en curso.
        if character then
            for _, obj in ipairs(character:GetChildren()) do
                if obj:IsA("Tool") and obj.Name == itemName then
                    return obj
                end
            end
        end

        if backpack then
            for _, obj in ipairs(backpack:GetChildren()) do
                if obj:IsA("Tool") and obj.Name == itemName then
                    return obj
                end
            end
        end

        return nil
    end

    local function waitForDefenderItem(itemName)
        for attempt = 1, DEFENDER_FIND_RETRIES do
            local tool = getDefenderItem(itemName)
            if tool and tool.Parent then
                return tool
            end

            if attempt < DEFENDER_FIND_RETRIES then
                task.wait(DEFENDER_FIND_DELAY)
            end
        end

        return nil
    end

    local function equipDefenderItem(tool, humanoid, character)
        if not tool or not humanoid or not character then
            return false
        end

        -- Si ya está equipado, no lo tocamos.
        if tool.Parent == character then
            return true
        end

        for attempt = 1, DEFENDER_EQUIP_RETRIES do
            if not tool.Parent then
                return false
            end

            if tool.Parent == character then
                return true
            end

            local ok = pcall(function()
                humanoid:EquipTool(tool)
            end)

            if tool.Parent == character then
                return true
            end

            -- Si EquipTool no movió el Tool todavía, esperamos a que Roblox
            -- complete el cambio Backpack -> Character antes de volver a intentar.
            if ok then
                task.wait(DEFENDER_EQUIP_DELAY)
            else
                task.wait(DEFENDER_EQUIP_DELAY * 1.5)
            end
        end

        return tool.Parent == character
    end

    local function activateDefenderItem(tool, humanoid, character)
        if not tool or not humanoid or not character then
            return false
        end

        -- Activation debe hacerse con el Tool realmente equipado.
        for attempt = 1, DEFENDER_ACTIVATE_RETRIES do
            if tool.Parent ~= character then
                return false
            end

            local enabled = true
            pcall(function()
                enabled = tool.Enabled ~= false
            end)

            if enabled then
                local ok = pcall(function()
                    tool:Activate()
                end)

                if ok then
                    -- Dar un pequeño frame al juego para que el evento
                    -- Tool.Activated/animación tenga oportunidad de ejecutarse.
                    task.wait(DEFENDER_ACTIVATE_DELAY)
                    return true
                end
            end

            task.wait(DEFENDER_ACTIVATE_DELAY)
        end

        return false
    end

    local function useDefenderItem(itemName)
        local character = LocalPlayer.Character
        if not character then
            return false
        end

        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if not humanoid or humanoid.Health <= 0 then
            return false
        end

        -- El Tool puede tardar en aparecer o cambiar de contenedor durante
        -- respawn/re-equipo. Esperamos de forma tolerante en vez de fallar.
        local tool = waitForDefenderItem(itemName)
        if not tool then
            return false
        end

        if not equipDefenderItem(tool, humanoid, character) then
            -- Último refresh: Roblox pudo haber reemplazado la instancia.
            tool = waitForDefenderItem(itemName)
            if not tool or not equipDefenderItem(tool, humanoid, character) then
                return false
            end
        end

        -- Usamos la instancia actual después del equip para evitar activar
        -- una referencia vieja si Roblox la reemplazó durante EquipTool().
        local equippedTool = getDefenderItem(itemName)
        if equippedTool and equippedTool.Parent == character then
            tool = equippedTool
        end

        return activateDefenderItem(tool, humanoid, character)
    end

    local function useDefenderOnce()
        -- Consolidamos varios toques en una sola ejecución pendiente para
        -- evitar workers simultáneos que se peleen por el Humanoid/Backpack.
        if defenderBusy then
            defenderQueued = true
            return
        end

        defenderBusy = true
        defenderQueued = false

        task.spawn(function()
            local ok, err = pcall(function()
                while defenderBusy do
                    local sequence = copyStringList(defenderItems)

                    -- Si no hay selección, no dejamos el estado "busy" colgado.
                    if #sequence == 0 then
                        break
                    end

                    for index, itemName in ipairs(sequence) do
                        if not defenderBusy then
                            break
                        end

                        -- Cada ítem recibe su propia rutina de búsqueda/equip/activate.
                        -- Un fallo de un Tool NO cancela los siguientes.
                        pcall(function()
                            useDefenderItem(itemName)
                        end)

                        if index < #sequence then
                            task.wait(ITEM_DELAY)
                        end
                    end

                    if defenderBusy and defenderQueued then
                        defenderQueued = false
                        task.wait(0.06)
                    else
                        break
                    end
                end
            end)

            defenderBusy = false
            defenderQueued = false

            if not ok then
                -- Nunca dejar el Defender bloqueado aunque una API de Roblox
                -- lance un error inesperado dentro del worker.
                warn("[TokitoHub] Defender worker error:", err)
            end
        end)
    end

    local function tween(object, info, properties)
        if not object or not object.Parent then return end
        pcall(function()
            TweenService:Create(object, info, properties):Play()
        end)
    end

    local function applyDefenderShape()
        local frame = defenderVisual.Frame
        local title = defenderVisual.Title
        local toggle = defenderVisual.Toggle
        local mark = defenderVisual.MiniMark
        local corner = defenderVisual.Corner
        if not frame or not frame.Parent then return end

        if defenderShape == "Circle" then
            frame.Size = UDim2.fromOffset(50, 50)
            corner.CornerRadius = UDim.new(1, 0)
            if title then title.Visible = false end
            if mark then mark.Visible = true; mark.Text = "D" end
            if toggle then
                toggle.Size = UDim2.fromScale(1, 1)
                toggle.Position = UDim2.fromScale(0, 0)
                toggle.Text = ""
            end
        else
            if defenderShape == "Oval" then
                frame.Size = UDim2.fromOffset(94, 44)
            else
                frame.Size = defenderStyle == "Minimal" and UDim2.fromOffset(90, 34) or UDim2.fromOffset(136, 44)
            end
            if defenderShape == "Square" then
                corner.CornerRadius = UDim.new(0, 3)
            elseif defenderShape == "Soft" then
                corner.CornerRadius = UDim.new(0, 15)
            elseif defenderShape == "Pill" or defenderShape == "Oval" then
                corner.CornerRadius = UDim.new(1, 0)
            else
                corner.CornerRadius = UDim.new(0, 10)
            end
            if mark then mark.Visible = false end
            if title then
                title.Visible = defenderStyle ~= "Minimal"
                title.Text = defenderText
            end
            if toggle then
                if defenderStyle == "Minimal" then
                    toggle.Size = UDim2.fromScale(1, 1)
                    toggle.Position = UDim2.fromScale(0, 0)
                    toggle.Text = defenderText
                else
                    toggle.Size = UDim2.fromOffset(34, 20)
                    toggle.Position = UDim2.new(1, -45, 0.5, -10)
                    toggle.Text = ""
                end
            end
        end
    end

    local function makeColorSequence(base)
        local h, s, v = Color3.toHSV(base)
        return ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, Color3.fromHSV((h + 0.58) % 1, math.max(0.55, s), math.min(1, v * 0.72))),
            ColorSequenceKeypoint.new(0.32, Color3.fromHSV(h, math.max(0.70, s), math.min(1, v * 1.05))),
            ColorSequenceKeypoint.new(0.67, Color3.fromHSV((h + 0.08) % 1, math.max(0.65, s), math.min(1, v * 0.95))),
            ColorSequenceKeypoint.new(1.00, Color3.fromHSV((h + 0.58) % 1, math.max(0.55, s), math.min(1, v * 0.72)))
        })
    end

    local function darkenColor(c, amount)
        local h, s, v = Color3.toHSV(c)
        return Color3.fromHSV(h, s, math.clamp(v * amount, 0, 1))
    end

    local function applyDefenderVisualStyle()
        local frame = defenderVisual.Frame
        local title = defenderVisual.Title
        local toggle = defenderVisual.Toggle
        local knob = defenderVisual.Knob
        local stroke = defenderVisual.Stroke
        local gradient = defenderVisual.Gradient
        local mark = defenderVisual.MiniMark
        local accent = defenderVisual.Accent

        if not frame or not frame.Parent or not toggle or not toggle.Parent then
            return
        end

        local scale = frame:FindFirstChild("DefenderScale")
        if not scale then
            scale = Instance.new("UIScale")
            scale.Name = "DefenderScale"
            scale.Parent = frame
        end
        scale.Scale = defenderScale

        if accent and accent.Parent then
            accent.Visible = defenderAccentEnabled
            accent.BackgroundColor3 = defenderStyle == "Minimal"
                and defenderTextColor
                or defenderColor
        end

        -- No compensación manual por UIScale: Roblox escala el UIStroke y UICorner
        -- junto al árbol visual. Esto evita que el borde se descuadre al cambiar tamaño.
        if stroke then
            stroke.Thickness = defenderBorderThickness
            stroke.Enabled = defenderBorderEnabled
            stroke.Transparency = defenderBorderEnabled and 0.08 or 1
            pcall(function()
                stroke.StrokeSizingMode = Enum.StrokeSizingMode.FixedSize
            end)
            pcall(function()
                stroke.LineJoinMode = defenderShape == "Square" and Enum.LineJoinMode.Miter or Enum.LineJoinMode.Round
            end)
        end

        if defenderShape == "Circle" then
            if title then title.Visible = false end
            if mark then
                mark.Visible = true
                mark.Text = "D"
                mark.TextColor3 = defenderStyle == "Minimal" and Color3.fromRGB(255,255,255) or defenderTextColor
                mark.TextScaled = false
                mark.TextSize = defenderTextSize
                mark.TextStrokeColor3 = Color3.fromRGB(0, 17, 42)
                mark.TextStrokeTransparency = 0.24
                mark.Font = Enum.Font.GothamBlack
            end
        else
            if mark then mark.Visible = false end
            if title then
                title.Visible = true
                title.Text = defenderText
            end
        end

        if defenderStyle == "Minimal" then
            -- Negro en reposo y rojo mientras se ejecuta; conserva la personalización.
            frame.BackgroundColor3 = defenderVisualActive and Color3.fromRGB(210, 20, 44) or Color3.fromRGB(0, 0, 0)
            frame.BackgroundTransparency = 0
            if gradient then gradient.Enabled = false end
            if accent then
                accent.Visible = defenderAccentEnabled
                accent.BackgroundColor3 = defenderColor
            end
            if stroke then stroke.Color = defenderColor end
            if title then
                title.TextColor3 = defenderTextColor
                title.Font = Enum.Font.GothamBold
                title.TextSize = defenderTextSize
                title.Visible = false
            end
            if toggle then
                toggle.BackgroundColor3 = defenderVisualActive and Color3.fromRGB(210, 20, 44) or Color3.fromRGB(0, 0, 0)
                toggle.TextColor3 = defenderTextColor
                toggle.Font = Enum.Font.GothamBold
                toggle.TextScaled = false
                toggle.TextSize = defenderTextSize
                toggle.Text = defenderShape == "Circle" and "" or defenderText
            end
            if knob then knob.Visible = false end
        else
            frame.BackgroundColor3 = darkenColor(defenderColor, 0.28)
            frame.BackgroundTransparency = 0
            if gradient then
                gradient.Enabled = true
                gradient.Color = makeColorSequence(defenderColor)
            end
            if stroke then
                stroke.Color = defenderColor
                stroke.Transparency = defenderBorderEnabled and 0.06 or 1
            end

            if title then
                title.TextColor3 = defenderTextColor
                title.Font = Enum.Font.GothamBlack
                title.TextSize = defenderTextSize
                title.TextStrokeColor3 = Color3.fromRGB(0, 16, 42)
                title.TextStrokeTransparency = 0.24
            end

            if toggle then
                if defenderShape == "Circle" then
                    toggle.BackgroundColor3 = darkenColor(defenderColor, 0.55)
                else
                    toggle.BackgroundColor3 = darkenColor(defenderColor, 0.42)
                end
                toggle.TextColor3 = defenderTextColor
                toggle.TextScaled = false
                toggle.TextSize = defenderTextSize
                toggle.Text = ""
            end

            if knob then
                knob.Visible = defenderShape ~= "Circle"
                knob.BackgroundColor3 = Color3.fromRGB(235, 245, 255)
                knob.Size = UDim2.fromOffset(14, 14)
                knob.Position = UDim2.new(0, 3, 0.5, -7)
            end
        end

        applyDefenderShape()
    end

    local function destroyDefender()
        defenderBusy = false
        defenderQueued = false
        defenderVisualActive = false
        for _, connection in ipairs(defenderConnections) do
            pcall(function() connection:Disconnect() end)
        end
        table.clear(defenderConnections)

        if defenderGui then
            pcall(function() defenderGui:Destroy() end)
            defenderGui = nil
        end
        table.clear(defenderVisual)
    end

    local function createDefender()
        destroyDefender()

        local screenGui = Instance.new("ScreenGui")
        screenGui.Name = "DefenderCompact"
        screenGui.ResetOnSpawn = false
        screenGui.IgnoreGuiInset = true
        screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        screenGui.DisplayOrder = 1000005

        local parent
        pcall(function() parent = gethui() end)
        if not parent then parent = game:GetService("CoreGui") end
        screenGui.Parent = parent
        defenderGui = screenGui

        local frame = Instance.new("Frame")
        frame.Name = "Defender"
        frame.Size = defenderStyle == "Minimal" and UDim2.fromOffset(60, 30) or UDim2.fromOffset(136, 44)
        frame.AnchorPoint = Vector2.new(0.5, 0.5)
        frame.Position = defenderPosition
        frame.BackgroundColor3 = darkenColor(defenderColor, 0.28)
        frame.BorderSizePixel = 0
        frame.Active = true
        frame.ZIndex = 2
        frame.Parent = screenGui

        local corner = Instance.new("UICorner")
        corner.Name = "DefenderCorner"
        corner.CornerRadius = UDim.new(0, 10)
        corner.Parent = frame

        local stroke = Instance.new("UIStroke")
        stroke.Name = "DefenderStroke"
        stroke.Thickness = defenderBorderThickness
        stroke.Transparency = defenderBorderEnabled and 0.06 or 1
        stroke.Color = defenderColor
        stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        pcall(function() stroke.StrokeSizingMode = Enum.StrokeSizingMode.FixedSize end)
        pcall(function() stroke.LineJoinMode = Enum.LineJoinMode.Round end)
        stroke.Parent = frame

        local gradient = Instance.new("UIGradient")
        gradient.Name = "DefenderGradient"
        gradient.Rotation = 32
        gradient.Color = makeColorSequence(defenderColor)
        gradient.Parent = frame

        local accent = Instance.new("Frame")
        accent.Name = "DefenderAccent"
        accent.Size = UDim2.new(0, 3, 1, -12)
        accent.Position = UDim2.new(0, 5, 0, 6)
        accent.BackgroundColor3 = defenderColor
        accent.BorderSizePixel = 0
        accent.ZIndex = 3
        accent.Parent = frame
        local accentCorner = Instance.new("UICorner")
        accentCorner.CornerRadius = UDim.new(1, 0)
        accentCorner.Parent = accent

        local title = Instance.new("TextLabel")
        title.Name = "Title"
        title.BackgroundTransparency = 1
        title.Size = UDim2.new(1, -60, 0, 20)
        title.Position = UDim2.new(0, 14, 0, 6)
        title.Text = defenderText
        title.TextColor3 = Color3.fromRGB(248, 252, 255)
        title.Font = Enum.Font.GothamBlack
        title.TextSize = defenderTextSize
        title.TextStrokeColor3 = Color3.fromRGB(0, 16, 42)
        title.TextStrokeTransparency = 0.24
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.TextTruncate = Enum.TextTruncate.AtEnd
        title.ZIndex = 4
        title.Parent = frame

        local miniMark = Instance.new("TextLabel")
        miniMark.Name = "MiniMark"
        miniMark.BackgroundTransparency = 1
        miniMark.Size = UDim2.fromScale(1, 1)
        miniMark.Position = UDim2.fromScale(0, 0)
        miniMark.Text = "D"
        miniMark.TextColor3 = defenderTextColor
        miniMark.Font = Enum.Font.GothamBlack
        miniMark.TextScaled = false
        miniMark.TextSize = defenderTextSize
        miniMark.Visible = false
        miniMark.ZIndex = 7
        miniMark.Parent = frame

        local toggle = Instance.new("TextButton")
        toggle.Name = "Use"
        toggle.Size = UDim2.fromOffset(34, 20)
        toggle.Position = UDim2.new(1, -45, 0.5, -10)
        toggle.BackgroundColor3 = darkenColor(defenderColor, 0.42)
        toggle.BorderSizePixel = 0
        toggle.Text = ""
        toggle.AutoButtonColor = false
        toggle.Active = true
        toggle.ZIndex = 6
        toggle.Parent = frame
        local toggleCorner = Instance.new("UICorner")
        toggleCorner.CornerRadius = UDim.new(1, 0)
        toggleCorner.Parent = toggle

        local knob = Instance.new("Frame")
        knob.Name = "Knob"
        knob.Size = UDim2.fromOffset(14, 14)
        knob.Position = UDim2.new(0, 3, 0.5, -7)
        knob.BackgroundColor3 = Color3.fromRGB(235, 245, 255)
        knob.BorderSizePixel = 0
        knob.ZIndex = 7
        knob.Parent = toggle
        local knobCorner = Instance.new("UICorner")
        knobCorner.CornerRadius = UDim.new(1, 0)
        knobCorner.Parent = knob

        defenderVisual.Frame = frame
        defenderVisual.Corner = corner
        defenderVisual.Stroke = stroke
        defenderVisual.Gradient = gradient
        defenderVisual.Accent = accent
        defenderVisual.Title = title
        defenderVisual.MiniMark = miniMark
        defenderVisual.Toggle = toggle
        defenderVisual.Knob = knob

        applyDefenderVisualStyle()

        local defenderVisualToken = 0

        local function setUsingVisual(active)
            if not defenderGui or not defenderGui.Parent then return end

            defenderVisualToken = defenderVisualToken + 1
            local token = defenderVisualToken

            defenderVisualActive = active
            local targetBg
            if defenderStyle == "Minimal" then
                targetBg = active and Color3.fromRGB(210, 20, 44) or Color3.fromRGB(0, 0, 0)
                if frame and frame.Parent then frame.BackgroundColor3 = targetBg end
            else
                targetBg = active and Color3.fromRGB(20, 205, 255) or darkenColor(defenderColor, 0.42)
            end

            pcall(function()
                TweenService:Create(
                    toggle,
                    TweenInfo.new(active and 0.10 or 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                    {BackgroundColor3 = targetBg}
                ):Play()
            end)

            if knob and knob.Parent and defenderShape ~= "Circle" and defenderStyle ~= "Minimal" then
                local targetPos = active
                    and UDim2.new(1, -17, 0.5, -7)
                    or UDim2.new(0, 3, 0.5, -7)

                knob.BackgroundColor3 = active
                    and Color3.fromRGB(255,255,255)
                    or Color3.fromRGB(235,245,255)

                pcall(function()
                    TweenService:Create(
                        knob,
                        TweenInfo.new(active and 0.12 or 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                        {Position = targetPos}
                    ):Play()
                end)
            end

            -- El "ON" visual queda visible aunque la ejecución sea muy rápida.
            -- El token evita que una ejecución vieja apague una nueva.
            if active then
                task.delay(0.35, function()
                    if token ~= defenderVisualToken then
                        return
                    end
                    if defenderGui and defenderGui.Parent and not defenderBusy then
                        setUsingVisual(false)
                    end
                end)
            end
        end

        local function executeDefender()
            if not defenderGui or not defenderGui.Parent then
                return
            end

            -- Siempre mostramos el feedback inmediatamente, incluso si ya
            -- había una ejecución en curso. No se pierde el toque.
            setUsingVisual(true)

            if defenderBusy then
                defenderQueued = true
                return
            end

            useDefenderOnce()

            task.spawn(function()
                while defenderBusy do
                    task.wait(0.02)
                end

                if defenderGui and defenderGui.Parent then
                    setUsingVisual(false)
                end
            end)
        end

        -- El switch sí tiene su propio evento. Esto evita depender del
        -- InputEnded del Frame y hace que un toque directo al toggle ejecute.
        table.insert(defenderConnections, toggle.Activated:Connect(function()
            executeDefender()
        end))

        -- ==================================================
        -- ARRASTRE ROBUSTO (PC + ANDROID)
        -- Un toque sin movimiento ejecuta Defender en Minimalista;
        -- al superar el umbral, el mismo gesto se convierte en arrastre.
        -- ==================================================
        local dragging = false
        local moved = false
        local dragStart = nil
        local startPosition = nil
        local activeInput = nil
        local dragInput = nil
        local MOVE_THRESHOLD = 8

        local function isPointer(input)
            return input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch
        end

        local function beginDefenderDrag(input)
            if not isPointer(input) then
                return
            end
            dragging = true
            moved = false
            dragStart = input.Position
            startPosition = frame.Position
            activeInput = input
            dragInput = nil
        end

        local function updateDrag(input)
            if not dragging or not dragStart or not startPosition or not activeInput then
                return
            end

            -- Nunca mover el Defender por un toque accidental o por una
            -- segunda pulsación en otra parte de la pantalla.
            -- Solo el mismo input que inició el gesto puede moverlo.
            if input ~= activeInput and activeInput.UserInputType == Enum.UserInputType.Touch then
                return
            end

            local delta = input.Position - dragStart
            if not moved then
                if math.abs(delta.X) < MOVE_THRESHOLD and math.abs(delta.Y) < MOVE_THRESHOLD then
                    return
                end
                moved = true
            end

            frame.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end

        table.insert(defenderConnections, frame.InputBegan:Connect(beginDefenderDrag))
        table.insert(defenderConnections, toggle.InputBegan:Connect(beginDefenderDrag))
        if title then
            table.insert(defenderConnections, title.InputBegan:Connect(beginDefenderDrag))
        end

        table.insert(defenderConnections, frame.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement then
                dragInput = input
            elseif input.UserInputType == Enum.UserInputType.Touch and activeInput == input then
                dragInput = input
            end
        end))

        table.insert(defenderConnections, UserInputService.InputChanged:Connect(function(input)
            if not dragging or not activeInput then
                return
            end

            if activeInput.UserInputType == Enum.UserInputType.MouseButton1 then
                if input.UserInputType == Enum.UserInputType.MouseMovement then
                    updateDrag(input)
                end
            elseif activeInput.UserInputType == Enum.UserInputType.Touch then
                if input == activeInput and input.UserInputType == Enum.UserInputType.Touch then
                    updateDrag(input)
                end
            end
        end))

        table.insert(defenderConnections, UserInputService.TouchMoved:Connect(function(touch)
            if not dragging or activeInput ~= touch then
                return
            end
            updateDrag(touch)
        end))

        table.insert(defenderConnections, UserInputService.InputEnded:Connect(function(input)
            if not dragging then
                return
            end

            if activeInput and input ~= activeInput then
                return
            end

            dragging = false
            activeInput = nil
            dragInput = nil

            if moved then
                saveDefenderPosition(frame.Position)
            else
                -- El switch se procesa mediante Activated. Aquí solo usamos
                -- el resto del Frame como área de ejecución para no dispararlo
                -- dos veces en el mismo toque.
                local tp = toggle.AbsolutePosition
                local ts = toggle.AbsoluteSize
                local p = input.Position
                local insideToggle = p.X >= tp.X and p.X <= tp.X + ts.X
                    and p.Y >= tp.Y and p.Y <= tp.Y + ts.Y

                if not insideToggle then
                    executeDefender()
                end
            end
        end))

        -- El botón flotante conserva su tamaño durante el arrastre.
        -- Minimalista también captura el gesto desde su TextButton completo.
        -- La posición se almacena usando el centro del Frame.

        -- RGB solo se aplica al botón Profesional; Minimalista permanece negro con blanco.
        table.insert(defenderConnections, RunService.RenderStepped:Connect(function(dt)
            if not defenderGui or not defenderGui.Parent then return end
            if defenderStyle == "Professional" then
                if defenderVisual.Gradient and defenderVisual.Gradient.Parent then
                    defenderVisual.Gradient.Rotation = (defenderVisual.Gradient.Rotation + dt * 7) % 360
                end
                if defenderVisual.Stroke and defenderVisual.Stroke.Parent and defenderBorderEnabled then
                    local h = (os.clock() * 0.035) % 1
                    local baseH = select(1, Color3.toHSV(defenderColor))
                    local animatedColor = Color3.fromHSV((baseH + h * 0.10) % 1, 0.82, 1)
                    defenderVisual.Stroke.Color = animatedColor
                    if defenderVisual.Accent and defenderVisual.Accent.Parent and defenderAccentEnabled then
                        defenderVisual.Accent.BackgroundColor3 = animatedColor
                    end
                end
            end
        end))
    end

    -- ============================================================
    -- PERSONALIZADOR DEL DEFENDER
    -- ============================================================
    local function closeDefenderCustomizer()
        for _, connection in ipairs(defenderCustomizerConnections) do
            pcall(function() connection:Disconnect() end)
        end
        table.clear(defenderCustomizerConnections)

        if defenderCustomizerGui then
            pcall(function() defenderCustomizerGui:Destroy() end)
            defenderCustomizerGui = nil
        end
        defenderCustomizerWindow = nil
    end

    local function makeDefenderCustomizer()
        if defenderCustomizerGui and defenderCustomizerGui.Parent then
            return
        end

        local screenGui = Instance.new("ScreenGui")
        screenGui.Name = "DefenderCustomizer"
        screenGui.ResetOnSpawn = false
        screenGui.IgnoreGuiInset = true
        screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        screenGui.DisplayOrder = 1000006

        local parent
        pcall(function() parent = gethui() end)
        if not parent then parent = game:GetService("CoreGui") end
        screenGui.Parent = parent
        defenderCustomizerGui = screenGui

        -- Panel adaptable para Android, con desplazamiento vertical y controles legibles.
        local window = Instance.new("Frame")
        window.Name = "DefenderControlWindow"
        window.Size = UDim2.fromOffset(350, 520)
        window.AnchorPoint = Vector2.new(0.5, 0.5)
        window.Position = UDim2.fromScale(0.5, 0.5)
        window.BackgroundColor3 = Color3.fromRGB(4, 12, 26)
        window.BorderSizePixel = 0
        window.Active = true
        window.Parent = screenGui
        defenderCustomizerWindow = window

        local responsiveScale = Instance.new("UIScale")
        responsiveScale.Name = "DefenderResponsiveScale"
        responsiveScale.Scale = 1
        responsiveScale.Parent = window

        local windowCorner = Instance.new("UICorner")
        windowCorner.CornerRadius = UDim.new(0, 17)
        windowCorner.Parent = window

        -- Borde azul/cyan animado, integrado con la paleta del TokitoHub.
        local outerStroke = Instance.new("UIStroke")
        outerStroke.Name = "NeonRGBStroke"
        outerStroke.Thickness = 2.2
        outerStroke.Transparency = 0.03
        outerStroke.Color = Color3.fromRGB(0, 170, 255)
        outerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        outerStroke.Parent = window

        local outerGradient = Instance.new("UIGradient")
        outerGradient.Name = "NeonRGBGradient"
        outerGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, Color3.fromRGB(0, 105, 255)),
            ColorSequenceKeypoint.new(0.25, Color3.fromRGB(0, 225, 255)),
            ColorSequenceKeypoint.new(0.48, Color3.fromRGB(90, 130, 255)),
            ColorSequenceKeypoint.new(0.72, Color3.fromRGB(0, 170, 255)),
            ColorSequenceKeypoint.new(1.00, Color3.fromRGB(0, 105, 255))
        })
        outerGradient.Rotation = 20
        outerGradient.Parent = outerStroke

        local innerStroke = Instance.new("UIStroke")
        innerStroke.Name = "InnerNeonStroke"
        innerStroke.Thickness = 0.75
        innerStroke.Transparency = 0.43
        innerStroke.Color = Color3.fromRGB(80, 190, 255)
        innerStroke.Parent = window

        local panelGradient = Instance.new("UIGradient")
        panelGradient.Name = "PanelBlueGradient"
        panelGradient.Rotation = 90
        panelGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, Color3.fromRGB(7, 31, 63)),
            ColorSequenceKeypoint.new(0.45, Color3.fromRGB(4, 17, 37)),
            ColorSequenceKeypoint.new(1.00, Color3.fromRGB(3, 10, 23))
        })
        panelGradient.Parent = window

        local header = Instance.new("Frame")
        header.Name = "Header"
        header.Size = UDim2.new(1, 0, 0, 50)
        header.BackgroundColor3 = Color3.fromRGB(6, 29, 58)
        header.BorderSizePixel = 0
        header.ZIndex = 50
        header.Active = true
        header.Parent = window

        local headerCorner = Instance.new("UICorner")
        headerCorner.CornerRadius = UDim.new(0, 15)
        headerCorner.Parent = header

        local headerGradient = Instance.new("UIGradient")
        headerGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(6, 53, 97)),
            ColorSequenceKeypoint.new(0.45, Color3.fromRGB(0, 116, 185)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(4, 37, 78))
        })
        headerGradient.Parent = header

        local title = Instance.new("TextLabel")
        title.BackgroundTransparency = 1
        title.Size = UDim2.new(1, -122, 0, 21)
        title.Position = UDim2.new(0, 12, 0, 9)
        title.Text = "DEFENDER STUDIO"
        title.TextColor3 = Color3.fromRGB(246, 252, 255)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 12
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Parent = header

        local subtitle = Instance.new("TextLabel")
        subtitle.BackgroundTransparency = 1
        subtitle.Size = UDim2.new(1, -122, 0, 15)
        subtitle.Position = UDim2.new(0, 12, 0, 32)
        subtitle.Text = "Apariencia, tamaño e ítems"
        subtitle.TextColor3 = Color3.fromRGB(142, 210, 250)
        subtitle.Font = Enum.Font.Gotham
        subtitle.TextSize = 9
        subtitle.TextXAlignment = Enum.TextXAlignment.Left
        subtitle.Parent = header

        header.ZIndex = 20
        header.ClipsDescendants = false

        local minimize = Instance.new("TextButton")
        minimize.Name = "Minimize"
        minimize.Size = UDim2.fromOffset(40, 40)
        minimize.Position = UDim2.new(1, -88, 0.5, -20)
        minimize.BackgroundColor3 = Color3.fromRGB(10, 55, 92)
        minimize.BorderSizePixel = 0
        minimize.AutoButtonColor = false
        minimize.Active = true
        minimize.Selectable = false
        minimize.Text = "−"
        minimize.TextColor3 = Color3.fromRGB(235, 248, 255)
        minimize.Font = Enum.Font.GothamBold
        minimize.TextSize = 16
        minimize.ZIndex = 200
        minimize.Parent = header
        local minimizeCorner = Instance.new("UICorner")
        minimizeCorner.CornerRadius = UDim.new(0, 12)
        minimizeCorner.Parent = minimize
        local minimizeStroke = Instance.new("UIStroke")
        minimizeStroke.Thickness = 1.2
        minimizeStroke.Transparency = 0.28
        minimizeStroke.Color = Color3.fromRGB(70, 200, 255)
        minimizeStroke.Parent = minimize

        local close = Instance.new("TextButton")
        close.Name = "Close"
        close.Size = UDim2.fromOffset(40, 40)
        close.Position = UDim2.new(1, -44, 0.5, -20)
        close.BackgroundColor3 = Color3.fromRGB(14, 58, 96)
        close.BorderSizePixel = 0
        close.AutoButtonColor = false
        close.Active = true
        close.Selectable = false
        close.Text = "×"
        close.TextColor3 = Color3.fromRGB(235, 247, 255)
        close.Font = Enum.Font.GothamBold
        close.TextSize = 18
        close.ZIndex = 100
        close.Parent = header
        local closeCorner = Instance.new("UICorner")
        closeCorner.CornerRadius = UDim.new(0, 12)
        closeCorner.Parent = close
        local closeStroke = Instance.new("UIStroke")
        closeStroke.Thickness = 1.1
        closeStroke.Transparency = 0.38
        closeStroke.Color = Color3.fromRGB(70, 190, 255)
        closeStroke.Parent = close

        local body = Instance.new("ScrollingFrame")
        body.Name = "Body"
        body.Size = UDim2.new(1, -14, 1, -58)
        body.Position = UDim2.new(0, 7, 0, 56)
        body.BackgroundTransparency = 1
        body.BorderSizePixel = 0
        body.Active = true
        body.ScrollingEnabled = true
        body.ScrollBarThickness = 4
        body.ScrollBarImageColor3 = Color3.fromRGB(42, 174, 255)
        body.ScrollBarImageTransparency = 0.12
        body.ScrollingDirection = Enum.ScrollingDirection.Y
        body.HorizontalScrollBarInset = Enum.ScrollBarInset.None
        body.VerticalScrollBarInset = Enum.ScrollBarInset.None
        body.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
        body.AutomaticCanvasSize = Enum.AutomaticSize.Y
        body.CanvasSize = UDim2.new(0, 0, 0, 0)
        body.ZIndex = 10
        body.Parent = window

        local bodyPad = Instance.new("UIPadding")
        bodyPad.PaddingLeft = UDim.new(0, 2)
        bodyPad.PaddingRight = UDim.new(0, 2)
        bodyPad.PaddingTop = UDim.new(0, 1)
        bodyPad.PaddingBottom = UDim.new(0, 9)
        bodyPad.Parent = body

        local bodyLayout = Instance.new("UIListLayout")
        bodyLayout.Padding = UDim.new(0, 7)
        bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
        bodyLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        bodyLayout.Parent = body

        local function makeCard(height)
            local card = Instance.new("Frame")
            card.Size = UDim2.new(1, -4, 0, height)
            card.BackgroundColor3 = Color3.fromRGB(6, 27, 54)
            card.BorderSizePixel = 0
            card.Parent = body

            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(0, 11)
            c.Parent = card

            local s = Instance.new("UIStroke")
            s.Thickness = 1.15
            s.Transparency = 0.18
            s.Color = Color3.fromRGB(24, 128, 215)
            s.Parent = card

            return card
        end

        local function makeCardTitle(parentFrame, textValue, subValue)
            local t = Instance.new("TextLabel")
            t.BackgroundTransparency = 1
            t.Size = UDim2.new(1, -18, 0, 16)
            t.Position = UDim2.new(0, 9, 0, 5)
            t.Text = textValue
            t.TextColor3 = Color3.fromRGB(235, 247, 255)
            t.Font = Enum.Font.GothamBold
            t.TextSize = 10
            t.TextXAlignment = Enum.TextXAlignment.Left
            t.Parent = parentFrame

            local st = Instance.new("TextLabel")
            st.BackgroundTransparency = 1
            st.Size = UDim2.new(1, -18, 0, 13)
            st.Position = UDim2.new(0, 9, 0, 21)
            st.Text = subValue
            st.TextColor3 = Color3.fromRGB(121, 183, 230)
            st.Font = Enum.Font.Gotham
            st.TextSize = 8
            st.TextXAlignment = Enum.TextXAlignment.Left
            st.Parent = parentFrame
        end

        -- ==================================================
        -- CABECERA VISUAL DEL PERSONALIZADOR
        -- ==================================================
        local introCard = makeCard(66)
        introCard.Name = "DefenderStudioOverview"
        introCard.BackgroundColor3 = Color3.fromRGB(7, 34, 61)

        local introGradient = Instance.new("UIGradient")
        introGradient.Rotation = 0
        introGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 55, 96)),
            ColorSequenceKeypoint.new(0.55, Color3.fromRGB(7, 34, 63)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 23, 45))
        })
        introGradient.Parent = introCard

        local introAccent = Instance.new("Frame")
        introAccent.Name = "StudioAccent"
        introAccent.Size = UDim2.new(0, 3, 1, -16)
        introAccent.Position = UDim2.new(0, 6, 0, 8)
        introAccent.BackgroundColor3 = Color3.fromRGB(0, 185, 255)
        introAccent.BorderSizePixel = 0
        introAccent.Parent = introCard
        Instance.new("UICorner", introAccent).CornerRadius = UDim.new(1, 0)

        local introAccentGradient = Instance.new("UIGradient")
        introAccentGradient.Rotation = 90
        introAccentGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 105, 255)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(80, 225, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 125, 255))
        })
        introAccentGradient.Parent = introAccent

        local introTitle = Instance.new("TextLabel")
        introTitle.BackgroundTransparency = 1
        introTitle.Size = UDim2.new(1, -112, 0, 22)
        introTitle.Position = UDim2.new(0, 15, 0, 10)
        introTitle.Text = "DEFENDER STUDIO"
        introTitle.TextColor3 = Color3.fromRGB(246, 251, 255)
        introTitle.Font = Enum.Font.GothamBlack
        introTitle.TextSize = 12
        introTitle.TextXAlignment = Enum.TextXAlignment.Left
        introTitle.Parent = introCard

        local introSubtitle = Instance.new("TextLabel")
        introSubtitle.BackgroundTransparency = 1
        introSubtitle.Size = UDim2.new(1, -112, 0, 20)
        introSubtitle.Position = UDim2.new(0, 15, 0, 33)
        introSubtitle.Text = "Cambios guardados automáticamente"
        introSubtitle.TextColor3 = Color3.fromRGB(146, 201, 239)
        introSubtitle.Font = Enum.Font.GothamMedium
        introSubtitle.TextSize = 8
        introSubtitle.TextXAlignment = Enum.TextXAlignment.Left
        introSubtitle.TextTruncate = Enum.TextTruncate.AtEnd
        introSubtitle.Parent = introCard

        local savePill = Instance.new("Frame")
        savePill.Name = "AutoSaveBadge"
        savePill.Size = UDim2.fromOffset(78, 25)
        savePill.Position = UDim2.new(1, -88, 0.5, -12)
        savePill.BackgroundColor3 = Color3.fromRGB(7, 70, 91)
        savePill.BorderSizePixel = 0
        savePill.Parent = introCard
        Instance.new("UICorner", savePill).CornerRadius = UDim.new(0, 8)
        local savePillStroke = Instance.new("UIStroke")
        savePillStroke.Thickness = 1
        savePillStroke.Transparency = 0.25
        savePillStroke.Color = Color3.fromRGB(0, 199, 255)
        savePillStroke.Parent = savePill

        local savePillLabel = Instance.new("TextLabel")
        savePillLabel.BackgroundTransparency = 1
        savePillLabel.Size = UDim2.fromScale(1, 1)
        savePillLabel.Text = "GUARDADO"
        savePillLabel.TextColor3 = Color3.fromRGB(190, 246, 255)
        savePillLabel.Font = Enum.Font.GothamBold
        savePillLabel.TextSize = 8
        savePillLabel.Parent = savePill

        -- ==================================================
        -- ITEMS
        -- ==================================================
        local itemsCard = makeCard(164)
        makeCardTitle(itemsCard, "ÍTEMS QUE USA DEFENDER", "Se ejecutan en este orden al pulsar el botón")

        local itemList = Instance.new("ScrollingFrame")
        itemList.Name = "CurrentItems"
        itemList.Size = UDim2.new(1, -18, 0, 78)
        itemList.Position = UDim2.new(0, 9, 0, 39)
        itemList.BackgroundColor3 = Color3.fromRGB(3, 15, 30)
        itemList.BorderSizePixel = 0
        itemList.Active = true
        itemList.ScrollingEnabled = true
        itemList.ScrollBarThickness = 3
        itemList.ScrollBarImageColor3 = Color3.fromRGB(0, 175, 255)
        itemList.ScrollingDirection = Enum.ScrollingDirection.Y
        itemList.HorizontalScrollBarInset = Enum.ScrollBarInset.None
        itemList.VerticalScrollBarInset = Enum.ScrollBarInset.None
        itemList.AutomaticCanvasSize = Enum.AutomaticSize.Y
        itemList.CanvasSize = UDim2.new()
        itemList.Parent = itemsCard

        local itemCorner = Instance.new("UICorner")
        itemCorner.CornerRadius = UDim.new(0, 8)
        itemCorner.Parent = itemList

        local itemPad = Instance.new("UIPadding")
        itemPad.PaddingTop = UDim.new(0, 3)
        itemPad.PaddingBottom = UDim.new(0, 3)
        itemPad.PaddingLeft = UDim.new(0, 3)
        itemPad.PaddingRight = UDim.new(0, 3)
        itemPad.Parent = itemList

        local itemLayout = Instance.new("UIListLayout")
        itemLayout.Padding = UDim.new(0, 2)
        itemLayout.SortOrder = Enum.SortOrder.LayoutOrder
        itemLayout.Parent = itemList

        local detectedCount = Instance.new("TextLabel")
        detectedCount.BackgroundTransparency = 1
        detectedCount.Size = UDim2.new(1, -145, 0, 13)
        detectedCount.Position = UDim2.new(0, 9, 1, -33)
        detectedCount.TextColor3 = Color3.fromRGB(89, 193, 255)
        detectedCount.Font = Enum.Font.GothamMedium
        detectedCount.TextSize = 8
        detectedCount.TextXAlignment = Enum.TextXAlignment.Left
        detectedCount.Parent = itemsCard

        local addButton = Instance.new("TextButton")
        addButton.Size = UDim2.fromOffset(120, 30)
        addButton.Position = UDim2.new(1, -129, 1, -33)
        addButton.BackgroundColor3 = Color3.fromRGB(8, 94, 155)
        addButton.BorderSizePixel = 0
        addButton.AutoButtonColor = false
        addButton.Text = "+  AGREGAR ITEM"
        addButton.TextColor3 = Color3.fromRGB(237, 250, 255)
        addButton.Font = Enum.Font.GothamBold
        addButton.TextSize = 9
        addButton.Parent = itemsCard
        local addButtonCorner = Instance.new("UICorner")
        addButtonCorner.CornerRadius = UDim.new(0, 8)
        addButtonCorner.Parent = addButton

        local addCard = makeCard(48)
        addCard.Name = "AddItemCard"
        addCard.Visible = false

        local addTitle = Instance.new("TextLabel")
        addTitle.BackgroundTransparency = 1
        addTitle.Size = UDim2.new(1, -18, 0, 16)
        addTitle.Position = UDim2.new(0, 9, 0, 5)
        addTitle.Text = "ÍTEMS DETECTADOS"
        addTitle.TextColor3 = Color3.fromRGB(234, 246, 255)
        addTitle.Font = Enum.Font.GothamBold
        addTitle.TextSize = 9
        addTitle.TextXAlignment = Enum.TextXAlignment.Left
        addTitle.Parent = addCard

        local availableList = Instance.new("ScrollingFrame")
        availableList.Name = "AvailableItems"
        availableList.Size = UDim2.new(1, -18, 0, 24)
        availableList.Position = UDim2.new(0, 9, 0, 26)
        availableList.BackgroundTransparency = 1
        availableList.BorderSizePixel = 0
        availableList.Active = true
        availableList.ScrollingEnabled = true
        availableList.ScrollBarThickness = 3
        availableList.ScrollBarImageColor3 = Color3.fromRGB(35, 170, 255)
        availableList.ScrollingDirection = Enum.ScrollingDirection.Y
        availableList.HorizontalScrollBarInset = Enum.ScrollBarInset.None
        availableList.VerticalScrollBarInset = Enum.ScrollBarInset.None
        availableList.AutomaticCanvasSize = Enum.AutomaticSize.Y
        availableList.CanvasSize = UDim2.new()
        availableList.Parent = addCard

        local availableLayout = Instance.new("UIListLayout")
        availableLayout.Padding = UDim.new(0, 3)
        availableLayout.SortOrder = Enum.SortOrder.LayoutOrder
        availableLayout.Parent = availableList

        local function getDefenderItemTexture(itemName)
            local tool = nil
            pcall(function() tool = getDefenderItem(itemName) end)
            if tool and tool:IsA("Tool") then
                local texture = ""
                pcall(function() texture = tool.TextureId end)
                if type(texture) == "string" and texture ~= "" then return texture end
            end
            return ""
        end

        local function addItemIcon(parentFrame, itemName, size)
            local holder = Instance.new("Frame")
            holder.Size = UDim2.fromOffset(size, size)
            holder.Position = UDim2.new(0, 4, 0.5, -size / 2)
            holder.BackgroundColor3 = Color3.fromRGB(4, 22, 40)
            holder.BorderSizePixel = 0
            holder.Parent = parentFrame
            local holderCorner = Instance.new("UICorner")
            holderCorner.CornerRadius = UDim.new(0, 6)
            holderCorner.Parent = holder
            local iconStroke = Instance.new("UIStroke")
            iconStroke.Thickness = 1
            iconStroke.Transparency = 0.25
            iconStroke.Color = Color3.fromRGB(35, 145, 230)
            iconStroke.Parent = holder

            local image = Instance.new("ImageLabel")
            image.Size = UDim2.new(1, -4, 1, -4)
            image.Position = UDim2.fromOffset(2, 2)
            image.BackgroundTransparency = 1
            image.ScaleType = Enum.ScaleType.Fit
            image.Image = getDefenderItemTexture(itemName)
            image.Visible = image.Image ~= ""
            image.Parent = holder

            local fallback = Instance.new("TextLabel")
            fallback.Size = UDim2.fromScale(1, 1)
            fallback.BackgroundTransparency = 1
            fallback.Text = string.upper(string.sub(itemName, 1, 1))
            fallback.TextColor3 = Color3.fromRGB(90, 195, 255)
            fallback.Font = Enum.Font.GothamBold
            fallback.TextSize = 9
            fallback.TextXAlignment = Enum.TextXAlignment.Center
            fallback.TextYAlignment = Enum.TextYAlignment.Center
            fallback.Visible = image.Image == ""
            fallback.Parent = holder
        end

        local function refreshLists()
            for _, child in ipairs(itemList:GetChildren()) do
                if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then
                    child:Destroy()
                end
            end

            for index, itemName in ipairs(defenderItems) do
                local row = Instance.new("Frame")
                row.Size = UDim2.new(1, 0, 0, 30)
                row.BackgroundColor3 = Color3.fromRGB(7, 31, 56)
                row.BorderSizePixel = 0
                row.Parent = itemList
                local rowCorner = Instance.new("UICorner")
                rowCorner.CornerRadius = UDim.new(0, 7)
                rowCorner.Parent = row
                local rowStroke = Instance.new("UIStroke")
                rowStroke.Thickness = 1
                rowStroke.Transparency = 0.28
                rowStroke.Color = Color3.fromRGB(23, 107, 183)
                rowStroke.Parent = row

                local orderLabel = Instance.new("TextLabel")
                orderLabel.BackgroundTransparency = 1
                orderLabel.Size = UDim2.fromOffset(24, 24)
                orderLabel.Position = UDim2.new(0, 4, 0, 0)
                orderLabel.Text = string.format("%02d", index)
                orderLabel.TextColor3 = Color3.fromRGB(66, 176, 240)
                orderLabel.Font = Enum.Font.GothamBold
                orderLabel.TextSize = 8
                orderLabel.Parent = row

                addItemIcon(row, itemName, 21)

                local nameLabel = Instance.new("TextLabel")
                nameLabel.BackgroundTransparency = 1
                nameLabel.Size = UDim2.new(1, -67, 1, 0)
                nameLabel.Position = UDim2.new(0, 28, 0, 0)
                nameLabel.Text = itemName
                nameLabel.TextColor3 = Color3.fromRGB(232, 244, 255)
                nameLabel.Font = Enum.Font.GothamMedium
                nameLabel.TextSize = 9
                nameLabel.TextXAlignment = Enum.TextXAlignment.Left
                nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
                nameLabel.Parent = row

                local remove = Instance.new("TextButton")
                remove.Size = UDim2.fromOffset(30, 26)
                remove.Position = UDim2.new(1, -34, 0.5, -13)
                remove.BackgroundColor3 = Color3.fromRGB(30, 42, 60)
                remove.BorderSizePixel = 0
                remove.AutoButtonColor = false
                remove.Text = "×"
                remove.TextColor3 = Color3.fromRGB(180, 225, 250)
                remove.Font = Enum.Font.GothamBold
                remove.TextSize = 14
                remove.Parent = row
                local removeCorner = Instance.new("UICorner")
                removeCorner.CornerRadius = UDim.new(0, 6)
                removeCorner.Parent = remove

                remove.Activated:Connect(function()
                    if removeDefenderConfiguredItem(index) then
                        refreshLists()
                    end
                end)
            end

            if #defenderItems == 0 then
                local empty = Instance.new("TextLabel")
                empty.Size = UDim2.new(1, 0, 0, 24)
                empty.BackgroundTransparency = 1
                empty.Text = "No hay items configurados."
                empty.TextColor3 = Color3.fromRGB(115, 170, 215)
                empty.Font = Enum.Font.Gotham
                empty.TextSize = 8
                empty.Parent = itemList
            end

            local detected = getDetectedDefenderItems()
            detectedCount.Text = "Detectados: " .. tostring(#detected) .. "   •   Configurados: " .. tostring(#defenderItems)

            for _, child in ipairs(availableList:GetChildren()) do
                if not child:IsA("UIListLayout") then
                    child:Destroy()
                end
            end

            local missing = {}
            for _, name in ipairs(detected) do
                if not hasDefenderItemConfigured(name) then
                    table.insert(missing, name)
                end
            end

            if #missing == 0 then
                local empty = Instance.new("TextLabel")
                empty.Size = UDim2.new(1, 0, 0, 24)
                empty.BackgroundTransparency = 1
                empty.Text = "No hay nuevos Tools para agregar."
                empty.TextColor3 = Color3.fromRGB(110, 165, 210)
                empty.Font = Enum.Font.Gotham
                empty.TextSize = 8
                empty.Parent = availableList
            else
                for _, itemName in ipairs(missing) do
                    local add = Instance.new("TextButton")
                    add.Size = UDim2.new(1, 0, 0, 30)
                    add.BackgroundColor3 = Color3.fromRGB(7, 36, 62)
                    add.BorderSizePixel = 0
                    add.AutoButtonColor = false
                    add.Text = ""
                    add.Parent = availableList
                    local addCorner = Instance.new("UICorner")
                    addCorner.CornerRadius = UDim.new(0, 7)
                    addCorner.Parent = add

                    local addStroke = Instance.new("UIStroke")
                    addStroke.Thickness = 1
                    addStroke.Transparency = 0.28
                    addStroke.Color = Color3.fromRGB(24, 111, 190)
                    addStroke.Parent = add

                    addItemIcon(add, itemName, 22)
                    local addName = Instance.new("TextLabel")
                    addName.BackgroundTransparency = 1
                    addName.Size = UDim2.new(1, -66, 1, 0)
                    addName.Position = UDim2.new(0, 28, 0, 0)
                    addName.Text = itemName
                    addName.TextColor3 = Color3.fromRGB(225, 243, 255)
                    addName.Font = Enum.Font.GothamMedium
                    addName.TextSize = 9
                    addName.TextXAlignment = Enum.TextXAlignment.Left
                    addName.TextTruncate = Enum.TextTruncate.AtEnd
                    addName.Parent = add

                    local glyph = Instance.new("TextLabel")
                    glyph.BackgroundTransparency = 1
                    glyph.Size = UDim2.fromOffset(24, 25)
                    glyph.Position = UDim2.new(1, -29, 0, 0)
                    glyph.Text = "+"
                    glyph.TextColor3 = Color3.fromRGB(85, 195, 255)
                    glyph.Font = Enum.Font.GothamBold
                    glyph.TextSize = 15
                    glyph.Parent = add

                    add.Activated:Connect(function()
                        if addDefenderConfiguredItem(itemName) then refreshLists() end
                    end)
                end
            end

            local count = #missing
            addCard.Size = UDim2.new(1, 0, 0, math.max(48, 50 + count * 28))
            availableList.Size = UDim2.new(1, -18, 0, math.max(24, 24 + count * 28))
        end

        local addOpen = false
        addButton.Activated:Connect(function()
            addOpen = not addOpen
            addCard.Visible = addOpen
            addButton.Text = addOpen and "−  CERRAR LISTA" or "+  AGREGAR ITEM"
            refreshLists()
        end)

        -- ==================================================
        -- ESTILO
        -- ==================================================
        local styleCard = makeCard(88)
        makeCardTitle(styleCard, "ESTILO", "Color configurable o Minimalista negro")

        local professional = Instance.new("TextButton")
        professional.Size = UDim2.new(0.5, -12, 0, 38)
        professional.Position = UDim2.new(0, 9, 0, 45)
        professional.BackgroundColor3 = Color3.fromRGB(11, 92, 154)
        professional.BorderSizePixel = 0
        professional.AutoButtonColor = false
        professional.Text = "PROFESIONAL"
        professional.TextColor3 = Color3.fromRGB(245, 252, 255)
        professional.Font = Enum.Font.GothamBold
        professional.TextSize = 10
        professional.Parent = styleCard
        local professionalCorner = Instance.new("UICorner")
        professionalCorner.CornerRadius = UDim.new(0, 8)
        professionalCorner.Parent = professional

        local minimal = Instance.new("TextButton")
        minimal.Size = UDim2.new(0.5, -12, 0, 38)
        minimal.Position = UDim2.new(0.5, 3, 0, 45)
        minimal.BackgroundColor3 = Color3.fromRGB(10, 10, 12)
        minimal.BorderSizePixel = 0
        minimal.AutoButtonColor = false
        minimal.Text = "MINIMALISTA"
        minimal.TextColor3 = Color3.fromRGB(255, 255, 255)
        minimal.Font = Enum.Font.GothamBold
        minimal.TextSize = 10
        minimal.Parent = styleCard
        local minimalCorner = Instance.new("UICorner")
        minimalCorner.CornerRadius = UDim.new(0, 8)
        minimalCorner.Parent = minimal

        local function updateStyleButtons()
            professional.BackgroundColor3 = defenderStyle == "Professional" and Color3.fromRGB(12, 101, 170) or Color3.fromRGB(8, 38, 62)
            minimal.BackgroundColor3 = defenderStyle == "Minimal" and Color3.fromRGB(34, 34, 38) or Color3.fromRGB(10, 10, 12)
            professional.TextColor3 = defenderStyle == "Professional" and Color3.fromRGB(245,252,255) or Color3.fromRGB(175,205,230)
            minimal.TextColor3 = Color3.fromRGB(255,255,255)
        end

        professional.Activated:Connect(function()
            defenderStyle = "Professional"
            if defenderTextSize < 12 then
                defenderTextSize = 12
            end
            persistDefenderSettings()
            applyDefenderVisualStyle()
            updateStyleButtons()
        end)
        minimal.Activated:Connect(function()
            defenderStyle = "Minimal"
            defenderVisualActive = false
            persistDefenderSettings()
            applyDefenderVisualStyle()
            updateStyleButtons()
        end)

        -- ==================================================
        -- FORMA
        -- ==================================================
        local shapeCard = makeCard(142)
        makeCardTitle(shapeCard, "FORMA", "Seis estilos con esquinas ajustadas automáticamente")

        local function shapeButton(textValue, xScale, yOffset)
            local button = Instance.new("TextButton")
            button.Size = UDim2.new(0.333, -8, 0, 34)
            button.Position = UDim2.new(xScale, xScale == 0 and 9 or 4, 0, yOffset)
            button.BackgroundColor3 = Color3.fromRGB(8, 37, 62)
            button.BorderSizePixel = 0
            button.AutoButtonColor = false
            button.Text = textValue
            button.TextColor3 = Color3.fromRGB(180, 210, 235)
            button.Font = Enum.Font.GothamBold
            button.TextSize = 8
            button.Parent = shapeCard
            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(0, 8)
            c.Parent = button
            local stroke = Instance.new("UIStroke", button)
            stroke.Thickness = 0.8
            stroke.Transparency = 0.55
            stroke.Color = Color3.fromRGB(35, 130, 195)
            return button
        end

        local roundedButton = shapeButton("REDONDEADA", 0, 47)
        local softButton = shapeButton("SOFT", 0.333, 47)
        local squareButton = shapeButton("CUADRADA", 0.666, 47)
        local circleButton = shapeButton("CIRCULAR", 0, 86)
        local pillButton = shapeButton("PÍLDORA", 0.333, 86)
        local ovalButton = shapeButton("OVALADA", 0.666, 86)

        local updateShapeButtons
        local function selectDefenderShape(shape)
            defenderShape = shape
            persistDefenderSettings()
            applyDefenderVisualStyle()
            updateShapeButtons()
        end

        updateShapeButtons = function()
            local function paint(button, active)
                button.BackgroundColor3 = active and Color3.fromRGB(10, 100, 168) or Color3.fromRGB(8, 37, 62)
                button.TextColor3 = active and Color3.fromRGB(245,252,255) or Color3.fromRGB(180,210,235)
                local stroke = button:FindFirstChildOfClass("UIStroke")
                if stroke then
                    stroke.Transparency = active and 0.06 or 0.55
                    stroke.Thickness = active and 1.35 or 0.8
                end
            end
            paint(roundedButton, defenderShape == "Rounded")
            paint(softButton, defenderShape == "Soft")
            paint(squareButton, defenderShape == "Square")
            paint(circleButton, defenderShape == "Circle")
            paint(pillButton, defenderShape == "Pill")
            paint(ovalButton, defenderShape == "Oval")
        end

        roundedButton.Activated:Connect(function() selectDefenderShape("Rounded") end)
        softButton.Activated:Connect(function() selectDefenderShape("Soft") end)
        squareButton.Activated:Connect(function() selectDefenderShape("Square") end)
        circleButton.Activated:Connect(function() selectDefenderShape("Circle") end)
        pillButton.Activated:Connect(function() selectDefenderShape("Pill") end)
        ovalButton.Activated:Connect(function() selectDefenderShape("Oval") end)

        -- ==================================================
        -- ESCALA
        -- ==================================================
        local sizeCard = makeCard(132)
        makeCardTitle(sizeCard, "ESCALA LIBRE", "100% por defecto; admite cualquier valor positivo")

        local sizeValue = Instance.new("TextLabel")
        sizeValue.BackgroundTransparency = 1
        sizeValue.Size = UDim2.fromOffset(105, 22)
        sizeValue.Position = UDim2.new(0, 10, 0, 43)
        sizeValue.TextColor3 = Color3.fromRGB(95, 212, 255)
        sizeValue.Font = Enum.Font.GothamBlack
        sizeValue.TextSize = 10
        sizeValue.TextXAlignment = Enum.TextXAlignment.Left
        sizeValue.Parent = sizeCard

        local sizeBox = Instance.new("TextBox")
        sizeBox.Name = "FreeScaleInput"
        sizeBox.Size = UDim2.new(0, 132, 0, 38)
        sizeBox.Position = UDim2.new(0.5, -66, 0, 40)
        sizeBox.BackgroundColor3 = Color3.fromRGB(3, 17, 33)
        sizeBox.BorderSizePixel = 0
        sizeBox.ClearTextOnFocus = false
        sizeBox.PlaceholderText = "100%"
        sizeBox.TextColor3 = Color3.fromRGB(242, 252, 255)
        sizeBox.PlaceholderColor3 = Color3.fromRGB(105, 150, 180)
        sizeBox.Font = Enum.Font.GothamBold
        sizeBox.TextSize = 12
        sizeBox.TextXAlignment = Enum.TextXAlignment.Center
        sizeBox.Parent = sizeCard
        local sizeBoxCorner = Instance.new("UICorner")
        sizeBoxCorner.CornerRadius = UDim.new(0, 8)
        sizeBoxCorner.Parent = sizeBox
        local sizeBoxStroke = Instance.new("UIStroke")
        sizeBoxStroke.Thickness = 1
        sizeBoxStroke.Transparency = 0.20
        sizeBoxStroke.Color = Color3.fromRGB(35, 145, 220)
        sizeBoxStroke.Parent = sizeBox

        local minus = Instance.new("TextButton")
        minus.Size = UDim2.fromOffset(36, 36)
        minus.Position = UDim2.new(0, 8, 0, 41)
        minus.BackgroundColor3 = Color3.fromRGB(10, 57, 94)
        minus.BorderSizePixel = 0
        minus.AutoButtonColor = false
        minus.Text = "−"
        minus.TextColor3 = Color3.fromRGB(224, 244, 255)
        minus.Font = Enum.Font.GothamBold
        minus.TextSize = 16
        minus.Parent = sizeCard
        local minusCorner = Instance.new("UICorner")
        minusCorner.CornerRadius = UDim.new(0, 8)
        minusCorner.Parent = minus

        local plus = Instance.new("TextButton")
        plus.Size = UDim2.fromOffset(36, 36)
        plus.Position = UDim2.new(1, -44, 0, 41)
        plus.BackgroundColor3 = Color3.fromRGB(10, 57, 94)
        plus.BorderSizePixel = 0
        plus.AutoButtonColor = false
        plus.Text = "+"
        plus.TextColor3 = Color3.fromRGB(224, 244, 255)
        plus.Font = Enum.Font.GothamBold
        plus.TextSize = 16
        plus.Parent = sizeCard
        local plusCorner = Instance.new("UICorner")
        plusCorner.CornerRadius = UDim.new(0, 8)
        plusCorner.Parent = plus

        local preset100 = Instance.new("TextButton")
        preset100.Size = UDim2.fromOffset(82, 30)
        preset100.Position = UDim2.new(0, 8, 1, -34)
        preset100.BackgroundColor3 = Color3.fromRGB(8, 69, 118)
        preset100.BorderSizePixel = 0
        preset100.AutoButtonColor = false
        preset100.Text = "100%"
        preset100.TextColor3 = Color3.fromRGB(230,247,255)
        preset100.Font = Enum.Font.GothamBold
        preset100.TextSize = 10
        preset100.Parent = sizeCard
        local preset100Corner = Instance.new("UICorner")
        preset100Corner.CornerRadius = UDim.new(0, 7)
        preset100Corner.Parent = preset100

        local preset200 = Instance.new("TextButton")
        preset200.Size = UDim2.fromOffset(82, 30)
        preset200.Position = UDim2.new(0, 92, 1, -34)
        preset200.BackgroundColor3 = Color3.fromRGB(8, 69, 118)
        preset200.BorderSizePixel = 0
        preset200.AutoButtonColor = false
        preset200.Text = "200%"
        preset200.TextColor3 = Color3.fromRGB(230,247,255)
        preset200.Font = Enum.Font.GothamBold
        preset200.TextSize = 10
        preset200.Parent = sizeCard
        local preset200Corner = Instance.new("UICorner")
        preset200Corner.CornerRadius = UDim.new(0, 7)
        preset200Corner.Parent = preset200

        local function refreshScaleLabels()
            local textValue = string.format("%.2f%%", defenderScale * 100)
            if defenderScale >= 10 then
                textValue = string.format("%.0f%%", defenderScale * 100)
            end
            sizeValue.Text = "ACTUAL  " .. textValue
            sizeBox.Text = textValue
        end

        local function applyScale(value)
            if not isValidDefenderScale(value) then return false end
            defenderScale = value
            persistDefenderSettings()
            applyDefenderVisualStyle()
            refreshScaleLabels()
            return true
        end

        local function parseScaleText(raw)
            if type(raw) ~= "string" then return nil end
            local cleaned = raw:gsub("%s+", ""):gsub("%%", ""):gsub(",", ".")
            local numberValue = tonumber(cleaned)
            if not numberValue then return nil end
            return numberValue / 100
        end

        sizeBox.FocusLost:Connect(function()
            local parsed = parseScaleText(sizeBox.Text)
            if not parsed or not isValidDefenderScale(parsed) then
                refreshScaleLabels()
                return
            end
            applyScale(parsed)
        end)

        minus.Activated:Connect(function() applyScale(defenderScale * 0.90) end)
        plus.Activated:Connect(function() applyScale(defenderScale * 1.10) end)
        preset100.Activated:Connect(function() applyScale(1) end)
        preset200.Activated:Connect(function() applyScale(2) end)

        -- ==================================================
        -- BORDE
        -- ==================================================
        local borderCard = makeCard(110)
        makeCardTitle(borderCard, "BORDE", "El contorno se escala junto al botón y conserva la forma")

        local borderToggle = Instance.new("TextButton")
        borderToggle.Size = UDim2.fromOffset(104, 36)
        borderToggle.Position = UDim2.new(0, 8, 0, 44)
        borderToggle.BackgroundColor3 = defenderBorderEnabled and Color3.fromRGB(10, 96, 160) or Color3.fromRGB(8, 38, 62)
        borderToggle.BorderSizePixel = 0
        borderToggle.AutoButtonColor = false
        borderToggle.Text = defenderBorderEnabled and "BORDE: ON" or "BORDE: OFF"
        borderToggle.TextColor3 = Color3.fromRGB(240,250,255)
        borderToggle.Font = Enum.Font.GothamBold
        borderToggle.TextSize = 9
        borderToggle.Parent = borderCard
        local borderToggleCorner = Instance.new("UICorner")
        borderToggleCorner.CornerRadius = UDim.new(0, 8)
        borderToggleCorner.Parent = borderToggle

        local borderValue = Instance.new("TextLabel")
        borderValue.BackgroundTransparency = 1
        borderValue.Size = UDim2.fromOffset(104, 20)
        borderValue.Position = UDim2.new(0.5, -10, 0, 46)
        borderValue.TextColor3 = Color3.fromRGB(91, 201, 255)
        borderValue.Font = Enum.Font.GothamBold
        borderValue.TextSize = 8
        borderValue.Parent = borderCard

        local borderMinus = Instance.new("TextButton")
        borderMinus.Size = UDim2.fromOffset(36, 36)
        borderMinus.Position = UDim2.new(1, -100, 0, 43)
        borderMinus.BackgroundColor3 = Color3.fromRGB(10, 57, 94)
        borderMinus.BorderSizePixel = 0
        borderMinus.AutoButtonColor = false
        borderMinus.Text = "−"
        borderMinus.TextColor3 = Color3.fromRGB(224,244,255)
        borderMinus.Font = Enum.Font.GothamBold
        borderMinus.TextSize = 16
        borderMinus.Parent = borderCard
        local borderMinusCorner = Instance.new("UICorner")
        borderMinusCorner.CornerRadius = UDim.new(0, 7)
        borderMinusCorner.Parent = borderMinus

        local borderPlus = Instance.new("TextButton")
        borderPlus.Size = UDim2.fromOffset(36, 36)
        borderPlus.Position = UDim2.new(1, -40, 0, 43)
        borderPlus.BackgroundColor3 = Color3.fromRGB(10, 57, 94)
        borderPlus.BorderSizePixel = 0
        borderPlus.AutoButtonColor = false
        borderPlus.Text = "+"
        borderPlus.TextColor3 = Color3.fromRGB(224,244,255)
        borderPlus.Font = Enum.Font.GothamBold
        borderPlus.TextSize = 16
        borderPlus.Parent = borderCard
        local borderPlusCorner = Instance.new("UICorner")
        borderPlusCorner.CornerRadius = UDim.new(0, 7)
        borderPlusCorner.Parent = borderPlus

        local function refreshBorderUI()
            borderToggle.Text = defenderBorderEnabled and "BORDE: ON" or "BORDE: OFF"
            borderToggle.BackgroundColor3 = defenderBorderEnabled and Color3.fromRGB(10, 96, 160) or Color3.fromRGB(8, 38, 62)
            borderValue.Text = string.format("GROSOR %.1f", defenderBorderThickness)
        end

        borderToggle.Activated:Connect(function()
            defenderBorderEnabled = not defenderBorderEnabled
            persistDefenderSettings()
            applyDefenderVisualStyle()
            refreshBorderUI()
        end)
        borderMinus.Activated:Connect(function()
            defenderBorderThickness = math.max(0, defenderBorderThickness - 0.5)
            persistDefenderSettings()
            applyDefenderVisualStyle()
            refreshBorderUI()
        end)
        borderPlus.Activated:Connect(function()
            defenderBorderThickness = defenderBorderThickness + 0.5
            persistDefenderSettings()
            applyDefenderVisualStyle()
            refreshBorderUI()
        end)

        -- ==================================================
        -- APARIENCIA
        -- ==================================================
        local appearanceCard = makeCard(206)
        makeCardTitle(appearanceCard, "APARIENCIA", "Cambia los colores y el texto del Defender")

        local colorLabel = Instance.new("TextLabel")
        colorLabel.BackgroundTransparency = 1
        colorLabel.Size = UDim2.fromOffset(62, 22)
        colorLabel.Position = UDim2.new(0, 10, 0, 42)
        colorLabel.Text = "COLOR"
        colorLabel.TextColor3 = Color3.fromRGB(175, 220, 248)
        colorLabel.Font = Enum.Font.GothamBold
        colorLabel.TextSize = 8
        colorLabel.TextXAlignment = Enum.TextXAlignment.Left
        colorLabel.Parent = appearanceCard

        local colorBox = Instance.new("TextBox")
        colorBox.Size = UDim2.fromOffset(116, 32)
        colorBox.Position = UDim2.new(0, 62, 0, 38)
        colorBox.BackgroundColor3 = Color3.fromRGB(3, 17, 33)
        colorBox.BorderSizePixel = 0
        colorBox.ClearTextOnFocus = false
        colorBox.PlaceholderText = "#00AAFF"
        colorBox.TextColor3 = Color3.fromRGB(243, 250, 255)
        colorBox.Font = Enum.Font.GothamBold
        colorBox.TextSize = 10
        colorBox.TextXAlignment = Enum.TextXAlignment.Center
        colorBox.Parent = appearanceCard
        local colorBoxCorner = Instance.new("UICorner")
        colorBoxCorner.CornerRadius = UDim.new(0, 8)
        colorBoxCorner.Parent = colorBox
        local colorBoxStroke = Instance.new("UIStroke")
        colorBoxStroke.Thickness = 1
        colorBoxStroke.Transparency = 0.18
        colorBoxStroke.Color = Color3.fromRGB(30, 145, 225)
        colorBoxStroke.Parent = colorBox

        local swatches = {
            {"AZUL", Color3.fromRGB(0, 170, 255)},
            {"CYAN", Color3.fromRGB(0, 235, 255)},
            {"VIOLETA", Color3.fromRGB(120, 90, 255)},
            {"MAGENTA", Color3.fromRGB(235, 80, 235)},
            {"VERDE", Color3.fromRGB(60, 230, 165)},
            {"ROJO", Color3.fromRGB(255, 76, 105)}
        }

        local function colorToHex(c)
            return string.format("#%02X%02X%02X", math.floor(c.R*255+0.5), math.floor(c.G*255+0.5), math.floor(c.B*255+0.5))
        end

        local function hexToColor3(raw)
            if type(raw) ~= "string" then return nil end
            local hex = raw:gsub("#", ""):gsub("%s+", "")
            if #hex ~= 6 or not hex:match("^[%da-fA-F]+$") then return nil end
            local r = tonumber(hex:sub(1,2), 16)
            local g = tonumber(hex:sub(3,4), 16)
            local b = tonumber(hex:sub(5,6), 16)
            if not r or not g or not b then return nil end
            return Color3.fromRGB(r, g, b)
        end

        local colorRow = Instance.new("Frame")
        colorRow.BackgroundTransparency = 1
        colorRow.Size = UDim2.new(1, -18, 0, 28)
        colorRow.Position = UDim2.new(0, 9, 0, 76)
        colorRow.Parent = appearanceCard

        for index, entry in ipairs(swatches) do
            local sw = Instance.new("TextButton")
            sw.Size = UDim2.fromOffset(44, 28)
            sw.Position = UDim2.new(0, (index-1)*49, 0, 0)
            sw.BackgroundColor3 = entry[2]
            sw.BorderSizePixel = 0
            sw.AutoButtonColor = false
            sw.Text = ""
            sw.Parent = colorRow
            local swCorner = Instance.new("UICorner")
            swCorner.CornerRadius = UDim.new(0, 8)
            swCorner.Parent = sw
            local swStroke = Instance.new("UIStroke")
            swStroke.Thickness = 1.2
            swStroke.Transparency = 0.12
            swStroke.Color = Color3.fromRGB(245, 252, 255)
            swStroke.Parent = sw
            sw.Activated:Connect(function()
                defenderColor = entry[2]
                colorBox.Text = colorToHex(defenderColor)
                persistDefenderSettings()
                applyDefenderVisualStyle()
            end)
        end

        local colorHint = Instance.new("TextLabel")
        colorHint.BackgroundTransparency = 1
        colorHint.Size = UDim2.new(1, -18, 0, 14)
        colorHint.Position = UDim2.new(0, 9, 0, 103)
        colorHint.Text = "El color se usa en el botón; Minimalista mantiene negro/blanco."
        colorHint.TextColor3 = Color3.fromRGB(110, 170, 215)
        colorHint.Font = Enum.Font.Gotham
        colorHint.TextSize = 8
        colorHint.TextXAlignment = Enum.TextXAlignment.Left
        colorHint.Parent = appearanceCard

        local letterColorLabel = Instance.new("TextLabel")
        letterColorLabel.BackgroundTransparency = 1
        letterColorLabel.Size = UDim2.fromOffset(62, 22)
        letterColorLabel.Position = UDim2.new(0, 10, 0, 120)
        letterColorLabel.Text = "COLOR TEXTO"
        letterColorLabel.TextColor3 = Color3.fromRGB(175, 220, 248)
        letterColorLabel.Font = Enum.Font.GothamBold
        letterColorLabel.TextSize = 8
        letterColorLabel.TextXAlignment = Enum.TextXAlignment.Left
        letterColorLabel.Parent = appearanceCard

        local letterColorBox = Instance.new("TextBox")
        letterColorBox.Size = UDim2.fromOffset(116, 30)
        letterColorBox.Position = UDim2.new(0, 62, 0, 116)
        letterColorBox.BackgroundColor3 = Color3.fromRGB(3, 17, 33)
        letterColorBox.BorderSizePixel = 0
        letterColorBox.ClearTextOnFocus = false
        letterColorBox.PlaceholderText = "#FFFFFF"
        letterColorBox.TextColor3 = Color3.fromRGB(245, 252, 255)
        letterColorBox.Font = Enum.Font.GothamBold
        letterColorBox.TextSize = 9
        letterColorBox.TextXAlignment = Enum.TextXAlignment.Center
        letterColorBox.Parent = appearanceCard
        local letterColorCorner = Instance.new("UICorner")
        letterColorCorner.CornerRadius = UDim.new(0, 8)
        letterColorCorner.Parent = letterColorBox
        local letterColorStroke = Instance.new("UIStroke")
        letterColorStroke.Thickness = 1
        letterColorStroke.Transparency = 0.18
        letterColorStroke.Color = Color3.fromRGB(30, 145, 225)
        letterColorStroke.Parent = letterColorBox

        local letterSwatches = {
            {"BLANCO", Color3.fromRGB(255, 255, 255)},
            {"CYAN", Color3.fromRGB(0, 235, 255)},
            {"AZUL", Color3.fromRGB(70, 145, 255)},
            {"VIOLETA", Color3.fromRGB(150, 105, 255)},
            {"MAGENTA", Color3.fromRGB(245, 95, 235)},
            {"VERDE", Color3.fromRGB(80, 235, 175)},
            {"AMARILLO", Color3.fromRGB(255, 220, 90)},
            {"ROJO", Color3.fromRGB(255, 90, 110)}
        }

        local letterColorRow = Instance.new("Frame")
        letterColorRow.BackgroundTransparency = 1
        letterColorRow.Size = UDim2.fromOffset(286, 28)
        letterColorRow.Position = UDim2.new(0, 9, 0, 154)
        letterColorRow.Parent = appearanceCard

        for index, entry in ipairs(letterSwatches) do
            local sw = Instance.new("TextButton")
            sw.Size = UDim2.fromOffset(32, 28)
            sw.Position = UDim2.new(0, (index - 1) * 35, 0, 0)
            sw.BackgroundColor3 = entry[2]
            sw.BorderSizePixel = 0
            sw.AutoButtonColor = false
            sw.Text = ""
            sw.Parent = letterColorRow
            local swCorner = Instance.new("UICorner")
            swCorner.CornerRadius = UDim.new(0, 8)
            swCorner.Parent = sw
            local swStroke = Instance.new("UIStroke")
            swStroke.Thickness = 1.2
            swStroke.Transparency = 0.12
            swStroke.Color = Color3.fromRGB(245, 252, 255)
            swStroke.Parent = sw
            sw.Activated:Connect(function()
                defenderTextColor = entry[2]
                letterColorBox.Text = colorToHex(defenderTextColor)
                persistDefenderSettings()
                applyDefenderVisualStyle()
            end)
        end

        local textSizeLabel = Instance.new("TextLabel")
        textSizeLabel.BackgroundTransparency = 1
        textSizeLabel.Size = UDim2.fromOffset(62, 22)
        textSizeLabel.Position = UDim2.new(0, 184, 0, 122)
        textSizeLabel.Text = "TAMAÑO"
        textSizeLabel.TextColor3 = Color3.fromRGB(175, 220, 248)
        textSizeLabel.Font = Enum.Font.GothamBold
        textSizeLabel.TextSize = 8
        textSizeLabel.TextXAlignment = Enum.TextXAlignment.Left
        textSizeLabel.Parent = appearanceCard

        local textSizeBox = Instance.new("TextBox")
        textSizeBox.Size = UDim2.fromOffset(52, 30)
        textSizeBox.Position = UDim2.new(1, -62, 0, 118)
        textSizeBox.BackgroundColor3 = Color3.fromRGB(3, 17, 33)
        textSizeBox.BorderSizePixel = 0
        textSizeBox.ClearTextOnFocus = false
        textSizeBox.PlaceholderText = "11"
        textSizeBox.TextColor3 = Color3.fromRGB(245, 252, 255)
        textSizeBox.Font = Enum.Font.GothamBold
        textSizeBox.TextSize = 10
        textSizeBox.TextXAlignment = Enum.TextXAlignment.Center
        textSizeBox.Parent = appearanceCard
        local textSizeCorner = Instance.new("UICorner")
        textSizeCorner.CornerRadius = UDim.new(0, 8)
        textSizeCorner.Parent = textSizeBox
        local textSizeStroke = Instance.new("UIStroke")
        textSizeStroke.Thickness = 1
        textSizeStroke.Transparency = 0.18
        textSizeStroke.Color = Color3.fromRGB(30, 145, 225)
        textSizeStroke.Parent = textSizeBox

        local textLabel = Instance.new("TextLabel")
        textLabel.BackgroundTransparency = 1
        textLabel.Size = UDim2.fromOffset(62, 22)
        textLabel.Position = UDim2.new(0, 10, 0, 188)
        textLabel.Text = "LETRAS"
        textLabel.TextColor3 = Color3.fromRGB(175, 220, 248)
        textLabel.Font = Enum.Font.GothamBold
        textLabel.TextSize = 8
        textLabel.TextXAlignment = Enum.TextXAlignment.Left
        textLabel.Parent = appearanceCard

        local textBox = Instance.new("TextBox")
        textBox.Size = UDim2.new(1, -81, 0, 28)
        textBox.Position = UDim2.new(0, 62, 0, 184)
        textBox.BackgroundColor3 = Color3.fromRGB(3, 17, 33)
        textBox.BorderSizePixel = 0
        textBox.ClearTextOnFocus = false
        textBox.PlaceholderText = "DEFENDER"
        textBox.TextColor3 = Color3.fromRGB(245, 252, 255)
        textBox.Font = Enum.Font.GothamBold
        textBox.TextSize = 9
        textBox.TextXAlignment = Enum.TextXAlignment.Left
        textBox.Parent = appearanceCard
        local textBoxCorner = Instance.new("UICorner")
        textBoxCorner.CornerRadius = UDim.new(0, 8)
        textBoxCorner.Parent = textBox

        local function refreshAppearanceUI()
            colorBox.Text = colorToHex(defenderColor)
            letterColorBox.Text = colorToHex(defenderTextColor)
            textBox.Text = defenderText
            textSizeBox.Text = tostring(math.floor(defenderTextSize + 0.5))
        end

        local function parseTextSize(raw)
            local n = tonumber(tostring(raw or ""):gsub("%s+", ""))
            if not n or n ~= n or n <= 0 or n == math.huge then
                return nil
            end
            return math.clamp(n, 6, 30)
        end

        colorBox.FocusLost:Connect(function()
            local parsed = hexToColor3(colorBox.Text)
            if parsed then
                defenderColor = parsed
                persistDefenderSettings()
                applyDefenderVisualStyle()
                refreshAppearanceUI()
            else
                refreshAppearanceUI()
            end
        end)

        letterColorBox.FocusLost:Connect(function()
            local parsed = hexToColor3(letterColorBox.Text)
            if parsed then
                defenderTextColor = parsed
                persistDefenderSettings()
                applyDefenderVisualStyle()
                refreshAppearanceUI()
            else
                refreshAppearanceUI()
            end
        end)

        textSizeBox.FocusLost:Connect(function()
            local parsed = parseTextSize(textSizeBox.Text)
            if parsed then
                defenderTextSize = parsed
                persistDefenderSettings()
                applyDefenderVisualStyle()
                refreshAppearanceUI()
            else
                refreshAppearanceUI()
            end
        end)

        textBox.FocusLost:Connect(function()
            local cleaned = tostring(textBox.Text or ""):gsub("[%c]", "")
            cleaned = string.sub(cleaned, 1, 18)
            if cleaned == "" then cleaned = "DEFENDER" end
            defenderText = cleaned
            persistDefenderSettings()
            applyDefenderVisualStyle()
            refreshAppearanceUI()
        end)

        local accentToggle = Instance.new("TextButton")
        accentToggle.Size = UDim2.fromOffset(126, 28)
        accentToggle.Position = UDim2.new(0, 62, 0, 216)
        accentToggle.BackgroundColor3 = defenderAccentEnabled and Color3.fromRGB(10, 95, 160) or Color3.fromRGB(8, 36, 60)
        accentToggle.BorderSizePixel = 0
        accentToggle.AutoButtonColor = false
        accentToggle.Text = defenderAccentEnabled and "LINEA: ON" or "LINEA: OFF"
        accentToggle.TextColor3 = Color3.fromRGB(240, 250, 255)
        accentToggle.Font = Enum.Font.GothamBold
        accentToggle.TextSize = 8
        accentToggle.Parent = appearanceCard
        local accentToggleCorner = Instance.new("UICorner")
        accentToggleCorner.CornerRadius = UDim.new(0, 8)
        accentToggleCorner.Parent = accentToggle

        local accentHint = Instance.new("TextLabel")
        accentHint.BackgroundTransparency = 1
        accentHint.Size = UDim2.fromOffset(108, 28)
        accentHint.Position = UDim2.new(0, 192, 0, 216)
        accentHint.Text = "La línea usa el color del botón"
        accentHint.TextColor3 = Color3.fromRGB(110, 170, 215)
        accentHint.Font = Enum.Font.Gotham
        accentHint.TextSize = 7
        accentHint.TextWrapped = true
        accentHint.TextXAlignment = Enum.TextXAlignment.Left
        accentHint.Parent = appearanceCard

        accentToggle.Activated:Connect(function()
            defenderAccentEnabled = not defenderAccentEnabled
            persistDefenderSettings()
            applyDefenderVisualStyle()
            accentToggle.Text = defenderAccentEnabled and "LINEA: ON" or "LINEA: OFF"
            accentToggle.BackgroundColor3 = defenderAccentEnabled and Color3.fromRGB(10, 95, 160) or Color3.fromRGB(8, 36, 60)
        end)

        -- ==================================================
        -- RESTABLECER
        -- ==================================================
        local resetCard = makeCard(56)
        local reset = Instance.new("TextButton")
        reset.Size = UDim2.new(1, -18, 0, 30)
        reset.Position = UDim2.new(0, 9, 0.5, -15)
        reset.BackgroundColor3 = Color3.fromRGB(10, 57, 93)
        reset.BorderSizePixel = 0
        reset.AutoButtonColor = false
        reset.Text = "RESTABLECER APARIENCIA"
        reset.TextColor3 = Color3.fromRGB(235, 249, 255)
        reset.Font = Enum.Font.GothamBold
        reset.TextSize = 8
        reset.Parent = resetCard
        local resetCorner = Instance.new("UICorner")
        resetCorner.CornerRadius = UDim.new(0, 9)
        resetCorner.Parent = reset

        reset.Activated:Connect(function()
            defenderStyle = "Professional"
            defenderShape = "Rounded"
            defenderScale = 1
            defenderBorderEnabled = true
            defenderBorderThickness = 1.6
            defenderAccentEnabled = true
            defenderText = "DEFENDER"
            defenderTextSize = 12
            defenderTextColor = Color3.fromRGB(255, 255, 255)
            defenderColor = Color3.fromRGB(0, 170, 255)
            persistDefenderSettings()
            applyDefenderVisualStyle()
            updateStyleButtons()
            updateShapeButtons()
            refreshScaleLabels()
            refreshBorderUI()
            refreshAppearanceUI()
        end)

        local footer = Instance.new("TextLabel")
        footer.Size = UDim2.new(1, 0, 0, 22)
        footer.BackgroundTransparency = 1
        footer.Text = "DESLIZA HACIA ABAJO  •  CAMBIOS GUARDADOS AUTOMÁTICAMENTE"
        footer.TextColor3 = Color3.fromRGB(88, 148, 195)
        footer.Font = Enum.Font.Gotham
        footer.TextSize = 8
        footer.Parent = body

        -- Tanto X como minimizar eliminan por completo este panel.
        -- Para volver a abrirlo se usa Personalización > Defender.
        minimize.Text = "−"
        minimize.Activated:Connect(closeDefenderCustomizer)
        close.Activated:Connect(closeDefenderCustomizer)

        -- El panel queda centrado en todo momento, también tras cambios de viewport.
        local cameraChangedConnection = nil
        local function keepCentered()
            if window and window.Parent then
                window.AnchorPoint = Vector2.new(0.5, 0.5)
                window.Position = UDim2.fromScale(0.5, 0.5)
                local camera = Workspace.CurrentCamera
                if camera then
                    local viewport = camera.ViewportSize
                    local widthScale = (viewport.X - 20) / 350
                    local heightScale = (viewport.Y - 76) / 520
                    responsiveScale.Scale = math.clamp(math.min(1, widthScale, heightScale), 0.45, 1)
                end
            end
        end
        keepCentered()

        if Workspace.CurrentCamera then
            cameraChangedConnection = Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(keepCentered)
            table.insert(defenderCustomizerConnections, cameraChangedConnection)
        end

        -- RGB del panel (no del botón flotante): gradiente vivo azul/cyan/violeta.
        table.insert(defenderCustomizerConnections, RunService.RenderStepped:Connect(function(dt)
            if not window or not window.Parent then return end
            outerGradient.Rotation = (outerGradient.Rotation + dt * 18) % 360
            outerGradient.Offset = Vector2.new(math.sin(os.clock() * 0.55) * 0.10, math.cos(os.clock() * 0.40) * 0.06)
            headerGradient.Rotation = (headerGradient.Rotation + dt * 9) % 360
        end))

        local function enhanceDefenderTextObject(obj)
            if not obj or not obj.Parent then return end
            if not (obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox")) then
                return
            end

            local currentSize = tonumber(obj.TextSize) or 0
            if currentSize > 0 and currentSize <= 8 then
                obj.TextSize = math.min(12, currentSize + 2)
            elseif currentSize > 8 and currentSize <= 10 then
                obj.TextSize = math.min(13, currentSize + 1)
            elseif currentSize > 10 and currentSize <= 12 then
                obj.TextSize = currentSize + 1
            end

            local color = obj.TextColor3
            local brightness = color.R * 0.299 + color.G * 0.587 + color.B * 0.114
            if brightness < 0.72 then
                obj.TextColor3 = color:Lerp(Color3.fromRGB(202, 237, 255), 0.56)
            end
            obj.TextStrokeColor3 = Color3.fromRGB(0, 13, 34)
            obj.TextStrokeTransparency = 0.48
        end

        for _, descendant in ipairs(screenGui:GetDescendants()) do
            enhanceDefenderTextObject(descendant)
        end

        table.insert(defenderCustomizerConnections, screenGui.DescendantAdded:Connect(function(descendant)
            task.defer(function()
                enhanceDefenderTextObject(descendant)
            end)
        end))

        refreshLists()
        updateStyleButtons()
        updateShapeButtons()
        refreshScaleLabels()
        refreshBorderUI()
        refreshAppearanceUI()
    end

    __TOKITO_ENV.__TokitoOpenDefenderCustomizer = makeDefenderCustomizer

    local __TokitoBaseCleanup = __TOKITO_ENV.__TokitoHubCleanup
    __TOKITO_ENV.__TokitoHubCleanup = function()
        closeDefenderCustomizer()
        defenderBusy = false
        defenderQueued = false
        destroyDefender()
        __TOKITO_ENV.__TokitoOpenDefenderCustomizer = nil
        pcall(function()
            if type(__TokitoBaseCleanup) == "function" then
                __TokitoBaseCleanup()
            end
        end)
    end

    createToggle("Defender", function(state)
        if state then
            createDefender()
        else
            destroyDefender()
        end
    end)
end

-- HOLD JUMP
local holdJumpEnabled = false

RunService.Heartbeat:Connect(function()
	if not holdJumpEnabled then
		return
	end

	local char = player.Character
	if not char then
		return
	end

	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")

	if root and hum and hum.Jump then
		root.Velocity = Vector3.new(
			root.Velocity.X,
			55,
			root.Velocity.Z
		)
	end
end)

createToggle("Hold Jump", function(state)
	holdJumpEnabled = state
end)

-- INFINITE JUMP
local infiniteJumpEnabled = false

UIS.JumpRequest:Connect(function()
	if not infiniteJumpEnabled then
		return
	end

	local char = player.Character or player.CharacterAdded:Wait()
	if not char then
		return
	end

	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return
	end

	local vel = hrp.AssemblyLinearVelocity

	hrp.AssemblyLinearVelocity = Vector3.new(
		vel.X,
		55,
		vel.Z
	)
end)

RunService.Heartbeat:Connect(function()
	if not infiniteJumpEnabled then
		return
	end

	local char = player.Character or player.CharacterAdded:Wait()
	if not char then
		return
	end

	local hrp = char:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return
	end

	local vel = hrp.AssemblyLinearVelocity

	if vel.Y < -35 then
		hrp.AssemblyLinearVelocity = Vector3.new(
			vel.X,
			-35,
			vel.Z
		)
	end
end)

createToggle("Infinite Jump", function(state)
	infiniteJumpEnabled = state
end)
-- ================= USE POTION =================

local potionGui = nil
local potionDragConnection = nil
local potionInputEndedConnection = nil
local potionInputBeganConnection = nil

local function getPotion()
    local player = game.Players.LocalPlayer
    local backpack = player:FindFirstChild("Backpack")
    local char = player.Character

    if char then
        local tool = char:FindFirstChild("Giant Potion")
        if tool then
            return tool
        end
    end

    if backpack then
        return backpack:FindFirstChild("Giant Potion")
    end
end

local function usePotion()
    local player = game.Players.LocalPlayer
    local char = player.Character
    if not char then return end

    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    local potion = getPotion()
    if not potion then return end

    hum:EquipTool(potion)
    task.wait(0.1)

    pcall(function()
        potion:Activate()
    end)
end

local function createPotionButton()
    if potionGui then
        return
    end

    local player = game.Players.LocalPlayer
    local UIS = game:GetService("UserInputService")
    
    -- Posición segura por defecto (Abajo al centro, separada del botón Drop)
    local defaultPos = UDim2.new(0.5, -56, 0.7, 0)
    local btnPos = defaultPos
    
    if Config["PotionPos"] then
        local p = Config["PotionPos"]
        if type(p) == "table" and #p >= 4 then
            btnPos = UDim2.new(p[1], p[2], p[3], p[4])
        end
    end

    potionGui = Instance.new("ScreenGui")
    potionGui.Name = "PotionGUI"
    potionGui.ResetOnSpawn = false
    potionGui.IgnoreGuiInset = true
    potionGui.Parent = player:WaitForChild("PlayerGui")

    local shadow = Instance.new("Frame")
    shadow.Name = "Shadow"
    shadow.Size = UDim2.new(0, 112, 0, 46)
    shadow.Position = btnPos
    shadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    shadow.BackgroundTransparency = 0.45
    shadow.BorderSizePixel = 0
    shadow.Parent = potionGui
    Instance.new("UICorner", shadow).CornerRadius = UDim.new(0, 14)

    local button = Instance.new("TextButton")
    button.Name = "PotionButton"
    button.Size = UDim2.new(1, 0, 1, 0)
    button.Position = UDim2.new(0, 0, 0, 0)
    button.BackgroundColor3 = Color3.fromRGB(18, 72, 160)
    button.Text = "POTION"
    button.Font = Enum.Font.GothamBold
    button.TextScaled = true
    button.TextColor3 = Color3.fromRGB(245, 250, 255)
    button.AutoButtonColor = false
    button.BorderSizePixel = 0
    button.Parent = shadow
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 14)

    local stroke = Instance.new("UIStroke")
    stroke.Thickness = 2
    stroke.Color = Color3.fromRGB(90, 175, 255)
    stroke.Transparency = 0.05
    stroke.Parent = button

    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(35, 110, 220)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 55, 140))
    })
    gradient.Rotation = 90
    gradient.Parent = button

    local padding = Instance.new("UIPadding")
    padding.PaddingLeft = UDim.new(0, 10)
    padding.PaddingRight = UDim.new(0, 10)
    padding.Parent = button

    local dragging = false
    local moved = false
    local dragStart = nil
    local startPos = nil
    local dragInput = nil
    local downInput = nil
    local dragThreshold = 8

    local function update(input)
        local delta = input.Position - dragStart
        if math.abs(delta.X) > dragThreshold or math.abs(delta.Y) > dragThreshold then
            moved = true
        end

        shadow.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end

    button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = input.Position
            startPos = shadow.Position
            downInput = input
        end
    end)

    button.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    potionDragConnection = UIS.InputChanged:Connect(function(input)
        if dragging and dragInput and input == dragInput then
            update(input)
        end
    end)

    potionInputEndedConnection = UIS.InputEnded:Connect(function(input)
        if downInput and input == downInput then
            dragging = false
            dragInput = nil
            downInput = nil

            if not moved then
                task.spawn(usePotion)
            else
                -- Guarda la posición exacta donde lo soltó el jugador
                Config["PotionPos"] = {shadow.Position.X.Scale, shadow.Position.X.Offset, shadow.Position.Y.Scale, shadow.Position.Y.Offset}
                saveConfig()
            end
        end
    end)

    button.MouseEnter:Connect(function()
        stroke.Transparency = 0
    end)

    button.MouseLeave:Connect(function()
        stroke.Transparency = 0.05
    end)
end

local function removePotionButton()
    if potionDragConnection then
        potionDragConnection:Disconnect()
        potionDragConnection = nil
    end

    if potionInputEndedConnection then
        potionInputEndedConnection:Disconnect()
        potionInputEndedConnection = nil
    end

    if potionInputBeganConnection then
        potionInputBeganConnection:Disconnect()
        potionInputBeganConnection = nil
    end

    if potionGui then
        potionGui:Destroy()
        potionGui = nil
    end
end

createToggle("Use Potion", function(state)
    if state then
        createPotionButton()
    else
        -- Resetea la posición al apagar el toggle
        Config["PotionPos"] = nil
        saveConfig()
        removePotionButton()
    end
end)

-- ================= END USE POTION =================


-- ================= FPS BOOST ULTRA =================
do
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local WorkspaceService = game:GetService("Workspace")
local MaterialService = game:GetService("MaterialService")

-- Protecciones para evitar errores si tu hub no tiene estas funciones globales
local _Config = type(Config) == "table" and Config or {}
local _saveConfig = type(saveConfig) == "function" and saveConfig or function() end
local _setToggle = type(setToggle) == "function" and setToggle or function() end

local OriginalTransparency = setmetatable({}, { __mode = "k" })
local _ultraThreads = {}
local _ultraConnections = {}

local function AddUltraThread(f)
	table.insert(_ultraThreads, task.spawn(f))
end

local function AddUltraConnection(c)
	table.insert(_ultraConnections, c)
end

local function SafeDestroyUltra(obj)
	if not obj then
		return
	end

	-- No tocar nada del overhead ni del sistema que usa el ESP
	if obj.Name == "Overhead"
		or obj.Name == "AnimalOverhead"
		or obj.Name == "Generation"
		or obj.Name == "DisplayName"
		or obj.Name == "FastOverheadTemplate" then
		return
	end

	pcall(function()
		obj:Destroy()
	end)
end

local ClothingClasses = {
	"Shirt", "Pants", "ShirtGraphic",
	"Accessory", "Hat", "HairAccessory",
	"FaceAccessory", "NeckAccessory", "ShoulderAccessory",
	"FrontAccessory", "BackAccessory", "WaistAccessory",
}

local function IsClothing(obj)
	for _, c in ipairs(ClothingClasses) do
		if obj:IsA(c) then
			return true
		end
	end
	return false
end

local function IsCharacterPart(obj)
	local parent = obj.Parent
	while parent and parent ~= WorkspaceService do
		if parent:IsA("Model") and Players:GetPlayerFromCharacter(parent) then
			return true
		end
		parent = parent.Parent
	end
	return false
end

local function IsOutOfRange(obj)
	if obj:IsA("BasePart") then
		local x = obj.Position.X
		return x < -560 or x > -240
	end
	return false
end

local BASE_NAMES = {
	["baseplate"] = true,
	["spawnlocation"] = true,
	["spawn location"] = true,
	["spawn"] = true,
}

local function IsBase(obj)
	if not obj:IsA("BasePart") then
		return false
	end

	local nameLower = obj.Name:lower()
	if BASE_NAMES[nameLower] then
		return true
	end

	for n in pairs(BASE_NAMES) do
		if nameLower:find(n, 1, true) then
			return true
		end
	end

	return false
end

local function IsInBase(obj)
	local p = obj.Parent
	while p and p ~= WorkspaceService do
		if IsBase(p) then
			return true
		end
		p = p.Parent
	end
	return false
end

local function IsProtectedFromBoost(obj)
	local p = obj
	while p and p ~= WorkspaceService do
		if p.Name == "Debris" then
			return true
		end
		if p.Name == "FastOverheadTemplate" then
			return true
		end
		if p.Name == "AnimalOverhead" then
			return true
		end
		p = p.Parent
	end
	return false
end

local function MakeTransparentUltra(obj)
	pcall(function()
		if IsBase(obj) and not IsCharacterPart(obj) then
			if OriginalTransparency[obj] == nil then
				OriginalTransparency[obj] = {
					trans = obj.Transparency,
					shadow = obj.CastShadow
				}
			end
			obj.Transparency = 1
			obj.CastShadow = false
		end
	end)
end

local function StripObjectUltra(obj)
	pcall(function()
		if IsProtectedFromBoost(obj) then
			return
		end

		if obj:IsA("Texture") or obj:IsA("Decal") or obj:IsA("SpecialMesh") then
			SafeDestroyUltra(obj)

		elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
			or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
			pcall(function() obj.Enabled = false end)
			SafeDestroyUltra(obj)

		elseif obj:IsA("SurfaceAppearance") then
			SafeDestroyUltra(obj)

		elseif obj:IsA("BasePart") then
			obj.CastShadow = false
			obj.Material = Enum.Material.Plastic
			obj.MaterialVariant = ""
			obj.Reflectance = 0
		end
	end)
end

local function CleanObjectUltra(obj)
	pcall(function()
		if IsProtectedFromBoost(obj) then
			return
		end

		if obj:IsA("SurfaceAppearance") then
			SafeDestroyUltra(obj)

		elseif obj:IsA("Decal") or obj:IsA("Texture") then
			if not (obj.Name == "face" and obj.Parent and obj.Parent.Name == "Head") then
				SafeDestroyUltra(obj)
			end

		elseif obj:IsA("SpecialMesh") then
			obj.TextureId = ""

		elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") then
			SafeDestroyUltra(obj)

		elseif obj:IsA("PointLight") or obj:IsA("SpotLight") or obj:IsA("SurfaceLight") then
			SafeDestroyUltra(obj)

		elseif obj:IsA("Fire") or obj:IsA("Smoke") or obj:IsA("Sparkles") or obj:IsA("Explosion") then
			SafeDestroyUltra(obj)

		elseif obj:IsA("Animation") or obj:IsA("AnimationController") then
			SafeDestroyUltra(obj)

		elseif obj:IsA("BasePart") then
			obj.CastShadow = false
			obj.Material = Enum.Material.Plastic
			obj.MaterialVariant = ""
			obj.Reflectance = 0
		end
	end)
end

local function StopAnimationsUltra(animator)
	pcall(function()
		for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
			local isChar = false
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr.Character and animator:IsDescendantOf(plr.Character) then
					isChar = true
					break
				end
			end
			if not isChar then
				track:Stop()
			end
		end
	end)
end

local function OptimizeCharacterUltra(char)
	if not char then
		return
	end

	task.spawn(function()
		task.wait(0.3)
		for _, obj in ipairs(char:GetDescendants()) do
			if IsClothing(obj) then
				SafeDestroyUltra(obj)
			else
				CleanObjectUltra(obj)
			end
		end
	end)
end

local function ApplyGreySkyUltra()
	pcall(function()
		for _, obj in ipairs(Lighting:GetChildren()) do
			if obj:IsA("Sky") then
				obj:Destroy()
			end
		end

		local sky = Instance.new("Sky")
		sky.SkyboxBk = ""
		sky.SkyboxDn = ""
		sky.SkyboxFt = ""
		sky.SkyboxLf = ""
		sky.SkyboxRt = ""
		sky.SkyboxUp = ""
		sky.CelestialBodiesShown = false
		sky.Parent = Lighting
	end)
end

local function OptimizeLightingUltra()
	pcall(function()
		Lighting.GlobalShadows = false
		Lighting.FogEnd = 9e9
		Lighting.FogStart = 9e9
		Lighting.EnvironmentDiffuseScale = 0
		Lighting.EnvironmentSpecularScale = 0
		Lighting.Brightness = 1.5
		Lighting.Ambient = Color3.fromRGB(60, 60, 60)
	end)

	for _, v in ipairs(Lighting:GetChildren()) do
		if v:IsA("PostEffect") then
			pcall(function()
				v.Enabled = false
			end)
		elseif (v:IsA("Atmosphere") or v:IsA("Clouds")) and currentSkyTheme == "Off" then
			v:Destroy()
		end
	end

	if currentSkyTheme == "Off" then
		ApplyGreySkyUltra()
	end
end

local function ApplyTerrainUltra()
	pcall(function()
		local T = WorkspaceService.Terrain
		T.Decoration = false
		T.WaterWaveSize = 0
		T.WaterWaveSpeed = 0
		T.WaterReflectance = 0
		T.WaterTransparency = 1
	end)
end

local function setFPSBoostUltra(enabled)
	_Config.FPSBoostUltra = enabled
	_saveConfig()
	_setToggle("FPS Boost Ultra", enabled)

	if enabled then
		pcall(function()
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
			settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Level01
			settings().Physics.AllowSleep = true
			settings().Physics.PhysicsEnvironmentalThrottle = 1
		end)

		if type(setfpscap) == "function" then
			pcall(setfpscap, 0)
		end

		OptimizeLightingUltra()
		ApplyTerrainUltra()

		AddUltraThread(function()
			local allDesc = WorkspaceService:GetDescendants()
			local BATCH_SIZE = 200

			for i = 1, #allDesc, BATCH_SIZE do
				if not _Config.FPSBoostUltra then
					break
				end

				local batchEnd = math.min(i + BATCH_SIZE - 1, #allDesc)
				for j = i, batchEnd do
					local obj = allDesc[j]
					if obj and obj.Parent then
						if IsProtectedFromBoost(obj) then
							-- No tocar los animales / overhead / debris
						elseif IsBase(obj) then
							MakeTransparentUltra(obj)
						elseif IsClothing(obj) then
							SafeDestroyUltra(obj)
						elseif IsInBase(obj) then
							-- skip
						elseif IsCharacterPart(obj) then
							-- skip
						elseif IsOutOfRange(obj) then
							SafeDestroyUltra(obj)
						else
							CleanObjectUltra(obj)
							StripObjectUltra(obj)
							if obj:IsA("Animator") then
								StopAnimationsUltra(obj)
							end
						end
					end
				end

				if i + BATCH_SIZE <= #allDesc then
					task.wait()
				end
			end
		end)

		AddUltraConnection(WorkspaceService.DescendantAdded:Connect(function(obj)
			task.defer(function()
				if not _Config.FPSBoostUltra then
					return
				end

				if IsProtectedFromBoost(obj) then
					return
				end

				if IsBase(obj) then
					MakeTransparentUltra(obj)
					return
				end

				if IsClothing(obj) then
					SafeDestroyUltra(obj)
				elseif IsInBase(obj) then
					-- skip
				elseif IsCharacterPart(obj) then
					-- skip
				elseif IsOutOfRange(obj) then
					SafeDestroyUltra(obj)
				else
					CleanObjectUltra(obj)
					StripObjectUltra(obj)
					if obj:IsA("Animator") then
						StopAnimationsUltra(obj)
					end
				end
			end)
		end))

		AddUltraConnection(Lighting.DescendantAdded:Connect(function(obj)
			if obj:GetAttribute(CANDY_SKY_TAG) and currentSkyTheme ~= "Off" then
				return
			end
			if obj:IsA("PostEffect") then
				pcall(function()
					obj.Enabled = false
				end)
			elseif (obj:IsA("Atmosphere") or obj:IsA("Clouds")) and currentSkyTheme == "Off" then
				SafeDestroyUltra(obj)
			end
		end))

		AddUltraConnection(MaterialService.DescendantAdded:Connect(function(obj)
			SafeDestroyUltra(obj)
		end))

		for _, plr in ipairs(Players:GetPlayers()) do
			OptimizeCharacterUltra(plr.Character)
			AddUltraConnection(plr.CharacterAdded:Connect(OptimizeCharacterUltra))
		end

		AddUltraConnection(Players.PlayerAdded:Connect(function(plr)
			AddUltraConnection(plr.CharacterAdded:Connect(OptimizeCharacterUltra))
		end))

		AddUltraThread(function()
			while _Config.FPSBoostUltra do
				task.wait(15)
				pcall(function()
					collectgarbage("collect")
				end)
			end
		end)
	else
		for _, conn in ipairs(_ultraConnections) do
			if typeof(conn) == "RBXScriptConnection" then
				conn:Disconnect()
			end
		end
		_ultraConnections = {}

		for _, thr in ipairs(_ultraThreads) do
			pcall(function()
				task.cancel(thr)
			end)
		end
		_ultraThreads = {}

		pcall(function()
			for part, data in pairs(OriginalTransparency) do
				if part and part.Parent then
					part.Transparency = data.trans
					part.CastShadow = data.shadow
				end
			end
		end)
		OriginalTransparency = {}

		pcall(function()
			settings().Rendering.QualityLevel = Enum.QualityLevel.Automatic
			settings().Rendering.MeshPartDetailLevel = Enum.MeshPartDetailLevel.Automatic
			Lighting.GlobalShadows = true
			Lighting.Brightness = 2
			Lighting.FogEnd = 100000
			WorkspaceService.Terrain.WaterWaveSize = 0.15
			WorkspaceService.Terrain.WaterWaveSpeed = 1
			WorkspaceService.Terrain.WaterReflectance = 0.5
			WorkspaceService.Terrain.WaterTransparency = 0.3
			WorkspaceService.Terrain.Decoration = true
		end)

		if currentSkyTheme ~= "Off" then
			task.defer(function() CandyApplyCustomSky(currentSkyTheme) end)
		end
	end
end

-- TOGGLE (Validación adicional por si usas otro nombre en tu librería UI)
if type(createToggle) == "function" then
	createToggle("FPS Boost Ultra", function(state)
		setFPSBoostUltra(state)
	end)
else
	warn("[HUB] Asegúrate de que la función createToggle existe en este punto del script.")
end

end
-- ================= FPS BOOSTER ULTRA V4 =================
do
	local Players = game:GetService("Players")
	local Lighting = game:GetService("Lighting")
	local WorkspaceService = game:GetService("Workspace")
	local MaterialService = game:GetService("MaterialService")

	-- =====================================================
	-- COMPATIBILIDAD
	-- =====================================================

	local _Config = type(Config) == "table" and Config or {}
	local _saveConfig = type(saveConfig) == "function" and saveConfig or function() end
	local _setToggle = type(setToggle) == "function" and setToggle or function() end

	-- =====================================================
	-- ESTADO
	-- =====================================================

	local boosterEnabled = false

	local OriginalTransparency = setmetatable({}, {
		__mode = "k"
	})

	local _ultraThreads = {}
	local _ultraConnections = {}

	-- =====================================================
	-- AJUSTES
	-- =====================================================

	-- Cantidad procesada durante la carga inicial
	local INITIAL_BATCH_SIZE = 200

	-- Objetos nuevos procesados por pequeña tanda
	local NEW_OBJECT_BATCH_SIZE = 30

	-- Tiempo entre tandas de objetos nuevos.
	-- Esto evita que el booster esté trabajando constantemente.
	local NEW_OBJECT_DELAY = 0.10

	-- =====================================================
	-- COLA DE OBJETOS NUEVOS
	-- =====================================================

	local pendingObjects = {}
	local pendingSet = setmetatable({}, {
		__mode = "k"
	})

	local queueProcessing = false

	-- =====================================================
	-- THREAD / CONNECTION HELPERS
	-- =====================================================

	local function AddUltraThread(thread)
		if thread then
			table.insert(_ultraThreads, thread)
		end
	end

	local function AddUltraConnection(connection)
		if connection then
			table.insert(_ultraConnections, connection)
		end
	end

	local function DisconnectEverything()
		for i = #_ultraConnections, 1, -1 do
			local connection = _ultraConnections[i]

			if typeof(connection) == "RBXScriptConnection" then
				pcall(function()
					connection:Disconnect()
				end)
			end
		end

		table.clear(_ultraConnections)
	end

	local function CancelEverything()
		for i = #_ultraThreads, 1, -1 do
			local thread = _ultraThreads[i]

			pcall(function()
				task.cancel(thread)
			end)
		end

		table.clear(_ultraThreads)
	end

	-- =====================================================
	-- LIMPIAR COLA
	-- =====================================================

	local function ClearPendingObjects()
		table.clear(pendingObjects)
		table.clear(pendingSet)
	end

	-- =====================================================
	-- ENCOLAR OBJETO
	-- =====================================================

	local function QueueObject(obj)
		if not boosterEnabled then
			return
		end

		if not obj or not obj.Parent then
			return
		end

		if pendingSet[obj] then
			return
		end

		pendingSet[obj] = true

		pendingObjects[#pendingObjects + 1] = obj
	end

	-- =====================================================
	-- PROTECCIONES
	-- =====================================================

	local function IsProtectedFromBoost(obj)
		local parent = obj

		while parent and parent ~= WorkspaceService do
			local name = parent.Name

			if name == "Debris"
				or name == "FastOverheadTemplate"
				or name == "AnimalOverhead" then

				return true
			end

			parent = parent.Parent
		end

		return false
	end

	-- =====================================================
	-- ROPA / ACCESORIOS
	-- =====================================================

	local function IsClothing(obj)
		return obj:IsA("Shirt")
			or obj:IsA("Pants")
			or obj:IsA("ShirtGraphic")
			or obj:IsA("Accessory")
			or obj:IsA("Hat")
			or obj:IsA("HairAccessory")
			or obj:IsA("FaceAccessory")
			or obj:IsA("NeckAccessory")
			or obj:IsA("ShoulderAccessory")
			or obj:IsA("FrontAccessory")
			or obj:IsA("BackAccessory")
			or obj:IsA("WaistAccessory")
	end

	-- =====================================================
	-- PERSONAJE
	-- =====================================================

	local function IsCharacterPart(obj)
		local parent = obj

		while parent and parent ~= WorkspaceService do
			if parent:IsA("Model") then
				if Players:GetPlayerFromCharacter(parent) then
					return true
				end
			end

			parent = parent.Parent
		end

		return false
	end

	-- =====================================================
	-- BASE
	-- =====================================================

	local BASE_NAMES = {
		["baseplate"] = true,
		["spawnlocation"] = true,
		["spawn location"] = true,
		["spawn"] = true,
	}

	local function IsBase(obj)
		if not obj:IsA("BasePart") then
			return false
		end

		local nameLower = obj.Name:lower()

		if BASE_NAMES[nameLower] then
			return true
		end

		for name in pairs(BASE_NAMES) do
			if nameLower:find(name, 1, true) then
				return true
			end
		end

		return false
	end

	-- =====================================================
	-- DENTRO DE BASE
	-- =====================================================

	local function IsInBase(obj)
		local parent = obj.Parent

		while parent and parent ~= WorkspaceService do
			if IsBase(parent) then
				return true
			end

			parent = parent.Parent
		end

		return false
	end

	-- =====================================================
	-- RANGO
	-- =====================================================

	local function IsOutOfRange(obj)
		if not obj:IsA("BasePart") then
			return false
		end

		local x = obj.Position.X

		return x < -560 or x > -240
	end

	-- =====================================================
	-- TRANSPARENCIA DE BASE
	-- =====================================================

	local function MakeTransparentUltra(obj)
		if not obj:IsA("BasePart") then
			return
		end

		if not IsBase(obj) then
			return
		end

		if IsCharacterPart(obj) then
			return
		end

		pcall(function()
			if OriginalTransparency[obj] == nil then
				OriginalTransparency[obj] = {
					trans = obj.Transparency,
					shadow = obj.CastShadow
				}
			end

			obj.Transparency = 1
			obj.CastShadow = false
		end)
	end

	-- =====================================================
	-- ELIMINAR DE FORMA SEGURA
	-- =====================================================

	local function SafeDestroyUltra(obj)
		if not obj then
			return
		end

		local name = obj.Name

		if name == "Overhead"
			or name == "AnimalOverhead"
			or name == "Generation"
			or name == "DisplayName"
			or name == "FastOverheadTemplate" then

			return
		end

		pcall(function()
			if obj.Parent then
				obj:Destroy()
			end
		end)
	end

	-- =====================================================
	-- OPTIMIZACIÓN DE OBJETO
	-- =====================================================

	local function OptimizeObjectUltra(obj)
		if not boosterEnabled then
			return
		end

		if not obj or not obj.Parent then
			return
		end

		-- Protección
		if IsProtectedFromBoost(obj) then
			return
		end

		-- Protección completa de personajes
		if IsCharacterPart(obj) then
			return
		end

		-- Protección de ropa y accesorios
		if IsClothing(obj) then
			return
		end

		-- Bases
		if IsBase(obj) then
			MakeTransparentUltra(obj)
			return
		end

		-- No tocar contenido de las bases
		if IsInBase(obj) then
			return
		end

		-- Eliminar objetos fuera del rango
		if IsOutOfRange(obj) then
			SafeDestroyUltra(obj)
			return
		end

		-- =================================================
		-- APARIENCIA
		-- =================================================

		if obj:IsA("SurfaceAppearance") then
			SafeDestroyUltra(obj)
			return
		end

		if obj:IsA("SpecialMesh") then
			SafeDestroyUltra(obj)
			return
		end

		if obj:IsA("Texture") then
			SafeDestroyUltra(obj)
			return
		end

		if obj:IsA("Decal") then
			-- Mantener la cara del personaje
			if obj.Name == "face"
				and obj.Parent
				and obj.Parent.Name == "Head" then

				return
			end

			SafeDestroyUltra(obj)
			return
		end

		-- =================================================
		-- EFECTOS
		-- =================================================

		if obj:IsA("ParticleEmitter")
			or obj:IsA("Trail")
			or obj:IsA("Beam")
			or obj:IsA("Smoke")
			or obj:IsA("Fire")
			or obj:IsA("Sparkles") then

			pcall(function()
				if obj:IsA("ParticleEmitter")
					or obj:IsA("Trail")
					or obj:IsA("Beam") then

					obj.Enabled = false
				end
			end)

			SafeDestroyUltra(obj)
			return
		end

		-- =================================================
		-- LUCES
		-- =================================================

		if obj:IsA("PointLight")
			or obj:IsA("SpotLight")
			or obj:IsA("SurfaceLight") then

			SafeDestroyUltra(obj)
			return
		end

		-- =================================================
		-- EXPLOSIONES
		-- =================================================

		if obj:IsA("Explosion") then
			SafeDestroyUltra(obj)
			return
		end

		-- =================================================
		-- ANIMACIONES NO RELACIONADAS CON JUGADORES
		-- =================================================

		if obj:IsA("Animation") then
			SafeDestroyUltra(obj)
			return
		end

		if obj:IsA("AnimationController") then
			SafeDestroyUltra(obj)
			return
		end

		-- =================================================
		-- PARTES
		-- =================================================

		if obj:IsA("BasePart") then
			pcall(function()
				obj.CastShadow = false
				obj.Material = Enum.Material.Plastic
				obj.MaterialVariant = ""
				obj.Reflectance = 0
			end)

			return
		end

		-- =================================================
		-- ANIMATOR
		-- =================================================

		if obj:IsA("Animator") then
			pcall(function()
				if not IsCharacterPart(obj) then
					for _, track in ipairs(
						obj:GetPlayingAnimationTracks()
					) do
						pcall(function()
							track:Stop()
						end)
					end
				end
			end)
		end
	end

	-- =====================================================
	-- PROCESAR OBJETOS NUEVOS
	-- =====================================================

	local function StartNewObjectProcessor()
		if queueProcessing then
			return
		end

		queueProcessing = true

		local thread = task.spawn(function()
			while boosterEnabled do
				local processed = 0
				local total = #pendingObjects

				while processed < NEW_OBJECT_BATCH_SIZE do
					if not boosterEnabled then
						break
					end

					if #pendingObjects == 0 then
						break
					end

					local obj = table.remove(pendingObjects, 1)

					if obj then
						pendingSet[obj] = nil

						if obj.Parent then
							OptimizeObjectUltra(obj)
						end
					end

					processed += 1
				end

				-- Solo espera cuando realmente hay trabajo.
				-- NO usa Heartbeat continuamente.
				if total > 0 and #pendingObjects > 0 then
					task.wait(NEW_OBJECT_DELAY)
				else
					task.wait(0.25)
				end
			end

			queueProcessing = false
		end)

		AddUltraThread(thread)
	end

	-- =====================================================
	-- OPTIMIZACIÓN INICIAL
	-- =====================================================

	local function ProcessInitialWorkspace()
		local objects = WorkspaceService:GetDescendants()
		local total = #objects

		for startIndex = 1, total, INITIAL_BATCH_SIZE do
			if not boosterEnabled then
				break
			end

			local endIndex = math.min(
				startIndex + INITIAL_BATCH_SIZE - 1,
				total
			)

			for i = startIndex, endIndex do
				local obj = objects[i]

				if obj and obj.Parent then
					OptimizeObjectUltra(obj)
				end
			end

			-- Un pequeño descanso entre lotes.
			if endIndex < total then
				task.wait()
			end
		end

		table.clear(objects)
	end

	-- =====================================================
	-- SKY
	-- =====================================================

	local function ApplyGreySkyUltra()
		pcall(function()
			for _, obj in ipairs(Lighting:GetChildren()) do
				if obj:IsA("Sky") then
					obj:Destroy()
				end
			end

			local sky = Instance.new("Sky")

			sky.SkyboxBk = ""
			sky.SkyboxDn = ""
			sky.SkyboxFt = ""
			sky.SkyboxLf = ""
			sky.SkyboxRt = ""
			sky.SkyboxUp = ""

			sky.CelestialBodiesShown = false
			sky.Parent = Lighting
		end)
	end

	-- =====================================================
	-- LIGHTING
	-- =====================================================

	local function OptimizeLightingUltra()
		pcall(function()
			Lighting.GlobalShadows = false
			Lighting.FogEnd = 9e9
			Lighting.FogStart = 9e9

			Lighting.EnvironmentDiffuseScale = 0
			Lighting.EnvironmentSpecularScale = 0

			Lighting.Brightness = 1.5
			Lighting.Ambient = Color3.fromRGB(60, 60, 60)
		end)

		for _, obj in ipairs(Lighting:GetChildren()) do
			if obj:IsA("PostEffect") then
				pcall(function()
					obj.Enabled = false
				end)

			elseif (obj:IsA("Atmosphere")
				or obj:IsA("Clouds")) and currentSkyTheme == "Off" then

				SafeDestroyUltra(obj)
			end
		end

		if currentSkyTheme == "Off" then
			ApplyGreySkyUltra()
		end
	end

	-- =====================================================
	-- TERRAIN
	-- =====================================================

	local function ApplyTerrainUltra()
		pcall(function()
			local terrain = WorkspaceService.Terrain

			terrain.Decoration = false
			terrain.WaterWaveSize = 0
			terrain.WaterWaveSpeed = 0
			terrain.WaterReflectance = 0
			terrain.WaterTransparency = 1
		end)
	end

	-- =====================================================
	-- RESTAURAR
	-- =====================================================

	local function RestoreUltra()
		ClearPendingObjects()

		pcall(function()
			for part, data in pairs(OriginalTransparency) do
				if part and part.Parent then
					part.Transparency = data.trans
					part.CastShadow = data.shadow
				end
			end
		end)

		table.clear(OriginalTransparency)

		pcall(function()
			settings().Rendering.QualityLevel =
				Enum.QualityLevel.Automatic

			settings().Rendering.MeshPartDetailLevel =
				Enum.MeshPartDetailLevel.Automatic
		end)

		pcall(function()
			Lighting.GlobalShadows = true
			Lighting.Brightness = 2
			Lighting.FogEnd = 100000
		end)

		if currentSkyTheme ~= "Off" then
			task.defer(function() CandyApplyCustomSky(currentSkyTheme) end)
		end

		pcall(function()
			local terrain = WorkspaceService.Terrain

			terrain.WaterWaveSize = 0.15
			terrain.WaterWaveSpeed = 1
			terrain.WaterReflectance = 0.5
			terrain.WaterTransparency = 0.3
			terrain.Decoration = true
		end)
	end

	-- =====================================================
	-- START / STOP
	-- =====================================================

	local function setFPSBoostUltra(enabled)
		-- Evitar reiniciar el sistema innecesariamente
		if boosterEnabled == enabled then
			return
		end

		boosterEnabled = enabled

		_Config.FPSBoosterUltraV2 = enabled

		pcall(function()
			_saveConfig()
		end)

		if type(setToggle) == "function" then
			pcall(function()
				setToggle(
					"FPS Booster Ultra v2",
					enabled
				)
			end)
		end

		DisconnectEverything()
		CancelEverything()

		queueProcessing = false

		if not enabled then
			RestoreUltra()
			return
		end

		-- =================================================
		-- AJUSTES DE RENDER / FÍSICA
		-- =================================================

		pcall(function()
			settings().Rendering.QualityLevel =
				Enum.QualityLevel.Level01

			settings().Rendering.MeshPartDetailLevel =
				Enum.MeshPartDetailLevel.Level01

			settings().Physics.AllowSleep = true
			settings().Physics.PhysicsEnvironmentalThrottle = 1
		end)

		if type(setfpscap) == "function" then
			pcall(setfpscap, 0)
		end

		-- =================================================
		-- LIGHTING / TERRAIN
		-- =================================================

		OptimizeLightingUltra()
		ApplyTerrainUltra()

		-- =================================================
		-- CARGA INICIAL
		-- =================================================

		AddUltraThread(
			task.spawn(function()
				ProcessInitialWorkspace()
			end)
		)

		-- =================================================
		-- OBJETOS NUEVOS
		--
		-- Importante:
		-- solo se encolan, no se procesa cada objeto
		-- inmediatamente.
		-- =================================================

		AddUltraConnection(
			WorkspaceService.DescendantAdded:Connect(function(obj)
				if not boosterEnabled then
					return
				end

				QueueObject(obj)

				if not queueProcessing then
					StartNewObjectProcessor()
				end
			end)
		)

		-- =================================================
		-- LIGHTING DINÁMICO
		-- =================================================

		AddUltraConnection(
			Lighting.DescendantAdded:Connect(function(obj)
				if not boosterEnabled then
					return
				end

				if obj:GetAttribute(CANDY_SKY_TAG) and currentSkyTheme ~= "Off" then
					return
				end

				if obj:IsA("PostEffect") then
					pcall(function()
						obj.Enabled = false
					end)

				elseif (obj:IsA("Atmosphere")
					or obj:IsA("Clouds")) and currentSkyTheme == "Off" then

					SafeDestroyUltra(obj)
				end
			end)
		)

		-- =================================================
		-- MATERIAL SERVICE
		-- =================================================

		AddUltraConnection(
			MaterialService.DescendantAdded:Connect(function(obj)
				if not boosterEnabled then
					return
				end

				SafeDestroyUltra(obj)
			end)
		)

		-- =================================================
		-- JUGADORES
		-- =================================================

		for _, player in ipairs(Players:GetPlayers()) do
			if player.Character then
				-- Deliberadamente no modificar personajes.
			end

			AddUltraConnection(
				player.CharacterAdded:Connect(function()
					-- Deliberadamente no modificar personajes.
				end)
			)
		end

		AddUltraConnection(
			Players.PlayerAdded:Connect(function(player)
				AddUltraConnection(
					player.CharacterAdded:Connect(function()
						-- Deliberadamente no modificar personajes.
					end)
				)
			end)
		)
	end

	-- =====================================================
	-- TOGGLE
	-- =====================================================

	if type(createToggle) == "function" then
		createToggle(
			"FPS Booster Ultra v2",
			function(state)
				pcall(function()
					setFPSBoostUltra(state)
				end)
			end
		)
	else
		warn(
			"[HUB] Asegúrate de que la función createToggle existe en este punto del script."
		)
	end
end

-- ================= END FPS BOOSTER ULTRA V4 =================
-- ============================================================
-- ============================================================
-- PREMIUM KICK PANEL V4
-- ESPAÑOL + KICK INSTANTÁNEO + ARRASTRE REAL + ESCALA
-- ============================================================

do
    -- ========================================================
    -- SERVICIOS
    -- ========================================================

    local Players = game:GetService("Players")
    local UserInputService = game:GetService("UserInputService")
    local TweenService = game:GetService("TweenService")
    local HttpService = game:GetService("HttpService")

    local player = Players.LocalPlayer

    -- ========================================================
    -- ESTADO
    -- ========================================================

    local kickButtonEnabled = false
    local kickGui = nil

    local settingsOpen = false
    local minimized = false

    local dragging = false
    local dragStart = nil
    local startPosition = nil
    local activeDragInput = nil

    local sliderDragging = false

    -- ========================================================
    -- CONFIGURACIÓN
    -- ========================================================

    local SAVE_FILE = "KickPanel_Config.json"

    local DEFAULT_WIDTH = 175
    local DEFAULT_HEIGHT = 88

    local DEFAULT_SCALE = 1
    local MIN_SCALE = 0.70
    local MAX_SCALE = 1.50

    local currentScale = DEFAULT_SCALE

    local defaultPosition = UDim2.new(
        0.5,
        -DEFAULT_WIDTH / 2,
        0.5,
        -DEFAULT_HEIGHT / 2
    )

    local lastPosition = defaultPosition

    -- ========================================================
    -- CARGAR CONFIGURACIÓN
    -- ========================================================

    pcall(function()
        if isfile and isfile(SAVE_FILE) and readfile then
            local raw = readfile(SAVE_FILE)
            local data = HttpService:JSONDecode(raw)

            if type(data) == "table" then
                if data.XScale ~= nil
                    and data.XOffset ~= nil
                    and data.YScale ~= nil
                    and data.YOffset ~= nil then

                    lastPosition = UDim2.new(
                        tonumber(data.XScale) or 0.5,
                        tonumber(data.XOffset) or -DEFAULT_WIDTH / 2,
                        tonumber(data.YScale) or 0.5,
                        tonumber(data.YOffset) or -DEFAULT_HEIGHT / 2
                    )
                end

                if tonumber(data.Scale) then
                    currentScale = math.clamp(
                        tonumber(data.Scale),
                        MIN_SCALE,
                        MAX_SCALE
                    )
                end
            end
        end
    end)

    -- ========================================================
    -- GUARDAR CONFIGURACIÓN
    -- ========================================================

    local function saveConfig(position, scale)
        if position then
            lastPosition = position
        end

        if scale ~= nil then
            currentScale = math.clamp(
                tonumber(scale) or DEFAULT_SCALE,
                MIN_SCALE,
                MAX_SCALE
            )
        end

        pcall(function()
            if writefile then
                local data = {
                    XScale = lastPosition.X.Scale,
                    XOffset = lastPosition.X.Offset,

                    YScale = lastPosition.Y.Scale,
                    YOffset = lastPosition.Y.Offset,

                    Scale = currentScale
                }

                writefile(
                    SAVE_FILE,
                    HttpService:JSONEncode(data)
                )
            end
        end)
    end

    -- ========================================================
    -- FUNCIÓN PARA CREAR EL PANEL
    -- ========================================================

    local function createKickButton()

        -- ====================================================
        -- LIMPIAR ANTERIOR
        -- ====================================================

        if kickGui then
            pcall(function()
                kickGui:Destroy()
            end)
            kickGui = nil
        end

        -- ====================================================
        -- SCREEN GUI
        -- ====================================================

        local gui = Instance.new("ScreenGui")
        gui.Name = "PremiumKickPanel"
        gui.ResetOnSpawn = false
        gui.IgnoreGuiInset = true
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        gui.Parent = player:WaitForChild("PlayerGui")

        kickGui = gui

        -- ====================================================
        -- MARCO PRINCIPAL
        -- ====================================================

        local mainFrame = Instance.new("Frame")
        mainFrame.Name = "MainFrame"

        mainFrame.Size = UDim2.new(
            0,
            DEFAULT_WIDTH,
            0,
            DEFAULT_HEIGHT
        )

        mainFrame.Position = lastPosition

        mainFrame.BackgroundColor3 = Color3.fromRGB(
            9,
            13,
            19
        )

        mainFrame.BackgroundTransparency = 0.03
        mainFrame.BorderSizePixel = 0
        mainFrame.Active = true
        mainFrame.ClipsDescendants = false
        mainFrame.Parent = gui

        -- ====================================================
        -- ESCALA
        -- ====================================================

        local uiScale = Instance.new("UIScale")
        uiScale.Name = "ResponsiveScale"
        uiScale.Scale = currentScale
        uiScale.Parent = mainFrame

        -- ====================================================
        -- SOMBRA
        -- ====================================================

        local shadow = Instance.new("ImageLabel")
        shadow.Name = "Shadow"

        shadow.AnchorPoint = Vector2.new(0.5, 0.5)

        shadow.Position = UDim2.new(
            0.5,
            0,
            0.5,
            4
        )

        shadow.Size = UDim2.new(
            0,
            DEFAULT_WIDTH + 34,
            0,
            DEFAULT_HEIGHT + 34
        )

        shadow.BackgroundTransparency = 1

        shadow.Image = "rbxassetid://1316045217"

        shadow.ImageColor3 = Color3.fromRGB(
            0,
            0,
            0
        )

        shadow.ImageTransparency = 0.35

        shadow.ScaleType = Enum.ScaleType.Slice

        shadow.SliceCenter = Rect.new(
            10,
            10,
            118,
            118
        )

        shadow.ZIndex = 0
        shadow.Parent = mainFrame

        -- ====================================================
        -- BORDE REDONDEADO
        -- ====================================================

        local frameCorner = Instance.new("UICorner")
        frameCorner.CornerRadius = UDim.new(0, 13)
        frameCorner.Parent = mainFrame

        -- ====================================================
        -- DEGRADADO DEL PANEL
        -- ====================================================

        local frameGradient = Instance.new("UIGradient")

        frameGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(
                0,
                Color3.fromRGB(14, 20, 29)
            ),

            ColorSequenceKeypoint.new(
                0.55,
                Color3.fromRGB(9, 14, 21)
            ),

            ColorSequenceKeypoint.new(
                1,
                Color3.fromRGB(6, 9, 14)
            )
        })

        frameGradient.Rotation = 90
        frameGradient.Parent = mainFrame

        -- ====================================================
        -- BORDE
        -- ====================================================

        local frameStroke = Instance.new("UIStroke")

        frameStroke.Color = Color3.fromRGB(
            0,
            170,
            255
        )

        frameStroke.Thickness = 1.5
        frameStroke.Transparency = 0.15
        frameStroke.Parent = mainFrame

        -- ====================================================
        -- CABECERA
        -- ====================================================

        local header = Instance.new("Frame")
        header.Name = "Header"

        header.Size = UDim2.new(
            1,
            -12,
            0,
            30
        )

        header.Position = UDim2.new(
            0,
            6,
            0,
            5
        )

        header.BackgroundTransparency = 1
        header.BorderSizePixel = 0
        header.Parent = mainFrame

        -- ====================================================
        -- ZONA DEDICADA PARA ARRASTRAR
        -- ESTA ES LA PARTE IMPORTANTE
        -- ====================================================

        local dragHandle = Instance.new("TextButton")

        dragHandle.Name = "DragHandle"

        -- Deja libres los dos botones de la derecha
        dragHandle.Size = UDim2.new(
            1,
            -54,
            1,
            0
        )

        dragHandle.Position = UDim2.new(
            0,
            0,
            0,
            0
        )

        dragHandle.BackgroundTransparency = 1
        dragHandle.BorderSizePixel = 0

        dragHandle.Text = ""
        dragHandle.AutoButtonColor = false

        dragHandle.Active = true
        dragHandle.Selectable = false

        dragHandle.ZIndex = 45

        dragHandle.Parent = header

        -- ====================================================
        -- ICONO
        -- ====================================================

        local icon = Instance.new("TextLabel")

        icon.Size = UDim2.new(
            0,
            25,
            0,
            25
        )

        icon.Position = UDim2.new(
            0,
            0,
            0,
            0
        )

        icon.BackgroundColor3 = Color3.fromRGB(
            0,
            95,
            160
        )

        icon.BackgroundTransparency = 0.15

        icon.Text = "⚡"

        icon.TextColor3 = Color3.fromRGB(
            255,
            255,
            255
        )

        icon.Font = Enum.Font.GothamBold
        icon.TextSize = 13
        icon.ZIndex = 46
        icon.Parent = header

        local iconCorner = Instance.new("UICorner")
        iconCorner.CornerRadius = UDim.new(0, 7)
        iconCorner.Parent = icon

        -- ====================================================
        -- TÍTULO
        -- ====================================================

        local title = Instance.new("TextLabel")

        title.Size = UDim2.new(
            1,
            -100,
            0,
            16
        )

        title.Position = UDim2.new(
            0,
            32,
            0,
            1
        )

        title.BackgroundTransparency = 1

        title.Text = "KICK BOTON"

        title.TextColor3 = Color3.fromRGB(
            235,
            245,
            255
        )

        title.Font = Enum.Font.GothamBold
        title.TextSize = 11
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.ZIndex = 46
        title.Parent = header

        -- ====================================================
        -- SUBTÍTULO
        -- ====================================================

        local subtitle = Instance.new("TextLabel")

        subtitle.Size = UDim2.new(
            1,
            -100,
            0,
            12
        )

        subtitle.Position = UDim2.new(
            0,
            32,
            0,
            16
        )

        subtitle.BackgroundTransparency = 1

        subtitle.Text = "PANEL DE CONTROL"

        subtitle.TextColor3 = Color3.fromRGB(
            105,
            125,
            145
        )

        subtitle.Font = Enum.Font.GothamMedium
        subtitle.TextSize = 7
        subtitle.TextXAlignment = Enum.TextXAlignment.Left
        subtitle.ZIndex = 46
        subtitle.Parent = header

        -- ====================================================
        -- BOTÓN DE CONFIGURACIÓN
        -- ====================================================

        local settingsBtn = Instance.new("TextButton")

        settingsBtn.Name = "Settings"

        settingsBtn.Size = UDim2.new(
            0,
            22,
            0,
            22
        )

        settingsBtn.Position = UDim2.new(
            1,
            -52,
            0,
            1
        )

        settingsBtn.BackgroundColor3 = Color3.fromRGB(
            18,
            28,
            40
        )

        settingsBtn.Text = "⚙"

        settingsBtn.TextColor3 = Color3.fromRGB(
            0,
            190,
            255
        )

        settingsBtn.Font = Enum.Font.GothamBold
        settingsBtn.TextSize = 13
        settingsBtn.AutoButtonColor = false
        settingsBtn.ZIndex = 70
        settingsBtn.Parent = header

        local settingsCorner = Instance.new("UICorner")
        settingsCorner.CornerRadius = UDim.new(0, 7)
        settingsCorner.Parent = settingsBtn

        local settingsStroke = Instance.new("UIStroke")

        settingsStroke.Color = Color3.fromRGB(
            0,
            110,
            180
        )

        settingsStroke.Thickness = 1
        settingsStroke.Parent = settingsBtn

        -- ====================================================
        -- BOTÓN MINIMIZAR
        -- ====================================================

        local minimizeBtn = Instance.new("TextButton")

        minimizeBtn.Name = "Minimize"

        minimizeBtn.Size = UDim2.new(
            0,
            22,
            0,
            22
        )

        minimizeBtn.Position = UDim2.new(
            1,
            -27,
            0,
            1
        )

        minimizeBtn.BackgroundColor3 = Color3.fromRGB(
            18,
            28,
            40
        )

        minimizeBtn.Text = "—"

        minimizeBtn.TextColor3 = Color3.fromRGB(
            150,
            180,
            200
        )

        minimizeBtn.Font = Enum.Font.GothamBold
        minimizeBtn.TextSize = 11
        minimizeBtn.AutoButtonColor = false
        minimizeBtn.ZIndex = 70
        minimizeBtn.Parent = header

        local minimizeCorner = Instance.new("UICorner")
        minimizeCorner.CornerRadius = UDim.new(0, 7)
        minimizeCorner.Parent = minimizeBtn

        -- ====================================================
        -- ESTADO
        -- ====================================================

        local status = Instance.new("TextLabel")

        status.Name = "Status"

        status.Size = UDim2.new(
            1,
            -24,
            0,
            14
        )

        status.Position = UDim2.new(
            0,
            12,
            0,
            33
        )

        status.BackgroundTransparency = 1

        status.Text = "● LISTO"

        status.TextColor3 = Color3.fromRGB(
            0,
            200,
            255
        )

        status.Font = Enum.Font.GothamMedium
        status.TextSize = 8
        status.TextXAlignment = Enum.TextXAlignment.Left
        status.ZIndex = 10
        status.Parent = mainFrame

        -- ====================================================
        -- BOTÓN KICK
        -- ====================================================

        local kickBtn = Instance.new("TextButton")

        kickBtn.Name = "KickButton"

        kickBtn.Size = UDim2.new(
            1,
            -24,
            0,
            32
        )

        kickBtn.Position = UDim2.new(
            0,
            12,
            0,
            51
        )

        kickBtn.BackgroundColor3 = Color3.fromRGB(
            0,
            125,
            220
        )

        kickBtn.BorderSizePixel = 0

        kickBtn.Text = "⚡  KICK"

        kickBtn.TextColor3 = Color3.fromRGB(
            255,
            255,
            255
        )

        kickBtn.Font = Enum.Font.GothamBold
        kickBtn.TextSize = 11
        kickBtn.AutoButtonColor = false
        kickBtn.ZIndex = 15
        kickBtn.Parent = mainFrame

        local kickCorner = Instance.new("UICorner")
        kickCorner.CornerRadius = UDim.new(0, 9)
        kickCorner.Parent = kickBtn

        local kickGradient = Instance.new("UIGradient")

        kickGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(
                0,
                Color3.fromRGB(
                    0,
                    190,
                    255
                )
            ),

            ColorSequenceKeypoint.new(
                1,
                Color3.fromRGB(
                    0,
                    95,
                    205
                )
            )
        })

        kickGradient.Rotation = 90
        kickGradient.Parent = kickBtn

        local kickStroke = Instance.new("UIStroke")

        kickStroke.Color = Color3.fromRGB(
            0,
            215,
            255
        )

        kickStroke.Transparency = 0.35
        kickStroke.Thickness = 1
        kickStroke.Parent = kickBtn

        -- ====================================================
        -- PANEL DE CONFIGURACIÓN
        -- ====================================================

        local settingsFrame = Instance.new("Frame")

        settingsFrame.Name = "SettingsFrame"

        settingsFrame.Size = UDim2.new(
            0,
            215,
            0,
            150
        )

        settingsFrame.Position = UDim2.new(
            0,
            -20,
            0,
            96
        )

        settingsFrame.BackgroundColor3 = Color3.fromRGB(
            8,
            13,
            20
        )

        settingsFrame.BorderSizePixel = 0
        settingsFrame.Visible = false
        settingsFrame.ZIndex = 20
        settingsFrame.Parent = mainFrame

        local settingsCorner2 = Instance.new("UICorner")
        settingsCorner2.CornerRadius = UDim.new(0, 12)
        settingsCorner2.Parent = settingsFrame

        local settingsStroke2 = Instance.new("UIStroke")

        settingsStroke2.Color = Color3.fromRGB(
            0,
            150,
            220
        )

        settingsStroke2.Thickness = 1.2
        settingsStroke2.Parent = settingsFrame

        -- ====================================================
        -- TÍTULO DE CONFIGURACIÓN
        -- ====================================================

        local settingsTitle = Instance.new("TextLabel")

        settingsTitle.Size = UDim2.new(
            1,
            -20,
            0,
            20
        )

        settingsTitle.Position = UDim2.new(
            0,
            10,
            0,
            9
        )

        settingsTitle.BackgroundTransparency = 1

        settingsTitle.Text = "⚙  CONFIGURACIÓN"

        settingsTitle.TextColor3 = Color3.fromRGB(
            0,
            210,
            255
        )

        settingsTitle.Font = Enum.Font.GothamBold
        settingsTitle.TextSize = 10
        settingsTitle.TextXAlignment = Enum.TextXAlignment.Left
        settingsTitle.ZIndex = 21
        settingsTitle.Parent = settingsFrame

        -- ====================================================
        -- ETIQUETA DEL TAMAÑO
        -- ====================================================

        local scaleLabel = Instance.new("TextLabel")

        scaleLabel.Size = UDim2.new(
            1,
            -20,
            0,
            20
        )

        scaleLabel.Position = UDim2.new(
            0,
            10,
            0,
            35
        )

        scaleLabel.BackgroundTransparency = 1

        scaleLabel.TextColor3 = Color3.fromRGB(
            200,
            215,
            230
        )

        scaleLabel.Font = Enum.Font.GothamMedium
        scaleLabel.TextSize = 9
        scaleLabel.TextXAlignment = Enum.TextXAlignment.Left
        scaleLabel.ZIndex = 21
        scaleLabel.Parent = settingsFrame

        -- ====================================================
        -- BARRA DE ESCALA
        -- ====================================================

        local slider = Instance.new("Frame")

        slider.Name = "ScaleSlider"

        slider.Size = UDim2.new(
            1,
            -40,
            0,
            7
        )

        slider.Position = UDim2.new(
            0,
            20,
            0,
            62
        )

        slider.BackgroundColor3 = Color3.fromRGB(
            26,
            39,
            52
        )

        slider.BorderSizePixel = 0
        slider.ZIndex = 21
        slider.Parent = settingsFrame

        local sliderCorner = Instance.new("UICorner")
        sliderCorner.CornerRadius = UDim.new(1, 0)
        sliderCorner.Parent = slider

        local sliderFill = Instance.new("Frame")

        sliderFill.Size = UDim2.new(
            0.5,
            0,
            1,
            0
        )

        sliderFill.BackgroundColor3 = Color3.fromRGB(
            0,
            175,
            255
        )

        sliderFill.BorderSizePixel = 0
        sliderFill.ZIndex = 22
        sliderFill.Parent = slider

        local sliderFillCorner = Instance.new("UICorner")
        sliderFillCorner.CornerRadius = UDim.new(1, 0)
        sliderFillCorner.Parent = sliderFill

        local knob = Instance.new("TextButton")

        knob.Name = "ScaleKnob"

        knob.Size = UDim2.new(
            0,
            17,
            0,
            17
        )

        knob.AnchorPoint = Vector2.new(
            0.5,
            0.5
        )

        knob.Position = UDim2.new(
            0.5,
            0,
            0.5,
            0
        )

        knob.BackgroundColor3 = Color3.fromRGB(
            0,
            215,
            255
        )

        knob.Text = ""
        knob.AutoButtonColor = false
        knob.ZIndex = 23
        knob.Parent = slider

        local knobCorner = Instance.new("UICorner")
        knobCorner.CornerRadius = UDim.new(1, 0)
        knobCorner.Parent = knob

        -- ====================================================
        -- BOTÓN MENOS
        -- ====================================================

        local minus = Instance.new("TextButton")

        minus.Size = UDim2.new(
            0,
            42,
            0,
            27
        )

        minus.Position = UDim2.new(
            0,
            15,
            0,
            94
        )

        minus.BackgroundColor3 = Color3.fromRGB(
            17,
            27,
            38
        )

        minus.Text = "−"

        minus.TextColor3 = Color3.fromRGB(
            220,
            230,
            240
        )

        minus.Font = Enum.Font.GothamBold
        minus.TextSize = 16
        minus.ZIndex = 21
        minus.Parent = settingsFrame

        local minusCorner = Instance.new("UICorner")
        minusCorner.CornerRadius = UDim.new(0, 7)
        minusCorner.Parent = minus

        -- ====================================================
        -- BOTÓN REINICIAR
        -- ====================================================

        local reset = Instance.new("TextButton")

        reset.Size = UDim2.new(
            0,
            70,
            0,
            27
        )

        reset.Position = UDim2.new(
            0.5,
            -35,
            0,
            94
        )

        reset.BackgroundColor3 = Color3.fromRGB(
            17,
            27,
            38
        )

        reset.Text = "REINICIAR"

        reset.TextColor3 = Color3.fromRGB(
            120,
            190,
            220
        )

        reset.Font = Enum.Font.GothamBold
        reset.TextSize = 8
        reset.ZIndex = 21
        reset.Parent = settingsFrame

        local resetCorner = Instance.new("UICorner")
        resetCorner.CornerRadius = UDim.new(0, 7)
        resetCorner.Parent = reset

        -- ====================================================
        -- BOTÓN MÁS
        -- ====================================================

        local plus = Instance.new("TextButton")

        plus.Size = UDim2.new(
            0,
            42,
            0,
            27
        )

        plus.Position = UDim2.new(
            1,
            -57,
            0,
            94
        )

        plus.BackgroundColor3 = Color3.fromRGB(
            17,
            27,
            38
        )

        plus.Text = "+"

        plus.TextColor3 = Color3.fromRGB(
            220,
            230,
            240
        )

        plus.Font = Enum.Font.GothamBold
        plus.TextSize = 16
        plus.ZIndex = 21
        plus.Parent = settingsFrame

        local plusCorner = Instance.new("UICorner")
        plusCorner.CornerRadius = UDim.new(0, 7)
        plusCorner.Parent = plus

        -- ====================================================
        -- ACTUALIZAR ESCALA
        -- ====================================================

        local function updateScale(value, shouldSave)

            value = tonumber(value)

            if not value then
                return
            end

            value = math.clamp(
                value,
                MIN_SCALE,
                MAX_SCALE
            )

            currentScale = value

            uiScale.Scale = currentScale

            local percentage = math.floor(
                currentScale * 100 + 0.5
            )

            scaleLabel.Text =
                "Tamaño de interfaz: "
                .. percentage
                .. "%"

            local alpha =
                (currentScale - MIN_SCALE)
                / (MAX_SCALE - MIN_SCALE)

            sliderFill.Size = UDim2.new(
                alpha,
                0,
                1,
                0
            )

            knob.Position = UDim2.new(
                alpha,
                0,
                0.5,
                0
            )

            if shouldSave then
                saveConfig(
                    nil,
                    currentScale
                )
            end
        end

        updateScale(
            currentScale,
            false
        )

        -- ====================================================
        -- ACTUALIZAR SLIDER
        -- ====================================================

        local function setSliderFromX(x)

            local left =
                slider.AbsolutePosition.X

            local width =
                slider.AbsoluteSize.X

            if width <= 0 then
                return
            end

            local alpha = math.clamp(
                (x - left) / width,
                0,
                1
            )

            local newScale =
                MIN_SCALE
                +
                (
                    (MAX_SCALE - MIN_SCALE)
                    * alpha
                )

            updateScale(
                newScale,
                true
            )
        end

        knob.InputBegan:Connect(function(input)

            if input.UserInputType ==
                Enum.UserInputType.MouseButton1
                or input.UserInputType ==
                Enum.UserInputType.Touch then

                sliderDragging = true
            end
        end)

        slider.InputBegan:Connect(function(input)

            if input.UserInputType ==
                Enum.UserInputType.MouseButton1
                or input.UserInputType ==
                Enum.UserInputType.Touch then

                sliderDragging = true

                setSliderFromX(
                    input.Position.X
                )
            end
        end)

        UserInputService.InputChanged:Connect(function(input)

            if not sliderDragging then
                return
            end

            if input.UserInputType ==
                Enum.UserInputType.MouseMovement
                or input.UserInputType ==
                Enum.UserInputType.Touch then

                setSliderFromX(
                    input.Position.X
                )
            end
        end)

        UserInputService.InputEnded:Connect(function(input)

            if input.UserInputType ==
                Enum.UserInputType.MouseButton1
                or input.UserInputType ==
                Enum.UserInputType.Touch then

                sliderDragging = false
            end
        end)

        -- ====================================================
        -- BOTONES DE ESCALA
        -- ====================================================

        minus.MouseButton1Click:Connect(function()

            updateScale(
                currentScale - 0.05,
                true
            )
        end)

        plus.MouseButton1Click:Connect(function()

            updateScale(
                currentScale + 0.05,
                true
            )
        end)

        reset.MouseButton1Click:Connect(function()

            updateScale(
                DEFAULT_SCALE,
                true
            )
        end)

        -- ====================================================
        -- ABRIR CONFIGURACIÓN
        -- ====================================================

        settingsBtn.MouseButton1Click:Connect(function()

            settingsOpen = not settingsOpen

            settingsFrame.Visible = settingsOpen

            if settingsOpen then

                settingsBtn.BackgroundColor3 =
                    Color3.fromRGB(
                        0,
                        75,
                        115
                    )

                settingsBtn.TextColor3 =
                    Color3.fromRGB(
                        255,
                        255,
                        255
                    )

            else

                settingsBtn.BackgroundColor3 =
                    Color3.fromRGB(
                        18,
                        28,
                        40
                    )

                settingsBtn.TextColor3 =
                    Color3.fromRGB(
                        0,
                        190,
                        255
                    )
            end
        end)

        -- ====================================================
        -- MINIMIZAR
        -- ====================================================

        minimizeBtn.MouseButton1Click:Connect(function()

            minimized = not minimized

            settingsOpen = false
            settingsFrame.Visible = false

            if minimized then

                TweenService:Create(
                    mainFrame,
                    TweenInfo.new(
                        0.20,
                        Enum.EasingStyle.Quint,
                        Enum.EasingDirection.Out
                    ),
                    {
                        Size = UDim2.new(
                            0,
                            DEFAULT_WIDTH,
                            0,
                            43
                        )
                    }
                ):Play()

                status.Visible = false
                kickBtn.Visible = false

                minimizeBtn.Text = "+"

            else

                TweenService:Create(
                    mainFrame,
                    TweenInfo.new(
                        0.20,
                        Enum.EasingStyle.Quint,
                        Enum.EasingDirection.Out
                    ),
                    {
                        Size = UDim2.new(
                            0,
                            DEFAULT_WIDTH,
                            0,
                            DEFAULT_HEIGHT
                        )
                    }
                ):Play()

                task.delay(
                    0.08,
                    function()

                        if kickGui
                            and not minimized then

                            status.Visible = true
                            kickBtn.Visible = true
                        end
                    end
                )

                minimizeBtn.Text = "—"
            end
        end)

        -- ====================================================
        -- ARRASTRE REAL
        -- ====================================================
        -- El DragHandle es el único objeto responsable de
        -- iniciar el movimiento.
        -- ====================================================

        dragHandle.InputBegan:Connect(function(input)

            if sliderDragging then
                return
            end

            local validInput =
                input.UserInputType ==
                    Enum.UserInputType.MouseButton1
                or input.UserInputType ==
                    Enum.UserInputType.Touch

            if not validInput then
                return
            end

            dragging = true

            dragStart = input.Position

            startPosition =
                mainFrame.Position

            activeDragInput = input
        end)

        -- ====================================================
        -- MOVIMIENTO DEL MOUSE
        -- ====================================================

        UserInputService.InputChanged:Connect(function(input)

            if not dragging then
                return
            end

            if input.UserInputType ==
                Enum.UserInputType.MouseMovement then

                local delta =
                    input.Position -
                    dragStart

                mainFrame.Position =
                    UDim2.new(
                        startPosition.X.Scale,
                        startPosition.X.Offset + delta.X,

                        startPosition.Y.Scale,
                        startPosition.Y.Offset + delta.Y
                    )
            end
        end)

        -- ====================================================
        -- MOVIMIENTO TÁCTIL
        -- ====================================================

        UserInputService.TouchMoved:Connect(function(
            touch,
            gameProcessed
        )

            if not dragging then
                return
            end

            if touch ~= activeDragInput then
                return
            end

            local delta =
                touch.Position -
                dragStart

            mainFrame.Position =
                UDim2.new(
                    startPosition.X.Scale,
                    startPosition.X.Offset + delta.X,

                    startPosition.Y.Scale,
                    startPosition.Y.Offset + delta.Y
                )
        end)

        -- ====================================================
        -- FINALIZAR ARRASTRE
        -- ====================================================

        UserInputService.InputEnded:Connect(function(input)

            local isMouse =
                input.UserInputType ==
                Enum.UserInputType.MouseButton1

            local isTouch =
                input.UserInputType ==
                Enum.UserInputType.Touch

            if not isMouse and not isTouch then
                return
            end

            if isTouch
                and activeDragInput
                and input ~= activeDragInput then

                return
            end

            if dragging then

                dragging = false
                activeDragInput = nil

                saveConfig(
                    mainFrame.Position,
                    currentScale
                )
            end
        end)

        -- ====================================================
        -- ANIMACIÓN DEL BOTÓN KICK
        -- ====================================================

        kickBtn.MouseEnter:Connect(function()

            TweenService:Create(
                kickBtn,
                TweenInfo.new(
                    0.14,
                    Enum.EasingStyle.Quad,
                    Enum.EasingDirection.Out
                ),
                {
                    BackgroundColor3 =
                        Color3.fromRGB(
                            0,
                            150,
                            235
                        )
                }
            ):Play()

            TweenService:Create(
                kickStroke,
                TweenInfo.new(0.14),
                {
                    Transparency = 0
                }
            ):Play()
        end)

        kickBtn.MouseLeave:Connect(function()

            TweenService:Create(
                kickBtn,
                TweenInfo.new(
                    0.14,
                    Enum.EasingStyle.Quad,
                    Enum.EasingDirection.Out
                ),
                {
                    BackgroundColor3 =
                        Color3.fromRGB(
                            0,
                            125,
                            220
                        )
                }
            ):Play()

            TweenService:Create(
                kickStroke,
                TweenInfo.new(0.14),
                {
                    Transparency = 0.35
                }
            ):Play()
        end)

        -- ====================================================
        -- KICK INSTANTÁNEO
        -- ====================================================

        kickBtn.MouseButton1Click:Connect(function()

            -- Se ejecuta inmediatamente
            player:Kick(
                "Has sido kickeado por el negro jeter."
            )
        end)

        -- ====================================================
        -- ANIMACIÓN DE APERTURA
        -- ====================================================

        mainFrame.Size = UDim2.new(
            0,
            0,
            0,
            0
        )

        mainFrame.BackgroundTransparency = 1

        title.TextTransparency = 1
        subtitle.TextTransparency = 1
        status.TextTransparency = 1
        icon.TextTransparency = 1

        kickBtn.TextTransparency = 1
        kickBtn.BackgroundTransparency = 1

        shadow.ImageTransparency = 1
        frameStroke.Transparency = 1

        TweenService:Create(
            mainFrame,
            TweenInfo.new(
                0.35,
                Enum.EasingStyle.Back,
                Enum.EasingDirection.Out
            ),
            {
                Size = UDim2.new(
                    0,
                    DEFAULT_WIDTH,
                    0,
                    DEFAULT_HEIGHT
                ),

                BackgroundTransparency = 0.03
            }
        ):Play()

        task.delay(
            0.07,
            function()

                if not kickGui then
                    return
                end

                local fade =
                    TweenInfo.new(
                        0.20,
                        Enum.EasingStyle.Quad,
                        Enum.EasingDirection.Out
                    )

                TweenService:Create(
                    shadow,
                    fade,
                    {
                        ImageTransparency = 0.35
                    }
                ):Play()

                TweenService:Create(
                    frameStroke,
                    fade,
                    {
                        Transparency = 0.15
                    }
                ):Play()

                TweenService:Create(
                    icon,
                    fade,
                    {
                        TextTransparency = 0
                    }
                ):Play()

                TweenService:Create(
                    title,
                    fade,
                    {
                        TextTransparency = 0
                    }
                ):Play()

                TweenService:Create(
                    subtitle,
                    fade,
                    {
                        TextTransparency = 0
                    }
                ):Play()

                TweenService:Create(
                    status,
                    fade,
                    {
                        TextTransparency = 0
                    }
                ):Play()

                TweenService:Create(
                    kickBtn,
                    fade,
                    {
                        BackgroundTransparency = 0,
                        TextTransparency = 0
                    }
                ):Play()
            end
        )

        return gui
    end

    -- ========================================================
    -- ACTIVAR
    -- ========================================================

    local function enableKickButton()

        if kickButtonEnabled then
            return
        end

        kickButtonEnabled = true

        kickGui = createKickButton()
    end

    -- ========================================================
    -- DESACTIVAR
    -- ========================================================

    local function disableKickButton()

        if not kickButtonEnabled then
            return
        end

        kickButtonEnabled = false

        if kickGui then

            local oldGui = kickGui
            kickGui = nil

            local frame =
                oldGui:FindFirstChild("MainFrame")

            if frame then

                TweenService:Create(
                    frame,
                    TweenInfo.new(
                        0.17,
                        Enum.EasingStyle.Quad,
                        Enum.EasingDirection.In
                    ),
                    {
                        Size = UDim2.new(
                            0,
                            0,
                            0,
                            0
                        ),

                        BackgroundTransparency = 1
                    }
                ):Play()

                task.delay(
                    0.18,
                    function()

                        pcall(function()
                            oldGui:Destroy()
                        end)
                    end
                )

            else

                pcall(function()
                    oldGui:Destroy()
                end)
            end
        end

        -- Conservar posición y tamaño
        saveConfig(
            lastPosition,
            currentScale
        )
    end

    -- ========================================================
    -- TOGGLE
    -- ========================================================

    createToggle(
        "Kick Boton",
        function(state)

            if state then
                enableKickButton()
            else
                disableKickButton()
            end
        end
    )
end

-- ================= END =================



-- ================= ANTI BEE =================

local antiBeeEnabled = false
local antiBeeConnections = {}

local antiBeeData = {
	originalMoveFunction = nil,
	controlsProtected = false,
	badLightingNames = {
		Blue = true,
		DiscoEffect = true,
		BeeBlur = true,
		ColorCorrection = true
	}
}

local function destroyBeeEffect(obj)
	if not obj or not obj.Parent then
		return
	end

	if antiBeeData.badLightingNames[obj.Name] then
		pcall(function()
			obj:Destroy()
		end)
	end
end

local function disconnectAntiBee()
	for _, conn in ipairs(antiBeeConnections) do
		pcall(function()
			conn:Disconnect()
		end)
	end

	table.clear(antiBeeConnections)
end

local function protectControls()

	if antiBeeData.controlsProtected then
		return
	end

	pcall(function()

		local PlayerModule =
			player.PlayerScripts:FindFirstChild("PlayerModule")

		if not PlayerModule then
			return
		end

		local Controls =
			require(PlayerModule):GetControls()

		if not Controls then
			return
		end

		if not antiBeeData.originalMoveFunction then
			antiBeeData.originalMoveFunction =
				Controls.moveFunction
		end

		local function protectedMove(
			self,
			moveVector,
			relativeToCamera
		)

			if antiBeeData.originalMoveFunction then
				antiBeeData.originalMoveFunction(
					self,
					moveVector,
					relativeToCamera
				)
			end
		end

		Controls.moveFunction =
			protectedMove

		table.insert(
			antiBeeConnections,

			RunService.Heartbeat:Connect(
				function()

					if not antiBeeEnabled then
						return
					end

					if Controls.moveFunction
						~= protectedMove then

						Controls.moveFunction =
							protectedMove
					end
				end
			)
		)

		antiBeeData.controlsProtected =
			true
	end)
end

local function restoreControls()

	if not antiBeeData.controlsProtected then
		return
	end

	pcall(function()

		local PlayerModule =
			player.PlayerScripts:FindFirstChild(
				"PlayerModule"
			)

		if not PlayerModule then
			return
		end

		local Controls =
			require(PlayerModule):GetControls()

		if Controls
			and antiBeeData.originalMoveFunction then

			Controls.moveFunction =
				antiBeeData.originalMoveFunction
		end

		antiBeeData.controlsProtected =
			false
	end)
end

local function blockBuzzing()

	pcall(function()

		local beeScript =
			player.PlayerScripts:FindFirstChild(
				"Bee",
				true
			)

		if beeScript then

			local buzzing =
				beeScript:FindFirstChild(
					"Buzzing"
				)

			if buzzing
				and buzzing:IsA("Sound") then

				buzzing:Stop()
				buzzing.Volume = 0
			end
		end
	end)
end

local function lockFOV()

	local cam = Workspace.CurrentCamera

	if cam then
		cam.FieldOfView = 70
	end
end

local function enableAntiBee()

	if antiBeeEnabled then
		return
	end

	antiBeeEnabled = true

	for _, obj in ipairs(
		Lighting:GetDescendants()
	) do
		destroyBeeEffect(obj)
	end

	table.insert(
		antiBeeConnections,

		Lighting.DescendantAdded:Connect(
			function(obj)

				if antiBeeEnabled then
					destroyBeeEffect(obj)
				end
			end
		)
	)

	protectControls()

	table.insert(
		antiBeeConnections,

		RunService.Heartbeat:Connect(
			function()

				if not antiBeeEnabled then
					return
				end

				blockBuzzing()
				lockFOV()
			end
		)
	)
end

local function disableAntiBee()

	antiBeeEnabled = false

	restoreControls()

	disconnectAntiBee()
end

createToggle(
	"Anti Bee (Beta xD)",

	function(state)

		if state then
			enableAntiBee()
		else
			disableAntiBee()
		end
	end
)

-- ================= END =================
-- ================= ANTI TURRET =================

local noTurretEnabledShared = Config.NoTurretEnabled == true
local antiTurretToggleEnabled = Config["Anti Torreta (Beta)"] == true
local sentryEnabled = false
local sentryConn

local function startSentryWatch()
    if sentryConn then
        sentryConn:Disconnect()
        sentryConn = nil
    end

    local lp = game.Players.LocalPlayer
    local Players = game:GetService("Players")

    sentryConn = workspace.DescendantAdded:Connect(function(desc)
        if not sentryEnabled then return end
        if not desc:IsA("Model") and not desc:IsA("BasePart") then return end
        if not string.find(desc.Name:lower(), "sentry") then return end

        local char = lp.Character
        if not char or not char:FindFirstChild("HumanoidRootPart") then return end

        local hrp = char.HumanoidRootPart

        -- ignorar tus propios sentries
        for _, playerObj in pairs(Players:GetPlayers()) do
            if playerObj == lp then continue end
            if playerObj.Character and desc:IsDescendantOf(playerObj.Character) then
                return
            end
        end

        task.wait(4.1)
        if not desc.Parent or not sentryEnabled then return end

        local backpack = lp:FindFirstChild("Backpack")
        local batTool = backpack and backpack:FindFirstChild("Bat") or char:FindFirstChild("Bat")

        -- buscar Bat en workspace si no tienes
        if not batTool then
            for _, obj in ipairs(workspace:GetDescendants()) do
                if obj:IsA("Tool") and obj.Name == "Bat" then
                    obj.Parent = backpack
                    batTool = obj
                    break
                end
            end
        end

        if not batTool then return end

        local humanoid = char:FindFirstChildOfClass("Humanoid")
        if batTool.Parent == backpack and humanoid then
            humanoid:EquipTool(batTool)
            task.wait(0.25)
        end

        -- colocar frente al jugador
        local offset = hrp.CFrame.LookVector * 3.5 + Vector3.new(0, 1.2, 0)

        if desc:IsA("Model") and desc.PrimaryPart then
            desc:SetPrimaryPartCFrame(hrp.CFrame + offset)
        elseif desc:IsA("BasePart") then
            desc.CFrame = hrp.CFrame + offset
        end

        -- atacar
        if batTool.Parent == char then
            batTool:Activate()
        end

        local hits = 0
        while sentryEnabled and desc.Parent and hits < 5 do
            task.wait(0.12)
            batTool:Activate()
            hits += 1
        end

        task.wait(0.1)

        if batTool.Parent == char then
            batTool.Parent = backpack
        end
    end)
end

local function stopSentryWatch()
    sentryEnabled = false

    if sentryConn then
        sentryConn:Disconnect()
        sentryConn = nil
    end
end

createToggle("Anti Torreta (Beta)", function(state)
    antiTurretToggleEnabled = state == true

    if antiTurretToggleEnabled or noTurretEnabledShared then
        sentryEnabled = true
        startSentryWatch()
    else
        stopSentryWatch()
    end
end)
-- ================= ANTI TURRETA (MAS AGRESIVO) =================

local sentryAggressiveEnabled = false
local sentryAggressiveConn
local processingTurrets = {}

local function isTurret(desc)

    local target = desc

    for _ = 1,5 do

        if not target then
            break
        end

        local n = target.Name:lower()

        if string.find(n,"sentry")
        or string.find(n,"turret")
        or string.find(n,"torreta") then

            return target
        end

        target = target.Parent
    end

    return nil
end

local function destroySentry(desc)

    if processingTurrets[desc] then
        return
    end

    processingTurrets[desc] = true

    local lp = game.Players.LocalPlayer
    local char = lp.Character

    if not char then
        processingTurrets[desc] = nil
        return
    end

    local hrp = char:FindFirstChild("HumanoidRootPart")
    local humanoid = char:FindFirstChildOfClass("Humanoid")

    if not hrp or not humanoid then
        processingTurrets[desc] = nil
        return
    end

    -- tiempo real de activacion
    task.wait(4.1)

    if not sentryAggressiveEnabled
    or not desc
    or not desc.Parent then

        processingTurrets[desc] = nil
        return
    end

    local backpack = lp:FindFirstChild("Backpack")

    local batTool =
        (backpack and backpack:FindFirstChild("Bat"))
        or char:FindFirstChild("Bat")

    if not batTool then
        processingTurrets[desc] = nil
        return
    end

    if batTool.Parent ~= char then
        humanoid:EquipTool(batTool)
        task.wait(0.12)
    end

    local function moveTarget()

        if not desc or not desc.Parent then
            return false
        end

        -- mover a un lado para no bloquearte
        local offset =
            hrp.CFrame.RightVector * 4
            + Vector3.new(0,1.5,0)

        pcall(function()

            if desc:IsA("Model") then

                local part =
                    desc.PrimaryPart
                    or desc:FindFirstChildWhichIsA("BasePart")

                if part then
                    desc:PivotTo(
                        CFrame.new(hrp.Position + offset)
                    )
                end

            elseif desc:IsA("BasePart") then

                desc.CFrame =
                    CFrame.new(hrp.Position + offset)

            end
        end)

        return true
    end

    local attempts = 0

    while sentryAggressiveEnabled
    and desc
    and desc.Parent
    and attempts < 150 do

        local ok = moveTarget()

        if not ok then
            break
        end

        batTool:Activate()

        task.wait(0.12)

        if not desc.Parent then
            break
        end

        attempts += 1
    end

    if batTool.Parent == char then
        batTool.Parent = backpack
    end

    processingTurrets[desc] = nil
end

local function startAggressiveWatch()

    if sentryAggressiveConn then
        sentryAggressiveConn:Disconnect()
        sentryAggressiveConn = nil
    end

    sentryAggressiveConn =
    workspace.DescendantAdded:Connect(function(desc)

        if not sentryAggressiveEnabled then
            return
        end

        local turret = isTurret(desc)

        if not turret then
            return
        end

        task.spawn(function()
            destroySentry(turret)
        end)
    end)
end

local function stopAggressiveWatch()

    sentryAggressiveEnabled = false
    processingTurrets = {}

    if sentryAggressiveConn then
        sentryAggressiveConn:Disconnect()
        sentryAggressiveConn = nil
    end
end

createToggle("Anti Torreta (Mas agresivo)", function(state)

    sentryAggressiveEnabled = state

    if state then
        startAggressiveWatch()
    else
        stopAggressiveWatch()
    end
end)
-- ============================================================
-- NO TORRETA / BOTÓN FLOTANTE
-- Reutiliza el comportamiento normal de Anti Torreta, no el modo agresivo.
-- ============================================================
do
    local LocalPlayer = Players.LocalPlayer
    local UserInputService = UIS
    local noTurretEnabled = Config.NoTurretEnabled == true
    local noTurretButtonGui = nil
    local noTurretFrame = nil
    local noTurretButton = nil
    local noTurretStroke = nil
    local noTurretGradient = nil
    local noTurretAccent = nil
    local noTurretLabel = nil
    local noTurretCorner = nil
    local noTurretCustomizerGui = nil
    local noTurretCustomizerConnections = {}
    local noTurretButtonConnections = {}

    local function configColor(key, fallback)
        local raw = Config[key]
        if type(raw) == "table" and #raw >= 3 then
            local r, g, b = tonumber(raw[1]), tonumber(raw[2]), tonumber(raw[3])
            if r and g and b then
                return Color3.fromRGB(
                    math.clamp(math.floor(r + 0.5), 0, 255),
                    math.clamp(math.floor(g + 0.5), 0, 255),
                    math.clamp(math.floor(b + 0.5), 0, 255)
                )
            end
        end
        return fallback
    end

    local noTurretStyle = Config.NoTurretStyle == "Minimal" and "Minimal" or "Professional"
    local allowedTurretShapes = {Rounded = true, Soft = true, Square = true, Circle = true, Pill = true, Oval = true}
    local noTurretShape = allowedTurretShapes[Config.NoTurretShape] and Config.NoTurretShape or "Rounded"
    local noTurretScale = tonumber(Config.NoTurretScale) or 1
    if noTurretScale ~= noTurretScale or noTurretScale <= 0 or noTurretScale == math.huge then noTurretScale = 1 end
    noTurretScale = math.clamp(noTurretScale, 0.5, 3)
    local noTurretColor = configColor("NoTurretColor", Color3.fromRGB(255, 55, 83))
    local noTurretTextColor = configColor("NoTurretTextColor", Color3.fromRGB(255, 255, 255))
    local noTurretText = tostring(Config.NoTurretText or "NO TORRETA"):gsub("[%c]", "")
    noTurretText = string.sub(noTurretText, 1, 18)
    if noTurretText == "" then noTurretText = "NO TORRETA" end
    local noTurretTextSize = math.clamp(tonumber(Config.NoTurretTextSize) or 10, 7, 26)
    local noTurretBorderEnabled = Config.NoTurretBorderEnabled ~= false
    local noTurretBorderThickness = math.clamp(tonumber(Config.NoTurretBorderThickness) or 1.6, 0, 5)
    local noTurretAccentEnabled = Config.NoTurretAccentEnabled ~= false
    local noTurretPosition = UDim2.new(0.80, 0, 0.72, 0)
    do
        local pos = Config.NoTurretButtonPos
        if type(pos) == "table" and #pos >= 4 then
            local xs, xo, ys, yo = tonumber(pos[1]), tonumber(pos[2]), tonumber(pos[3]), tonumber(pos[4])
            if xs and xo and ys and yo then
                noTurretPosition = UDim2.new(xs, xo, ys, yo)
            end
        end
    end

    local function persistNoTurretSettings()
        Config.NoTurretEnabled = noTurretEnabled
        Config.NoTurretStyle = noTurretStyle
        Config.NoTurretShape = noTurretShape
        Config.NoTurretScale = noTurretScale
        Config.NoTurretColor = {
            math.floor(noTurretColor.R * 255 + 0.5),
            math.floor(noTurretColor.G * 255 + 0.5),
            math.floor(noTurretColor.B * 255 + 0.5)
        }
        Config.NoTurretTextColor = {
            math.floor(noTurretTextColor.R * 255 + 0.5),
            math.floor(noTurretTextColor.G * 255 + 0.5),
            math.floor(noTurretTextColor.B * 255 + 0.5)
        }
        Config.NoTurretText = noTurretText
        Config.NoTurretTextSize = noTurretTextSize
        Config.NoTurretBorderEnabled = noTurretBorderEnabled
        Config.NoTurretBorderThickness = noTurretBorderThickness
        Config.NoTurretAccentEnabled = noTurretAccentEnabled
        Config.NoTurretButtonPos = {
            noTurretPosition.X.Scale, noTurretPosition.X.Offset,
            noTurretPosition.Y.Scale, noTurretPosition.Y.Offset
        }
        saveConfig()
    end

    local function noTurretDarken(color, amount)
        local h, sat, value = Color3.toHSV(color)
        return Color3.fromHSV(h, sat, math.clamp(value * amount, 0, 1))
    end

    local function applyNoTurretAppearance()
        if not noTurretFrame or not noTurretFrame.Parent then return end
        local isCircle = noTurretShape == "Circle"
        local isOval = noTurretShape == "Oval"
        if isCircle then
            noTurretFrame.Size = UDim2.fromOffset(52, 52)
            noTurretCorner.CornerRadius = UDim.new(1, 0)
        else
            noTurretFrame.Size = isOval and UDim2.fromOffset(96, 44)
                or (noTurretStyle == "Minimal" and UDim2.fromOffset(104, 36) or UDim2.fromOffset(145, 46))
            if noTurretShape == "Square" then
                noTurretCorner.CornerRadius = UDim.new(0, 3)
            elseif noTurretShape == "Soft" then
                noTurretCorner.CornerRadius = UDim.new(0, 15)
            elseif noTurretShape == "Pill" or isOval then
                noTurretCorner.CornerRadius = UDim.new(1, 0)
            else
                noTurretCorner.CornerRadius = UDim.new(0, 11)
            end
        end
        local scale = noTurretFrame:FindFirstChild("NoTurretUIScale")
        if scale then scale.Scale = noTurretScale end
        noTurretFrame.BackgroundColor3 = noTurretStyle == "Minimal"
            and (noTurretEnabled and Color3.fromRGB(211, 22, 45) or Color3.fromRGB(0, 0, 0))
            or noTurretDarken(noTurretColor, noTurretEnabled and 0.52 or 0.30)
        noTurretFrame.BackgroundTransparency = 0
        noTurretStroke.Enabled = noTurretBorderEnabled
        noTurretStroke.Thickness = noTurretBorderThickness
        noTurretStroke.Transparency = noTurretBorderEnabled and 0.06 or 1
        noTurretStroke.Color = noTurretStyle == "Minimal" and noTurretColor or noTurretColor
        noTurretGradient.Enabled = noTurretStyle == "Professional"
        noTurretGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, noTurretDarken(noTurretColor, 0.45)),
            ColorSequenceKeypoint.new(0.48, noTurretColor),
            ColorSequenceKeypoint.new(1, noTurretDarken(noTurretColor, 0.65))
        })
        noTurretAccent.Visible = noTurretAccentEnabled and noTurretShape ~= "Circle"
        noTurretAccent.BackgroundColor3 = noTurretColor
        noTurretLabel.Text = isCircle and "T" or noTurretText
        noTurretLabel.TextColor3 = noTurretTextColor
        noTurretLabel.TextSize = noTurretTextSize
        noTurretLabel.Font = noTurretStyle == "Minimal" and Enum.Font.GothamBold or Enum.Font.GothamBlack
        noTurretLabel.TextTruncate = Enum.TextTruncate.AtEnd
        if noTurretEnabled then
            noTurretLabel.TextStrokeColor3 = Color3.fromRGB(60, 0, 10)
            noTurretLabel.TextStrokeTransparency = 0.3
        else
            noTurretLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
            noTurretLabel.TextStrokeTransparency = noTurretStyle == "Minimal" and 0.35 or 0.55
        end
    end

    local function setNoTurretEnabled(state, shouldPersist)
        noTurretEnabled = state == true
        noTurretEnabledShared = noTurretEnabled

        if noTurretEnabled or antiTurretToggleEnabled then
            sentryEnabled = true
            startSentryWatch()
        else
            stopSentryWatch()
        end

        if noTurretButtonGui and noTurretButtonGui.Parent then
            noTurretButtonGui.Enabled = noTurretEnabled
        end
        applyNoTurretAppearance()
        if updateNoTurretSectionCard then updateNoTurretSectionCard(noTurretEnabled) end
        if shouldPersist ~= false then persistNoTurretSettings() end
    end

    local function createNoTurretButton()
        if noTurretButtonGui and noTurretButtonGui.Parent then return end
        local screenGui = Instance.new("ScreenGui")
        screenGui.Name = "TokitoNoTurretFloating"
        screenGui.ResetOnSpawn = false
        screenGui.IgnoreGuiInset = true
        screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        screenGui.DisplayOrder = 1000007
        screenGui.Enabled = noTurretEnabled
        local parent
        pcall(function() parent = gethui() end)
        if not parent then parent = game:GetService("CoreGui") end
        screenGui.Parent = parent
        noTurretButtonGui = screenGui

        local frame = Instance.new("Frame")
        frame.Name = "NoTurretFloat"
        frame.AnchorPoint = Vector2.new(0.5, 0.5)
        frame.Position = noTurretPosition
        frame.Size = UDim2.fromOffset(145, 46)
        frame.BackgroundColor3 = Color3.fromRGB(30, 10, 18)
        frame.BorderSizePixel = 0
        frame.Active = true
        frame.Parent = screenGui
        noTurretFrame = frame
        noTurretCorner = Instance.new("UICorner", frame)
        noTurretCorner.CornerRadius = UDim.new(0, 11)
        noTurretStroke = Instance.new("UIStroke", frame)
        noTurretStroke.Thickness = noTurretBorderThickness
        noTurretStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        noTurretGradient = Instance.new("UIGradient", frame)
        noTurretGradient.Rotation = 24
        local scale = Instance.new("UIScale", frame)
        scale.Name = "NoTurretUIScale"
        scale.Scale = noTurretScale
        noTurretAccent = Instance.new("Frame", frame)
        noTurretAccent.Name = "Accent"
        noTurretAccent.Size = UDim2.new(0, 3, 1, -12)
        noTurretAccent.Position = UDim2.new(0, 5, 0, 6)
        noTurretAccent.BorderSizePixel = 0
        noTurretAccent.BackgroundColor3 = noTurretColor
        Instance.new("UICorner", noTurretAccent).CornerRadius = UDim.new(1, 0)
        noTurretButton = Instance.new("TextButton", frame)
        noTurretButton.Name = "Toggle"
        noTurretButton.Size = UDim2.fromScale(1, 1)
        noTurretButton.Position = UDim2.fromScale(0, 0)
        noTurretButton.BackgroundTransparency = 1
        noTurretButton.BorderSizePixel = 0
        noTurretButton.Text = ""
        noTurretButton.AutoButtonColor = false
        noTurretButton.Active = true
        noTurretLabel = Instance.new("TextLabel", noTurretButton)
        noTurretLabel.Name = "ButtonLabel"
        noTurretLabel.BackgroundTransparency = 1
        noTurretLabel.Position = UDim2.new(0, 10, 0, 0)
        noTurretLabel.Size = UDim2.new(1, -20, 1, 0)
        noTurretLabel.Text = noTurretText
        noTurretLabel.TextColor3 = noTurretTextColor
        noTurretLabel.Font = Enum.Font.GothamBlack
        noTurretLabel.TextSize = noTurretTextSize
        noTurretLabel.TextWrapped = false
        noTurretLabel.Active = false

        local dragging, moved, dragStart, startPosition, activeInput = false, false, nil, nil, nil
        local suppressClick = false
        local MOVE_THRESHOLD = 8
        local function pointerInput(input)
            return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
        end
        local function beginDrag(input)
            if not pointerInput(input) then return end
            dragging, moved = true, false
            dragStart = input.Position
            startPosition = frame.Position
            activeInput = input
        end
        local function updateDrag(input)
            if not dragging or not dragStart or not startPosition or not activeInput then return end
            if activeInput.UserInputType == Enum.UserInputType.Touch and input ~= activeInput then return end
            local delta = input.Position - dragStart
            if not moved and (math.abs(delta.X) > MOVE_THRESHOLD or math.abs(delta.Y) > MOVE_THRESHOLD) then
                moved = true
                suppressClick = true
            end
            if moved then
                frame.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X,
                    startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
                noTurretPosition = frame.Position
            end
        end
        frame.InputBegan:Connect(beginDrag)
        noTurretButton.InputBegan:Connect(beginDrag)
        table.insert(noTurretButtonConnections, UserInputService.InputChanged:Connect(function(input)
            if not dragging or not activeInput then return end
            if activeInput.UserInputType == Enum.UserInputType.MouseButton1 and input.UserInputType == Enum.UserInputType.MouseMovement then
                updateDrag(input)
            elseif activeInput.UserInputType == Enum.UserInputType.Touch and input == activeInput then
                updateDrag(input)
            end
        end))
        table.insert(noTurretButtonConnections, UserInputService.TouchMoved:Connect(function(input)
            if dragging and activeInput == input then updateDrag(input) end
        end))
        table.insert(noTurretButtonConnections, UserInputService.InputEnded:Connect(function(input)
            if not dragging or not activeInput then return end
            if input ~= activeInput and activeInput.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
            local didMove = moved
            dragging, activeInput = false, nil
            if didMove then
                persistNoTurretSettings()
                task.delay(0.24, function() suppressClick = false end)
            end
        end))
        noTurretButton.Activated:Connect(function()
            if suppressClick then return end
            setNoTurretEnabled(not noTurretEnabled)
        end)
        noTurretFrame = frame
        applyNoTurretAppearance()
    end

    -- ------------------------------------------------------------
    -- PERSONALIZADOR PROPIO: mismas opciones visuales que Defender,
    -- sin lista ni controles para añadir/quitar ítems.
    -- ------------------------------------------------------------
    local function closeNoTurretCustomizer()
        for _, connection in ipairs(noTurretCustomizerConnections) do
            pcall(function() connection:Disconnect() end)
        end
        table.clear(noTurretCustomizerConnections)
        if noTurretCustomizerGui then
            pcall(function() noTurretCustomizerGui:Destroy() end)
            noTurretCustomizerGui = nil
        end
    end

    local function makeNoTurretCustomizer()
        if noTurretCustomizerGui and noTurretCustomizerGui.Parent then return end
        local screenGui = Instance.new("ScreenGui")
        screenGui.Name = "NoTurretCustomizer"
        screenGui.ResetOnSpawn = false
        screenGui.IgnoreGuiInset = true
        screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        screenGui.DisplayOrder = 1000008
        local parent
        pcall(function() parent = gethui() end)
        if not parent then parent = game:GetService("CoreGui") end
        screenGui.Parent = parent
        noTurretCustomizerGui = screenGui

        local window = Instance.new("Frame", screenGui)
        window.Name = "NoTurretStudio"
        window.Size = UDim2.fromOffset(348, 508)
        window.AnchorPoint = Vector2.new(0.5, 0.5)
        window.Position = UDim2.fromScale(0.5, 0.5)
        window.BackgroundColor3 = Color3.fromRGB(5, 13, 27)
        window.BorderSizePixel = 0
        window.Active = true
        Instance.new("UICorner", window).CornerRadius = UDim.new(0, 18)
        local outerStroke = Instance.new("UIStroke", window)
        outerStroke.Thickness = 2
        outerStroke.Transparency = 0.04
        outerStroke.Color = Color3.fromRGB(255, 63, 91)
        local outerGradient = Instance.new("UIGradient", outerStroke)
        outerGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 57, 92)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 192, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 57, 92))
        })
        local panelGradient = Instance.new("UIGradient", window)
        panelGradient.Rotation = 90
        panelGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(18, 26, 47)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 10, 23))
        })
        local header = Instance.new("Frame", window)
        header.Size = UDim2.new(1, 0, 0, 51)
        header.BackgroundColor3 = Color3.fromRGB(52, 18, 35)
        header.BorderSizePixel = 0
        Instance.new("UICorner", header).CornerRadius = UDim.new(0, 17)
        local headerGradient = Instance.new("UIGradient", header)
        headerGradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(97, 24, 48)),
            ColorSequenceKeypoint.new(0.55, Color3.fromRGB(24, 32, 53)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(6, 24, 43))
        })
        local title = Instance.new("TextLabel", header)
        title.BackgroundTransparency = 1
        title.Position = UDim2.new(0, 13, 0, 6)
        title.Size = UDim2.new(1, -65, 0, 23)
        title.Text = "NO TORRETA STUDIO"
        title.TextColor3 = Color3.fromRGB(255, 247, 249)
        title.Font = Enum.Font.GothamBlack
        title.TextSize = 12
        title.TextXAlignment = Enum.TextXAlignment.Left
        local subtitle = Instance.new("TextLabel", header)
        subtitle.BackgroundTransparency = 1
        subtitle.Position = UDim2.new(0, 13, 0, 30)
        subtitle.Size = UDim2.new(1, -65, 0, 14)
        subtitle.Text = "APARIENCIA DEL BOTÓN FLOTANTE"
        subtitle.TextColor3 = Color3.fromRGB(237, 151, 176)
        subtitle.Font = Enum.Font.GothamMedium
        subtitle.TextSize = 8
        subtitle.TextXAlignment = Enum.TextXAlignment.Left
        local close = Instance.new("TextButton", header)
        close.Size = UDim2.fromOffset(32, 32)
        close.Position = UDim2.new(1, -41, 0.5, -16)
        close.BackgroundColor3 = Color3.fromRGB(92, 26, 45)
        close.BorderSizePixel = 0
        close.AutoButtonColor = false
        close.Text = "×"
        close.TextColor3 = Color3.fromRGB(255, 246, 249)
        close.Font = Enum.Font.GothamBlack
        close.TextSize = 18
        Instance.new("UICorner", close).CornerRadius = UDim.new(0, 10)
        close.Activated:Connect(closeNoTurretCustomizer)

        local body = Instance.new("ScrollingFrame", window)
        body.Name = "Options"
        body.Size = UDim2.new(1, -14, 1, -60)
        body.Position = UDim2.new(0, 7, 0, 56)
        body.BackgroundTransparency = 1
        body.BorderSizePixel = 0
        body.ScrollBarThickness = 3
        body.ScrollBarImageColor3 = Color3.fromRGB(255, 72, 99)
        body.ScrollingDirection = Enum.ScrollingDirection.Y
        body.AutomaticCanvasSize = Enum.AutomaticSize.Y
        body.CanvasSize = UDim2.new()
        local bodyPadding = Instance.new("UIPadding", body)
        bodyPadding.PaddingLeft = UDim.new(0, 2)
        bodyPadding.PaddingRight = UDim.new(0, 2)
        bodyPadding.PaddingBottom = UDim.new(0, 8)
        local bodyLayout = Instance.new("UIListLayout", body)
        bodyLayout.Padding = UDim.new(0, 7)
        bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
        bodyLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center

        local function makeCard(height, heading, hint)
            local card = Instance.new("Frame", body)
            card.Size = UDim2.new(1, -4, 0, height)
            card.BackgroundColor3 = Color3.fromRGB(13, 22, 40)
            card.BorderSizePixel = 0
            Instance.new("UICorner", card).CornerRadius = UDim.new(0, 11)
            local stroke = Instance.new("UIStroke", card)
            stroke.Thickness = 0.9
            stroke.Transparency = 0.28
            stroke.Color = Color3.fromRGB(146, 50, 83)
            local h = Instance.new("TextLabel", card)
            h.BackgroundTransparency = 1
            h.Position = UDim2.new(0, 10, 0, 5)
            h.Size = UDim2.new(1, -20, 0, 15)
            h.Text = heading
            h.TextColor3 = Color3.fromRGB(247, 249, 255)
            h.Font = Enum.Font.GothamBold
            h.TextSize = 9
            h.TextXAlignment = Enum.TextXAlignment.Left
            local sub = Instance.new("TextLabel", card)
            sub.BackgroundTransparency = 1
            sub.Position = UDim2.new(0, 10, 0, 21)
            sub.Size = UDim2.new(1, -20, 0, 12)
            sub.Text = hint
            sub.TextColor3 = Color3.fromRGB(171, 183, 207)
            sub.Font = Enum.Font.Gotham
            sub.TextSize = 7
            sub.TextXAlignment = Enum.TextXAlignment.Left
            return card
        end
        local function makeButton(parentFrame, textValue, size, position)
            local button = Instance.new("TextButton", parentFrame)
            button.Size = size
            button.Position = position
            button.BackgroundColor3 = Color3.fromRGB(22, 34, 56)
            button.BorderSizePixel = 0
            button.AutoButtonColor = false
            button.Text = textValue
            button.TextColor3 = Color3.fromRGB(224, 235, 249)
            button.Font = Enum.Font.GothamBold
            button.TextSize = 8
            Instance.new("UICorner", button).CornerRadius = UDim.new(0, 8)
            local stroke = Instance.new("UIStroke", button)
            stroke.Thickness = 0.8
            stroke.Transparency = 0.42
            stroke.Color = Color3.fromRGB(103, 81, 125)
            return button
        end
        local function makeInput(parentFrame, placeholder, size, position, value)
            local input = Instance.new("TextBox", parentFrame)
            input.Size = size
            input.Position = position
            input.BackgroundColor3 = Color3.fromRGB(5, 13, 28)
            input.BorderSizePixel = 0
            input.ClearTextOnFocus = false
            input.PlaceholderText = placeholder
            input.Text = value or ""
            input.TextColor3 = Color3.fromRGB(244, 248, 255)
            input.PlaceholderColor3 = Color3.fromRGB(140, 157, 185)
            input.Font = Enum.Font.GothamMedium
            input.TextSize = 10
            input.TextXAlignment = Enum.TextXAlignment.Center
            Instance.new("UICorner", input).CornerRadius = UDim.new(0, 7)
            local stroke = Instance.new("UIStroke", input)
            stroke.Thickness = 0.8
            stroke.Transparency = 0.5
            stroke.Color = Color3.fromRGB(95, 106, 141)
            return input
        end
        local function colorToHex(color)
            return string.format("#%02X%02X%02X", math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5))
        end
        local function parseHex(value)
            local hex = tostring(value or ""):gsub("#", "")
            if #hex ~= 6 or not hex:match("^%x%x%x%x%x%x$") then return nil end
            return Color3.fromRGB(tonumber(hex:sub(1, 2), 16), tonumber(hex:sub(3, 4), 16), tonumber(hex:sub(5, 6), 16))
        end
        local controls = {}
        local function refreshInputs()
            if controls.buttonColor then controls.buttonColor.Text = colorToHex(noTurretColor) end
            if controls.textColor then controls.textColor.Text = colorToHex(noTurretTextColor) end
            if controls.labelText then controls.labelText.Text = noTurretText end
            if controls.textSize then controls.textSize.Text = tostring(noTurretTextSize) end
            if controls.scale then controls.scale.Text = tostring(math.floor(noTurretScale * 100 + 0.5)) .. "%" end
            if controls.border then controls.border.Text = noTurretBorderEnabled and "BORDE: ON" or "BORDE: OFF"; controls.border.BackgroundColor3 = noTurretBorderEnabled and Color3.fromRGB(90, 32, 58) or Color3.fromRGB(22, 34, 56) end
            if controls.accent then controls.accent.Text = noTurretAccentEnabled and "LÍNEA: ON" or "LÍNEA: OFF"; controls.accent.BackgroundColor3 = noTurretAccentEnabled and Color3.fromRGB(90, 32, 58) or Color3.fromRGB(22, 34, 56) end
            if controls.thickness then controls.thickness.Text = string.format("GROSOR %.1f", noTurretBorderThickness) end
            if controls.stylePro then controls.stylePro.BackgroundColor3 = noTurretStyle == "Professional" and Color3.fromRGB(118, 32, 64) or Color3.fromRGB(22, 34, 56) end
            if controls.styleMinimal then controls.styleMinimal.BackgroundColor3 = noTurretStyle == "Minimal" and Color3.fromRGB(118, 32, 64) or Color3.fromRGB(22, 34, 56) end
            for shape, button in pairs(controls.shapeButtons or {}) do
                button.BackgroundColor3 = noTurretShape == shape and Color3.fromRGB(118, 32, 64) or Color3.fromRGB(22, 34, 56)
            end
        end
        local function commitAppearance()
            persistNoTurretSettings()
            applyNoTurretAppearance()
            refreshInputs()
        end

        local styleCard = makeCard(74, "ESTILO", "Profesional con degradado o minimalista negro/rojo")
        controls.stylePro = makeButton(styleCard, "PROFESIONAL", UDim2.new(0.5, -15, 0, 30), UDim2.new(0, 10, 0, 40))
        controls.styleMinimal = makeButton(styleCard, "MINIMALISTA", UDim2.new(0.5, -15, 0, 30), UDim2.new(0.5, 5, 0, 40))
        controls.stylePro.Activated:Connect(function() noTurretStyle = "Professional"; commitAppearance() end)
        controls.styleMinimal.Activated:Connect(function() noTurretStyle = "Minimal"; commitAppearance() end)

        local shapeCard = makeCard(129, "FORMA", "Seis variantes de borde")
        controls.shapeButtons = {}
        local shapeOptions = {
            {"REDONDEADA", "Rounded"}, {"SOFT", "Soft"}, {"CUADRADA", "Square"},
            {"CIRCULAR", "Circle"}, {"PÍLDORA", "Pill"}, {"OVALADA", "Oval"}
        }
        for i, option in ipairs(shapeOptions) do
            local row = i > 3 and 1 or 0
            local col = (i - 1) % 3
            local b = makeButton(shapeCard, option[1], UDim2.new(0.333, -8, 0, 31), UDim2.new(col / 3, col == 0 and 9 or 4, 0, 43 + row * 37))
            controls.shapeButtons[option[2]] = b
            b.Activated:Connect(function() noTurretShape = option[2]; commitAppearance() end)
        end

        local scaleCard = makeCard(86, "TAMAÑO", "100% = tamaño normal; se guarda automáticamente")
        controls.scale = makeInput(scaleCard, "100%", UDim2.fromOffset(104, 30), UDim2.new(0.5, -52, 0, 42), "100%")
        local scaleMinus = makeButton(scaleCard, "−", UDim2.fromOffset(33, 30), UDim2.new(0, 12, 0, 42))
        local scalePlus = makeButton(scaleCard, "+", UDim2.fromOffset(33, 30), UDim2.new(1, -45, 0, 42))
        local function applyScale(value)
            if not value or value ~= value or value <= 0 or value == math.huge then refreshInputs(); return end
            noTurretScale = math.clamp(value, 0.5, 3)
            commitAppearance()
        end
        scaleMinus.Activated:Connect(function() applyScale(noTurretScale * 0.9) end)
        scalePlus.Activated:Connect(function() applyScale(noTurretScale * 1.1) end)
        controls.scale.FocusLost:Connect(function()
            local value = tonumber(controls.scale.Text:gsub("%%", ""):gsub(",", "."))
            applyScale(value and value / 100 or nil)
        end)

        local borderCard = makeCard(112, "BORDE Y DETALLES", "Grosor del contorno y línea de acento")
        controls.border = makeButton(borderCard, "BORDE: ON", UDim2.fromOffset(106, 29), UDim2.new(0, 10, 0, 42))
        controls.thickness = makeButton(borderCard, "GROSOR 1.6", UDim2.fromOffset(100, 29), UDim2.new(0.5, -50, 0, 42))
        local thicknessMinus = makeButton(borderCard, "−", UDim2.fromOffset(27, 29), UDim2.new(1, -64, 0, 42))
        local thicknessPlus = makeButton(borderCard, "+", UDim2.fromOffset(27, 29), UDim2.new(1, -33, 0, 42))
        controls.accent = makeButton(borderCard, "LÍNEA: ON", UDim2.fromOffset(106, 25), UDim2.new(0, 10, 1, -29))
        controls.border.Activated:Connect(function() noTurretBorderEnabled = not noTurretBorderEnabled; commitAppearance() end)
        controls.accent.Activated:Connect(function() noTurretAccentEnabled = not noTurretAccentEnabled; commitAppearance() end)
        thicknessMinus.Activated:Connect(function() noTurretBorderThickness = math.max(0, noTurretBorderThickness - 0.5); commitAppearance() end)
        thicknessPlus.Activated:Connect(function() noTurretBorderThickness = math.min(5, noTurretBorderThickness + 0.5); commitAppearance() end)

        local appearanceCard = makeCard(205, "APARIENCIA", "Texto y colores personalizados")
        local buttonColorLabel = Instance.new("TextLabel", appearanceCard)
        buttonColorLabel.BackgroundTransparency = 1
        buttonColorLabel.Position = UDim2.new(0, 10, 0, 40)
        buttonColorLabel.Size = UDim2.fromOffset(65, 20)
        buttonColorLabel.Text = "COLOR"
        buttonColorLabel.TextColor3 = Color3.fromRGB(203, 213, 232)
        buttonColorLabel.Font = Enum.Font.GothamBold
        buttonColorLabel.TextSize = 8
        buttonColorLabel.TextXAlignment = Enum.TextXAlignment.Left
        controls.buttonColor = makeInput(appearanceCard, "#FF3753", UDim2.fromOffset(102, 28), UDim2.new(0, 80, 0, 37), colorToHex(noTurretColor))
        local swatches = {
            {"ROJO", Color3.fromRGB(255, 55, 83)}, {"AZUL", Color3.fromRGB(0, 150, 255)},
            {"CYAN", Color3.fromRGB(0, 220, 255)}, {"MORADO", Color3.fromRGB(170, 70, 255)},
            {"VERDE", Color3.fromRGB(42, 224, 145)}
        }
        for i, swatch in ipairs(swatches) do
            local btn = makeButton(appearanceCard, swatch[1], UDim2.new(0.2, -7, 0, 24), UDim2.new((i - 1) * 0.2, 5, 0, 68))
            btn.TextSize = 6
            btn.BackgroundColor3 = noTurretDarken(swatch[2], 0.5)
            btn.Activated:Connect(function() noTurretColor = swatch[2]; commitAppearance() end)
        end
        local textColorLabel = Instance.new("TextLabel", appearanceCard)
        textColorLabel.BackgroundTransparency = 1
        textColorLabel.Position = UDim2.new(0, 10, 0, 98)
        textColorLabel.Size = UDim2.fromOffset(65, 20)
        textColorLabel.Text = "TEXTO"
        textColorLabel.TextColor3 = Color3.fromRGB(203, 213, 232)
        textColorLabel.Font = Enum.Font.GothamBold
        textColorLabel.TextSize = 8
        textColorLabel.TextXAlignment = Enum.TextXAlignment.Left
        controls.textColor = makeInput(appearanceCard, "#FFFFFF", UDim2.fromOffset(102, 26), UDim2.new(0, 80, 0, 94), colorToHex(noTurretTextColor))
        controls.labelText = makeInput(appearanceCard, "Texto del botón", UDim2.new(1, -90, 0, 27), UDim2.new(0, 10, 0, 128), noTurretText)
        controls.textSize = makeInput(appearanceCard, "10", UDim2.fromOffset(58, 27), UDim2.new(1, -68, 0, 128), tostring(noTurretTextSize))
        controls.buttonColor.FocusLost:Connect(function()
            local value = parseHex(controls.buttonColor.Text)
            if value then noTurretColor = value end
            commitAppearance()
        end)
        controls.textColor.FocusLost:Connect(function()
            local value = parseHex(controls.textColor.Text)
            if value then noTurretTextColor = value end
            commitAppearance()
        end)
        controls.labelText.FocusLost:Connect(function()
            local cleaned = tostring(controls.labelText.Text or ""):gsub("[%c]", "")
            cleaned = string.sub(cleaned, 1, 18)
            if cleaned ~= "" then noTurretText = cleaned end
            commitAppearance()
        end)
        controls.textSize.FocusLost:Connect(function()
            local value = tonumber(controls.textSize.Text)
            if value and value == value then noTurretTextSize = math.clamp(math.floor(value + 0.5), 7, 26) end
            commitAppearance()
        end)

        local resetCard = makeCard(55, "RESTABLECER", "Vuelve a la apariencia predeterminada")
        local reset = makeButton(resetCard, "RESTABLECER APARIENCIA", UDim2.new(1, -20, 0, 28), UDim2.new(0, 10, 0, 25))
        reset.Activated:Connect(function()
            noTurretStyle = "Professional"
            noTurretShape = "Rounded"
            noTurretScale = 1
            noTurretColor = Color3.fromRGB(255, 55, 83)
            noTurretTextColor = Color3.fromRGB(255, 255, 255)
            noTurretText = "NO TORRETA"
            noTurretTextSize = 10
            noTurretBorderEnabled = true
            noTurretBorderThickness = 1.6
            noTurretAccentEnabled = true
            commitAppearance()
        end)

        local viewportConnection
        local function fitWindow()
            local camera = Workspace.CurrentCamera
            if not camera then return end
            local viewport = camera.ViewportSize
            local scale = math.clamp(math.min((viewport.X - 20) / 348, (viewport.Y - 30) / 508, 1), 0.45, 1)
            local uiScale = window:FindFirstChildOfClass("UIScale")
            if not uiScale then uiScale = Instance.new("UIScale", window) end
            uiScale.Scale = scale
        end
        fitWindow()
        if Workspace.CurrentCamera then
            viewportConnection = Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitWindow)
            table.insert(noTurretCustomizerConnections, viewportConnection)
        end
        table.insert(noTurretCustomizerConnections, RunService.RenderStepped:Connect(function(dt)
            if window.Parent then
                outerGradient.Rotation = (outerGradient.Rotation + dt * 18) % 360
                headerGradient.Rotation = (headerGradient.Rotation + dt * 8) % 360
            end
        end))
        refreshInputs()
    end

    __TOKITO_ENV.__TokitoOpenNoTurretCustomizer = makeNoTurretCustomizer
    __TOKITO_ENV.__TokitoToggleNoTurret = function()
        setNoTurretEnabled(not noTurretEnabled)
    end

    createNoTurretButton()
    setNoTurretEnabled(noTurretEnabled, false)
    
    local previousCleanup = __TOKITO_ENV.__TokitoHubCleanup
    __TOKITO_ENV.__TokitoHubCleanup = function()
        setNoTurretEnabled(false, false)
        if not antiTurretToggleEnabled then
            stopSentryWatch()
        end
        closeNoTurretCustomizer()
        for _, connection in ipairs(noTurretButtonConnections) do
            pcall(function() connection:Disconnect() end)
        end
        table.clear(noTurretButtonConnections)
        if noTurretButtonGui then
            pcall(function() noTurretButtonGui:Destroy() end)
            noTurretButtonGui = nil
        end
        __TOKITO_ENV.__TokitoOpenNoTurretCustomizer = nil
        __TOKITO_ENV.__TokitoToggleNoTurret = nil
        pcall(function()
            if type(previousCleanup) == "function" then previousCleanup() end
        end)
    end
end

-- ============================================================
-- MULTIPLE EMPTY BASES ESP (Rojo, Texto "Empty Base" a distancia)
-- ============================================================
do
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local emptyESPEnabled = false
local emptyESPBillboards = {}
local emptyESPConnection = nil

-- Función para detectar si el texto indica base vacía (Múltiples idiomas y variantes)
local function isEmptyBase(text)
    if not text then return false end
    local lowerText = text:lower()
    
    local keywords = {
        "empty", 
        "vacía", 
        "vacia", 
        "unclaimed", 
        "libre", 
        "free", 
        "vacante", 
        "available"
    }
    
    for _, word in ipairs(keywords) do
        if lowerText:find(word, 1, true) then
            return true
        end
    end
    return false
end

-- Limpiar todos los ESP de bases vacías activos
local function clearEmptyESP()
    for plot, billboard in pairs(emptyESPBillboards) do
        pcall(function()
            if billboard then billboard:Destroy() end
        end)
    end
    table.clear(emptyESPBillboards)
end

-- Actualizar y crear los BillboardGuis en todas las bases vacías detectadas
local function updateEmptyESP()
    if not emptyESPEnabled then return end
    
    local plots = workspace:FindFirstChild("Plots")
    if not plots then return end

    local currentActivePlots = {}

    for _, plot in ipairs(plots:GetChildren()) do
        local sign = plot:FindFirstChild("PlotSign")
        if sign then
            local surfaceGui = sign:FindFirstChildWhichIsA("SurfaceGui", true)
            local label = surfaceGui and surfaceGui:FindFirstChildWhichIsA("TextLabel", true)
            
            if label and isEmptyBase(label.Text) then
                currentActivePlots[plot] = true
                
                -- Si no tiene un ESP creado, se lo creamos en rojo
                if not emptyESPBillboards[plot] or not emptyESPBillboards[plot].Parent then
                    local billboard = Instance.new("BillboardGui")
                    billboard.Name = "EmptyBaseESP_GUI"
                    billboard.Adornee = sign
                    billboard.Size = UDim2.new(0, 200, 0, 50)
                    billboard.StudsOffset = Vector3.new(0, 3, 0)
                    billboard.AlwaysOnTop = true
                    billboard.MaxDistance = math.huge
                    
                    local textLabel = Instance.new("TextLabel")
                    textLabel.Size = UDim2.new(1, 0, 1, 0)
                    textLabel.BackgroundTransparency = 1
                    textLabel.Text = "Empty Base"
                    textLabel.TextColor3 = Color3.fromRGB(255, 60, 60) -- Rojo brillante
                    textLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
                    textLabel.TextStrokeTransparency = 0
                    textLabel.Font = Enum.Font.GothamBold
                    textLabel.TextSize = 16
                    textLabel.Parent = billboard
                    
                    billboard.Parent = sign
                    emptyESPBillboards[plot] = billboard
                end
            end
        end
    end

    -- Remover ESP de bases que ya fueron reclamadas o eliminadas
    for plot, billboard in pairs(emptyESPBillboards) do
        if not currentActivePlots[plot] or not plot.Parent then
            pcall(function() billboard:Destroy() end)
            emptyESPBillboards[plot] = nil
        end
    end
end

-- Activar el sistema
local function startEmptyESP()
    emptyESPEnabled = true
    if emptyESPConnection then
        emptyESPConnection:Disconnect()
    end
    
    local counter = 0
    emptyESPConnection = RunService.Heartbeat:Connect(function()
        if not emptyESPEnabled then return end
        counter = counter + 1
        if counter >= 30 then -- Optimizado para ejecutarse cada ~0.5 segundos
            counter = 0
            pcall(updateEmptyESP)
        end
    end)
    
    pcall(updateEmptyESP)
end

-- Desactivar el sistema
local function stopEmptyESP()
    emptyESPEnabled = false
    if emptyESPConnection then
        emptyESPConnection:Disconnect()
        emptyESPConnection = nil
    end
    clearEmptyESP()
end

-- Integración con el Toggle del Hub
if type(createToggle) == "function" then
    createToggle("Empty Bases ESP", function(state)
        if state then
            startEmptyESP()
        else
            stopEmptyESP()
        end
    end)
end

end


-- ============================================================
-- ULTIMATE STABLE HUB MODULE (Icono Arriba, Nombre Abajo)
-- ============================================================
task.spawn(function()
    local success, err = pcall(function()
        local Players = game:GetService("Players")
        
        -- Obtener LocalPlayer de forma segura sin bloquear
        local LocalPlayer = Players.LocalPlayer
        local startTime = tick()
        while not LocalPlayer and (tick() - startTime) < 5 do
            task.wait(0.1)
            LocalPlayer = Players.LocalPlayer
        end
        if not LocalPlayer then return end

        -- Sistema seguro para registrar toggles
        local function registerToggle(name, callback)
            task.spawn(function()
                local timeout = 0
                while type(createToggle) ~= "function" and timeout < 50 do
                    task.wait(0.1)
                    timeout = timeout + 1
                end
                if type(createToggle) == "function" then
                    pcall(function()
                        createToggle(name, callback)
                    end)
                end
            end)
        end

        -- ==========================================
        -- 1. ITEMS ESP (Icono Arriba - Offset 4.4)
        -- ==========================================
        local itemsESPEnabled = false
        local playerBillboards = {}
        local itemESPLoopRunning = false

        local function getToolIcon(p)
            if not p or not p.Character then return "" end
            for _, o in ipairs(p.Character:GetChildren()) do
                if o and o:IsA("Tool") then
                    if o.TextureId and o.TextureId ~= "" then
                        return o.TextureId
                    else
                        local handle = o:FindFirstChild("Handle")
                        if handle then
                            if handle:IsA("MeshPart") and handle.TextureID and handle.TextureID ~= "" then
                                return handle.TextureID
                            else
                                for _, child in ipairs(handle:GetChildren()) do
                                    if child and (child:IsA("Texture") or child:IsA("Decal")) and child.Texture and child.Texture ~= "" then
                                        return child.Texture
                                    end
                                end
                            end
                        end
                    end
                end
            end
            return ""
        end

        local function clearItemsESP()
            for _, entry in pairs(playerBillboards) do
                if entry and entry.bb then
                    pcall(function() entry.bb:Destroy() end)
                end
            end
            table.clear(playerBillboards)
        end

        local function createOrRefreshItemsESP(plr)
            if not plr or plr == LocalPlayer then return end
            local char = plr.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")

            if not hrp then
                if playerBillboards[plr.UserId] then
                    pcall(function() playerBillboards[plr.UserId].bb:Destroy() end)
                    playerBillboards[plr.UserId] = nil
                end
                return
            end

            local entry = playerBillboards[plr.UserId]

            if not entry or not entry.bb or not entry.bb.Parent then
                local bb = Instance.new("BillboardGui")
                bb.Name = "ItemsESP_" .. tostring(plr.UserId)
                bb.Size = UDim2.new(0, 26, 0, 26)
                bb.Adornee = hrp
                bb.StudsOffset = Vector3.new(0, 7.5, 0) -- Icono ubicado arriba del nombre
                bb.AlwaysOnTop = true
                bb.LightInfluence = 0
                bb.ResetOnSpawn = false

                local iconImg = Instance.new("ImageLabel")
                iconImg.Name = "IconLabel"
                iconImg.Size = UDim2.new(1, 0, 1, 0)
                iconImg.BackgroundTransparency = 1
                iconImg.Image = ""
                iconImg.Visible = false
                iconImg.Parent = bb

                bb.Parent = hrp

                playerBillboards[plr.UserId] = {
                    bb = bb,
                    iconImg = iconImg,
                    player = plr
                }
            else
                entry.player = plr
            end
        end

        local function enableItemsESP()
            if itemsESPEnabled then return end
            itemsESPEnabled = true

            if itemESPLoopRunning then return end
            itemESPLoopRunning = true

            task.spawn(function()
                while itemsESPEnabled do
                    task.wait(0.4)

                    pcall(function()
                        for _, plr in ipairs(Players:GetPlayers()) do
                            if plr ~= LocalPlayer then
                                createOrRefreshItemsESP(plr)
                            end
                        end

                        for _, entry in pairs(playerBillboards) do
                            if entry and entry.bb and entry.bb.Parent and entry.player then
                                local icon = getToolIcon(entry.player)
                                if icon ~= "" then
                                    entry.iconImg.Image = icon
                                    entry.iconImg.Visible = true
                                else
                                    entry.iconImg.Visible = false
                                end
                            end
                        end
                    end)
                end

                clearItemsESP()
                itemESPLoopRunning = false
            end)
        end

        local function disableItemsESP()
            itemsESPEnabled = false
            clearItemsESP()
        end

        Players.PlayerRemoving:Connect(function(plr)
            if playerBillboards[plr.UserId] then
                pcall(function() playerBillboards[plr.UserId].bb:Destroy() end)
                playerBillboards[plr.UserId] = nil
            end
        end)

        registerToggle("Items Esp", function(state)
            if state then
                enableItemsESP()
            else
                disableItemsESP()
            end
        end)


-- ==========================================
-- AP ESP SYSTEM - OPTIMIZADO
-- SOLO MUESTRA JUGADORES CON AP
-- ==========================================

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

State = State or {}
Connections = Connections or {}
SharedState = SharedState or {}

local activeHighlights = {}
local activeBillboards = {}
local espConnections = {}

local APESPEnabled = false

-- ==========================================
-- LIMPIAR ESP DE UN JUGADOR
-- ==========================================

local function removeESP(targetPlayer)
    local char = targetPlayer.Character

    if char then
        local hl = char:FindFirstChild("AdminESP")
        if hl then
            hl:Destroy()
        end

        local head = char:FindFirstChild("Head")
        if head then
            local tag = head:FindFirstChild("AdminTag")
            if tag then
                tag:Destroy()
            end
        end
    end

    activeHighlights[targetPlayer] = nil
    activeBillboards[targetPlayer] = nil
end

-- ==========================================
-- DESCONECTAR EVENTOS
-- ==========================================

local function disconnectPlayerConnections(targetPlayer)
    local connections = espConnections[targetPlayer]

    if connections then
        for _, connection in ipairs(connections) do
            pcall(function()
                connection:Disconnect()
            end)
        end

        espConnections[targetPlayer] = nil
    end
end

-- ==========================================
-- DESACTIVAR TODO EL ESP
-- ==========================================

local function disableAPESP()
    for player in pairs(activeHighlights) do
        removeESP(player)
    end

    for player in pairs(activeBillboards) do
        removeESP(player)
    end

    -- Limpieza adicional
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local char = player.Character

            local hl = char:FindFirstChild("AdminESP")
            if hl then
                hl:Destroy()
            end

            local head = char:FindFirstChild("Head")
            if head then
                local tag = head:FindFirstChild("AdminTag")
                if tag then
                    tag:Destroy()
                end
            end
        end
    end
end

-- ==========================================
-- CREAR ESP
-- ==========================================

local function createESP(targetPlayer)
    if not APESPEnabled then
        return
    end

    local char = targetPlayer.Character

    if not char or targetPlayer == LocalPlayer then
        return
    end

    -- Solo permitir AP
    if targetPlayer:GetAttribute("AdminCommands") ~= true then
        removeESP(targetPlayer)
        return
    end

    -- Eliminar ESP anterior
    removeESP(targetPlayer)

    -- ==========================================
    -- HIGHLIGHT
    -- ==========================================

    local hl = Instance.new("Highlight")
    hl.Name = "AdminESP"

    hl.FillColor = Color3.fromRGB(80, 80, 80)
    hl.OutlineColor = Color3.fromRGB(100, 100, 100)

    hl.FillTransparency = 0.5
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop

    hl.Parent = char

    activeHighlights[targetPlayer] = hl

    -- ==========================================
    -- TAG
    -- ==========================================

    local head = char:FindFirstChild("Head")

    if not head then
        return
    end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "AdminTag"
    billboard.AlwaysOnTop = true

    billboard.Size = UDim2.new(0, 45, 0, 16)
    billboard.StudsOffset = Vector3.new(0, 3.2, 0)

    billboard.Parent = head

    activeBillboards[targetPlayer] = billboard

    -- ==========================================
    -- FRAME
    -- ==========================================

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, 0)

    frame.BackgroundTransparency = 0.15
    frame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)

    frame.Parent = billboard

    local uiCorner = Instance.new("UICorner")
    uiCorner.CornerRadius = UDim.new(0, 4)
    uiCorner.Parent = frame

    -- ==========================================
    -- GRADIENT
    -- ==========================================

    local gradient = Instance.new("UIGradient")

    gradient.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(
            0,
            Color3.fromRGB(30, 30, 35)
        ),

        ColorSequenceKeypoint.new(
            0.5,
            Color3.fromRGB(40, 40, 45)
        ),

        ColorSequenceKeypoint.new(
            1,
            Color3.fromRGB(30, 30, 35)
        )
    }

    gradient.Rotation = 90
    gradient.Parent = frame

    -- ==========================================
    -- BORDE
    -- ==========================================

    local stroke = Instance.new("UIStroke")

    stroke.Color = Color3.fromRGB(150, 150, 150)
    stroke.Thickness = 0.7
    stroke.Transparency = 0.35

    stroke.Parent = frame

    -- ==========================================
    -- TEXTO
    -- ==========================================

    local label = Instance.new("TextLabel")

    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1

    -- SOLO AP
    label.Text = "AP"

    label.TextColor3 = Color3.fromRGB(200, 200, 200)

    label.TextStrokeTransparency = 0.4
    label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)

    label.Font = Enum.Font.GothamBold
    label.TextSize = 7

    label.TextXAlignment = Enum.TextXAlignment.Center
    label.TextYAlignment = Enum.TextYAlignment.Center

    label.Parent = frame

    -- ==========================================
    -- GLOW
    -- ==========================================

    local glowStroke = Instance.new("UIStroke")

    glowStroke.Color = Color3.fromRGB(150, 150, 150)
    glowStroke.Thickness = 1
    glowStroke.Transparency = 0.75
    glowStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    glowStroke.Parent = frame
end

-- ==========================================
-- COMPROBAR JUGADOR
-- ==========================================

local function checkPlayerESP(targetPlayer)
    if targetPlayer == LocalPlayer then
        return
    end

    -- Si el toggle está apagado
    if not APESPEnabled then
        removeESP(targetPlayer)
        return
    end

    -- Si no tiene personaje
    if not targetPlayer.Character then
        removeESP(targetPlayer)
        return
    end

    -- ==========================================
    -- COMPROBAR AP
    -- ==========================================

    local isAdmin =
        targetPlayer:GetAttribute("AdminCommands") == true

    -- Si NO tiene AP, no hacer absolutamente nada
    if not isAdmin then
        removeESP(targetPlayer)
        return
    end

    -- Si tiene AP, crear ESP
    createESP(targetPlayer)
end

-- ==========================================
-- CONFIGURAR JUGADOR
-- ==========================================

local function setupPlayerESP(targetPlayer)
    if targetPlayer == LocalPlayer then
        return
    end

    -- Evitar conexiones duplicadas
    disconnectPlayerConnections(targetPlayer)

    local connections = {}

    -- ==========================================
    -- CHARACTER ADDED
    -- ==========================================

    table.insert(
        connections,
        targetPlayer.CharacterAdded:Connect(function()
            task.wait(0.5)

            if APESPEnabled then
                checkPlayerESP(targetPlayer)
            end
        end)
    )

    -- ==========================================
    -- CHARACTER REMOVING
    -- ==========================================

    table.insert(
        connections,
        targetPlayer.CharacterRemoving:Connect(function()
            removeESP(targetPlayer)
        end)
    )

    -- ==========================================
    -- AP ATTRIBUTE CAMBIADO
    -- ==========================================

    table.insert(
        connections,
        targetPlayer:GetAttributeChangedSignal("AdminCommands"):Connect(function()

            -- Si pierde AP, se elimina inmediatamente
            if not APESPEnabled then
                removeESP(targetPlayer)
                return
            end

            checkPlayerESP(targetPlayer)
        end)
    )

    espConnections[targetPlayer] = connections

    -- Comprobar si ya tiene personaje
    if APESPEnabled and targetPlayer.Character then
        checkPlayerESP(targetPlayer)
    end
end

-- ==========================================
-- PREPARAR JUGADORES ACTUALES
-- ==========================================

for _, player in ipairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        setupPlayerESP(player)
    end
end

-- ==========================================
-- NUEVOS JUGADORES
-- ==========================================

Players.PlayerAdded:Connect(function(player)
    if player == LocalPlayer then
        return
    end

    setupPlayerESP(player)

    if APESPEnabled then
        task.spawn(function()
            task.wait(0.5)
            checkPlayerESP(player)
        end)
    end
end)

-- ==========================================
-- JUGADOR SALE
-- ==========================================

Players.PlayerRemoving:Connect(function(player)
    removeESP(player)
    disconnectPlayerConnections(player)

    activeHighlights[player] = nil
    activeBillboards[player] = nil
end)

-- ==========================================
-- AP ESP TOGGLE
-- ==========================================

createToggle("AP ESP", function(state)

    APESPEnabled = state
    State.APESPEnabled = state

    if state then

        -- Activar para jugadores actuales
        for _, player in ipairs(Players:GetPlayers()) do

            if player ~= LocalPlayer then

                task.spawn(function()
                    checkPlayerESP(player)
                end)

            end

        end

    else

        -- Apagar y limpiar todo
        disableAPESP()

    end
end)
-- ============================================================
        -- ==========================================
        -- 2. PLAYER ESP (Nombre Abajo - Offset 2.8)
        -- ==========================================
        local playerESPEnabled = false
        local playerHighlights = {}
        local playerNameLabels = {}
        local characterConnections = {}
        local playerAddedConnection = nil

        -- Variable global para saber a quién targetea el ESP específico
        _G.SpecificESP_SelectedPlayer = nil 

        local function addGradient(obj)
            local gradient = Instance.new("UIGradient")
            gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 170, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
            })
            gradient.Parent = obj
        end

        local function clearPlayerESP()
            for _, highlight in pairs(playerHighlights) do
                pcall(function() highlight:Destroy() end)
            end
            playerHighlights = {}

            for _, label in pairs(playerNameLabels) do
                pcall(function() label:Destroy() end)
            end
            playerNameLabels = {}
        end

        local function removePlayerESP(otherPlayer)
            if playerHighlights[otherPlayer] then
                pcall(function() playerHighlights[otherPlayer]:Destroy() end)
                playerHighlights[otherPlayer] = nil
            end

            if playerNameLabels[otherPlayer] then
                pcall(function() playerNameLabels[otherPlayer]:Destroy() end)
                playerNameLabels[otherPlayer] = nil
            end
        end

        local function addESPToPlayer(otherPlayer)
            local Players = game:GetService("Players")
            local LocalPlayer = Players.LocalPlayer
            if not playerESPEnabled or otherPlayer == LocalPlayer then return end
            
            -- EVITAR DUPLICACIÓN: Si tiene el ESP rojo específico, cancelamos este
            if _G.SpecificESP_SelectedPlayer == otherPlayer then return end

            local character = otherPlayer.Character
            if not character then return end

            removePlayerESP(otherPlayer)

            local highlight = Instance.new("Highlight")
            highlight.Name = "PlayerESP"
            highlight.Adornee = character
            highlight.FillColor = Color3.fromRGB(140, 100, 200)
            highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            highlight.Parent = character

            playerHighlights[otherPlayer] = highlight

            local hrp = character:WaitForChild("HumanoidRootPart", 5)

            if hrp then
                local billboard = Instance.new("BillboardGui")
                billboard.Name = "PlayerESPLabel"
                billboard.Adornee = hrp
                billboard.Size = UDim2.new(0, 200, 0, 40)
                billboard.StudsOffset = Vector3.new(0, 2.8, 0)
                billboard.AlwaysOnTop = true
                billboard.MaxDistance = math.huge
                billboard.Parent = hrp

                local label = Instance.new("TextLabel")
                label.Size = UDim2.new(1, 0, 1, 0)
                label.BackgroundTransparency = 1
                label.Text = otherPlayer.DisplayName
                label.TextColor3 = Color3.new(1, 1, 1)
                label.TextStrokeTransparency = 0
                label.Font = Enum.Font.GothamBold
                label.TextSize = 15
                label.Parent = billboard

                addGradient(label)

                playerNameLabels[otherPlayer] = billboard
            end
        end

        -- Funciones globales para que el ESP Específico las pueda llamar
        _G.RemoveGeneralESP = removePlayerESP
        _G.AddGeneralESP = addESPToPlayer
        _G.IsGeneralESPEnabled = function() return playerESPEnabled end

        local function setupPlayer(plr)
            local LocalPlayer = game:GetService("Players").LocalPlayer
            if plr == LocalPlayer then return end

            if characterConnections[plr] then
                characterConnections[plr]:Disconnect()
            end

            characterConnections[plr] = plr.CharacterAdded:Connect(function(character)
                task.wait(1)
                if playerESPEnabled and character then
                    addESPToPlayer(plr)
                end
            end)

            plr.AncestryChanged:Connect(function(_, parent)
                if not parent then
                    removePlayerESP(plr)
                    if characterConnections[plr] then
                        characterConnections[plr]:Disconnect()
                        characterConnections[plr] = nil
                    end
                end
            end)

            if plr.Character and playerESPEnabled then
                task.spawn(function()
                    addESPToPlayer(plr)
                end)
            end
        end

        local function startPlayerESP()
            local Players = game:GetService("Players")
            playerESPEnabled = true

            for _, plr in ipairs(Players:GetPlayers()) do
                setupPlayer(plr)
            end

            if not playerAddedConnection then
                playerAddedConnection = Players.PlayerAdded:Connect(function(plr)
                    setupPlayer(plr)
                end)
            end
        end

        local function stopPlayerESP()
            playerESPEnabled = false
            clearPlayerESP()

            for _, conn in pairs(characterConnections) do
                if conn then conn:Disconnect() end
            end
            characterConnections = {}

            if playerAddedConnection then
                playerAddedConnection:Disconnect()
                playerAddedConnection = nil
            end
        end

        registerToggle("Player ESP", function(state)
            if state then
                startPlayerESP()
            else
                stopPlayerESP()
            end
        end)

    end)

    if not success then
        warn("Hub Critical Error: " .. tostring(err))
    end
end)
-- ============================================================
-- PLAYER ESP ESPECIFICO (BULLETPROOF / INTERFAZ COMPACTA / ANTI-OPTIMIZACIÓN)
-- ============================================================
task.spawn(function()
    local success, err = pcall(function()
        
        local Players = game:GetService("Players")
        local RunService = game:GetService("RunService")
        local TweenService = game:GetService("TweenService")
        local UserInputService = game:GetService("UserInputService")
        local HttpService = game:GetService("HttpService")
        local LocalPlayer = Players.LocalPlayer

        -- ================== SISTEMA DE GUARDADO DE CONFIGURACIÓN ==================
        local configFileName = "TokitoSpecificESP_Config.json"
        local defaultMainPos = UDim2.new(0.5, -95, 0.5, -125)
        local defaultMiniPos = UDim2.new(0.5, -20, 0.5, -20)

        local savedMainPosition = defaultMainPos
        local savedMiniPosition = defaultMiniPos
        local savedMinimizedState = false
        local isFirstLoad = true

        local function loadConfig()
            pcall(function()
                if readfile and isfile and isfile(configFileName) then
                    local data = HttpService:JSONDecode(readfile(configFileName))
                    if data and data.mainX and data.mainY and data.miniX and data.miniY then
                        -- Validación de seguridad: si las coordenadas están en la esquina (0,0) o muy cerca, se restablecen al centro
                        if data.mainX > 50 and data.mainY > 50 then
                            savedMainPosition = UDim2.new(0, data.mainX, 0, data.mainY)
                        else
                            savedMainPosition = defaultMainPos
                        end
                        
                        if data.miniX and data.miniY and data.miniX > 20 and data.miniY > 20 then
                            savedMiniPosition = UDim2.new(0, data.miniX, 0, data.miniY)
                        else
                            savedMiniPosition = defaultMiniPos
                        end
                        
                        savedMinimizedState = false
                    end
                end
            end)
        end

        local function saveConfig(mainPos, miniPos, isMiniState)
            pcall(function()
                if writefile then
                    local data = {
                        mainX = mainPos.X.Offset,
                        mainY = mainPos.Y.Offset,
                        miniX = miniPos.X.Offset,
                        miniY = miniPos.Y.Offset,
                        minimized = isMiniState
                    }
                    writefile(configFileName, HttpService:JSONEncode(data))
                end
            end)
        end

        loadConfig()

        -- ================== OBTENCIÓN SEGURA DE GUI ==================
        local function getSafeGuiParent()
            local ok, gui = pcall(function() return gethui() end)
            if ok and gui then return gui end
            
            ok, gui = pcall(function() return game:GetService("CoreGui") end)
            if ok and gui then return gui end
            
            return LocalPlayer:WaitForChild("PlayerGui", 5)
        end
        local targetGuiParent = getSafeGuiParent()
        if not targetGuiParent then return end 

        local specificESPEnabled = false
        local selectedPlayer = nil

        local ESP_Gui, MainFrame, MiniButton, TracerLine
        local PlayerListScroll
        local renderConnection
        local playerAddedConn, playerRemovingConn
        local currentHighlight, currentBillboard

        local function safeTween(object, properties, duration)
            pcall(function()
                local tweenInfo = TweenInfo.new(duration or 0.3, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
                TweenService:Create(object, tweenInfo, properties):Play()
            end)
        end

        local function makeDraggable(topbar, object, isMini)
            local dragging, dragInput, dragStart, startPos
            
            pcall(function()
                topbar.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                        dragStart = input.Position
                        startPos = object.Position
                        input.Changed:Connect(function()
                            if input.UserInputState == Enum.UserInputState.End then
                                dragging = false
                                if isMini then 
                                    savedMiniPosition = object.Position 
                                else 
                                    savedMainPosition = object.Position 
                                end
                                saveConfig(savedMainPosition, savedMiniPosition, not MainFrame.Visible)
                            end
                        end)
                    end
                end)
                topbar.InputChanged:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                        dragInput = input
                    end
                end)
                UserInputService.InputChanged:Connect(function(input)
                    if input == dragInput and dragging then
                        local delta = input.Position - dragStart
                        object.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
                    end
                end)
            end)
        end

        local function clearTargetESP()
            pcall(function()
                if currentHighlight then currentHighlight:Destroy() currentHighlight = nil end
                if currentBillboard then currentBillboard:Destroy() currentBillboard = nil end
                if TracerLine then TracerLine.Visible = false end
            end)
        end

        local function applyTargetESP(target)
            clearTargetESP()
            if not target or not target.Character then return end
            
            pcall(function()
                local char = target.Character

                currentHighlight = Instance.new("Highlight")
                currentHighlight.Name = "SpecificTargetESP"
                currentHighlight.Adornee = char
                currentHighlight.FillColor = Color3.fromRGB(255, 0, 0)
                currentHighlight.OutlineColor = Color3.fromRGB(255, 100, 100)
                currentHighlight.FillTransparency = 0.5
                currentHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                currentHighlight.Parent = char

                -- CAMBIO APLICADO: Head como prioridad sobre HumanoidRootPart
                local hrp = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
                if hrp then
                    currentBillboard = Instance.new("BillboardGui")
                    currentBillboard.Size = UDim2.new(0, 200, 0, 50)
                    currentBillboard.StudsOffset = Vector3.new(0, 3, 0)
                    currentBillboard.AlwaysOnTop = true
                    currentBillboard.Parent = hrp

                    local txt = Instance.new("TextLabel")
                    txt.Size = UDim2.new(1, 0, 1, 0)
                    txt.BackgroundTransparency = 1
                    txt.Text = target.DisplayName
                    txt.TextColor3 = Color3.fromRGB(255, 0, 0)
                    txt.TextStrokeTransparency = 0
                    txt.Font = Enum.Font.GothamBlack
                    txt.TextSize = 16
                    txt.Parent = currentBillboard
                end
            end)
        end

        local function createUI()
            pcall(function()
                if targetGuiParent:FindFirstChild("Tokito_SpecificESP") then
                    targetGuiParent.Tokito_SpecificESP:Destroy()
                end

                if not isFirstLoad then
                    savedMainPosition = defaultMainPos
                    savedMiniPosition = defaultMiniPos
                    savedMinimizedState = false
                end
                isFirstLoad = false

                ESP_Gui = Instance.new("ScreenGui")
                ESP_Gui.Name = "Tokito_SpecificESP"
                ESP_Gui.ResetOnSpawn = false
                ESP_Gui.Parent = targetGuiParent

                -- TRACER ANTI-OPTIMIZACIÓN
                TracerLine = Instance.new("Frame")
                TracerLine.Name = "ImmuneTracerLine"
                TracerLine.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                TracerLine.BorderSizePixel = 0
                TracerLine.AnchorPoint = Vector2.new(0.5, 0.5)
                TracerLine.ZIndex = 99999
                TracerLine.Visible = false
                TracerLine.Parent = ESP_Gui

                local uiGradientLine = Instance.new("UIGradient")
                uiGradientLine.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 50, 50)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 0, 0))
                })
                uiGradientLine.Parent = TracerLine

                MiniButton = Instance.new("TextButton")
                MiniButton.Size = UDim2.new(0, 40, 0, 40)
                MiniButton.Position = savedMiniPosition
                MiniButton.BackgroundColor3 = Color3.fromRGB(15, 20, 25)
                MiniButton.Text = "Pl"
                MiniButton.TextColor3 = Color3.fromRGB(0, 170, 255)
                MiniButton.Font = Enum.Font.GothamBold
                MiniButton.TextSize = 18
                MiniButton.Visible = savedMinimizedState
                MiniButton.ClipsDescendants = true
                MiniButton.AutoButtonColor = false
                MiniButton.Parent = ESP_Gui

                Instance.new("UICorner", MiniButton).CornerRadius = UDim.new(1, 0)
                local miniStroke = Instance.new("UIStroke")
                miniStroke.Color = Color3.fromRGB(0, 170, 255)
                miniStroke.Thickness = 2
                miniStroke.Parent = MiniButton
                makeDraggable(MiniButton, MiniButton, true)

                -- INTERFAZ PRINCIPAL
                MainFrame = Instance.new("Frame")
                MainFrame.Size = UDim2.new(0, 190, 0, 230)
                MainFrame.Position = savedMainPosition
                MainFrame.BackgroundColor3 = Color3.fromRGB(15, 20, 25)
                MainFrame.Visible = not savedMinimizedState
                MainFrame.ClipsDescendants = true
                MainFrame.Parent = ESP_Gui

                Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)
                local mainStroke = Instance.new("UIStroke")
                mainStroke.Color = Color3.fromRGB(0, 170, 255)
                mainStroke.Thickness = 2
                mainStroke.Parent = MainFrame

                local Topbar = Instance.new("Frame")
                Topbar.Size = UDim2.new(1, 0, 0, 30)
                Topbar.BackgroundColor3 = Color3.fromRGB(25, 30, 40)
                Topbar.BorderSizePixel = 0
                Topbar.Parent = MainFrame
                makeDraggable(Topbar, MainFrame, false)

                Instance.new("UICorner", Topbar).CornerRadius = UDim.new(0, 8)
                local topFix = Instance.new("Frame")
                topFix.Size = UDim2.new(1, 0, 0, 5)
                topFix.Position = UDim2.new(0, 0, 1, -5)
                topFix.BackgroundColor3 = Color3.fromRGB(25, 30, 40)
                topFix.BorderSizePixel = 0
                topFix.Parent = Topbar

                local Title = Instance.new("TextLabel")
                Title.Size = UDim2.new(1, -35, 1, 0)
                Title.Position = UDim2.new(0, 8, 0, 0)
                Title.BackgroundTransparency = 1
                Title.Text = "ESP Específico"
                Title.TextColor3 = Color3.fromRGB(0, 170, 255)
                Title.Font = Enum.Font.GothamBold
                Title.TextSize = 13
                Title.TextXAlignment = Enum.TextXAlignment.Left
                Title.Parent = Topbar

                local MinBtn = Instance.new("TextButton")
                MinBtn.Size = UDim2.new(0, 22, 0, 22)
                MinBtn.Position = UDim2.new(1, -26, 0.5, -11)
                MinBtn.BackgroundColor3 = Color3.fromRGB(40, 45, 55)
                MinBtn.Text = "-"
                MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                MinBtn.Font = Enum.Font.GothamBold
                MinBtn.TextSize = 16
                MinBtn.AutoButtonColor = false
                MinBtn.Parent = Topbar
                Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 4)

                PlayerListScroll = Instance.new("ScrollingFrame")
                PlayerListScroll.Size = UDim2.new(1, -16, 1, -40)
                PlayerListScroll.Position = UDim2.new(0, 8, 0, 34)
                PlayerListScroll.BackgroundTransparency = 1
                PlayerListScroll.ScrollBarThickness = 3
                PlayerListScroll.ScrollBarImageColor3 = Color3.fromRGB(0, 170, 255)
                PlayerListScroll.Parent = MainFrame

                local UIListLayout = Instance.new("UIListLayout")
                UIListLayout.Padding = UDim.new(0, 4)
                UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
                UIListLayout.Parent = PlayerListScroll

                MinBtn.MouseButton1Click:Connect(function()
                    saveConfig(savedMainPosition, savedMiniPosition, true)
                    safeTween(MainFrame, {Size = UDim2.new(0, 190, 0, 0)}, 0.3)
                    task.delay(0.3, function()
                        MainFrame.Visible = false
                        MiniButton.Visible = true
                        MiniButton.Size = UDim2.new(0, 40, 0, 40)
                    end)
                end)

                MiniButton.MouseButton1Click:Connect(function()
                    saveConfig(savedMainPosition, savedMiniPosition, false)
                    MiniButton.Visible = false
                    MainFrame.Visible = true
                    MainFrame.Size = UDim2.new(0, 190, 0, 230)
                end)
            end)
        end

        local function updatePlayerList()
            if not PlayerListScroll then return end
            
            pcall(function()
                for _, child in pairs(PlayerListScroll:GetChildren()) do
                    if child:IsA("Frame") then child:Destroy() end
                end

                for _, plr in pairs(Players:GetPlayers()) do
                    if plr == LocalPlayer then continue end

                    local PlayerRow = Instance.new("Frame")
                    PlayerRow.Size = UDim2.new(1, -4, 0, 34)
                    PlayerRow.BackgroundColor3 = Color3.fromRGB(25, 30, 40)
                    PlayerRow.Parent = PlayerListScroll
                    Instance.new("UICorner", PlayerRow).CornerRadius = UDim.new(0, 5)

                    local UIStrokeRow = Instance.new("UIStroke")
                    UIStrokeRow.Color = Color3.fromRGB(0, 170, 255)
                    UIStrokeRow.Transparency = (selectedPlayer == plr) and 0 or 1
                    UIStrokeRow.Parent = PlayerRow

                    local HeadIcon = Instance.new("ImageLabel")
                    HeadIcon.Size = UDim2.new(0, 24, 0, 24)
                    HeadIcon.Position = UDim2.new(0, 4, 0.5, -12)
                    HeadIcon.BackgroundColor3 = Color3.fromRGB(40, 45, 55)
                    HeadIcon.Parent = PlayerRow
                    Instance.new("UICorner", HeadIcon).CornerRadius = UDim.new(1, 0)
                    
                    task.spawn(function()
                        local ok, content, isReady = pcall(function()
                            return Players:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
                        end)
                        if ok and isReady and HeadIcon and HeadIcon.Parent then 
                            HeadIcon.Image = content 
                        end
                    end)

                    local NameLabel = Instance.new("TextLabel")
                    NameLabel.Size = UDim2.new(1, -32, 1, 0)
                    NameLabel.Position = UDim2.new(0, 32, 0, 0)
                    NameLabel.BackgroundTransparency = 1
                    NameLabel.Text = plr.DisplayName
                    NameLabel.TextColor3 = (selectedPlayer == plr) and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(255, 255, 255)
                    NameLabel.Font = Enum.Font.GothamSemibold
                    NameLabel.TextSize = 12
                    NameLabel.TextXAlignment = Enum.TextXAlignment.Left
                    NameLabel.Parent = PlayerRow

                    local SelectBtn = Instance.new("TextButton")
                    SelectBtn.Size = UDim2.new(1, 0, 1, 0)
                    SelectBtn.BackgroundTransparency = 1
                    SelectBtn.Text = ""
                    SelectBtn.Parent = PlayerRow

                    SelectBtn.MouseEnter:Connect(function()
                        if selectedPlayer ~= plr then safeTween(PlayerRow, {BackgroundColor3 = Color3.fromRGB(35, 40, 55)}, 0.2) end
                    end)
                    SelectBtn.MouseLeave:Connect(function()
                        if selectedPlayer ~= plr then safeTween(PlayerRow, {BackgroundColor3 = Color3.fromRGB(25, 30, 40)}, 0.2) end
                    end)

                    SelectBtn.MouseButton1Click:Connect(function()
                        if selectedPlayer == plr then
                            local oldPlayer = selectedPlayer
                            selectedPlayer = nil
                            _G.SpecificESP_SelectedPlayer = nil
                            clearTargetESP()
                            
                            if oldPlayer and _G.IsGeneralESPEnabled and _G.IsGeneralESPEnabled() then
                                if _G.AddGeneralESP then _G.AddGeneralESP(oldPlayer) end
                            end
                        else
                            local oldPlayer = selectedPlayer
                            selectedPlayer = plr
                            _G.SpecificESP_SelectedPlayer = plr
                            
                            if oldPlayer and _G.IsGeneralESPEnabled and _G.IsGeneralESPEnabled() then
                                if _G.AddGeneralESP then _G.AddGeneralESP(oldPlayer) end
                            end
                            
                            if _G.RemoveGeneralESP then _G.RemoveGeneralESP(plr) end
                            
                            applyTargetESP(plr)
                        end
                        updatePlayerList() 
                    end)
                end
            end)
        end

local function handleTracer()
    pcall(function()
        local Camera = workspace.CurrentCamera

        if specificESPEnabled and selectedPlayer and selectedPlayer.Character and Camera then

            if not TracerLine or not TracerLine.Parent then
                if ESP_Gui then
                    TracerLine = Instance.new("Frame")
                    TracerLine.Name = "ImmuneTracerLine"
                    TracerLine.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                    TracerLine.BorderSizePixel = 0
                    TracerLine.AnchorPoint = Vector2.new(0.5, 0.5)
                    TracerLine.ZIndex = 99999
                    TracerLine.Parent = ESP_Gui

                    local uiGradientLine = Instance.new("UIGradient")
                    uiGradientLine.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 50, 50)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(200, 0, 0))
                    })
                    uiGradientLine.Parent = TracerLine
                end
            end

            local char = selectedPlayer.Character
            local hrp = char:FindFirstChild("HumanoidRootPart")
            local head = char:FindFirstChild("Head")

            if not hrp then
                if TracerLine then TracerLine.Visible = false end
                return
            end

            local pos = hrp.Position
            local headPos = head and head.Position or (pos + Vector3.new(0, 2, 0))

            local topV3 = headPos + Vector3.new(0, 0.6, 0)
            local bottomV3 = pos - Vector3.new(0, 2.8, 0)

            local top2D, topOnScreen = Camera:WorldToViewportPoint(topV3)
            local bottom2D, bottomOnScreen = Camera:WorldToViewportPoint(bottomV3)

            local center2D, centerOnScreen = Camera:WorldToViewportPoint(pos + Vector3.new(0, 0.5, 0))

            if topOnScreen and bottomOnScreen and centerOnScreen and center2D.Z > 0 then
                if not currentHighlight or not currentHighlight.Parent then
                    applyTargetESP(selectedPlayer)
                end

                local origin = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y - 25)
                local center = Vector2.new(center2D.X, center2D.Y)

                local dir = center - origin
                if dir.Magnitude < 1 then
                    if TracerLine then TracerLine.Visible = false end
                    return
                end

                local bodyScreenHeight = math.abs(top2D.Y - bottom2D.Y)

                -- Esto hace que la línea atraviese todo el personaje
                local extraPixels = math.max(bodyScreenHeight * 0.9, 24)

                dir = dir.Unit
                local endPos = center + (dir * extraPixels)

                local length = (endPos - origin).Magnitude
                local lineCenter = (origin + endPos) / 2
                local angle = math.deg(math.atan2(endPos.Y - origin.Y, endPos.X - origin.X))

                if TracerLine then
                    TracerLine.AnchorPoint = Vector2.new(0.5, 0.5)
                    TracerLine.Size = UDim2.new(0, length, 0, 3)
                    TracerLine.Position = UDim2.new(0, lineCenter.X, 0, lineCenter.Y)
                    TracerLine.Rotation = angle
                    TracerLine.Visible = true
                end
            else
                if TracerLine then TracerLine.Visible = false end
            end
        else
            if TracerLine then TracerLine.Visible = false end
        end
    end)
end

        local function startSpecificESP()
            specificESPEnabled = true
            createUI()
            updatePlayerList()

            playerAddedConn = Players.PlayerAdded:Connect(function() task.wait(1) updatePlayerList() end)
            playerRemovingConn = Players.PlayerRemoving:Connect(function(plr)
                if selectedPlayer == plr then
                    selectedPlayer = nil
                    _G.SpecificESP_SelectedPlayer = nil
                    clearTargetESP()
                end
                updatePlayerList()
            end)

            renderConnection = RunService.RenderStepped:Connect(handleTracer)
        end

        local function stopSpecificESP()
            specificESPEnabled = false
            
            local oldPlayer = selectedPlayer
            selectedPlayer = nil
            _G.SpecificESP_SelectedPlayer = nil
            clearTargetESP()

            if oldPlayer and _G.IsGeneralESPEnabled and _G.IsGeneralESPEnabled() then
                if _G.AddGeneralESP then _G.AddGeneralESP(oldPlayer) end
            end

            pcall(function()
                if renderConnection then renderConnection:Disconnect() renderConnection = nil end
                if playerAddedConn then playerAddedConn:Disconnect() playerAddedConn = nil end
                if playerRemovingConn then playerRemovingConn:Disconnect() playerRemovingConn = nil end
                if ESP_Gui then ESP_Gui:Destroy() ESP_Gui = nil end
            end)
        end

        task.spawn(function()
            local timeout = 0
            while type(createToggle) ~= "function" and timeout < 100 do
                task.wait(0.1)
                timeout = timeout + 1
            end

            if type(createToggle) == "function" then
                pcall(function()
                    createToggle("Player ESP Especifico", function(state)
                        if state then
                            startSpecificESP()
                        else
                            stopSpecificESP()
                        end
                    end)
                end)
            end
        end)

    end)

    if not success then
        warn("El Player ESP Especifico ha fallado silenciosamente sin romper el menú:", tostring(err))
    end
end)





-- ================= XRAY =================

local xrayEnabled = false
local xrayConnection = nil
local originalDecorationsTransparency = {}

local XRayTransparency = 1 -- 1 = invisible total

local function startXRay()
	if xrayConnection then
		xrayConnection:Disconnect()
		xrayConnection = nil
	end

	local plots = workspace:FindFirstChild("Plots")

	if plots then
		for _, plot in ipairs(plots:GetChildren()) do
			local decorations = plot:FindFirstChild("Decorations")

			if plot:IsA("Model") and decorations then
				for _, part in ipairs(decorations:GetDescendants()) do
					if part:IsA("BasePart") then
						if originalDecorationsTransparency[part] == nil then
							originalDecorationsTransparency[part] = part.Transparency
						end

						part.Transparency = XRayTransparency
						part.CastShadow = false
					end
				end
			end
		end
	end

	xrayConnection = RunService.Heartbeat:Connect(function()
		if not xrayEnabled then
			return
		end

		local plots = workspace:FindFirstChild("Plots")
		if not plots then
			return
		end

		for _, plot in ipairs(plots:GetChildren()) do
			local decorations = plot:FindFirstChild("Decorations")

			if plot:IsA("Model") and decorations then
				for _, part in ipairs(decorations:GetDescendants()) do
					if part:IsA("BasePart") then
						part.Transparency = XRayTransparency
						part.CastShadow = false
					end
				end
			end
		end
	end)

	xrayEnabled = true
end

local function stopXRay()
	if xrayConnection then
		xrayConnection:Disconnect()
		xrayConnection = nil
	end

	local plots = workspace:FindFirstChild("Plots")

	if plots then
		for _, plot in ipairs(plots:GetChildren()) do
			local decorations = plot:FindFirstChild("Decorations")

			if plot:IsA("Model") and decorations then
				for _, part in ipairs(decorations:GetDescendants()) do
					if part:IsA("BasePart") then
						local old = originalDecorationsTransparency[part]

						if old ~= nil then
							part.Transparency = old
						else
							part.Transparency = 0
						end

						part.CastShadow = true
					end
				end
			end
		end
	end

	xrayEnabled = false
end

createToggle("Xray V2", function(state)
	if state then
		startXRay()
	else
		stopXRay()
	end
end)
-- ================= XRAY OPTIMIZADO =================

local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local xrayEnabled = false
local XRayTransparency = 1 -- 1 = totalmente invisible

-- Guarda los valores originales para restaurarlos correctamente
local originalProperties = {}

-- Conexiones activas
local connections = {}

-- Cola de piezas pendientes
local pendingParts = {}
local pendingSet = {}

-- Cuántas piezas como máximo procesar por frame.
-- Si las bases son MUY grandes, puedes bajarlo a 50-100.
local MAX_PARTS_PER_FRAME = 100

local plotsFolderConnection = nil


-- =====================================================
-- UTILIDADES
-- =====================================================

local function disconnectAll()
	for _, connection in pairs(connections) do
		if connection then
			connection:Disconnect()
		end
	end

	table.clear(connections)

	if plotsFolderConnection then
		plotsFolderConnection:Disconnect()
		plotsFolderConnection = nil
	end
end


local function saveOriginal(part)
	if originalProperties[part] == nil then
		originalProperties[part] = {
			Transparency = part.Transparency,
			CastShadow = part.CastShadow
		}
	end
end


local function applyXRay(part)
	if not xrayEnabled then
		return
	end

	if not part:IsA("BasePart") then
		return
	end

	if not part:IsDescendantOf(Workspace) then
		return
	end

	saveOriginal(part)

	part.Transparency = XRayTransparency
	part.CastShadow = false
end


local function queuePart(part)
	if not xrayEnabled then
		return
	end

	if not part:IsA("BasePart") then
		return
	end

	if pendingSet[part] then
		return
	end

	pendingSet[part] = true
	pendingParts[#pendingParts + 1] = part
end


-- =====================================================
-- PROCESAMIENTO POR LOTES
-- =====================================================

local heartbeatConnection = RunService.Heartbeat:Connect(function()
	if not xrayEnabled then
		return
	end

	local processed = 0

	while processed < MAX_PARTS_PER_FRAME and #pendingParts > 0 do
		local part = table.remove(pendingParts, 1)

		pendingSet[part] = nil

		if part and part.Parent then
			applyXRay(part)
		end

		processed += 1
	end
end)

table.insert(connections, heartbeatConnection)


-- =====================================================
-- DECORATIONS
-- =====================================================

local function processDecorations(decorations)
	if not xrayEnabled then
		return
	end

	if not decorations then
		return
	end

	-- Procesar las piezas existentes
	for _, obj in ipairs(decorations:GetDescendants()) do
		if obj:IsA("BasePart") then
			queuePart(obj)
		end
	end

	-- Detectar piezas nuevas sin volver a recorrer todo
	local connection = decorations.DescendantAdded:Connect(function(obj)
		if xrayEnabled and obj:IsA("BasePart") then
			queuePart(obj)
		end
	end)

	table.insert(connections, connection)
end


-- =====================================================
-- PLOTS
-- =====================================================

local function processPlot(plot)
	if not xrayEnabled then
		return
	end

	if not plot:IsA("Model") then
		return
	end

	-- Si Decorations ya existe
	local decorations = plot:FindFirstChild("Decorations")

	if decorations then
		processDecorations(decorations)
	end

	-- Por si Decorations aparece después
	local childConnection

	childConnection = plot.ChildAdded:Connect(function(child)
		if not xrayEnabled then
			return
		end

		if child.Name == "Decorations" then
			processDecorations(child)
		end
	end)

	table.insert(connections, childConnection)
end


-- =====================================================
-- INICIALIZACIÓN DE PLOTS
-- =====================================================

local function setupPlots()
	local plots = Workspace:FindFirstChild("Plots")

	if not plots then
		return
	end

	-- Procesar bases actuales
	for _, plot in ipairs(plots:GetChildren()) do
		processPlot(plot)
	end

	-- Detectar bases nuevas
	plotsFolderConnection = plots.ChildAdded:Connect(function(plot)
		if xrayEnabled then
			processPlot(plot)
		end
	end)
end


-- =====================================================
-- RESTAURAR
-- =====================================================

local function restoreAll()
	for part, properties in pairs(originalProperties) do
		if part and part.Parent then
			part.Transparency = properties.Transparency
			part.CastShadow = properties.CastShadow
		end
	end
end


-- =====================================================
-- START
-- =====================================================

local function startXRay()
	if xrayEnabled then
		return
	end

	xrayEnabled = true

	table.clear(pendingParts)
	table.clear(pendingSet)

	setupPlots()
end


-- =====================================================
-- STOP
-- =====================================================

local function stopXRay()
	if not xrayEnabled then
		return
	end

	xrayEnabled = false

	-- Vaciar cola
	table.clear(pendingParts)
	table.clear(pendingSet)

	-- Restaurar propiedades originales
	restoreAll()

	-- Desconectar listeners
	disconnectAll()
end


-- =====================================================
-- SI "Plots" APARECE DESPUÉS
-- =====================================================

local workspaceConnection = Workspace.ChildAdded:Connect(function(child)
	if not xrayEnabled then
		return
	end

	if child.Name == "Plots" then
		task.defer(function()
			if xrayEnabled then
				setupPlots()
			end
		end)
	end
end)

table.insert(connections, workspaceConnection)


-- =====================================================
-- TOGGLE
-- =====================================================

createToggle("Xray V2 OPTIMIZADO", function(state)
	if state then
		startXRay()
	else
		stopXRay()
	end
end)
-- ================= END =================
-- ================= XRAY =================

local xrayEnabled = false
local xrayConnection = nil
local originalDecorationsTransparency = {}

local XRayTransparency = 0.5

local function startXRay()

	if xrayConnection then
		xrayConnection:Disconnect()
		xrayConnection = nil
	end

	local plots = workspace:FindFirstChild("Plots")

	if plots then
		for _, plot in ipairs(plots:GetChildren()) do

			local decorations = plot:FindFirstChild("Decorations")

			if plot:IsA("Model") and decorations then

				for _, part in ipairs(decorations:GetDescendants()) do

					if part:IsA("BasePart") then

						if originalDecorationsTransparency[part] == nil then
							originalDecorationsTransparency[part] =
								part.Transparency
						end

						part.Transparency =
							XRayTransparency
					end
				end
			end
		end
	end

	xrayConnection =
		RunService.Heartbeat:Connect(function()

			if not xrayEnabled then
				return
			end

			local plots =
				workspace:FindFirstChild("Plots")

			if not plots then
				return
			end

			for _, plot in ipairs(
				plots:GetChildren()
			) do

				local decorations =
					plot:FindFirstChild(
						"Decorations"
					)

				if plot:IsA("Model")
					and decorations then

					for _, part in ipairs(
						decorations:GetDescendants()
					) do

						if part:IsA(
							"BasePart"
						) then

							part.Transparency =
								XRayTransparency
						end
					end
				end
			end
		end)

	xrayEnabled = true
end

local function stopXRay()

	if xrayConnection then
		xrayConnection:Disconnect()
		xrayConnection = nil
	end

	local plots = workspace:FindFirstChild("Plots")

	if plots then
		for _, plot in ipairs(plots:GetChildren()) do

			local decorations =
				plot:FindFirstChild(
					"Decorations"
				)

			if plot:IsA("Model")
				and decorations then

				for _, part in ipairs(
					decorations:GetDescendants()
				) do

					if part:IsA(
						"BasePart"
					) then

						local old =
							originalDecorationsTransparency[
								part
							]

						if old ~= nil then
							part.Transparency =
								old
						else
							part.Transparency = 0
						end
					end
				end
			end
		end
	end

	xrayEnabled = false
end

createToggle("Xray (Undetectable) ", function(state)

	if state then
		startXRay()
	else
		stopXRay()
	end

end)

-- ================= END =================
-- ================= SUBSPACE MINE ESP =================

local subspaceMineESPData = {}
local subspaceMineConn = nil
local FolderName = "ToolsAdds"

local function getMineOwner(mineName)
	local ownerName = mineName:match("SubspaceTripmine(.+)")

	if not ownerName then
		return "Unknown"
	end

	local foundPlayer = Players:FindFirstChild(ownerName)

	return foundPlayer and foundPlayer.DisplayName or ownerName
end

local function createMineESP(mine)

	local ownerName = getMineOwner(mine.Name)

	local selectionBox = Instance.new("SelectionBox")
	selectionBox.Name = "ESP_Hitbox"
	selectionBox.Adornee = mine
	selectionBox.Color3 = Color3.fromRGB(167,142,255)
	selectionBox.LineThickness = 0.05
	selectionBox.Parent = mine

	local billboardGui = Instance.new("BillboardGui")
	billboardGui.Name = "ESP_Label"
	billboardGui.Adornee = mine
	billboardGui.Size = UDim2.new(0,250,0,50)
	billboardGui.StudsOffset = Vector3.new(0,2.5,0)
	billboardGui.AlwaysOnTop = true
	billboardGui.Parent = mine

	local textLabel = Instance.new("TextLabel")
	textLabel.Size = UDim2.new(1,0,1,0)
	textLabel.BackgroundTransparency = 1
	textLabel.Text = "Mina"
	textLabel.TextColor3 = Color3.fromRGB(167,142,255)
	textLabel.TextStrokeColor3 = Color3.fromRGB(0,0,0)
	textLabel.TextStrokeTransparency = 0
	textLabel.Font = Enum.Font.GothamBold
	textLabel.TextSize = 16
	textLabel.Parent = billboardGui

	subspaceMineESPData[mine] = {
		selectionBox = selectionBox,
		billboardGui = billboardGui
	}
end

local function clearMineESP()

	for mine,data in pairs(subspaceMineESPData) do

		pcall(function()

			if data.selectionBox then
				data.selectionBox:Destroy()
			end

			if data.billboardGui then
				data.billboardGui:Destroy()
			end

		end)

	end

	table.clear(subspaceMineESPData)
end

local function startMineESP()

	if subspaceMineConn then
		subspaceMineConn:Disconnect()
	end

	subspaceMineConn =
	RunService.Heartbeat:Connect(function()

		local folder =
			workspace:FindFirstChild(FolderName)

		if not folder then
			return
		end

		for _,obj in ipairs(folder:GetChildren()) do

			if obj:IsA("BasePart")
			and obj.Name:match("^SubspaceTripmine")
			and not subspaceMineESPData[obj] then

				createMineESP(obj)

			end
		end

		for mine,data in pairs(subspaceMineESPData) do

			if not mine.Parent then

				if data.selectionBox then
					data.selectionBox:Destroy()
				end

				if data.billboardGui then
					data.billboardGui:Destroy()
				end

				subspaceMineESPData[mine] = nil

			end
		end
	end)
end

local function stopMineESP()

	clearMineESP()

	if subspaceMineConn then
		subspaceMineConn:Disconnect()
		subspaceMineConn = nil
	end
end

createToggle("ESP MINAS", function(state)

	if state then
		startMineESP()
	else
		stopMineESP()
	end

end)

-- ================= BASE TIMER ESP =================

local baseESPData = {}
local baseESPConn = nil

local function clearBaseESP()

	for _,gui in pairs(baseESPData) do

		pcall(function()
			gui:Destroy()
		end)

	end

	table.clear(baseESPData)
end

local function startBaseESP()

	if baseESPConn then
		baseESPConn:Disconnect()
	end

	baseESPConn =
	RunService.Heartbeat:Connect(function()

		local plots =
			workspace:FindFirstChild("Plots")

		if not plots then
			return
		end

		for _,plot in ipairs(plots:GetChildren()) do

			local purchases =
				plot:FindFirstChild("Purchases")

			local plotBlock =
				purchases
				and purchases:FindFirstChild("PlotBlock")

			local main =
				plotBlock
				and plotBlock:FindFirstChild("Main")

			local timeLabel =
				main
				and main:FindFirstChild("BillboardGui")
				and main.BillboardGui:FindFirstChild("RemainingTime")

			if main and timeLabel then

				if not baseESPData[plot] then

					local billboard =
						Instance.new("BillboardGui")

					billboard.Name = "BaseTimerESP"
					billboard.Size = UDim2.new(0,60,0,25)
					billboard.StudsOffset = Vector3.new(0,5,0)
					billboard.AlwaysOnTop = true
					billboard.Adornee = main
					billboard.Parent = plot

					local label =
						Instance.new("TextLabel")

					label.Size = UDim2.new(1,0,1,0)
					label.BackgroundTransparency = 1
					label.TextStrokeTransparency = 0
					label.Font = Enum.Font.GothamBlack
					label.TextSize = 17
					label.TextColor3 = Color3.new(1,1,1)
					label.Parent = billboard

					baseESPData[plot] =
						billboard
				end

				local label =
					baseESPData[plot]
					:FindFirstChildOfClass("TextLabel")

				if label then
					label.Text = timeLabel.Text
				end

			elseif baseESPData[plot] then

				baseESPData[plot]:Destroy()
				baseESPData[plot] = nil

			end
		end
	end)
end

local function stopBaseESP()

	clearBaseESP()

	if baseESPConn then
		baseESPConn:Disconnect()
		baseESPConn = nil
	end
end

createToggle("ESP BASE", function(state)

	if state then
		startBaseESP()
	else
		stopBaseESP()
	end

end)

-- ============================================================
-- LINE TO BASE (Azul y Ejecución Directa e Independiente)
-- ============================================================
do
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local LocalPlayer = Players.LocalPlayer

    local plotBeam = nil
    local plotBeamAttachment0 = nil
    local plotBeamAttachment1 = nil

    local function findMyPlot()
        local plots = workspace:FindFirstChild("Plots")
        if not plots then return nil end
        for _, plot in ipairs(plots:GetChildren()) do
            local sign = plot:FindFirstChild("PlotSign")
            if sign then
                local surfaceGui = sign:FindFirstChildWhichIsA("SurfaceGui", true)
                if surfaceGui then
                    local label = surfaceGui:FindFirstChildWhichIsA("TextLabel", true)
                    if label then
                        local text = label.Text:lower()
                        if text:find(LocalPlayer.DisplayName:lower(), 1, true) or text:find(LocalPlayer.Name:lower(), 1, true) then
                            return plot
                        end
                    end
                end
            end
        end
        return nil
    end

    local function createPlotBeam()
        local myPlot = findMyPlot()
        if not myPlot or not myPlot.Parent then return end
        
        local character = LocalPlayer.Character
        if not character or not character.Parent then return end
        
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if not hrp or not hrp.Parent then return end
        
        if plotBeam then pcall(function() plotBeam:Destroy() end) end
        if plotBeamAttachment0 then pcall(function() plotBeamAttachment0:Destroy() end) end
        
        plotBeamAttachment0 = hrp:FindFirstChild("PlotBeamAttach_Player") or Instance.new("Attachment")
        plotBeamAttachment0.Name = "PlotBeamAttach_Player"
        plotBeamAttachment0.Position = Vector3.new(0, 0, 0)
        plotBeamAttachment0.Parent = hrp
        
        local plotPart = myPlot:FindFirstChild("MainRootPart") or myPlot:FindFirstChildWhichIsA("BasePart")
        if not plotPart or not plotPart.Parent then return end
        
        plotBeamAttachment1 = plotPart:FindFirstChild("PlotBeamAttach_Plot") or Instance.new("Attachment")
        plotBeamAttachment1.Name = "PlotBeamAttach_Plot"
        plotBeamAttachment1.Position = Vector3.new(0, 5, 0)
        plotBeamAttachment1.Parent = plotPart
        
        plotBeam = hrp:FindFirstChild("PlotBeam") or Instance.new("Beam")
        plotBeam.Name = "PlotBeam"
        plotBeam.Attachment0 = plotBeamAttachment0
        plotBeam.Attachment1 = plotBeamAttachment1
        plotBeam.FaceCamera = true
        plotBeam.LightEmission = 0.5
        
        -- Color azul
        plotBeam.Color = ColorSequence.new(Color3.fromRGB(0, 100, 255)) 
        
        plotBeam.Transparency = NumberSequence.new(0)
        plotBeam.Width0 = 0.7
        plotBeam.Width1 = 0.7
        plotBeam.TextureMode = Enum.TextureMode.Wrap
        plotBeam.TextureSpeed = 0
        plotBeam.Parent = hrp
    end

    local function resetPlotBeam()
        if plotBeam then pcall(function() plotBeam:Destroy() end) end
        if plotBeamAttachment0 then pcall(function() plotBeamAttachment0:Destroy() end) end
        if plotBeamAttachment1 then pcall(function() plotBeamAttachment1:Destroy() end) end
        plotBeam = nil
        plotBeamAttachment0 = nil
        plotBeamAttachment1 = nil
    end

    task.spawn(function()
        local checkCounter = 0
        RunService.Heartbeat:Connect(function()
            checkCounter = checkCounter + 1
            if checkCounter >= 30 then
                checkCounter = 0
                if not plotBeam or not plotBeam.Parent or not plotBeamAttachment0 or not plotBeamAttachment0.Parent then
                    pcall(createPlotBeam)
                end
            end
        end)
    end)

    LocalPlayer.CharacterAdded:Connect(function(character)
        task.wait(0.5)
        if character then
            pcall(createPlotBeam)
        end
    end)

    if LocalPlayer.Character then
        task.spawn(function()
            task.wait(0.2)
            createPlotBeam()
        end)
    end
end

-- ================= VER RENDIMIENTO =================

local performanceEnabled = false
local performanceGui = nil
local performanceConn = nil
local performanceStats = game:GetService("Stats")

local function enablePerformance()
	if performanceEnabled then return end
	performanceEnabled = true

	local frameCount = 0
	local lastFPSUpdate = tick()

	performanceGui = Instance.new("ScreenGui")
	performanceGui.Name = "StatsGui"
	performanceGui.ResetOnSpawn = false
	performanceGui.IgnoreGuiInset = true
	performanceGui.DisplayOrder = 2000
	performanceGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	performanceGui.Parent = game:GetService("CoreGui")

	local shadow = Instance.new("Frame")
	shadow.Name = "PerformanceShadow"
	shadow.Size = UDim2.new(0, 244, 0, 66)
	shadow.Position = UDim2.new(0.5, 0, 0, 16)
	shadow.AnchorPoint = Vector2.new(0.5, 0)
	shadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	shadow.BackgroundTransparency = 0.48
	shadow.BorderSizePixel = 0
	shadow.ZIndex = 1
	shadow.Parent = performanceGui
	Instance.new("UICorner", shadow).CornerRadius = UDim.new(0, 18)

	local container = Instance.new("Frame")
	container.Name = "PerformanceCard"
	container.Size = UDim2.new(0, 236, 0, 58)
	container.Position = UDim2.new(0.5, 0, 0, 11)
	container.AnchorPoint = Vector2.new(0.5, 0)
	container.BackgroundColor3 = Color3.fromRGB(7, 15, 30)
	container.BackgroundTransparency = 0.035
	container.BorderSizePixel = 0
	container.Active = true
	container.ZIndex = 10
	container.Parent = performanceGui
	Instance.new("UICorner", container).CornerRadius = UDim.new(0, 16)

	local containerGrad = Instance.new("UIGradient")
	containerGrad.Rotation = 90
	containerGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(13, 28, 54)),
		ColorSequenceKeypoint.new(0.55, Color3.fromRGB(7, 18, 37)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(4, 11, 24))
	})
	containerGrad.Parent = container

	local stroke = Instance.new("UIStroke")
	stroke.Name = "NeonBorder"
	stroke.Color = Color3.fromRGB(0, 155, 255)
	stroke.Thickness = 1.6
	stroke.Transparency = 0.06
	stroke.Parent = container

	local glowStroke = Instance.new("UIStroke")
	glowStroke.Name = "OuterGlow"
	glowStroke.Color = Color3.fromRGB(0, 110, 255)
	glowStroke.Thickness = 4
	glowStroke.Transparency = 0.78
	glowStroke.Parent = container

	local accent = Instance.new("Frame")
	accent.Size = UDim2.new(0, 3, 1, -20)
	accent.Position = UDim2.new(0, 9, 0, 10)
	accent.BackgroundColor3 = Color3.fromRGB(0, 185, 255)
	accent.BorderSizePixel = 0
	accent.ZIndex = 12
	accent.Parent = container
	Instance.new("UICorner", accent).CornerRadius = UDim.new(1, 0)

	local icon = Instance.new("TextLabel")
	icon.Name = "PerformanceIcon"
	icon.Size = UDim2.new(0, 34, 0, 30)
	icon.Position = UDim2.new(0, 19, 0, 14)
	icon.BackgroundColor3 = Color3.fromRGB(10, 37, 68)
	icon.BackgroundTransparency = 0.08
	icon.BorderSizePixel = 0
	icon.Text = "◈"
	icon.TextColor3 = Color3.fromRGB(80, 205, 255)
	icon.Font = Enum.Font.GothamBold
	icon.TextSize = 17
	icon.ZIndex = 13
	icon.Parent = container
	Instance.new("UICorner", icon).CornerRadius = UDim.new(0, 9)

	local iconStroke = Instance.new("UIStroke")
	iconStroke.Color = Color3.fromRGB(0, 130, 255)
	iconStroke.Thickness = 1
	iconStroke.Transparency = 0.34
	iconStroke.Parent = icon

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.new(0, 128, 0, 17)
	title.Position = UDim2.new(0, 60, 0, 7)
	title.BackgroundTransparency = 1
	title.Text = "RENDIMIENTO"
	title.TextColor3 = Color3.fromRGB(235, 247, 255)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 10
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.ZIndex = 13
	title.Parent = container

	local liveDot = Instance.new("Frame")
	liveDot.Size = UDim2.new(0, 7, 0, 7)
	liveDot.Position = UDim2.new(0, 183, 0, 13)
	liveDot.BackgroundColor3 = Color3.fromRGB(35, 225, 255)
	liveDot.BorderSizePixel = 0
	liveDot.ZIndex = 13
	liveDot.Parent = container
	Instance.new("UICorner", liveDot).CornerRadius = UDim.new(1, 0)

	local liveText = Instance.new("TextLabel")
	liveText.Size = UDim2.new(0, 34, 0, 14)
	liveText.Position = UDim2.new(0, 194, 0, 9)
	liveText.BackgroundTransparency = 1
	liveText.Text = "LIVE"
	liveText.TextColor3 = Color3.fromRGB(86, 207, 255)
	liveText.Font = Enum.Font.GothamBold
	liveText.TextSize = 8
	liveText.TextXAlignment = Enum.TextXAlignment.Left
	liveText.ZIndex = 13
	liveText.Parent = container

	local statsLabel = Instance.new("TextLabel")
	statsLabel.Name = "Stats"
	statsLabel.Size = UDim2.new(1, -82, 0, 22)
	statsLabel.Position = UDim2.new(0, 60, 0, 26)
	statsLabel.BackgroundTransparency = 1
	statsLabel.Font = Enum.Font.GothamSemibold
	statsLabel.TextColor3 = Color3.fromRGB(190, 225, 250)
	statsLabel.TextSize = 11
	statsLabel.TextXAlignment = Enum.TextXAlignment.Left
	statsLabel.Text = "FPS: 0   •   PING: 0ms"
	statsLabel.ZIndex = 13
	statsLabel.Parent = container

	-- Arrastre del panel de rendimiento.
	local dragging = false
	local dragStart = nil
	local startPos = nil

	container.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = container.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	UIS.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end

		local dx = input.Position.X - dragStart.X
		local dy = input.Position.Y - dragStart.Y
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1000, 1000)
		local sz = container.AbsoluteSize
		local startX = startPos.X.Scale * vp.X + startPos.X.Offset
		local startY = startPos.Y.Scale * vp.Y + startPos.Y.Offset
		local newX = math.clamp(startX + dx, sz.X / 2, vp.X - sz.X / 2)
		local newY = math.clamp(startY + dy, 2, vp.Y - sz.Y - 2)

		container.Position = UDim2.new(0, newX, 0, newY)
		shadow.Position = UDim2.new(0, newX, 0, newY + 5)
	end)

	performanceConn = RunService.RenderStepped:Connect(function()
		frameCount = frameCount + 1
		local now = tick()

		if now - lastFPSUpdate >= 1 then
			local fps = math.floor(frameCount / (now - lastFPSUpdate))
			frameCount = 0
			lastFPSUpdate = now

			local ping = 0
			pcall(function()
				ping = math.floor(performanceStats.Network.ServerStatsItem["Data Ping"]:GetValue() or 0)
			end)

			statsLabel.Text = string.format("FPS: %d   •   PING: %dms", fps, ping)
		end
	end)
end

local function disablePerformance()
	performanceEnabled = false

	if performanceConn then
		performanceConn:Disconnect()
		performanceConn = nil
	end

	if performanceGui then
		performanceGui:Destroy()
		performanceGui = nil
	end
end

createToggle("Ver rendimiento", function(state)
	if state then
		enablePerformance()
	else
		disablePerformance()
	end
end)

-- Estilo especial solo para el toggle de rendimiento.
task.defer(function()
	local section = sections.UTILIDADES
	if not section then return end
	for _, row in ipairs(section:GetChildren()) do
		if row:IsA("TextButton") then
			local label = row:FindFirstChildWhichIsA("TextLabel")
			if label and label.Text == "Ver rendimiento" then
				row.Size = UDim2.new(1, 0, 0, 34)
				local rowStroke = row:FindFirstChildOfClass("UIStroke")
				if rowStroke then
					rowStroke.Color = Color3.fromRGB(0, 145, 255)
					rowStroke.Thickness = 1.25
					rowStroke.Transparency = 0.52
				end
				local label = row:FindFirstChildWhichIsA("TextLabel")
				if label then
					label.TextSize = 11
					label.TextColor3 = Color3.fromRGB(225, 242, 255)
				end

				local accent = Instance.new("Frame")
				accent.Name = "PerformanceAccent"
				accent.Size = UDim2.new(0, 3, 1, -12)
				accent.Position = UDim2.new(0, 5, 0, 6)
				accent.BackgroundColor3 = Color3.fromRGB(0, 175, 255)
				accent.BorderSizePixel = 0
				accent.ZIndex = 4
				accent.Parent = row
				Instance.new("UICorner", accent).CornerRadius = UDim.new(1, 0)
				break
			end
		end
	end
end)

-- ================= DROP BRAINROT BUTTON =================

local dropBrainrotGui = nil
local dropBrainrotConn = nil
local dropBrainrotActive = false
local dropBrainrotAnimConn = nil
local dropModeRow = nil
local dropMode = tostring(Config["Drop Brainrot Mode"] or "Jump Drop")
if dropMode ~= "Fling" and dropMode ~= "Jump Drop" then
	dropMode = "Jump Drop"
end

local function updateDropModeDisplay()
	if dropModeRow and dropModeRow.Parent then
		dropModeRow.Text = "Drop Mode: " .. dropMode
	end
end

local DROP_ASCEND_DURATION = 0.2
local DROP_ASCEND_SPEED = 150

local function stopDropBrainrot()
	if dropBrainrotConn then
		dropBrainrotConn:Disconnect()
		dropBrainrotConn = nil
	end
	dropBrainrotActive = false
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root then
		root.AssemblyLinearVelocity = Vector3.zero
		root.AssemblyAngularVelocity = Vector3.zero
	end
end

local function runDropBrainrot()
	if dropBrainrotActive then return end

	local char = player.Character
	if not char then return end

	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then return end

	if dropMode == "Fling" then
		dropBrainrotActive = true
		local flingThread
		flingThread = task.spawn(function()
			local startTime = tick()
			while dropBrainrotActive and (tick() - startTime) < 0.25 do
				RunService.Heartbeat:Wait()
				local c = player.Character
				local r = c and c:FindFirstChild("HumanoidRootPart")
				if not r then break end

				local vel = r.AssemblyLinearVelocity
				vel = Vector3.new(0, vel.Y, 0)
				r.AssemblyLinearVelocity = vel * 10000 + Vector3.new(0, 10000, 0)
				RunService.RenderStepped:Wait()
				if r and r.Parent then r.AssemblyLinearVelocity = vel end
				RunService.Stepped:Wait()
				if r and r.Parent then r.AssemblyLinearVelocity = vel + Vector3.new(0, 0.1, 0) end
			end
			stopDropBrainrot()
		end)
		task.delay(0.35, function()
			if dropBrainrotActive then
				stopDropBrainrot()
			end
		end)
		return
	end

	dropBrainrotActive = true
	local startTick = tick()

	dropBrainrotConn = RunService.Heartbeat:Connect(function()
		local r = char and char:FindFirstChild("HumanoidRootPart")

		if not r then
			stopDropBrainrot()
			return
		end

		if tick() - startTick >= DROP_ASCEND_DURATION then
			stopDropBrainrot()

			local rp = RaycastParams.new()
			rp.FilterDescendantsInstances = { char }
			rp.FilterType = Enum.RaycastFilterType.Exclude

			local ray = workspace:Raycast(
				r.Position,
				Vector3.new(0, -2000, 0),
				rp
			)

			if ray then
				local hum = char:FindFirstChildOfClass("Humanoid")
				local offset = ((hum and hum.HipHeight) or 2) + (r.Size.Y / 2)

				r.CFrame = CFrame.new(
					r.Position.X,
					ray.Position.Y + offset,
					r.Position.Z
				)

				r.AssemblyLinearVelocity = Vector3.zero
				r.AssemblyAngularVelocity = Vector3.zero
			end

			return
		end

		r.AssemblyLinearVelocity = Vector3.new(
			r.AssemblyLinearVelocity.X,
			DROP_ASCEND_SPEED,
			r.AssemblyLinearVelocity.Z
		)
	end)
end

local function destroyDropBrainrotGui()
	if dropBrainrotAnimConn then
		dropBrainrotAnimConn:Disconnect()
		dropBrainrotAnimConn = nil
	end

	if dropBrainrotConn then
		dropBrainrotConn:Disconnect()
		dropBrainrotConn = nil
	end

	dropBrainrotActive = false

	if dropBrainrotGui then
		dropBrainrotGui:Destroy()
		dropBrainrotGui = nil
	end
end

local function createDropBrainrotButton()
	if dropBrainrotGui then
		destroyDropBrainrotGui()
	end

	local defaultPos = UDim2.new(0, 10, 0, 10)
	local btnPos = defaultPos
	if Config["DropBrainrotPos"] then
		local p = Config["DropBrainrotPos"]
		if type(p) == "table" and #p >= 4 then
			btnPos = UDim2.new(p[1], p[2], p[3], p[4])
		end
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "DropBrainrotGui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	gui.Parent = player:WaitForChild("PlayerGui")
	dropBrainrotGui = gui

	local shadow = Instance.new("ImageLabel")
	shadow.Name = "Shadow"
	shadow.Parent = gui
	shadow.BackgroundTransparency = 1
	shadow.Size = UDim2.new(0, 92, 0, 92)
	shadow.Position = UDim2.new(btnPos.X.Scale, btnPos.X.Offset + 3, btnPos.Y.Scale, btnPos.Y.Offset + 3)
	shadow.Image = "rbxassetid://6014261993"
	shadow.ImageTransparency = 0.78
	shadow.ScaleType = Enum.ScaleType.Slice
	shadow.SliceCenter = Rect.new(49, 49, 450, 450)
	shadow.ZIndex = 1

	local btn = Instance.new("TextButton")
	btn.Name = "DropButton"
	btn.Size = UDim2.new(0, 72, 0, 72)
	btn.Position = btnPos
	btn.BackgroundColor3 = Color3.fromRGB(14, 18, 30)
	btn.BorderSizePixel = 0
	btn.AutoButtonColor = false
	btn.Text = ""
	btn.Parent = gui
	btn.ZIndex = 3
	btn.Active = true

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = btn

	local uiScale = Instance.new("UIScale")
	uiScale.Scale = 0.95
	uiScale.Parent = btn

	local stroke = Instance.new("UIStroke")
	stroke.Parent = btn
	stroke.Thickness = 2
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = Color3.fromRGB(0, 170, 255)
	stroke.Transparency = 0.15

	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 120, 255)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(55, 95, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 180))
	})
	grad.Rotation = 135
	grad.Parent = btn

	local inner = Instance.new("Frame")
	inner.Name = "Inner"
	inner.Parent = btn
	inner.BackgroundColor3 = Color3.fromRGB(18, 24, 40)
	inner.BackgroundTransparency = 0.22
	inner.BorderSizePixel = 0
	inner.Size = UDim2.new(1, -8, 1, -8)
	inner.Position = UDim2.new(0, 4, 0, 4)
	inner.ZIndex = 2

	local innerCorner = Instance.new("UICorner")
	innerCorner.CornerRadius = UDim.new(1, 0)
	innerCorner.Parent = inner

	local innerGrad = Instance.new("UIGradient")
	innerGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 30, 50)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 16, 28))
	})
	innerGrad.Rotation = 90
	innerGrad.Parent = inner

	local glow = Instance.new("Frame")
	glow.Name = "Glow"
	glow.Parent = btn
	glow.BackgroundTransparency = 1
	glow.BorderSizePixel = 0
	glow.Size = UDim2.new(1, 6, 1, 6)
	glow.Position = UDim2.new(0, -3, 0, -3)
	glow.ZIndex = 1

	local glowCorner = Instance.new("UICorner")
	glowCorner.CornerRadius = UDim.new(1, 0)
	glowCorner.Parent = glow

	local glowStroke = Instance.new("UIStroke")
	glowStroke.Parent = glow
	glowStroke.Thickness = 1
	glowStroke.Color = Color3.fromRGB(0, 170, 255)
	glowStroke.Transparency = 0.72

	local icon = Instance.new("TextLabel")
	icon.Name = "Icon"
	icon.Parent = btn
	icon.BackgroundTransparency = 1
	icon.Size = UDim2.new(1, 0, 0.34, 0)
	icon.Position = UDim2.new(0, 0, 0.10, 0)
	icon.Text = "⚡"
	icon.TextScaled = true
	icon.Font = Enum.Font.GothamBlack
	icon.TextColor3 = Color3.fromRGB(255, 255, 255)
	icon.ZIndex = 4

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Parent = btn
	title.BackgroundTransparency = 1
	title.Size = UDim2.new(1, -8, 0.20, 0)
	title.Position = UDim2.new(0, 4, 0.55, 0)
	title.Text = "DROP"
	title.TextScaled = true
	title.Font = Enum.Font.GothamBlack
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.ZIndex = 4

	local subtitle = Instance.new("TextLabel")
	subtitle.Name = "Subtitle"
	subtitle.Parent = btn
	subtitle.BackgroundTransparency = 1
	subtitle.Size = UDim2.new(1, -8, 0.12, 0)
	subtitle.Position = UDim2.new(0, 4, 0.76, 0)
	subtitle.Text = "Brainrot"
	subtitle.TextScaled = true
	subtitle.Font = Enum.Font.GothamMedium
	subtitle.TextColor3 = Color3.fromRGB(210, 220, 255)
	subtitle.TextTransparency = 0.08
	subtitle.ZIndex = 4

	local close = Instance.new("TextButton")
	close.Name = "Close"
	close.Parent = btn
	close.Size = UDim2.new(0, 18, 0, 18)
	close.Position = UDim2.new(1, -9, 0, -9)
	close.AnchorPoint = Vector2.new(0.5, 0.5)
	close.BackgroundColor3 = Color3.fromRGB(255, 70, 70)
	close.BorderSizePixel = 0
	close.AutoButtonColor = false
	close.Text = "×"
	close.TextScaled = true
	close.Font = Enum.Font.GothamBold
	close.TextColor3 = Color3.fromRGB(255, 255, 255)
	close.ZIndex = 5

	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(1, 0)
	closeCorner.Parent = close

	local closeStroke = Instance.new("UIStroke")
	closeStroke.Parent = close
	closeStroke.Thickness = 1
	closeStroke.Color = Color3.fromRGB(255, 255, 255)
	closeStroke.Transparency = 0.45

	dropBrainrotAnimConn = RunService.RenderStepped:Connect(function()
		if not gui.Parent then return end
		grad.Rotation = (grad.Rotation + 0.5) % 360
	end)

	task.defer(function()
		btn.Size = UDim2.new(0, 0, 0, 0)
		shadow.Size = UDim2.new(0, 0, 0, 0)

		TweenService:Create(
			btn,
			TweenInfo.new(0.30, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Size = UDim2.new(0, 72, 0, 72) }
		):Play()

		TweenService:Create(
			shadow,
			TweenInfo.new(0.30, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Size = UDim2.new(0, 92, 0, 92) }
		):Play()

		TweenService:Create(
			uiScale,
			TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Scale = 0.95 }
		):Play()
	end)

	local function setPremiumHover(on)
		if on then
			TweenService:Create(
				btn,
				TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ BackgroundColor3 = Color3.fromRGB(18, 22, 38) }
			):Play()

			TweenService:Create(
				uiScale,
				TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Scale = 1 }
			):Play()

			stroke.Transparency = 0.02
			glowStroke.Transparency = 0.62
		else
			TweenService:Create(
				btn,
				TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ BackgroundColor3 = Color3.fromRGB(14, 18, 30) }
			):Play()

			TweenService:Create(
				uiScale,
				TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ Scale = 0.95 }
			):Play()

			stroke.Transparency = 0.15
			glowStroke.Transparency = 0.72
		end
	end

	btn.MouseEnter:Connect(function()
		setPremiumHover(true)
	end)

	btn.MouseLeave:Connect(function()
		setPremiumHover(false)
	end)

	btn.MouseButton1Down:Connect(function()
		TweenService:Create(
			uiScale,
			TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Scale = 0.90 }
		):Play()
	end)

	btn.MouseButton1Up:Connect(function()
		TweenService:Create(
			uiScale,
			TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
			{ Scale = 1 }
		):Play()
	end)

	close.MouseEnter:Connect(function()
		TweenService:Create(
			close,
			TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ BackgroundColor3 = Color3.fromRGB(255, 95, 95) }
		):Play()
	end)

	close.MouseLeave:Connect(function()
		TweenService:Create(
			close,
			TweenInfo.new(0.10, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ BackgroundColor3 = Color3.fromRGB(255, 70, 70) }
		):Play()
	end)

	close.MouseButton1Click:Connect(function()
		Config["Drop Brainrot Btn"] = false
		Config["DropBrainrotPos"] = nil
		saveConfig()
		destroyDropBrainrotGui()
	end)

	btn.MouseButton1Click:Connect(function()
		runDropBrainrot()
	end)

	local dragging = false
	local dragStart
	local startPos
	local dragInput

	local function updateDrag(input)
		local delta = input.Position - dragStart

		btn.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)

		shadow.Position = UDim2.new(
			btn.Position.X.Scale,
			btn.Position.X.Offset + 3,
			btn.Position.Y.Scale,
			btn.Position.Y.Offset + 3
		)
	end

	btn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = input.Position
			startPos = btn.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					Config["DropBrainrotPos"] = {btn.Position.X.Scale, btn.Position.X.Offset, btn.Position.Y.Scale, btn.Position.Y.Offset}
					saveConfig()
				end
			end)
		end
	end)

	btn.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == dragInput then
			updateDrag(input)
		end
	end)

	return gui
end

createButton("Drop Brainrot Btn", function()
	if dropBrainrotGui then
		Config["Drop Brainrot Btn"] = false
		Config["DropBrainrotPos"] = nil
		saveConfig()
		destroyDropBrainrotGui()
		return
	end

	Config["Drop Brainrot Btn"] = true
	saveConfig()
	dropBrainrotGui = createDropBrainrotButton()
end)

-- Selector de modo de Drop debajo de "Drop Brainrot Btn".
dropModeRow = createButton("Drop Mode: " .. dropMode, function()
	if dropBrainrotActive then
		stopDropBrainrot()
	end

	dropMode = (dropMode == "Fling") and "Jump Drop" or "Fling"
	Config["Drop Brainrot Mode"] = dropMode
	saveConfig()
	updateDropModeDisplay()
end)
updateDropModeDisplay()

if Config["Drop Brainrot Btn"] then
	task.defer(function()
		dropBrainrotGui = createDropBrainrotButton()
	end)
end

-- ================= END =================


-- ================= SERVER HOPPER =================

local TeleportService = game:GetService("TeleportService")
local Players = game:GetService("Players")

local function serverHop()
	local player = Players.LocalPlayer
	local placeId = game.PlaceId
	local jobId = game.JobId

	local success, servers = pcall(function()
		return game.HttpService:JSONDecode(
			game:HttpGet(
				"https://games.roblox.com/v1/games/" ..
				placeId ..
				"/servers/Public?sortOrder=Asc&limit=100"
			)
		)
	end)

	if success and servers and servers.data then
		for _, server in ipairs(servers.data) do
			if server.playing < server.maxPlayers and server.id ~= jobId then
				TeleportService:TeleportToPlaceInstance(
					placeId,
					server.id,
					player
				)
				break
			end
		end
	end
end

createButton("Server Hopper", function()
	serverHop()
end)

-- ================= END SERVER HOPPER =================
UI.finish()
UI.open()
end

if splash then
splash:Destroy()
end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local LP = Players.LocalPlayer

local function playIntro(accentColor, onFinished)
accentColor = accentColor or Color3.fromRGB(192, 192, 192)

local introStart = os.clock()

local playerGui = LP:WaitForChild("PlayerGui")

local introGui = Instance.new("ScreenGui")
introGui.Name = "ReusableIntro"
introGui.IgnoreGuiInset = true
introGui.ResetOnSpawn = false
introGui.DisplayOrder = 100
introGui.Parent = playerGui

local darkBg = Instance.new("Frame")
darkBg.Size = UDim2.new(1, 0, 1, 0)
darkBg.BackgroundColor3 = Color3.fromRGB(2, 4, 14)
darkBg.BackgroundTransparency = 1
darkBg.BorderSizePixel = 0
darkBg.Parent = introGui

local bgGrad = Instance.new("UIGradient")
bgGrad.Color = ColorSequence.new(
	Color3.fromRGB(8, 12, 30),
	Color3.fromRGB(0, 0, 4)
)
bgGrad.Rotation = 90
bgGrad.Parent = darkBg

local stars = {}
for i = 1, 60 do
	local s = Instance.new("Frame")
	local size = math.random(1, 4)
	s.Size = UDim2.new(0, size, 0, size)
	s.Position = UDim2.new(math.random(), 0, math.random(), 0)
	s.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	s.BackgroundTransparency = 1
	s.BorderSizePixel = 0
	s.Parent = introGui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(1, 0)
	corner.Parent = s

	stars[i] = {
		frame = s,
		speed = 0.005 + math.random() * 0.025,
		targetTrans = 0.05 + math.random() * 0.35,
	}
end

local moonContainer = Instance.new("Frame")
moonContainer.Size = UDim2.new(0, 140, 0, 140)
moonContainer.AnchorPoint = Vector2.new(0.5, 0.5)
moonContainer.Position = UDim2.new(0.78, 0, -0.3, 0)
moonContainer.BackgroundTransparency = 1
moonContainer.Parent = introGui

local moonGlow = Instance.new("Frame")
moonGlow.Size = UDim2.new(2.2, 0, 2.2, 0)
moonGlow.AnchorPoint = Vector2.new(0.5, 0.5)
moonGlow.Position = UDim2.new(0.5, 0, 0.5, 0)
moonGlow.BackgroundColor3 = Color3.fromRGB(200, 220, 255)
moonGlow.BackgroundTransparency = 1
moonGlow.BorderSizePixel = 0
moonGlow.Parent = moonContainer
Instance.new("UICorner", moonGlow).CornerRadius = UDim.new(1, 0)

local moonHalo = Instance.new("Frame")
moonHalo.Size = UDim2.new(1.4, 0, 1.4, 0)
moonHalo.AnchorPoint = Vector2.new(0.5, 0.5)
moonHalo.Position = UDim2.new(0.5, 0, 0.5, 0)
moonHalo.BackgroundColor3 = Color3.fromRGB(255, 255, 240)
moonHalo.BackgroundTransparency = 1
moonHalo.BorderSizePixel = 0
moonHalo.Parent = moonContainer
Instance.new("UICorner", moonHalo).CornerRadius = UDim.new(1, 0)

local moon = Instance.new("Frame")
moon.Size = UDim2.new(1, 0, 1, 0)
moon.BackgroundColor3 = Color3.fromRGB(240, 240, 230)
moon.BackgroundTransparency = 1
moon.BorderSizePixel = 0
moon.Parent = moonContainer
Instance.new("UICorner", moon).CornerRadius = UDim.new(1, 0)

local moonGrad = Instance.new("UIGradient")
moonGrad.Color = ColorSequence.new(
	Color3.fromRGB(255, 255, 240),
	Color3.fromRGB(150, 155, 170)
)
moonGrad.Rotation = 135
moonGrad.Parent = moon

local craterData = {
	{0.25, 0.22, 22},
	{0.58, 0.38, 12},
	{0.60, 0.68, 16},
	{0.32, 0.70, 9},
}

for _, cd in ipairs(craterData) do
	local c = Instance.new("Frame")
	c.Size = UDim2.new(0, cd[3], 0, cd[3])
	c.Position = UDim2.new(cd[1], 0, cd[2], 0)
	c.BackgroundColor3 = Color3.fromRGB(170, 170, 165)
	c.BackgroundTransparency = 1
	c.BorderSizePixel = 0
	c.Parent = moon
	Instance.new("UICorner", c).CornerRadius = UDim.new(1, 0)
end

local center = Instance.new("Frame")
center.AnchorPoint = Vector2.new(0.5, 0.5)
center.Position = UDim2.new(0.5, 0, 0.5, 0)
center.Size = UDim2.new(0, 600, 0, 240)
center.BackgroundTransparency = 1
center.Parent = introGui

local lineTop = Instance.new("Frame")
lineTop.AnchorPoint = Vector2.new(0.5, 0)
lineTop.Position = UDim2.new(0.5, 0, 0, 60)
lineTop.Size = UDim2.new(0, 0, 0, 2)
lineTop.BackgroundColor3 = accentColor
lineTop.BorderSizePixel = 0
lineTop.Parent = center

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 80)
title.Position = UDim2.new(0, 0, 0, 80)
title.BackgroundTransparency = 1
title.Text = "TokitoHub"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBlack
title.TextSize = 76
title.TextTransparency = 1
title.TextStrokeTransparency = 1
title.TextStrokeColor3 = accentColor
title.Parent = center

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, 0, 0, 24)
subtitle.Position = UDim2.new(0, 0, 0, 170)
subtitle.BackgroundTransparency = 1
subtitle.Text = "by Tokito/Andres"
subtitle.TextColor3 = accentColor
subtitle.Font = Enum.Font.GothamMedium
subtitle.TextSize = 18
subtitle.TextTransparency = 1
subtitle.Parent = center

local lineBot = Instance.new("Frame")
lineBot.AnchorPoint = Vector2.new(0.5, 1)
lineBot.Position = UDim2.new(0.5, 0, 1, -10)
lineBot.Size = UDim2.new(0, 0, 0, 2)
lineBot.BackgroundColor3 = accentColor
lineBot.BorderSizePixel = 0
lineBot.Parent = center

local shootStar = Instance.new("Frame")
shootStar.Size = UDim2.new(0, 100, 0, 2)
shootStar.AnchorPoint = Vector2.new(0.5, 0.5)
shootStar.Position = UDim2.new(-0.1, 0, 0.18, 0)
shootStar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
shootStar.BackgroundTransparency = 1
shootStar.BorderSizePixel = 0
shootStar.Rotation = 20
shootStar.Parent = introGui

local shootGlow = Instance.new("UIStroke")
shootGlow.Color = Color3.fromRGB(255, 255, 240)
shootGlow.Thickness = 4
shootGlow.Transparency = 0.5
shootGlow.Parent = shootStar

local introActive = true
local driftConn = RunService.Heartbeat:Connect(function()
	if not introActive then
		return
	end

	for _, sd in ipairs(stars) do
		local pos = sd.frame.Position
		local newX = pos.X.Scale - sd.speed
		if newX < -0.02 then
			newX = 1.2
		end
		sd.frame.Position = UDim2.new(newX, 0, pos.Y.Scale, pos.Y.Offset)
	end
end)

TweenService:Create(darkBg, TweenInfo.new(0.5), {BackgroundTransparency = 0.5}):Play()
for _, sd in ipairs(stars) do
	task.delay(math.random() * 0.6, function()
		if sd.frame and sd.frame.Parent then
			TweenService:Create(sd.frame, TweenInfo.new(0.4 + math.random() * 0.4), {
				BackgroundTransparency = sd.targetTrans
			}):Play()
		end
	end)
end

task.wait(0.6)

TweenService:Create(moonContainer, TweenInfo.new(1.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
	Position = UDim2.new(0.78, 0, 0.24, 0)
}):Play()
TweenService:Create(moon, TweenInfo.new(0.8, Enum.EasingStyle.Quad), {BackgroundTransparency = 0}):Play()
TweenService:Create(moonHalo, TweenInfo.new(1), {BackgroundTransparency = 0.55}):Play()
TweenService:Create(moonGlow, TweenInfo.new(1.2), {BackgroundTransparency = 0.78}):Play()

task.wait(1.2)

task.spawn(function()
	TweenService:Create(shootStar, TweenInfo.new(0.06), {BackgroundTransparency = 0.1}):Play()
	TweenService:Create(shootStar, TweenInfo.new(0.7, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Position = UDim2.new(1.1, 0, 0.42, 0)
	}):Play()
	task.wait(0.55)
	TweenService:Create(shootStar, TweenInfo.new(0.2), {BackgroundTransparency = 1}):Play()
end)

TweenService:Create(lineTop, TweenInfo.new(0.6, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
	Size = UDim2.new(0, 480, 0, 2)
}):Play()
TweenService:Create(lineBot, TweenInfo.new(0.6, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
	Size = UDim2.new(0, 480, 0, 2)
}):Play()

task.wait(0.15)

TweenService:Create(title, TweenInfo.new(0.55, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
	TextTransparency = 0,
	TextStrokeTransparency = 0.3
}):Play()

task.wait(0.55)

TweenService:Create(subtitle, TweenInfo.new(0.45), {TextTransparency = 0}):Play()
task.wait(0.25)

for _ = 1, 3 do
	TweenService:Create(title, TweenInfo.new(0.07), {TextColor3 = accentColor}):Play()
	task.wait(0.07)
	TweenService:Create(title, TweenInfo.new(0.07), {TextColor3 = Color3.fromRGB(255, 255, 255)}):Play()
	task.wait(0.07)
end

task.wait(0.15)

TweenService:Create(center, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
	Size = UDim2.new(0, 0, 0, 0)
}):Play()
TweenService:Create(title, TweenInfo.new(0.4), {TextTransparency = 1, TextStrokeTransparency = 1}):Play()
TweenService:Create(subtitle, TweenInfo.new(0.35), {TextTransparency = 1}):Play()
TweenService:Create(lineTop, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
	Size = UDim2.new(0, 0, 0, 2)
}):Play()
TweenService:Create(lineBot, TweenInfo.new(0.35, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {
	Size = UDim2.new(0, 0, 0, 2)
}):Play()

TweenService:Create(darkBg, TweenInfo.new(0.6), {BackgroundTransparency = 1}):Play()
TweenService:Create(moonContainer, TweenInfo.new(0.6, Enum.EasingStyle.Quad), {
	Position = UDim2.new(0.78, 0, 1.2, 0)
}):Play()
TweenService:Create(moon, TweenInfo.new(0.6), {BackgroundTransparency = 1}):Play()
TweenService:Create(moonHalo, TweenInfo.new(0.6), {BackgroundTransparency = 1}):Play()
TweenService:Create(moonGlow, TweenInfo.new(0.6), {BackgroundTransparency = 1}):Play()

for _, sd in ipairs(stars) do
	TweenService:Create(sd.frame, TweenInfo.new(0.6), {BackgroundTransparency = 1}):Play()
end

local elapsed = os.clock() - introStart
local remaining = 6 - elapsed
if remaining > 0 then
	task.wait(remaining)
end

introActive = false
if driftConn then
	driftConn:Disconnect()
end
introGui:Destroy()

if onFinished then
	onFinished()
end

end

if shouldSkipIntro() then
	createMenu()
	pcall(function() gui:SetAttribute("TokitoReady",true) end)
else
	playIntro(Color3.fromRGB(192, 192, 192), function()
		createMenu()
		pcall(function() gui:SetAttribute("TokitoReady",true) end)
	end)
end
