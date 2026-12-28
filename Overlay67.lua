--====================================================--
--              OVERLAY STUDIO v4.0
--           ANDROID / TABLET (DELTA)

--   Pon tus imágenes en: Delta/Workspace/ImagenesToki
--====================================================--

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local CONFIG = {
FOLDER = "ImagenesToki",
STATE_FILE = "ImagenesToki_config.json",
FORMATS = { png = true, jpg = true, jpeg = true, bmp = true, tga = true },
UNSUPPORTED = { webp = true, gif = true, heic = true, heif = true, avif = true },
REFRESH_SECONDS = 2.5,
DEFAULT_WIDTH = 260,
MIN_WIDTH = 60,
MIN_TEXT = 10,
MAX_TEXT = 60,
}

local C = {
Bg = Color3.fromRGB(23, 21, 31),
Panel = Color3.fromRGB(33, 30, 44),
Surface = Color3.fromRGB(49, 45, 64),
Paper = Color3.fromRGB(240, 236, 243),
Shade = Color3.fromRGB(216, 209, 222),
Ink = Color3.fromRGB(42, 33, 48),
Text = Color3.fromRGB(246, 242, 248),
Muted = Color3.fromRGB(166, 159, 182),
Accent = Color3.fromRGB(247, 168, 184),
AccentInk = Color3.fromRGB(52, 22, 34),
Danger = Color3.fromRGB(255, 122, 122),
}

local TEXT_COLORS = {
Color3.fromRGB(255, 255, 255),
Color3.fromRGB(247, 168, 184),
Color3.fromRGB(255, 220, 90),
Color3.fromRGB(128, 230, 170),
Color3.fromRGB(120, 195, 255),
}

local FONT = Enum.Font.Gotham
local FONT_MEDIUM = Enum.Font.GothamMedium
local FONT_BOLD = Enum.Font.GothamBold
local CENTER = Enum.TextXAlignment.Center
local BACK = Enum.EasingStyle.Back
local QUAD = Enum.EasingStyle.Quad
local IN = Enum.EasingDirection.In

--====================================================--
-- FUNCIONES DEL EJECUTOR
--====================================================--

local GetAsset = (type(getcustomasset) == "function" and getcustomasset)
or (type(getsynasset) == "function" and getsynasset)
or nil

local MISSING = {}

local function Need(name, fn)
if type(fn) ~= "function" then
table.insert(MISSING, name)
end
end

Need("readfile", readfile)
Need("writefile", writefile)
Need("listfiles", listfiles)
Need("isfolder", isfolder)
Need("makefolder", makefolder)
Need("delfile", delfile)
Need("getcustomasset", GetAsset)

local CAN_FILES = #MISSING == 0

local function FileExists(path)
if type(isfile) == "function" then
local ok, result = pcall(isfile, path)
return ok and result == true
end

return (pcall(readfile, path))

end

--====================================================--
-- INTERFAZ BASE
--====================================================--

local function Create(class, parent, properties)
local object = Instance.new(class)

if object:IsA("GuiObject") then
object.BorderSizePixel = 0
end

for key, value in pairs(properties or {}) do
object[key] = value
end

object.Parent = parent
return object

end

-- Quita versiones anteriores
for _, name in ipairs({ "OverlayPanel", "OverlayStudio" }) do
local old = PlayerGui:FindFirstChild(name)

if old then
old:Destroy()
end

end

local GUI = Create("ScreenGui", PlayerGui, {
Name = "OverlayStudio",
ResetOnSpawn = false,
IgnoreGuiInset = true,
DisplayOrder = 999,
ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

local alive = true
local connections = {}

local function Track(connection)
table.insert(connections, connection)
end

GUI.Destroying:Connect(function()
alive = false

for _, connection in ipairs(connections) do
connection:Disconnect()
end

end)

local function Layer(name, zindex)
return Create("Frame", GUI, {
Name = name,
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ZIndex = zindex,
})
end

local OverlayLayer = Layer("Pantalla", 10) -- debajo del panel
local PeekLayer = Layer("Vista", 100)      -- encima del panel

local function ScreenSize()
local size = GUI.AbsoluteSize

if size.X > 1 and size.Y > 1 then
return size
end

local camera = workspace.CurrentCamera
return camera and camera.ViewportSize or Vector2.new(800, 390)

end

--====================================================--
-- ANIMACIONES Y ESTILO
--====================================================--

local function Corner(object, radius)
return Create("UICorner", object, { CornerRadius = UDim.new(0, radius or 10) })
end

local function Stroke(object, color, thickness, transparency)
return Create("UIStroke", object, {
Color = color,
Thickness = thickness or 1,
Transparency = transparency or 0,
ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
})
end

local function Padding(object, left, right, top, bottom)
Create("UIPadding", object, {
PaddingLeft = UDim.new(0, left),
PaddingRight = UDim.new(0, right),
PaddingTop = UDim.new(0, top or 0),
PaddingBottom = UDim.new(0, bottom or 0),
})
end

local function Tween(object, duration, goal, style, direction)
local info = TweenInfo.new(
duration,
style or Enum.EasingStyle.Quint,
direction or Enum.EasingDirection.Out
)

local tween = TweenService:Create(object, info, goal)
tween:Play()
return tween

end

local function ScaleOf(object)
return object:FindFirstChildOfClass("UIScale") or Create("UIScale", object)
end

local function Pop(object, from, duration)
local scale = ScaleOf(object)
scale.Scale = from or 0.85
Tween(scale, duration or 0.35, { Scale = 1 }, BACK)
end

--====================================================--
-- TOQUES (cada dedo se sigue por separado)
--====================================================--

local drags = {}

local function IsPointer(input)
return input.UserInputType == Enum.UserInputType.Touch
or input.UserInputType == Enum.UserInputType.MouseButton1
end

local function PointerKey(input)
if input.UserInputType == Enum.UserInputType.Touch then
return input
end

return "mouse"

end

local function Point(input)
return Vector2.new(input.Position.X, input.Position.Y)
end

local function Drag(input, onMove, onEnd)
local key = PointerKey(input)
drags[key] = drags[key] or {}
table.insert(drags[key], { move = onMove, finish = onEnd })
end

Track(UIS.InputChanged:Connect(function(input)
local key = nil

if input.UserInputType == Enum.UserInputType.Touch then
key = input
elseif input.UserInputType == Enum.UserInputType.MouseMovement then
key = "mouse"
end

local list = key and drags[key]

if list then
for _, drag in ipairs(list) do
if drag.move then
drag.move(Point(input))
end
end
end

end))

Track(UIS.InputEnded:Connect(function(input)
if not IsPointer(input) then
return
end

local key = PointerKey(input)
local list = drags[key]

if not list then
return
end

drags[key] = nil

for _, drag in ipairs(list) do
if drag.finish then
drag.finish(Point(input))
end
end

end))

--====================================================--
-- COMPONENTES
--====================================================--

local function AddPress(button, target)
local scale = ScaleOf(target or button)

button.InputBegan:Connect(function(input)
if not IsPointer(input) then
return
end

Tween(scale, 0.08, { Scale = 0.94 })    

Drag(input, nil, function()    
    Tween(scale, 0.3, { Scale = 1 }, BACK)    
end)

end)

end

-- Hace que los botones se encojan desde el centro
local function CenterPivot(object)
if object.AnchorPoint.X ~= 0 or object.AnchorPoint.Y ~= 0 then
return
end

local p, s = object.Position, object.Size

object.AnchorPoint = Vector2.new(0.5, 0.5)
object.Position = UDim2.new(
p.X.Scale + s.X.Scale / 2, p.X.Offset + s.X.Offset / 2,
p.Y.Scale + s.Y.Scale / 2, p.Y.Offset + s.Y.Offset / 2
)

end

local function Label(parent, text, properties)
local label = Create("TextLabel", parent, {
Text = text,
Font = FONT,
TextSize = 12,
TextColor3 = C.Text,
BackgroundTransparency = 1,
TextWrapped = true,
TextXAlignment = Enum.TextXAlignment.Left,
})

for key, value in pairs(properties or {}) do
label[key] = value
end

return label

end

local function Button(parent, text, properties)
local button = Create("TextButton", parent, {
Text = text,
Font = FONT_MEDIUM,
TextSize = 12,
TextColor3 = C.Text,
BackgroundColor3 = C.Surface,
AutoButtonColor = false,
Size = UDim2.fromScale(1, 1),
})

for key, value in pairs(properties or {}) do
button[key] = value
end

Corner(button, 10)
CenterPivot(button)
AddPress(button)
return button

end

local function Input(parent, placeholder, properties)
local box = Create("TextBox", parent, {
Text = "",
PlaceholderText = placeholder,
PlaceholderColor3 = C.Muted,
TextColor3 = C.Text,
BackgroundColor3 = C.Panel,
Font = FONT,
TextSize = 13,
ClearTextOnFocus = false,
TextXAlignment = Enum.TextXAlignment.Left,
Size = UDim2.fromScale(1, 1),
})

for key, value in pairs(properties or {}) do
box[key] = value
end

Corner(box, 10)
Padding(box, 10, 10, 4, 4)
return box

end

local function ScrollList(parent)
local scroll = Create("ScrollingFrame", parent, {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollingDirection = Enum.ScrollingDirection.Y,
ScrollBarThickness = 3,
ScrollBarImageColor3 = C.Muted,
})

Create("UIListLayout", scroll, {
Padding = UDim.new(0, 8),
SortOrder = Enum.SortOrder.LayoutOrder,
})

Padding(scroll, 2, 7, 2, 8)

local count = 0

local function Row(height)
count += 1

return Create("Frame", scroll, {    
    Size = UDim2.new(1, 0, 0, height),    
    BackgroundTransparency = 1,    
    LayoutOrder = count,    
})

end

return scroll, Row

end

local function Slider(parent, title, format)
local slider = { min = 0, max = 1, value = 0 }

Label(parent, title, { Size = UDim2.new(0.65, 0, 0, 18), Font = FONT_MEDIUM })

local valueLabel = Label(parent, "", {
Position = UDim2.fromScale(0.65, 0),
Size = UDim2.new(0.35, 0, 0, 18),
TextColor3 = C.Muted,
TextXAlignment = Enum.TextXAlignment.Right,
})

local hit = Create("TextButton", parent, {
Position = UDim2.fromOffset(0, 18),
Size = UDim2.new(1, 0, 0, 28),
BackgroundTransparency = 1,
Text = "",
})

local track = Create("Frame", hit, {
Position = UDim2.new(0, 9, 0.5, -3),
Size = UDim2.new(1, -18, 0, 6),
BackgroundColor3 = C.Surface,
})
Corner(track, 3)

local fill = Create("Frame", track, { BackgroundColor3 = C.Accent })
Corner(fill, 3)

local knob = Create("Frame", track, {
AnchorPoint = Vector2.new(0.5, 0.5),
Size = UDim2.fromOffset(18, 18),
BackgroundColor3 = C.Text,
})
Corner(knob, 9)

function slider.Set(value, min, max)
slider.min = min or slider.min
slider.max = max or slider.max
slider.value = math.clamp(value, slider.min, slider.max)

local range = slider.max - slider.min    
local alpha = range > 0 and (slider.value - slider.min) / range or 0    

fill.Size = UDim2.fromScale(alpha, 1)    
knob.Position = UDim2.fromScale(alpha, 0.5)    
valueLabel.Text = format(slider.value)

end

local function FromX(x)
local width = math.max(track.AbsoluteSize.X, 1)
local alpha = math.clamp((x - track.AbsolutePosition.X) / width, 0, 1)

slider.Set(slider.min + alpha * (slider.max - slider.min))    

if slider.changed then    
    slider.changed(slider.value)    
end

end

hit.InputBegan:Connect(function(input)
if not IsPointer(input) then
return
end

local scroller = hit:FindFirstAncestorOfClass("ScrollingFrame")    

if scroller then    
    scroller.ScrollingEnabled = false    
end    

if slider.grabbed then    
    slider.grabbed()    
end    

Tween(ScaleOf(knob), 0.15, { Scale = 1.35 })    
FromX(input.Position.X)    

Drag(input, function(point)    
    FromX(point.X)    
end, function()    
    if scroller then    
        scroller.ScrollingEnabled = true    
    end    

    Tween(ScaleOf(knob), 0.25, { Scale = 1 }, BACK)    

    if slider.released then    
        slider.released()    
    end    
end)

end)

return slider

end

local function Toggle(parent, title, onChange)
local toggle = { value = false }

local row = Create("TextButton", parent, {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = C.Panel,
Text = "",
AutoButtonColor = false,
})
Corner(row, 10)
CenterPivot(row)
AddPress(row)

Label(row, title, {
Position = UDim2.fromOffset(10, 0),
Size = UDim2.new(1, -62, 1, 0),
TextSize = 11,
})

local track = Create("Frame", row, {
AnchorPoint = Vector2.new(1, 0.5),
Position = UDim2.new(1, -8, 0.5, 0),
Size = UDim2.fromOffset(38, 22),
BackgroundColor3 = C.Surface,
})
Corner(track, 11)

local knob = Create("Frame", track, {
Position = UDim2.fromOffset(3, 3),
Size = UDim2.fromOffset(16, 16),
BackgroundColor3 = C.Muted,
})
Corner(knob, 8)

function toggle.Set(value)
toggle.value = value

Tween(knob, 0.25, {    
    Position = UDim2.fromOffset(value and 19 or 3, 3),    
    BackgroundColor3 = value and C.AccentInk or C.Muted,    
}, BACK)    

Tween(track, 0.2, { BackgroundColor3 = value and C.Accent or C.Surface })

end

row.Activated:Connect(function()
toggle.Set(not toggle.value)
onChange(toggle.value)
end)

return toggle

end

--====================================================--
-- AJUSTES GUARDADOS
--====================================================--

local State = {
remember = true,
autoMinimize = true,
images = {},
text = {
content = "", size = 22, color = 1,
box = true, locked = false, shown = false,
x = 0.5, y = 0.8,
},
window = { x = 0.5, y = 0.5 },
bubble = { x = 0.07, y = 0.4 },
}

local function NewImageSettings()
return { x = 0.5, y = 0.5, w = 0, opacity = 1, rotation = 0, locked = false, shown = false }
end

local function Merge(target, source)
if type(source) ~= "table" then
return target
end

for key, value in pairs(target) do
if type(value) == "table" then
Merge(value, source[key])
elseif type(source[key]) == type(value) then
target[key] = source[key]
end
end

return target

end

local function LoadState()
if type(readfile) ~= "function" or not FileExists(CONFIG.STATE_FILE) then
return
end

local ok, data = pcall(function()
return HttpService:JSONDecode(readfile(CONFIG.STATE_FILE))
end)

if not ok or type(data) ~= "table" then
return
end

Merge(State, data)

if type(data.images) == "table" then
for name, saved in pairs(data.images) do
State.images[name] = Merge(NewImageSettings(), saved)
end
end

end

LoadState()

local savePending = false

local function SaveNow()
savePending = false

if type(writefile) == "function" then
pcall(function()
writefile(CONFIG.STATE_FILE, HttpService:JSONEncode(State))
end)
end

end

local function Save()
if savePending then
return
end

savePending = true

task.delay(0.6, function()
if savePending and alive then
SaveNow()
end
end)

end

--====================================================--
-- AVISOS
--====================================================--

local Toast = Create("TextLabel", GUI, {
AnchorPoint = Vector2.new(0.5, 1),
Position = UDim2.new(0.5, 0, 1, 80),
Size = UDim2.new(0.85, 0, 0, 42),
BackgroundColor3 = C.Paper,
TextColor3 = C.Ink,
Font = FONT_MEDIUM,
TextSize = 12,
TextWrapped = true,
Visible = false,
ZIndex = 200,
})
Corner(Toast, 12)
Padding(Toast, 12, 12)
Create("UISizeConstraint", Toast, { MaxSize = Vector2.new(380, 60) })

local toastCount = 0

local function Notify(message, isError)
toastCount += 1
local mine = toastCount

Toast.Text = message
Toast.BackgroundColor3 = isError and C.Danger or C.Paper
Toast.Position = UDim2.new(0.5, 0, 1, 80)
Toast.Visible = true

Tween(Toast, 0.4, { Position = UDim2.new(0.5, 0, 1, -14) }, BACK)

task.delay(2.6, function()
if mine == toastCount and alive then
Tween(Toast, 0.25, { Position = UDim2.new(0.5, 0, 1, 80) }, QUAD, IN)
end
end)

end

--====================================================--
-- VENTANA DE CONFIRMACIÓN
--====================================================--

local Modal = Create("TextButton", GUI, {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = Color3.new(0, 0, 0),
BackgroundTransparency = 1,
Text = "",
AutoButtonColor = false,
Visible = false,
ZIndex = 150,
})

local DialogBox = Create("Frame", Modal, {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.38),
Size = UDim2.fromOffset(300, 170),
BackgroundColor3 = C.Panel,
Active = true,
})
Corner(DialogBox, 14)
Stroke(DialogBox, C.Surface)

local DialogTitle = Label(DialogBox, "", {
Position = UDim2.fromOffset(16, 12),
Size = UDim2.new(1, -32, 0, 24),
Font = FONT_BOLD,
TextSize = 15,
})

local DialogMessage = Label(DialogBox, "", {
Position = UDim2.fromOffset(16, 42),
Size = UDim2.new(1, -32, 0, 62),
TextColor3 = C.Muted,
})

local DialogInput = Input(DialogBox, "Nombre nuevo", {
Position = UDim2.fromOffset(16, 52),
Size = UDim2.new(1, -32, 0, 40),
BackgroundColor3 = C.Surface,
})

local DialogCancel = Button(DialogBox, "Cancelar", {
Position = UDim2.new(0, 16, 1, -52),
Size = UDim2.new(0.5, -20, 0, 38),
})

local DialogAccept = Button(DialogBox, "Aceptar", {
Position = UDim2.new(0.5, 4, 1, -52),
Size = UDim2.new(0.5, -20, 0, 38),
TextColor3 = C.AccentInk,
Font = FONT_BOLD,
})

local dialogAction = nil

local function CloseDialog()
dialogAction = nil
DialogInput:ReleaseFocus()

Tween(Modal, 0.15, { BackgroundTransparency = 1 })
Tween(ScaleOf(DialogBox), 0.15, { Scale = 0.8 }, QUAD, IN)

task.delay(0.16, function()
if not dialogAction then
Modal.Visible = false
end
end)

end

local function Ask(options)
dialogAction = options.onConfirm

local wantsInput = options.input ~= nil

DialogTitle.Text = options.title
DialogMessage.Text = options.message or ""
DialogMessage.Visible = not wantsInput
DialogInput.Visible = wantsInput
DialogInput.Text = options.input or ""
DialogAccept.Text = options.confirm or "Aceptar"
DialogAccept.BackgroundColor3 = options.danger and C.Danger or C.Accent

Modal.BackgroundTransparency = 1
Modal.Visible = true
Tween(Modal, 0.2, { BackgroundTransparency = 0.45 })
Pop(DialogBox, 0.75, 0.32)

if wantsInput then
task.delay(0.2, function()
if dialogAction then
DialogInput:CaptureFocus()
end
end)
end

end

local function AcceptDialog()
local action = dialogAction

if action and action(DialogInput.Text) ~= false then
CloseDialog()
end

end

DialogAccept.Activated:Connect(AcceptDialog)
DialogCancel.Activated:Connect(CloseDialog)

DialogInput.FocusLost:Connect(function(enterPressed)
if enterPressed then
AcceptDialog()
end
end)

--====================================================--
-- ARCHIVOS
--====================================================--

local function FullPath(name)
return CONFIG.FOLDER .. "/" .. name
end

local function BaseName(path)
return tostring(path):match("([^/]+)$") or tostring(path)
end

local function Extension(name)
return (name:match("%.([^%.]+)$") or ""):lower()
end

local function StripExtension(name)
return (name:gsub("%.[^%.]+$", ""))
end

local function EnsureFolder()
if isfolder(CONFIG.FOLDER) then
return false
end

makefolder(CONFIG.FOLDER)
return true

end

local function Scan()
if not CAN_FILES then
return nil
end

local ok, list = pcall(function()
EnsureFolder()
return listfiles(CONFIG.FOLDER)
end)

if not ok or type(list) ~= "table" then
return nil
end

local images, unsupported = {}, 0

for _, path in ipairs(list) do
local name = BaseName(path)
local extension = Extension(name)

if name:sub(1, 1) ~= "." then    
    if CONFIG.FORMATS[extension] then    
        table.insert(images, name)    
    elseif CONFIG.UNSUPPORTED[extension] then    
        unsupported += 1    
    end    
end

end

table.sort(images, function(a, b)
return a:lower() < b:lower()
end)

return images, unsupported

end

local function U16(data, i)
local a, b = data:byte(i, i + 1)
return (a or 0) * 256 + (b or 0)
end

local function U16LE(data, i)
local a, b = data:byte(i, i + 1)
return (b or 0) * 256 + (a or 0)
end

-- Lee el formato real y las medidas desde la cabecera del archivo
local function Inspect(data, extension)
if data:sub(1, 8) == "\137PNG\r\n\26\n" then
return "PNG", U16(data, 17) * 65536 + U16(data, 19), U16(data, 21) * 65536 + U16(data, 23)
end

if data:sub(1, 3) == "\255\216\255" then
local i = 3

while i + 8 <= #data and data:byte(i) == 255 do    
    local marker = data:byte(i + 1)    

    if marker == 255 then    
        i += 1    
    elseif marker == 1 or (marker >= 208 and marker <= 217) then    
        i += 2    
    elseif marker >= 192 and marker <= 207    
        and marker ~= 196 and marker ~= 200 and marker ~= 204 then    
        return "JPG", U16(data, i + 7), U16(data, i + 5)    
    else    
        i += 2 + U16(data, i + 2)    
    end    
end    

return "JPG"

end

if data:sub(1, 2) == "BM" then
local width = U16LE(data, 21) * 65536 + U16LE(data, 19)
local height = U16LE(data, 25) * 65536 + U16LE(data, 23)

if height >= 2147483648 then    
    height = 4294967296 - height    
end    

return "BMP", width, height

end

if data:sub(1, 4) == "RIFF" and data:sub(9, 12) == "WEBP" then
return "WEBP"
end

if data:sub(1, 4) == "GIF8" then
return "GIF"
end

if extension == "tga" and #data > 18 then
return "TGA", U16LE(data, 13), U16LE(data, 15)
end

return nil

end

local Meta = {}

local function GetMeta(name)
local meta = Meta[name]

if meta then
return meta
end

meta = { ok = false, bytes = 0 }
Meta[name] = meta

local path = FullPath(name)
local read, data = pcall(readfile, path)

if not read or type(data) ~= "string" then
meta.error = "No se pudo leer el archivo."
return meta
end

meta.bytes = #data
meta.format, meta.width, meta.height = Inspect(data, Extension(name))

if meta.format == "WEBP" or meta.format == "GIF" then
meta.error = "Por dentro es " .. meta.format .. " y Roblox no lo muestra. Conviértela a PNG o JPG."
elseif not meta.format then
meta.error = "El archivo está dañado o no es una imagen."
else
local loaded, asset = pcall(GetAsset, path)

if loaded and type(asset) == "string" and asset ~= "" then    
    meta.ok, meta.asset = true, asset    
else    
    meta.error = "Delta no pudo cargarla. Prueba renombrarla sin símbolos."    
end

end

return meta

end

local function Ratio(name)
local meta = GetMeta(name)

if meta.width and meta.height and meta.width > 0 and meta.height > 0 then
return math.clamp(meta.width / meta.height, 0.1, 10)
end

return 1

end

local function Describe(meta)
local kb = meta.bytes / 1024
local size

if kb >= 1024 then
size = string.format("%.1f MB", kb / 1024)
else
size = string.format("%d KB", math.max(1, math.floor(kb + 0.5)))
end

if meta.width and meta.height then
return string.format("%s, %d × %d, %s", meta.format, meta.width, meta.height, size)
end

return meta.format .. ", " .. size

end

local function CleanName(text)
text = text:gsub('[/:%*%?"<>|%c]', "")

local length = utf8.len(text)

if length and length > 40 then
text = text:sub(1, utf8.offset(text, 41) - 1)
end

text = text:gsub("^[%s%.]+", "")
text = text:gsub("[%s%.]+$", "")
return text

end

local function CopyVerified(path, data)
writefile(path, data)
assert(readfile(path) == data, "copia incompleta")
end

local function RenameFile(oldName, typed)
local extension = oldName:match("%.([^%.]+)$")
local base = CleanName(typed)
local suffix = "." .. extension:lower()

if base:lower():sub(-#suffix) == suffix then
base = CleanName(base:sub(1, -#suffix - 1))
end

if base == "" then
return nil, "Escribe un nombre."
end

local newName = base .. "." .. extension

if newName == oldName then
return oldName
end

local onlyCase = newName:lower() == oldName:lower()

if not onlyCase then
for _, other in ipairs(Scan() or {}) do
if other:lower() == newName:lower() then
return nil, "Ya hay una imagen con ese nombre."
end
end

if FileExists(FullPath(newName)) then    
    return nil, "Ya existe un archivo con ese nombre."    
end

end

-- Primero se copia y se comprueba; solo entonces se borra el original
local ok = pcall(function()
local data = readfile(FullPath(oldName))

if onlyCase then    
    -- Android no distingue mayúsculas: se pasa por un temporal    
    local temporary = FullPath("renombrando_temp." .. extension)    
    CopyVerified(temporary, data)    
    delfile(FullPath(oldName))    
    CopyVerified(FullPath(newName), data)    
    delfile(temporary)    
else    
    CopyVerified(FullPath(newName), data)    
    delfile(FullPath(oldName))    
end

end)

if not ok then
return nil, "No se pudo renombrar. Revisa la carpeta."
end

return newName

end

--====================================================--
-- IMÁGENES EN PANTALLA
--====================================================--

local Overlays = {}
local SyncSheet, UpdateBadge, SyncTextPage, Minimize

local function Settings(name)
local settings = State.images[name]

if not settings then
settings = NewImageSettings()
State.images[name] = settings
end

return settings

end

local function MaxWidth(name)
local screen = ScreenSize()
return math.max(CONFIG.MIN_WIDTH, math.min(screen.X, screen.Y * Ratio(name)))
end

local function Width(name)
local settings = Settings(name)

if settings.w <= 0 then
local screen = ScreenSize()
settings.w = math.min(CONFIG.DEFAULT_WIDTH, screen.X * 0.6, screen.Y * 0.6 * Ratio(name))
end

return math.clamp(settings.w, CONFIG.MIN_WIDTH, MaxWidth(name))

end

local function Raise(object)
object.Parent = PeekLayer
end

local function Lower(object)
if object.Parent == PeekLayer then
object.Parent = OverlayLayer
end
end

local peeks = {}

-- Muestra algo por encima del panel durante un momento
local function Peek(object)
local token = {}
peeks[object] = token
Raise(object)

task.delay(1.1, function()
if peeks[object] == token then
peeks[object] = nil
Lower(object)
end
end)

end

local function ApplyOverlay(name)
local overlay = Overlays[name]

if not overlay then
return
end

local settings = Settings(name)
local width = Width(name)
local image = overlay.image

image.Size = UDim2.fromOffset(width, width / Ratio(name))
image.Position = UDim2.fromScale(settings.x, settings.y)
image.ImageTransparency = 1 - settings.opacity
image.Rotation = settings.rotation
image.Active = not settings.locked

end

-- Un dedo mueve, dos dedos (pellizco) cambian el tamaño
local function AddGestures(overlay)
local points, base = {}, nil

local function Read()
local list = {}

for _, point in pairs(points) do    
    table.insert(list, point)    
end    

if #list >= 2 then    
    return (list[1] + list[2]) / 2, (list[1] - list[2]).Magnitude    
end    

return list[1], 0

end

local function Rebase()
local middle, spread = Read()

if not middle then    
    base = nil    
    return    
end    

local settings, screen = Settings(overlay.name), ScreenSize()    

base = {    
    middle = middle,    
    spread = spread,    
    width = Width(overlay.name),    
    center = Vector2.new(settings.x * screen.X, settings.y * screen.Y),    
}

end

local function Update()
local middle, spread = Read()

if not base or not middle or Overlays[overlay.name] ~= overlay then    
    return    
end    

local settings, screen = Settings(overlay.name), ScreenSize()    
local center = base.center + (middle - base.middle)    

settings.x = math.clamp(center.X / screen.X, 0, 1)    
settings.y = math.clamp(center.Y / screen.Y, 0, 1)    

if spread > 0 and base.spread > 0 then    
    settings.w = math.clamp(    
        base.width * spread / base.spread,    
        CONFIG.MIN_WIDTH,    
        MaxWidth(overlay.name)    
    )    
end    

ApplyOverlay(overlay.name)

end

overlay.image.InputBegan:Connect(function(input)
if not IsPointer(input) or Settings(overlay.name).locked then
return
end

local key = PointerKey(input)    
points[key] = Point(input)    
Rebase()    

Drag(input, function(point)    
    points[key] = point    
    Update()    
end, function()    
    points[key] = nil    

    if Overlays[overlay.name] == overlay then    
        Rebase()    
        Save()    
        SyncSheet()    
    end    
end)

end)

end

local function ShowOverlay(name, from)
if Overlays[name] then
return true
end

local meta = GetMeta(name)

if not meta.ok then
Notify(meta.error, true)
return false
end

local settings = Settings(name)
local overlay = { name = name }

overlay.image = Create("ImageLabel", OverlayLayer, {
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundTransparency = 1,
Image = meta.asset,
ScaleType = Enum.ScaleType.Fit,
})

Overlays[name] = overlay
settings.shown = true

AddGestures(overlay)
ApplyOverlay(name)

local image = overlay.image

if from then
-- Vuela desde la vista previa hasta su sitio
local size, position = image.Size, image.Position
image.Size, image.Position = from.size, from.position
Raise(image)
Tween(image, 0.55, { Size = size, Position = position })

task.delay(0.55, function()    
    Lower(image)    
end)

else
image.ImageTransparency = 1
Tween(image, 0.3, { ImageTransparency = 1 - settings.opacity })
Pop(image, 0.7)
end

UpdateBadge(name)
Save()
return true

end

local function HideOverlay(name)
local overlay = Overlays[name]

if not overlay then
return
end

Overlays[name] = nil
Settings(name).shown = false

local image = overlay.image
image.Active = false

Tween(image, 0.22, { ImageTransparency = 1 }, QUAD)
Tween(ScaleOf(image), 0.25, { Scale = 0.6 }, BACK, IN)

task.delay(0.26, function()
image:Destroy()
end)

UpdateBadge(name)
Save()

end

--====================================================--
-- TEXTO EN PANTALLA
--====================================================--

local TextOverlay = nil

local function RemoveText()
State.text.shown = false
Save()

if not TextOverlay then
return
end

local frame = TextOverlay.frame
TextOverlay = nil

Tween(ScaleOf(frame), 0.22, { Scale = 0 }, BACK, IN)

task.delay(0.24, function()
frame:Destroy()
end)

end

local function RenderText()
local text = State.text

if not text.shown or text.content == "" then
return
end

local isNew = TextOverlay == nil

if isNew then
local frame = Create("Frame", OverlayLayer, {
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundColor3 = C.Bg,
Active = true,
ZIndex = 5,
})
Corner(frame, 12)

local label = Label(frame, "", {    
    AnchorPoint = Vector2.new(0.5, 0.5),    
    Position = UDim2.fromScale(0.5, 0.5),    
    Size = UDim2.new(1, -20, 1, -10),    
    Font = FONT_BOLD,    
    TextXAlignment = CENTER,    
    TextStrokeColor3 = Color3.new(0, 0, 0),    
})    

local close = Button(frame, "×", {    
    AnchorPoint = Vector2.new(0.5, 0.5),    
    Position = UDim2.new(1, -2, 0, 2),    
    Size = UDim2.fromOffset(24, 24),    
    TextSize = 16,    
})    

TextOverlay = { frame = frame, label = label, close = close }    

close.Activated:Connect(function()    
    RemoveText()    
    SyncTextPage()    
end)    

frame.InputBegan:Connect(function(input)    
    if not IsPointer(input) or State.text.locked then    
        return    
    end    

    local start, screen = Point(input), ScreenSize()    
    local x, y = State.text.x * screen.X, State.text.y * screen.Y    

    Drag(input, function(point)    
        State.text.x = math.clamp((x + point.X - start.X) / screen.X, 0, 1)    
        State.text.y = math.clamp((y + point.Y - start.Y) / screen.Y, 0, 1)    
        frame.Position = UDim2.fromScale(State.text.x, State.text.y)    
    end, Save)    
end)

end

local screen = ScreenSize()
local frame, label = TextOverlay.frame, TextOverlay.label
local maxWidth, maxHeight = screen.X * 0.9, screen.Y * 0.85
local size = text.size
local bounds

-- Si no cabe en la pantalla, se dibuja más pequeño
while true do
bounds = TextService:GetTextSize(text.content, size, FONT_BOLD, Vector2.new(maxWidth - 28, 10000))

if bounds.Y + 20 <= maxHeight or size <= CONFIG.MIN_TEXT then    
    break    
end    

size = math.max(CONFIG.MIN_TEXT, size - 2)

end

frame.Size = UDim2.fromOffset(
math.min(maxWidth, bounds.X + 32),
math.min(maxHeight, bounds.Y + 20)
)
frame.Position = UDim2.fromScale(text.x, text.y)
frame.BackgroundTransparency = text.box and 0.12 or 1
frame.Active = not text.locked

label.Text = text.content
label.TextSize = size
label.TextColor3 = TEXT_COLORS[text.color] or TEXT_COLORS[1]
label.TextStrokeTransparency = text.box and 1 or 0.35

TextOverlay.close.Visible = not text.locked

if isNew then
Pop(frame, 0.6)
end

end

--====================================================--
-- PANEL PRINCIPAL
--====================================================--

local RAIL = 68

local Main = Create("Frame", GUI, {
Name = "Panel",
AnchorPoint = Vector2.new(0.5, 0.5),
BackgroundColor3 = C.Bg,
Active = true,
ZIndex = 50,
})
Corner(Main, 16)
Stroke(Main, C.Surface)

local Header = Create("Frame", Main, {
Size = UDim2.new(1, 0, 0, 46),
BackgroundTransparency = 1,
Active = true,
})

Label(Header, "Overlay Studio", {
Position = UDim2.fromOffset(16, 0),
Size = UDim2.new(0, 132, 1, 0),
Font = FONT_BOLD,
TextSize = 16,
})

local CountLabel = Label(Header, "", {
Position = UDim2.fromOffset(154, 0),
Size = UDim2.new(1, -204, 1, 0),
TextColor3 = C.Muted,
TextSize = 11,
})

local MinimizeButton = Button(Header, "—", {
Position = UDim2.new(1, -42, 0, 8),
Size = UDim2.fromOffset(32, 30),
})

local Rail = Create("Frame", Main, {
Position = UDim2.fromOffset(8, 46),
Size = UDim2.new(0, RAIL, 1, -54),
BackgroundColor3 = C.Panel,
})
Corner(Rail, 12)

local Indicator = Create("Frame", Rail, {
Position = UDim2.fromOffset(4, 6),
Size = UDim2.new(1, -8, 0, 54),
BackgroundColor3 = C.Surface,
})
Corner(Indicator, 10)

Corner(Create("Frame", Indicator, {
Position = UDim2.new(0, 0, 0.5, -12),
Size = UDim2.fromOffset(3, 24),
BackgroundColor3 = C.Accent,
}), 2)

local Pages = Create("Frame", Main, {
Position = UDim2.fromOffset(RAIL + 16, 46),
Size = UDim2.new(1, -RAIL - 24, 1, -54),
BackgroundTransparency = 1,
ClipsDescendants = true,
})

local Tabs = {}
local currentTab = nil

local function SelectTab(key)
local tab = Tabs[key]

if key == currentTab then
return
end

currentTab = key
Tween(Indicator, 0.35, { Position = UDim2.fromOffset(4, tab.y) }, BACK)

for other, data in pairs(Tabs) do
data.page.Visible = other == key
Tween(data.label, 0.2, { TextColor3 = other == key and C.Text or C.Muted })
end

tab.page.Position = UDim2.fromOffset(0, 22)
Tween(tab.page, 0.35, { Position = UDim2.fromOffset(0, 0) })

if tab.onShow then
tab.onShow()
end

end

local function AddTab(key, icon, title, index)
local y = 6 + (index - 1) * 58

local button = Create("TextButton", Rail, {
Position = UDim2.fromOffset(4, y),
Size = UDim2.new(1, -8, 0, 54),
BackgroundTransparency = 1,
Text = "",
ZIndex = 2,
})
CenterPivot(button)
AddPress(button)

Label(button, icon, {
Position = UDim2.fromOffset(0, 4),
Size = UDim2.new(1, 0, 0, 30),
TextSize = 20,
TextXAlignment = CENTER,
})

local label = Label(button, title, {
Position = UDim2.fromOffset(0, 34),
Size = UDim2.new(1, 0, 0, 16),
TextSize = 10,
Font = FONT_MEDIUM,
TextColor3 = C.Muted,
TextXAlignment = CENTER,
})

local page = Create("Frame", Pages, {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
Visible = false,
})

Tabs[key] = { y = y, page = page, label = label }

button.Activated:Connect(function()
SelectTab(key)
end)

return page

end

local PhotosPage = AddTab("fotos", "🖼️", "Fotos", 1)
local TextPage = AddTab("texto", "✏️", "Texto", 2)
local SettingsPage = AddTab("ajustes", "⚙️", "Ajustes", 3)

--====================================================--
-- GALERÍA
--====================================================--

local Toolbar = Create("Frame", PhotosPage, {
Size = UDim2.new(1, 0, 0, 34),
BackgroundTransparency = 1,
})

local Search = Input(Toolbar, "Buscar imagen", { Size = UDim2.new(1, -96, 1, 0) })

local RefreshButton = Button(Toolbar, "Actualizar", {
Position = UDim2.new(1, -90, 0, 0),
Size = UDim2.new(0, 90, 1, 0),
})

local Notice = Label(PhotosPage, "", {
Position = UDim2.fromOffset(2, 38),
Size = UDim2.new(1, -4, 0, 28),
TextColor3 = C.Accent,
TextSize = 11,
Visible = false,
})

local Grid = Create("ScrollingFrame", PhotosPage, {
Position = UDim2.fromOffset(0, 40),
Size = UDim2.new(1, 0, 1, -40),
BackgroundTransparency = 1,
CanvasSize = UDim2.new(),
AutomaticCanvasSize = Enum.AutomaticSize.Y,
ScrollingDirection = Enum.ScrollingDirection.Y,
ScrollBarThickness = 3,
ScrollBarImageColor3 = C.Muted,
})

local GridLayout = Create("UIGridLayout", Grid, {
CellPadding = UDim2.fromOffset(8, 8),
CellSize = UDim2.fromOffset(100, 120),
SortOrder = Enum.SortOrder.LayoutOrder,
})

Padding(Grid, 3, 3, 3, 8)

local Empty = Label(PhotosPage, "", {
Position = UDim2.fromOffset(12, 44),
Size = UDim2.new(1, -24, 1, -52),
TextColor3 = C.Muted,
TextSize = 13,
TextXAlignment = CENTER,
Visible = false,
})

local Sheet = Create("TextButton", PhotosPage, {
Name = "Detalle",
AnchorPoint = Vector2.new(1, 0),
Position = UDim2.new(1, 240, 0, 0),
Size = UDim2.new(0, 240, 1, 0),
BackgroundColor3 = C.Panel,
Text = "",
AutoButtonColor = false,
Visible = false,
ZIndex = 10,
})
Corner(Sheet, 12)
Stroke(Sheet, C.Surface)

local SheetScroll, SheetRow = ScrollList(Sheet)
SheetScroll.Position = UDim2.fromOffset(7, 7)
SheetScroll.Size = UDim2.new(1, -9, 1, -12)

local titleRow = SheetRow(30)

local SheetTitle = Label(titleRow, "", {
Size = UDim2.new(1, -36, 1, 0),
Font = FONT_BOLD,
TextSize = 14,
TextWrapped = false,
TextTruncate = Enum.TextTruncate.AtEnd,
})

local SheetClose = Button(titleRow, "×", {
Position = UDim2.new(1, -30, 0, 0),
Size = UDim2.fromOffset(30, 30),
TextSize = 18,
})

local PreviewFrame = Create("Frame", SheetRow(108), {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = C.Paper,
})
Corner(PreviewFrame, 10)

local Preview = Create("ImageLabel", PreviewFrame, {
Position = UDim2.fromOffset(6, 6),
Size = UDim2.new(1, -12, 1, -12),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
})

local SheetInfo = Label(SheetRow(40), "", {
Size = UDim2.fromScale(1, 1),
TextColor3 = C.Muted,
TextSize = 11,
})

local ShowButton = Button(SheetRow(38), "Poner en pantalla", { Font = FONT_BOLD })

local SizeSlider = Slider(SheetRow(46), "Tamaño", function(value)
return math.floor(value + 0.5) .. " px"
end)

local OpacitySlider = Slider(SheetRow(46), "Opacidad", function(value)
return math.floor(value * 100 + 0.5) .. "%"
end)

local moveRow = SheetRow(34)
local RotateButton = Button(moveRow, "Girar 90°", { Size = UDim2.new(0.5, -4, 1, 0) })
local CenterButton = Button(moveRow, "Centrar", {
Position = UDim2.new(0.5, 4, 0, 0),
Size = UDim2.new(0.5, -4, 1, 0),
})

local selected = nil
local sheetOpen = false
local sheetWidth = 240

local LockToggle = Toggle(SheetRow(36), "Fijar (los toques la atraviesan)", function(value)
if selected then
Settings(selected).locked = value
ApplyOverlay(selected)
Save()
Notify(value and "Fijada: ya no se mueve." or "Suelta: puedes moverla.")
end
end)

local fileRow = SheetRow(34)
local RenameButton = Button(fileRow, "Renombrar", { Size = UDim2.new(0.5, -4, 1, 0) })
local DeleteButton = Button(fileRow, "Borrar", {
Position = UDim2.new(0.5, 4, 0, 0),
Size = UDim2.new(0.5, -4, 1, 0),
TextColor3 = C.Danger,
})

local cards = {}
local lastSignature = nil

local function LayoutGrid(animated)
local top = Notice.Visible and 68 or 40
local pageWidth = Main.Size.X.Offset - RAIL - 24
local shrink = sheetOpen and pageWidth - sheetWidth - 8 >= 110

local columns = math.max(2, math.floor((pageWidth + 2) / 104))
local cell = math.floor((pageWidth - 9 - (columns - 1) * 8) / columns)

GridLayout.CellSize = UDim2.fromOffset(cell, cell + 20)
Grid.Position = UDim2.fromOffset(0, top)

local size = UDim2.new(1, shrink and -(sheetWidth + 8) or 0, 1, -top)

if animated then
Tween(Grid, 0.3, { Size = size })
else
Grid.Size = size
end

end

function SyncSheet()
local name = selected

if not name then
return
end

local meta = GetMeta(name)
local settings = Settings(name)
local shown = Overlays[name] ~= nil
local primary = meta.ok and not shown

SheetTitle.Text = StripExtension(name)
Preview.Image = meta.asset or ""
SheetInfo.Text = meta.ok and Describe(meta) or meta.error

if not meta.ok then
ShowButton.Text = "No se puede mostrar"
else
ShowButton.Text = shown and "Quitar de pantalla" or "Poner en pantalla"
end

ShowButton.BackgroundColor3 = primary and C.Accent or C.Surface
ShowButton.TextColor3 = primary and C.AccentInk or C.Text

SizeSlider.Set(Width(name), CONFIG.MIN_WIDTH, MaxWidth(name))
OpacitySlider.Set(settings.opacity, 0.1, 1)
LockToggle.Set(settings.locked)

end

function UpdateBadge(name)
local card = cards[name]

if card then
card.badge.Visible = Overlays[name] ~= nil

if card.badge.Visible then    
    Pop(card.badge, 0.1, 0.45)    
end

end

if selected == name then
SyncSheet()
end

end

local function OpenSheet(name)
if selected and cards[selected] then
cards[selected].outline.Transparency = 1
end

selected = name

if cards[name] then
Tween(cards[name].outline, 0.2, { Transparency = 0 })
end

SyncSheet()

if sheetOpen then
Pop(PreviewFrame, 0.85)
return
end

sheetOpen = true
SheetScroll.CanvasPosition = Vector2.new(0, 0)
Sheet.Position = UDim2.new(1, sheetWidth, 0, 0)
Sheet.Visible = true

Tween(Sheet, 0.38, { Position = UDim2.fromScale(1, 0) })
LayoutGrid(true)

end

local function CloseSheet()
if not sheetOpen then
return
end

if selected and cards[selected] then
Tween(cards[selected].outline, 0.2, { Transparency = 1 })
end

selected = nil
sheetOpen = false

Tween(Sheet, 0.25, { Position = UDim2.new(1, sheetWidth, 0, 0) }, QUAD, IN)

task.delay(0.26, function()
if not sheetOpen then
Sheet.Visible = false
end
end)

LayoutGrid(true)

end

local function CreateCard(name)
local button = Create("TextButton", Grid, {
Name = "Tarjeta",
BackgroundTransparency = 1,
Text = "",
})

local photo = Create("Frame", button, {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.fromScale(0.5, 0.5),
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = C.Paper,
})
Corner(photo, 8)

local outline = Stroke(photo, C.Accent, 3, 1)

local mat = Create("Frame", photo, {
Position = UDim2.fromOffset(5, 5),
Size = UDim2.new(1, -10, 1, -28),
BackgroundColor3 = C.Shade,
})
Corner(mat, 5)

local image = Create("ImageLabel", mat, {
Size = UDim2.fromScale(1, 1),
BackgroundTransparency = 1,
ScaleType = Enum.ScaleType.Fit,
})

local warning = Label(mat, "⚠️", {
Size = UDim2.fromScale(1, 1),
TextSize = 24,
TextColor3 = C.Ink,
TextXAlignment = CENTER,
Visible = false,
})

Label(photo, StripExtension(name), {
Position = UDim2.new(0, 6, 1, -21),
Size = UDim2.new(1, -12, 0, 18),
Font = FONT_MEDIUM,
TextSize = 11,
TextColor3 = C.Ink,
TextWrapped = false,
TextTruncate = Enum.TextTruncate.AtEnd,
TextXAlignment = CENTER,
})

-- Punto rosa: la imagen está puesta en pantalla
local badge = Create("Frame", photo, {
AnchorPoint = Vector2.new(0.5, 0.5),
Position = UDim2.new(1, -9, 0, 9),
Size = UDim2.fromOffset(14, 14),
BackgroundColor3 = C.Accent,
Visible = Overlays[name] ~= nil,
})
Corner(badge, 7)
Stroke(badge, C.Ink, 2)

AddPress(button, photo)

local card = {
name = name,
button = button,
image = image,
warning = warning,
badge = badge,
outline = outline,
scale = ScaleOf(photo),
}

button.Activated:Connect(function()
OpenSheet(card.name)
end)

return card

end

local function FillCard(card)
local meta = GetMeta(card.name)

if meta.ok then
card.image.Image = meta.asset
card.image.ImageTransparency = 1
Tween(card.image, 0.35, { ImageTransparency = 0 })
else
card.warning.Visible = true
end

end

local function ApplyFilter()
local query = Search.Text:lower()
local total, visible = 0, 0

for name, card in pairs(cards) do
local match = query == "" or StripExtension(name):lower():find(query, 1, true) ~= nil

card.button.Visible = match    
total += 1    

if match then    
    visible += 1    
end

end

if total > 0 then
Empty.Text = "Ninguna imagen coincide con la búsqueda."
Empty.Visible = visible == 0
end

end

Search:GetPropertyChangedSignal("Text"):Connect(ApplyFilter)

local function Refresh(force)
local files, unsupported = Scan()

if not files then
CountLabel.Text = ""
Empty.Visible = true

if #MISSING > 0 then    
    Empty.Text = "Tu ejecutor no tiene: " .. table.concat(MISSING, ", ")    
        .. ".\nActualiza Delta para usar la carpeta."    
else    
    Empty.Text = "No se pudo leer la carpeta. Toca Actualizar."    
end    

return false

end

local signature = table.concat(files, "\n") .. "|" .. unsupported

if not force and signature == lastSignature then
return true
end

lastSignature = signature

if force then
table.clear(Meta)

for _, card in pairs(cards) do    
    card.button:Destroy()    
end    

table.clear(cards)

end

local present = {}

for _, name in ipairs(files) do
present[name] = true
end

for name, card in pairs(cards) do
if not present[name] then
cards[name] = nil
Meta[name] = nil
Tween(card.scale, 0.2, { Scale = 0 }, BACK, IN)

task.delay(0.22, function()    
        card.button:Destroy()    
    end)    
end

end

if selected and not present[selected] then
CloseSheet()
end

local gone = {}

for name in pairs(Overlays) do
if not present[name] then
table.insert(gone, name)
end
end

for _, name in ipairs(gone) do
HideOverlay(name)
end

local fresh = {}

for index, name in ipairs(files) do
local card = cards[name]

if not card then    
    card = CreateCard(name)    
    cards[name] = card    
    table.insert(fresh, card)    

    card.scale.Scale = 0    

    task.delay(math.min(#fresh, 15) * 0.035, function()    
        Tween(card.scale, 0.35, { Scale = 1 }, BACK)    
    end)    
end    

card.button.LayoutOrder = index

end

-- Miniaturas poco a poco para no trabar el juego
task.spawn(function()
for _, card in ipairs(fresh) do
if alive and cards[card.name] == card then
FillCard(card)
task.wait()
end
end
end)

CountLabel.Text = #files == 1 and "1 imagen" or (#files .. " imágenes")

Notice.Visible = unsupported > 0
Notice.Text = "Archivos WEBP, GIF o HEIC sin mostrar: " .. unsupported
.. ". Conviértelos a PNG o JPG."
LayoutGrid()

Empty.Visible = #files == 0
Empty.Text = "Todavía no hay imágenes.\n\nCopia fotos PNG o JPG en\nDelta/Workspace/"
.. CONFIG.FOLDER .. "\ny aparecerán aquí solas."

ApplyFilter()
return true

end

Tabs.fotos.onShow = function()
Refresh(false)
end

--====================================================--
-- BOTONES DE LA GALERÍA
--====================================================--

RefreshButton.Activated:Connect(function()
if not Refresh(true) then
return
end

if selected then
cards[selected].outline.Transparency = 0
SyncSheet()
end

Notify("Galería actualizada.")

end)

SheetClose.Activated:Connect(CloseSheet)

ShowButton.Activated:Connect(function()
local name = selected

if not name then
return
end

if Overlays[name] then
HideOverlay(name)
return
end

local area = Preview.AbsoluteSize
local ratio = Ratio(name)
local width = math.min(area.X, area.Y * ratio)
local center = Preview.AbsolutePosition + area / 2 - OverlayLayer.AbsolutePosition

local shown = ShowOverlay(name, {
size = UDim2.fromOffset(width, width / ratio),
position = UDim2.fromOffset(center.X, center.Y),
})

if shown and State.autoMinimize then
Minimize()
Notify("Arrástrala para moverla. Pellizca para cambiar el tamaño.")
end

end)

local function LiveSlider(slider, field)
slider.grabbed = function()
if selected and Overlays[selected] then
Raise(Overlays[selected].image)
end
end

slider.changed = function(value)
if selected then
Settings(selected)[field] = value
ApplyOverlay(selected)
end
end

slider.released = function()
if selected and Overlays[selected] then
Lower(Overlays[selected].image)
end

Save()

end

end

LiveSlider(SizeSlider, "w")
LiveSlider(OpacitySlider, "opacity")

RotateButton.Activated:Connect(function()
local name = selected

if not name then
return
end

local settings = Settings(name)
local start = settings.rotation
settings.rotation = (start + 90) % 360

local overlay = Overlays[name]

if overlay then
overlay.image.Rotation = start
Peek(overlay.image)
Tween(overlay.image, 0.4, { Rotation = start + 90 }, BACK)
else
Notify("Se verá girada al ponerla en pantalla.")
end

Save()

end)

CenterButton.Activated:Connect(function()
local name = selected

if not name then
return
end

local settings = Settings(name)
settings.x, settings.y = 0.5, 0.5

local overlay = Overlays[name]

if overlay then
Peek(overlay.image)
Tween(overlay.image, 0.45, { Position = UDim2.fromScale(0.5, 0.5) })
else
Notify("Aparecerá en el centro.")
end

Save()

end)

RenameButton.Activated:Connect(function()
local name = selected

if not name then
return
end

Ask({
title = "Renombrar imagen",
input = StripExtension(name),
confirm = "Guardar",
onConfirm = function(text)
local newName, problem = RenameFile(name, text)

if not newName then    
        Notify(problem, true)    
        return false    
    end    

    if newName == name then    
        return true    
    end    

    -- Conserva posición, tamaño y lo que está en pantalla    
    State.images[newName], State.images[name] = State.images[name], nil    
    Meta[name], Meta[newName] = nil, nil    

    local overlay = Overlays[name]    

    if overlay then    
        Overlays[name], Overlays[newName] = nil, overlay    
        overlay.name = newName    

        local meta = GetMeta(newName)    

        if meta.ok then    
            overlay.image.Image = meta.asset    
        end    
    end    

    selected = newName    
    Refresh(false)    
    OpenSheet(newName)    
    Save()    
    Notify("Imagen renombrada.")    
    return true    
end,

})

end)

DeleteButton.Activated:Connect(function()
local name = selected

if not name then
return
end

Ask({
title = "¿Borrar imagen?",
message = "«" .. name .. "» se borrará de la carpeta. No se puede deshacer.",
confirm = "Borrar",
danger = true,
onConfirm = function()
if not pcall(delfile, FullPath(name)) then
Notify("No se pudo borrar.", true)
return true
end

CloseSheet()    
    HideOverlay(name)    
    State.images[name] = nil    
    Meta[name] = nil    
    Refresh(false)    
    Save()    
    Notify("Imagen borrada.")    
    return true    
end,

})

end)

--====================================================--
-- PÁGINA DE TEXTO
--====================================================--

local _, TextRow = ScrollList(TextPage)

local TextInput = Input(TextRow(70), "Escribe aquí...", {
Text = State.text.content,
MultiLine = true,
TextWrapped = true,
TextYAlignment = Enum.TextYAlignment.Top,
})

local textButtons = TextRow(36)

local ApplyTextButton = Button(textButtons, "Mostrar texto", {
Size = UDim2.new(0.65, -4, 1, 0),
BackgroundColor3 = C.Accent,
TextColor3 = C.AccentInk,
Font = FONT_BOLD,
})

local RemoveTextButton = Button(textButtons, "Quitar", {
Position = UDim2.new(0.65, 4, 0, 0),
Size = UDim2.new(0.35, -4, 1, 0),
TextColor3 = C.Danger,
})

function SyncTextPage()
ApplyTextButton.Text = TextOverlay and "Actualizar texto" or "Mostrar texto"
end

local TextSizeSlider = Slider(TextRow(46), "Tamaño del texto", function(value)
return tostring(math.floor(value + 0.5))
end)

TextSizeSlider.grabbed = function()
if TextOverlay then
Raise(TextOverlay.frame)
end
end

TextSizeSlider.changed = function(value)
State.text.size = math.floor(value + 0.5)
RenderText()
end

TextSizeSlider.released = function()
if TextOverlay then
Lower(TextOverlay.frame)
end

Save()

end

local function UpdateTextStyle()
RenderText()

if TextOverlay then
Peek(TextOverlay.frame)
end

Save()

end

local colorRow = TextRow(34)
local rings = {}

for index, color in ipairs(TEXT_COLORS) do
local chip = Button(colorRow, "", {
Position = UDim2.fromOffset(3 + (index - 1) * 38, 2),
Size = UDim2.fromOffset(30, 30),
BackgroundColor3 = color,
})
chip:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(1, 0)

rings[index] = Stroke(chip, C.Accent, 3, index == State.text.color and 0 or 1)

chip.Activated:Connect(function()
State.text.color = index

for other, ring in ipairs(rings) do    
    Tween(ring, 0.2, { Transparency = other == index and 0 or 1 })    
end    

UpdateTextStyle()

end)

end

local BoxToggle = Toggle(TextRow(36), "Con fondo", function(value)
State.text.box = value
UpdateTextStyle()
end)

local TextLockToggle = Toggle(TextRow(36), "Fijar (los toques lo atraviesan)", function(value)
State.text.locked = value
UpdateTextStyle()
end)

ApplyTextButton.Activated:Connect(function()
local value = TextInput.Text:match("^%s*(.-)%s*$")

if value == "" then
Notify("Escribe algo primero.", true)
return
end

local isNew = TextOverlay == nil

State.text.content = value
State.text.shown = true
UpdateTextStyle()
SyncTextPage()

if isNew and State.autoMinimize then
Minimize()
end

end)

RemoveTextButton.Activated:Connect(function()
RemoveText()
SyncTextPage()
end)

--====================================================--
-- PÁGINA DE AJUSTES
--====================================================--

local _, SettingsRow = ScrollList(SettingsPage)

local folderCard = Create("Frame", SettingsRow(82), {
Size = UDim2.fromScale(1, 1),
BackgroundColor3 = C.Panel,
})
Corner(folderCard, 10)
Padding(folderCard, 10, 10, 6, 6)

Label(folderCard, "Tu carpeta de imágenes", {
Size = UDim2.new(1, 0, 0, 18),
Font = FONT_BOLD,
})

Label(folderCard, "Delta/Workspace/" .. CONFIG.FOLDER, {
Position = UDim2.fromOffset(0, 20),
Size = UDim2.new(1, 0, 0, 18),
TextColor3 = C.Accent,
TextSize = 11,
})

Label(folderCard, "PNG, JPG, BMP o TGA. Lo que copies aparece solo.", {
Position = UDim2.fromOffset(0, 40),
Size = UDim2.new(1, 0, 0, 30),
TextColor3 = C.Muted,
TextSize = 11,
})

local RememberToggle = Toggle(SettingsRow(36), "Recordar lo que hay en pantalla", function(value)
State.remember = value
Save()
end)

local MinimizeToggle = Toggle(SettingsRow(36), "Minimizar al poner algo", function(value)
State.autoMinimize = value
Save()
end)

local ClearButton = Button(SettingsRow(36), "Quitar todo de la pantalla")
local ExitButton = Button(SettingsRow(36), "Cerrar Overlay Studio", { TextColor3 = C.Danger })

ClearButton.Activated:Connect(function()
local names = {}

for name in pairs(Overlays) do
table.insert(names, name)
end

for _, name in ipairs(names) do
HideOverlay(name)
end

RemoveText()
SyncTextPage()
Notify("Pantalla limpia.")

end)

ExitButton.Activated:Connect(function()
Ask({
title = "¿Cerrar Overlay Studio?",
message = "Se quitará todo de la pantalla. Tus imágenes siguen en la carpeta.",
confirm = "Cerrar",
danger = true,
onConfirm = function()
SaveNow()
GUI:Destroy()
return true
end,
})
end)

--====================================================--
-- BURBUJA, MINIMIZAR Y MOVER EL PANEL
--====================================================--

local Bubble = Create("TextButton", GUI, {
AnchorPoint = Vector2.new(0.5, 0.5),
Size = UDim2.fromOffset(52, 52),
BackgroundColor3 = C.Accent,
Text = "🖼️",
TextSize = 24,
AutoButtonColor = false,
Visible = false,
ZIndex = 60,
})
Corner(Bubble, 26)
Stroke(Bubble, C.Paper, 2)
AddPress(Bubble)

local panelOpen = true

local function BubblePosition()
local screen = ScreenSize()

return UDim2.fromOffset(
math.clamp(State.bubble.x * screen.X, 30, math.max(30, screen.X - 30)),
math.clamp(State.bubble.y * screen.Y, 30, math.max(30, screen.Y - 30))
)

end

local function HomePosition()
local screen = ScreenSize()
local halfX, halfY = Main.Size.X.Offset / 2, Main.Size.Y.Offset / 2

return UDim2.fromOffset(
math.clamp(State.window.x * screen.X,
math.min(halfX, screen.X / 2), math.max(screen.X - halfX, screen.X / 2)),
math.clamp(State.window.y * screen.Y,
math.min(halfY, screen.Y / 2), math.max(screen.Y - halfY, screen.Y / 2))
)

end

function Minimize()
if not panelOpen then
return
end

panelOpen = false

-- El panel se encoge hasta convertirse en la burbuja
Tween(Main, 0.34, { Position = BubblePosition() }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
Tween(ScaleOf(Main), 0.34, { Scale = 0.06 }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)

task.delay(0.32, function()
if panelOpen then
return
end

Main.Visible = false    
Bubble.Position = BubblePosition()    
Bubble.Visible = true    
Pop(Bubble, 0.3, 0.45)

end)

end

local function Restore()
if panelOpen then
return
end

panelOpen = true
Bubble.Visible = false

Main.Position = BubblePosition()
ScaleOf(Main).Scale = 0.06
Main.Visible = true

Tween(Main, 0.42, { Position = HomePosition() })
Tween(ScaleOf(Main), 0.45, { Scale = 1 }, BACK)

if currentTab == "fotos" then
Refresh(false)
end

end

MinimizeButton.Activated:Connect(Minimize)

Bubble.InputBegan:Connect(function(input)
if not IsPointer(input) then
return
end

local start, screen = Point(input), ScreenSize()
local x, y = Bubble.Position.X.Offset, Bubble.Position.Y.Offset
local moved = false

Drag(input, function(point)
moved = moved or (point - start).Magnitude > 8

if moved then    
    State.bubble.x = math.clamp((x + point.X - start.X) / screen.X, 0, 1)    
    State.bubble.y = math.clamp((y + point.Y - start.Y) / screen.Y, 0, 1)    
    Bubble.Position = BubblePosition()    
end

end, function()
if moved then
Save()
else
Restore()
end
end)

end)

Header.InputBegan:Connect(function(input)
if not IsPointer(input) or not panelOpen then
return
end

local start, screen = Point(input), ScreenSize()
local x, y = Main.Position.X.Offset, Main.Position.Y.Offset

Drag(input, function(point)
if panelOpen then
State.window.x = (x + point.X - start.X) / screen.X
State.window.y = (y + point.Y - start.Y) / screen.Y
Main.Position = HomePosition()
end
end, Save)

end)

--====================================================--
-- ADAPTAR A LA PANTALLA
--====================================================--

local function UpdateLayout()
local screen = ScreenSize()
local width = math.clamp(screen.X - 24, 300, 640)
local height = math.clamp(screen.Y - 24, 260, 440)

Main.Size = UDim2.fromOffset(width, height)
sheetWidth = math.min(240, width - RAIL - 24)
Sheet.Size = UDim2.new(0, sheetWidth, 1, 0)

if panelOpen then
Main.Position = HomePosition()
end

Bubble.Position = BubblePosition()
LayoutGrid()

for name in pairs(Overlays) do
ApplyOverlay(name)
end

if TextOverlay then
RenderText()
end

end

GUI:GetPropertyChangedSignal("AbsoluteSize"):Connect(UpdateLayout)

--====================================================--
-- INICIO
--====================================================--

local createdFolder = false

if CAN_FILES then
pcall(function()
createdFolder = EnsureFolder()
end)
end

RememberToggle.Set(State.remember)
MinimizeToggle.Set(State.autoMinimize)
BoxToggle.Set(State.text.box)
TextLockToggle.Set(State.text.locked)
TextSizeSlider.Set(State.text.size, CONFIG.MIN_TEXT, CONFIG.MAX_TEXT)

UpdateLayout()
SelectTab("fotos")

if State.remember then
local restore = {}

for name, settings in pairs(State.images) do
if settings.shown then
table.insert(restore, name)
end
end

if CAN_FILES then
for _, name in ipairs(restore) do
if FileExists(FullPath(name)) then
ShowOverlay(name)
end
end
end

RenderText()

else
for _, settings in pairs(State.images) do
settings.shown = false
end

State.text.shown = false

end

SyncTextPage()
Pop(Main, 0.75, 0.5)

if createdFolder then
Notify("Carpeta ImagenesToki creada en Delta/Workspace.")
end

-- Detecta imágenes nuevas mientras la galería está abierta
task.spawn(function()
while alive do
task.wait(CONFIG.REFRESH_SECONDS)

if alive and panelOpen and currentTab == "fotos" and not Modal.Visible then
Refresh(false)
end
end

end)

print("Overlay Studio v4.0 listo.")
