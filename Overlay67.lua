--====================================================--
--              OVERLAY STUDIO v3.1
--              ANDROID / TABLET
--====================================================--

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TextService = game:GetService("TextService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local CONFIG = {
    URL = "https://raw.githubusercontent.com/mariandrespat18-cpu/Vrg/refs/heads/main/se_busca_candy_v8.jpg",
    FILE = "overlay_github_image.jpg",

    DEFAULT_WIDTH = 290,
    MIN_WIDTH = 120,
    MAX_WIDTH = 650,

    DEFAULT_TEXT = 15,
    MIN_TEXT = 10,
    MAX_TEXT = 60,
    TEXT_STEP = 3,
}

local COLORS = {
    Background = Color3.fromRGB(12, 12, 14),
    Panel = Color3.fromRGB(20, 20, 23),
    Surface = Color3.fromRGB(31, 31, 35),
    White = Color3.fromRGB(245, 245, 245),
    Gray = Color3.fromRGB(155, 155, 160),
    Red = Color3.fromRGB(220, 75, 75),
}

--====================================================--
-- CLEAN PREVIOUS INTERFACE
--====================================================--

local old = PlayerGui:FindFirstChild("OverlayPanel")

if old then
    old:Destroy()
end

--====================================================--
-- UTILITIES
--====================================================--

local function Create(class, parent, properties)
    local object = Instance.new(class)

    for key, value in pairs(properties or {}) do
        object[key] = value
    end

    object.Parent = parent
    return object
end

local function Corner(object, radius)
    Create("UICorner", object, {
        CornerRadius = UDim.new(0, radius or 8)
    })
end

local function Button(parent, text, position, size)
    local button = Create("TextButton", parent, {
        Position = position,
        Size = size,
        BackgroundColor3 = COLORS.Surface,
        BorderSizePixel = 0,
        Text = text,
        TextColor3 = COLORS.White,
        TextSize = 12,
        Font = Enum.Font.GothamSemibold,
        AutoButtonColor = true,
    })

    Corner(button, 8)
    return button
end

local function Label(parent, text, position, size, color, textSize)
    return Create("TextLabel", parent, {
        Position = position,
        Size = size,
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = color or COLORS.White,
        TextSize = textSize or 12,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
    })
end

local function GetViewport()
    local camera = workspace.CurrentCamera

    if camera then
        return camera.ViewportSize
    end

    return Vector2.new(390, 800)
end

--====================================================--
-- GITHUB IMAGE LOADER
--====================================================--

local ImageAsset = nil
local ImageLoading = false
local ImageObject = nil
local ImageConnections = {}

local function DownloadImage()
    if ImageAsset then
        return ImageAsset
    end

    if type(writefile) ~= "function" then
        return nil, "writefile no disponible."
    end

    local success, data = pcall(function()
        return game:HttpGet(CONFIG.URL)
    end)

    if not success or type(data) ~= "string" then
        return nil, "Error descargando desde GitHub."
    end

    if #data < 100 or data:sub(1, 2) ~= "\255\216" then
        return nil, "La respuesta no es un JPEG valido."
    end

    local saved, saveError = pcall(function()
        writefile(CONFIG.FILE, data)
    end)

    if not saved then
        return nil, "Error guardando imagen: " .. tostring(saveError)
    end

    local asset = nil

    if type(getcustomasset) == "function" then
        local successAsset, result = pcall(function()
            return getcustomasset(CONFIG.FILE)
        end)

        if successAsset then
            asset = result
        end
    end

    if not asset and type(getsynasset) == "function" then
        local successAsset, result = pcall(function()
            return getsynasset(CONFIG.FILE)
        end)

        if successAsset then
            asset = result
        end
    end

    if not asset then
        return nil, "No se pudo convertir la imagen."
    end

    ImageAsset = asset
    return ImageAsset
end

--====================================================--
-- IMAGE CONNECTION MANAGEMENT
--====================================================--

local function ClearImageConnections()
    for _, connection in ipairs(ImageConnections) do
        if connection then
            connection:Disconnect()
        end
    end

    table.clear(ImageConnections)
end

--====================================================--
-- IMAGE MOVEMENT SYSTEM
--====================================================--

local function MakeImageMovable(image)
    local dragging = false
    local dragStart = nil
    local startPosition = nil

    ImageConnections[#ImageConnections + 1] =
        image.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPosition = image.Position
            end
        end)

    ImageConnections[#ImageConnections + 1] =
        UIS.InputChanged:Connect(function(input)
            if not dragging then
                return
            end

            if input.UserInputType ~= Enum.UserInputType.MouseMovement
            and input.UserInputType ~= Enum.UserInputType.Touch then
                return
            end

            local delta = input.Position - dragStart
            local viewport = GetViewport()
            local size = image.AbsoluteSize

            local minX = size.X / 2
            local maxX = viewport.X - size.X / 2
            local minY = size.Y / 2
            local maxY = viewport.Y - size.Y / 2

            local newX = math.clamp(
                startPosition.X.Offset + delta.X,
                minX,
                math.max(minX, maxX)
            )

            local newY = math.clamp(
                startPosition.Y.Offset + delta.Y,
                minY,
                math.max(minY, maxY)
            )

            image.Position = UDim2.fromOffset(newX, newY)
        end)

    ImageConnections[#ImageConnections + 1] =
        UIS.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
                dragStart = nil
                startPosition = nil
            end
        end)
end

--====================================================--
-- SINGLE IMAGE CREATION
--====================================================--

local function CreateImage()
    if ImageObject and ImageObject.Parent then
        ImageObject.Visible = true
        return true
    end

    if ImageLoading then
        return false, "La imagen se esta cargando."
    end

    ImageLoading = true

    local success, asset, errorMessage = pcall(function()
        return DownloadImage()
    end)

    ImageLoading = false

    if not success then
        return false, tostring(asset)
    end

    if not asset then
        return false, errorMessage or "No se pudo cargar la imagen."
    end

    if ImageObject and ImageObject.Parent then
        ImageObject.Visible = true
        return true
    end

    local viewport = GetViewport()
    local width = math.min(CONFIG.DEFAULT_WIDTH, viewport.X * 0.90)
    local height = math.min(width * (220 / 290), viewport.Y * 0.85)

    ImageObject = Create("ImageLabel", PlayerGui:WaitForChild("OverlayPanel"), {
        Name = "FloatingImage",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(viewport.X / 2, viewport.Y / 2),
        Size = UDim2.fromOffset(width, height),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Image = asset,
        ImageColor3 = Color3.new(1, 1, 1),
        ImageTransparency = 0,
        ScaleType = Enum.ScaleType.Fit,
        Active = true,
        Selectable = false,
        ZIndex = 10,
    })

    MakeImageMovable(ImageObject)

    return true
end

--====================================================--
-- DELETE / CENTER / RESIZE IMAGE
--====================================================--

local function DeleteImage()
    ImageLoading = false
    ClearImageConnections()

    if ImageObject then
        ImageObject:Destroy()
        ImageObject = nil
    end
end

local function CenterImage()
    if not ImageObject or not ImageObject.Parent then
        return false
    end

    local viewport = GetViewport()

    ImageObject.AnchorPoint = Vector2.new(0.5, 0.5)
    ImageObject.Position = UDim2.fromOffset(viewport.X / 2, viewport.Y / 2)

    return true
end

local function ResizeImage(amount)
    if not ImageObject or not ImageObject.Parent then
        return false
    end

    local current = ImageObject.AbsoluteSize
    local ratio = current.X / current.Y
    local viewport = GetViewport()

    local maxWidth = math.min(
        CONFIG.MAX_WIDTH,
        viewport.X * 0.95,
        viewport.Y * 0.90 * ratio
    )

    local width = math.clamp(current.X + amount, CONFIG.MIN_WIDTH, maxWidth)

    ImageObject.Size = UDim2.fromOffset(width, width / ratio)

    return true
end

--====================================================--
-- SCREEN GUI
--====================================================--

local GUI = Create("ScreenGui", PlayerGui, {
    Name = "OverlayPanel",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

--====================================================--
-- MAIN MENU
--====================================================--

local Main = Create("Frame", GUI, {
    Name = "Main",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = COLORS.Background,
    BorderSizePixel = 0,
    ZIndex = 50,
})

Corner(Main, 12)

Create("UIStroke", Main, {
    Color = COLORS.Gray,
    Transparency = 0.75,
    Thickness = 1,
})

local Header = Create("Frame", Main, {
    Size = UDim2.new(1, 0, 0, 48),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
    ZIndex = 51,
})

Corner(Header, 12)

Label(
    Header,
    "CONTROLES",
    UDim2.fromOffset(15, 8),
    UDim2.new(1, -60, 0, 30),
    COLORS.White,
    16
).Font = Enum.Font.GothamBold

local CloseMenu = Button(Header, "X", UDim2.new(1, -39, 0, 9), UDim2.fromOffset(29, 29))
CloseMenu.TextColor3 = COLORS.Red

local OpenMenu = Button(GUI, "OPEN", UDim2.new(0, 12, 0.5, -22), UDim2.fromOffset(52, 44))
OpenMenu.Visible = false
OpenMenu.ZIndex = 60

CloseMenu.Activated:Connect(function()
    Main.Visible = false
    OpenMenu.Visible = true
end)

OpenMenu.Activated:Connect(function()
    Main.Visible = true
    OpenMenu.Visible = false
end)

--====================================================--
-- RESPONSIVE LAYOUT
--====================================================--

local Sidebar = Create("Frame", Main, {
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
    ZIndex = 51,
})

local Content = Create("Frame", Main, {
    BackgroundTransparency = 1,
    ClipsDescendants = true,
    ZIndex = 52,
})

local function UpdateLayout()
    local vp = GetViewport()

    local width = math.clamp(vp.X - 24, 280, 620)
    local height = math.clamp(vp.Y - 24, 300, 470)

    Main.Size = UDim2.fromOffset(width, height)

    Sidebar.Position = UDim2.fromOffset(0, 48)

    local sideWidth = math.clamp(width * 0.27, 78, 108)

    Sidebar.Size = UDim2.new(0, sideWidth, 1, -48)
    Content.Position = UDim2.fromOffset(sideWidth + 8, 57)
    Content.Size = UDim2.new(1, -sideWidth - 16, 1, -65)
    OpenMenu.Position = UDim2.new(0, 12, 0.5, -22)
end

UpdateLayout()

--====================================================--
-- NAVIGATION BUTTONS
--====================================================--

local ContentTab = Button(Sidebar, "CONTENIDO", UDim2.fromOffset(7, 15), UDim2.new(1, -14, 0, 40))
local ImageTab = Button(Sidebar, "IMAGEN", UDim2.fromOffset(7, 62), UDim2.new(1, -14, 0, 40))

ContentTab.BackgroundColor3 = COLORS.Surface

--====================================================--
-- CONTENT PAGE
--====================================================--

local ContentPage = Create("Frame", Content, {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
})

Label(
    ContentPage,
    "Contenido en pantalla",
    UDim2.fromOffset(0, 0),
    UDim2.new(1, 0, 0, 27),
    COLORS.White,
    16
).Font = Enum.Font.GothamBold

local TextInput = Create("TextBox", ContentPage, {
    Position = UDim2.fromOffset(0, 32),
    Size = UDim2.new(1, 0, 0, 55),
    BackgroundColor3 = COLORS.Surface,
    BorderSizePixel = 0,
    Text = "",
    PlaceholderText = "Escribe aqui...",
    TextColor3 = COLORS.White,
    PlaceholderColor3 = COLORS.Gray,
    TextSize = 13,
    Font = Enum.Font.Gotham,
    TextWrapped = true,
    MultiLine = true,
    ClearTextOnFocus = false,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
})

Corner(TextInput, 8)

local CreateContentButton = Button(
    ContentPage,
    "CREAR / ACTUALIZAR",
    UDim2.fromOffset(0, 93),
    UDim2.new(1, 0, 0, 32)
)

local TextSmallerButton = Button(
    ContentPage,
    "A- REDUCIR",
    UDim2.fromOffset(0, 131),
    UDim2.new(0.48, 0, 0, 32)
)

local TextBiggerButton = Button(
    ContentPage,
    "A+ AMPLIAR",
    UDim2.new(0.52, 0, 0, 131),
    UDim2.new(0.48, 0, 0, 32)
)

local DeleteContentButton = Button(
    ContentPage,
    "ELIMINAR",
    UDim2.fromOffset(0, 169),
    UDim2.new(1, 0, 0, 32)
)

DeleteContentButton.TextColor3 = COLORS.Red

local ContentStatus = Label(
    ContentPage,
    "Sistema preparado.",
    UDim2.fromOffset(0, 205),
    UDim2.new(1, 0, 0, 24),
    COLORS.Gray,
    10
)

--====================================================--
-- FLOATING CONTENT
--====================================================--

local FloatingContent = nil
local ContentConnections = {}
local CurrentTextSize = CONFIG.DEFAULT_TEXT

-- Ajusta el cuadro al tamano del texto
local function FitFloatingContent()
    if not FloatingContent then
        return
    end

    local label = FloatingContent:FindFirstChild("Value")

    if not label then
        return
    end

    local viewport = GetViewport()
    local scale = CurrentTextSize / CONFIG.DEFAULT_TEXT
    local width = math.min(math.max(280, 280 * scale), viewport.X * 0.95)
    local maxHeight = viewport.Y * 0.90
    local size = CurrentTextSize
    local height

    -- Si no cabe en pantalla, limita el tamano
    while true do
        local bounds = TextService:GetTextSize(
            label.Text,
            size,
            label.Font,
            Vector2.new(width - 20, 10000)
        )

        height = math.max(95, bounds.Y + 48)

        if height <= maxHeight or size <= CONFIG.MIN_TEXT then
            break
        end

        size = size - 1
    end

    CurrentTextSize = size
    label.TextSize = size
    FloatingContent.Size = UDim2.fromOffset(width, math.min(height, maxHeight))
end

local function ResizeText(amount)
    CurrentTextSize = math.clamp(
        CurrentTextSize + amount,
        CONFIG.MIN_TEXT,
        CONFIG.MAX_TEXT
    )

    FitFloatingContent()
    ContentStatus.Text = "Tamano del texto: " .. CurrentTextSize
end

local function DeleteFloatingContent()
    for _, connection in ipairs(ContentConnections) do
        connection:Disconnect()
    end

    table.clear(ContentConnections)

    if FloatingContent then
        FloatingContent:Destroy()
        FloatingContent = nil
    end
end

local function CreateFloatingContent(value)
    if FloatingContent then
        local label = FloatingContent:FindFirstChild("Value")

        if label then
            label.Text = value
            FitFloatingContent()
        end

        return
    end

    FloatingContent = Create("Frame", GUI, {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.75),
        Size = UDim2.fromOffset(280, 95),
        BackgroundColor3 = COLORS.Background,
        BorderSizePixel = 0,
        ZIndex = 30,
    })

    Corner(FloatingContent, 9)

    local top = Create("Frame", FloatingContent, {
        Size = UDim2.new(1, 0, 0, 28),
        BackgroundColor3 = COLORS.Panel,
        BorderSizePixel = 0,
        Active = true,
    })

    local close = Button(top, "X", UDim2.new(1, -27, 0, 2), UDim2.fromOffset(23, 23))
    close.TextColor3 = COLORS.Red

    Create("TextLabel", FloatingContent, {
        Name = "Value",
        Position = UDim2.fromOffset(10, 32),
        Size = UDim2.new(1, -20, 1, -38),
        BackgroundTransparency = 1,
        Text = value,
        TextColor3 = COLORS.White,
        Font = Enum.Font.GothamSemibold,
        TextSize = CurrentTextSize,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
    })

    FitFloatingContent()

    local dragging = false
    local dragStart
    local startPosition

    ContentConnections[#ContentConnections + 1] =
        top.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPosition = FloatingContent.Position
            end
        end)

    ContentConnections[#ContentConnections + 1] =
        UIS.InputChanged:Connect(function(input)
            if dragging and (
                input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch
            ) then
                local delta = input.Position - dragStart

                FloatingContent.Position = UDim2.new(
                    startPosition.X.Scale,
                    startPosition.X.Offset + delta.X,
                    startPosition.Y.Scale,
                    startPosition.Y.Offset + delta.Y
                )
            end
        end)

    ContentConnections[#ContentConnections + 1] =
        UIS.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)

    close.Activated:Connect(function()
        DeleteFloatingContent()
        ContentStatus.Text = "Elemento eliminado."
    end)
end

CreateContentButton.Activated:Connect(function()
    local value = TextInput.Text:match("^%s*(.-)%s*$")

    if value == "" then
        ContentStatus.Text = "Escribe algo primero."
        return
    end

    CreateFloatingContent(value)
    ContentStatus.Text = "Elemento actualizado."
end)

TextSmallerButton.Activated:Connect(function()
    ResizeText(-CONFIG.TEXT_STEP)
end)

TextBiggerButton.Activated:Connect(function()
    ResizeText(CONFIG.TEXT_STEP)
end)

DeleteContentButton.Activated:Connect(function()
    DeleteFloatingContent()
    ContentStatus.Text = "Elemento eliminado."
end)

--====================================================--
-- IMAGE PAGE
--====================================================--

local ImagePage = Create("Frame", Content, {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Visible = false,
})

Label(
    ImagePage,
    "Imagen",
    UDim2.fromOffset(0, 0),
    UDim2.new(1, 0, 0, 28),
    COLORS.White,
    17
).Font = Enum.Font.GothamBold

local ImageStatus = Label(
    ImagePage,
    "Imagen de GitHub.",
    UDim2.fromOffset(0, 32),
    UDim2.new(1, 0, 0, 28),
    COLORS.Gray,
    10
)

local ShowButton = Button(ImagePage, "MOSTRAR IMAGEN", UDim2.fromOffset(0, 67), UDim2.new(1, 0, 0, 35))
local HideButton = Button(ImagePage, "OCULTAR IMAGEN", UDim2.fromOffset(0, 108), UDim2.new(1, 0, 0, 35))
local CenterButton = Button(ImagePage, "CENTRAR IMAGEN", UDim2.fromOffset(0, 149), UDim2.new(1, 0, 0, 35))
local SmallerButton = Button(ImagePage, "- REDUCIR", UDim2.fromOffset(0, 190), UDim2.new(0.48, 0, 0, 35))
local BiggerButton = Button(ImagePage, "+ AMPLIAR", UDim2.new(0.52, 0, 0, 190), UDim2.new(0.48, 0, 0, 35))
local RemoveButton = Button(ImagePage, "ELIMINAR IMAGEN", UDim2.fromOffset(0, 231), UDim2.new(1, 0, 0, 35))

RemoveButton.TextColor3 = COLORS.Red

--====================================================--
-- IMAGE CONTROLS
--====================================================--

ShowButton.Activated:Connect(function()
    local success, err = CreateImage()

    if success then
        ImageStatus.Text = "Imagen visible."
    else
        ImageStatus.Text = err or "Error cargando imagen."
    end
end)

HideButton.Activated:Connect(function()
    if ImageObject then
        ImageObject.Visible = false
        ImageStatus.Text = "Imagen oculta."
    else
        ImageStatus.Text = "No hay imagen."
    end
end)

CenterButton.Activated:Connect(function()
    if CenterImage() then
        ImageStatus.Text = "Centrada. Puedes seguir moviendola."
    else
        ImageStatus.Text = "No hay imagen."
    end
end)

SmallerButton.Activated:Connect(function()
    if not ResizeImage(-20) then
        ImageStatus.Text = "No hay imagen."
    end
end)

BiggerButton.Activated:Connect(function()
    if not ResizeImage(20) then
        ImageStatus.Text = "No hay imagen."
    end
end)

RemoveButton.Activated:Connect(function()
    DeleteImage()
    ImageStatus.Text = "Imagen eliminada."
end)

--====================================================--
-- PAGE NAVIGATION
--====================================================--

ContentTab.Activated:Connect(function()
    ContentPage.Visible = true
    ImagePage.Visible = false
    ContentTab.BackgroundColor3 = COLORS.Surface
    ImageTab.BackgroundColor3 = COLORS.Panel
end)

ImageTab.Activated:Connect(function()
    ImagePage.Visible = true
    ContentPage.Visible = false
    ImageTab.BackgroundColor3 = COLORS.Surface
    ContentTab.BackgroundColor3 = COLORS.Panel
end)

--====================================================--
-- RESPONSIVE VIEWPORT
--====================================================--

local cameraConnection

local function ConnectCamera()
    if cameraConnection then
        cameraConnection:Disconnect()
    end

    local camera = workspace.CurrentCamera

    if camera then
        cameraConnection =
            camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
                UpdateLayout()
                FitFloatingContent()
            end)
    end
end

ConnectCamera()

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    ConnectCamera()
    UpdateLayout()
    FitFloatingContent()
end)

--====================================================--
-- AUTOMATIC IMAGE LOADING
--====================================================--

task.spawn(function()
    local success, err = CreateImage()

    if success then
        ImageStatus.Text = "Imagen cargada correctamente."
    else
        ImageStatus.Text = err or "Error cargando imagen."
    end
end)

print("Overlay Studio v3.1 initialized.")
