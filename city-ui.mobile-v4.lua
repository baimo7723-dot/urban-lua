local CityEnv = getgenv()
local CityReloadState = getfenv().STATE
local oldMenu = CityEnv.CityMenu
if oldMenu and type(oldMenu.stop) == "function" then pcall(oldMenu.stop) end
local oldDiagnostics = CityEnv.CityMobileDiagnostics
if oldDiagnostics and type(oldDiagnostics.stop) == "function" then pcall(oldDiagnostics.stop) end
local Library: any = (function()
--[[
    Code is not as clean as it could be but it works
    
    Made by samet
    This is a FREE ui release made by me (samet) on May 30 to celebrate my birthday, If anyone is selling this they are scammers.
    The design credits for the ui goes to eskolzz. It was brought to life in luau by me.

    MY ONLY ACCOUNT IS: joestar._3

    If you want to commission a ui:
    https://discord.gg/XsTteAwprs

    Please give credit if used or modified.
]]

if CityEnv.Library then
    CityEnv.Library:Exit()
end

local cloneref = cloneref or function(...) return ... end 

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local GuiService = game:GetService("GuiService")
local CoreGui = cloneref(game:GetService("CoreGui"))

local gethui = function() return Players.LocalPlayer:WaitForChild("PlayerGui") end

local LocalPlayer = Players.LocalPlayer
local IsMobile = UserInputService.TouchEnabled or false
local GuiInset = GuiService:GetGuiInset().Y
local Mouse = cloneref(LocalPlayer:GetMouse())

local Library: any = { 
    Flags = { },
    MenuKeybind = tostring(Enum.KeyCode.X), -- has to be a string

    Directory = "juanitaaaaaaa",
    Folders = {
        Assets = "/Assets",
        Configs = "/Configs",
        Themes = "/Themes"
    },

    FontSize = 14,

    Animation = {
        Time = 0.3,
        Style = "Quint",
        Direction = "Out"
    },

    TabAnimation = {
        Time = 0.2,
        Style = "Exponential",
        Direction = "Out"
    },

    ColorpickerAnimation = {
        Time = 0.55,
        Style = "Exponential",
        Direction = "Out"
    },

    NotifAnimation = {
        Time = 0.85,
        Style = "Exponential",
        Direction = "Out"
    },

    ZIndexOrder = {
        ["OptionHolder"] = 4,
        ["KeybindWindow"] = 4, -- burp
        ["ColorpickerWindow"] = 6
    },

    -- Ignore below
    Threads = { },
    Connections = { },
    SetFlags = { },

    ThemingStuff = { },
    ThemeMap = { },

    OpenFrames = { },

    Holder = nil,
    UnusedHolder = nil,

    Font = nil,

    Notifications = { },
    KeyList = nil,

    Theme = nil,
} do 
    Library.__index = Library

    local Flags = Library.Flags 
    local SetFlags = Library.SetFlags

    local Keys = {
        ["Unknown"]           = "Unknown",
        ["Backspace"]         = "Back",
        ["Tab"]               = "Tab",
        ["Clear"]             = "Clear",
        ["Return"]            = "Return",
        ["Pause"]             = "Pause",
        ["Escape"]            = "Escape",
        ["Space"]             = "Space",
        ["QuotedDouble"]      = '"',
        ["Hash"]              = "#",
        ["Dollar"]            = "$",
        ["Percent"]           = "%",
        ["Ampersand"]         = "&",
        ["Quote"]             = "'",
        ["LeftParenthesis"]   = "(",
        ["RightParenthesis"]  = " )",
        ["Asterisk"]          = "*",
        ["Plus"]              = "+",
        ["Comma"]             = ",",
        ["Minus"]             = "-",
        ["Period"]            = ".",
        ["Slash"]             = "`",
        ["Three"]             = "3",
        ["Seven"]             = "7",
        ["Eight"]             = "8",
        ["Colon"]             = ":",
        ["Semicolon"]         = ";",
        ["LessThan"]          = "<",
        ["GreaterThan"]       = ">",
        ["Question"]          = "?",
        ["Equals"]            = "=",
        ["At"]                = "@",
        ["LeftBracket"]       = "LeftBracket",
        ["RightBracket"]      = "RightBracked",
        ["BackSlash"]         = "BackSlash",
        ["Caret"]             = "^",
        ["Underscore"]        = "_",
        ["Backquote"]         = "`",
        ["LeftCurly"]         = "{",
        ["Pipe"]              = "|",
        ["RightCurly"]        = "}",
        ["Tilde"]             = "~",
        ["Delete"]            = "Delete",
        ["End"]               = "End",
        ["KeypadZero"]        = "Keypad0",
        ["KeypadOne"]         = "Keypad1",
        ["KeypadTwo"]         = "Keypad2",
        ["KeypadThree"]       = "Keypad3",
        ["KeypadFour"]        = "Keypad4",
        ["KeypadFive"]        = "Keypad5",
        ["KeypadSix"]         = "Keypad6",
        ["KeypadSeven"]       = "Keypad7",
        ["KeypadEight"]       = "Keypad8",
        ["KeypadNine"]        = "Keypad9",
        ["KeypadPeriod"]      = "KeypadP",
        ["KeypadDivide"]      = "KeypadD",
        ["KeypadMultiply"]    = "KeypadM",
        ["KeypadMinus"]       = "KeypadM",
        ["KeypadPlus"]        = "KeypadP",
        ["KeypadEnter"]       = "KeypadE",
        ["KeypadEquals"]      = "KeypadE",
        ["Insert"]            = "Insert",
        ["Home"]              = "Home",
        ["PageUp"]            = "PageUp",
        ["PageDown"]          = "PageDown",
        ["RightShift"]        = "RightShift",
        ["LeftShift"]         = "LeftShift",
        ["RightControl"]      = "RightControl",
        ["LeftControl"]       = "LeftControl",
        ["LeftAlt"]           = "LeftAlt",
        ["RightAlt"]          = "RightAlt"
    }

    -- Folders
    if not isfolder(Library.Directory) then 
        makefolder(Library.Directory)
    end

    for _, Folder in Library.Folders do 
        if not isfolder(Library.Directory .. Folder) then 
            makefolder(Library.Directory .. Folder)
        end
    end

    if not isfile(Library.Directory .. "/autoload.json") then 
        writefile(Library.Directory .. "/autoload.json", "")
    end

    local Themes = {
        ["Preset"] = {
            ["Border"] = Color3.fromRGB(9, 15, 25),
            ["Outline"] = Color3.fromRGB(43, 58, 76),
            ["Background"] = Color3.fromRGB(15, 22, 33),
            ["Inline"] = Color3.fromRGB(21, 31, 45),
            ["Accent"] = Color3.fromRGB(73, 209, 191),
            ["Text"] = Color3.fromRGB(231, 238, 247),
            ["Inactive Text"] = Color3.fromRGB(143, 161, 183),
            ["Element"] = Color3.fromRGB(31, 45, 63),
            ["Element 2"] = Color3.fromRGB(49, 69, 91),
            ["Hovered Element"] = Color3.fromRGB(43, 62, 83)
        }
    }

    Library.Theme = Themes.Preset

    -- Custom Font
    local CustomFont = { } do
        function CustomFont:New(Name, Weight, Style, Data)
            if not isfile(Data.Id) then 
                writefile(Data.Id, game:HttpGet(Data.Url))
            end

            local Data = {
                name = Name,
                faces = {
                    {
                        name = Name,
                        weight = Weight,
                        style = Style,
                        assetId = getcustomasset(Data.Id)
                    }
                }
            }

            writefile(`{Library.Directory .. Library.Folders.Assets}/{Name}.font`, HttpService:JSONEncode(Data))
            return Font.new(getcustomasset(`{Library.Directory .. Library.Folders.Assets}/{Name}.font`))
        end

        Library.Font = Font.fromEnum(Enum.Font.SourceSans)
    end

    Library.Exit = function(Self)
        for _, Connection in Library.Connections do 
            Connection:Disconnect()
        end

        for _, Thread in Library.Threads do 
            coroutine.close(Thread)
        end

        if Self.Holder then 
            Self.Holder.Instance:Destroy()
        end

        if Self.UnusedHolder then 
            Self.UnusedHolder.Instance:Destroy()
        end

        for Index, Value in Library.Notifications do 
            Value.Items.Notification.Instance:Destroy()
        end

        if Self.NotifHolder then 
            Self.NotifHolder.Instance:Destroy()
        end

        Library = nil
        CityEnv.Library = nil
    end

    Library.Create = function(Self, Class, Properties)
        local Data = {
            Class = Class,
            Properties = Properties,
            Instance = Instance.new(Class)
        }

        for Index, Property in Properties do 
            if Property == "FontFace" then
                Data.Instance[Property] = Library.Font
                continue
            end

            if Property == "TextSize" then 
                Data.Instance[Property] = Library.FontSize
                continue
            end

            if Property == "Name" then 
                Data.Instance[Property] = "\0"
                continue
            end

            if Class == "TextButton" then 
                if Property == "AutoButtonColor" then 
                    Data.Instance[Property] = false
                    continue
                end

                if Property == "Text" then 
                    Data.Instance[Property] = ""
                    continue
                end
            end

            Data.Instance[Index] = Property
        end

        return setmetatable(Data, Library)
    end

    Library.Thread = function(Self, Function)
        local NewThread = coroutine.create(Function)
        
        coroutine.wrap(function()
            coroutine.resume(NewThread)
        end)()

        table.insert(Library.Threads, NewThread)
        return NewThread
    end

    Library.Connect = function(Self, Signal, Callback)
        local originalCallback = Callback
        Callback = function(...)
            if setthreadidentity then setthreadidentity(8) end
            return originalCallback(...)
        end
        local Connection

        if Self.Instance then
            if Self.Instance[Signal] then 
                if IsMobile and Signal == "MouseButton1Down" then 
                    Connection = Self.Instance.InputBegan:Connect(function(Input)
                        if Input.UserInputType == Enum.UserInputType.Touch or Input.UserInputType == Enum.UserInputType.MouseButton1 then
                            Callback(Input)
                        end
                    end)

                    table.insert(Library.Connections, Connection)
                    return Connection
                end
                
                Connection = Self.Instance[Signal]:Connect(Callback)
            else
                Connection = Signal:Connect(Callback)
            end
        else
            Connection = Signal:Connect(Callback)
        end

        table.insert(Library.Connections, Connection)
        return Connection
    end

    Library.Tween = function(Self, Properties, Info, IsRawItem)
        if not Library then return end 

        local Object = Self.Instance or IsRawItem
        Info = Info or TweenInfo.new(Library.Animation.Time, (Enum.EasingStyle :: any)[Library.Animation.Style], (Enum.EasingDirection :: any)[Library.Animation.Direction])

        if not Object then 
            return 
        end

        local NewTween = TweenService:Create(Object, Info, Properties)
        NewTween:Play()

        return NewTween
    end

    Library.GetTweenProperty = function(Self, IsRawItem)
        local Object = Self.Instance or IsRawItem

        if not Object then 
            return { }
        end

        if Object:IsA("Frame") then
            return { "BackgroundTransparency" }
        elseif Object:IsA("TextLabel") or Object:IsA("TextButton") then
            return { "TextTransparency", "BackgroundTransparency" }
        elseif Object:IsA("ImageLabel") or Object:IsA("ImageButton") then
            return { "BackgroundTransparency", "ImageTransparency" }
        elseif Object:IsA("ScrollingFrame") then
            return { "BackgroundTransparency", "ScrollBarImageTransparency" }
        elseif Object:IsA("TextBox") then
            return { "TextTransparency", "BackgroundTransparency" }
        elseif Object:IsA("UIStroke") then 
            return { "Transparency" }
        end
        return {}
    end

    Library.Fade = function(Self, Property, Visibility, IsRawItem)
        local Object = Self.Instance or IsRawItem

        if not Object then 
            return 
        end

        local OldTransparency = Object[Property]
        Object[Property] = Visibility and 1 or OldTransparency

        local NewTween = Library:Tween({[Property] = Visibility and OldTransparency or 1}, nil, Object)

        Library:Connect(NewTween.Completed, function()
            if not Visibility then 
                task.wait()
                Object[Property] = OldTransparency
            end
        end)

        return NewTween
    end

    Library.FadeDescendants = function(Self, Visibility, Callback)
        if Visibility then 
            Self.Instance.Visible = true 
        end

        local NewTween 

        local Children = Self.Instance:GetDescendants()
        table.insert(Children, Self.Instance)

        for _, Child in Children do 
            local TransparencyProperty = Library:GetTweenProperty(Child)

            if not TransparencyProperty then 
                continue 
            end

            if type(TransparencyProperty) == "table" then
                for _, Property in TransparencyProperty do
                    NewTween = Library:Fade(Property, Visibility, Child)
                end
            else
                NewTween = Library:Fade(TransparencyProperty, Visibility, Child)
            end
        end

        Library:Connect(NewTween.Completed, function()
            if Callback and type(Callback) == "function" then 
                Callback()
            end

            Self.Instance.Visible = Visibility
        end)
    end

    Library.MakeDraggable = function(Self)
        if not Self.Instance then 
            return
        end
    
        local Gui = Self.Instance
        local Dragging = false 
        local DragStart
        local StartPosition 
    
        local Set = function(Input)
            local Scale = Library:GetScreenScale()
            local DragDelta = (Input.Position - DragStart) / Scale
            
            local NewX = StartPosition.X.Offset + DragDelta.X
            local NewY = StartPosition.Y.Offset + DragDelta.Y

            local ScreenSize = Gui.Parent.AbsoluteSize / Scale
            local GuiSize = Gui.AbsoluteSize / Scale
            
            NewX = math.clamp(NewX, 0, math.max(0, ScreenSize.X - GuiSize.X))
            NewY = math.clamp(NewY, 0, math.max(0, ScreenSize.Y - GuiSize.Y))
    
            Self:Tween({Position = UDim2.new(0, NewX, 0, NewY)}, TweenInfo.new(0.65, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out))
        end
    
        local InputChanged
    
        Self:Connect("InputBegan", function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                if Gui:GetAttribute("CityMainWindow") and Input.Position.Y > Gui.AbsolutePosition.Y + 42 * Library:GetScreenScale() then return end
                if Gui:GetAttribute("CityMainWindow") then
                    local absolute = Gui.AbsolutePosition
                    local origin = Gui.Parent.AbsolutePosition
                    local scale = Library:GetScreenScale()
                    Gui.AnchorPoint = Vector2.zero
                    Gui.Position = UDim2.fromOffset((absolute.X - origin.X) / scale, (absolute.Y - origin.Y) / scale)
                end
                Dragging = true
                DragStart = Input.Position
                StartPosition = Gui.Position
    
                if InputChanged then 
                    return
                end
    
                InputChanged = Input.Changed:Connect(function()
                    if Input.UserInputState == Enum.UserInputState.End then
                        Dragging = false
                        InputChanged:Disconnect()
                        InputChanged = nil
                    end
                end)
            end
        end)
    
        Library:Connect(UserInputService.InputChanged, function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                if Dragging then
                    Set(Input)
                end
            end
        end)
    
        return Dragging
    end

    Library.MakeResizeable = function(Self, Minimum)
        if not Self.Instance then 
            return
        end

        local Gui = Self.Instance

        local Resizing = false 
        local CurrentSide = nil

        local StartMouse = nil 
        local StartPosition = nil 
        local StartSize = nil
        
        local EdgeThickness = 2

        local MakeEdge = function(Name, Position, Size)
            local Button = Library:Create("TextButton", {
                Name = "\0",
                Size = Size,
                Position = Position,
                BackgroundColor3 = Color3.fromRGB(166, 147, 243),
                BackgroundTransparency = 1,
                Text = "",
                BorderSizePixel = 0,
                AutoButtonColor = false,
                Parent = Gui,
            }); Button:AddToTheme({BackgroundColor3 = "Accent"})

            return Button
        end

        local Edges = {
            {Button = MakeEdge(
                "Left", 
                UDim2.new(0, 0, 0, 0), 
                UDim2.new(0, EdgeThickness, 1, 0)), 
                Side = "L"
            },

            {Button = MakeEdge(
                "Right", 
                UDim2.new(1, -EdgeThickness, 0, 0), 
                UDim2.new(0, EdgeThickness, 1, 0)), 
                Side = "R"
            },

            {Button = MakeEdge(
                "Top", UDim2.new(0, 0, 0, 0), 
                UDim2.new(1, 0, 0, EdgeThickness)), 
                Side = "T"
            },

            {Button = MakeEdge(
                "Bottom", 
                UDim2.new(0, 0, 1, -EdgeThickness), 
                UDim2.new(1, 0, 0, EdgeThickness)), 
                Side = "B"
            },
        }

        local BeginResizing = function(Side)
            Resizing = true 
            CurrentSide = Side 

            StartMouse = UserInputService:GetMouseLocation()

            StartPosition = Vector2.new(Gui.Position.X.Offset, Gui.Position.Y.Offset)
            StartSize = Vector2.new(Gui.Size.X.Offset, Gui.Size.Y.Offset)
            
            for Index, Value in Edges do 
                Value.Button.Instance.BackgroundTransparency = (Value.Side == Side) and 0 or 1
            end
        end

        local EndResizing = function()
            Resizing = false 
            CurrentSide = nil

            for Index, Value in Edges do 
                Value.Button.Instance.BackgroundTransparency = 1
            end
        end

        for Index, Value in Edges do 
            Value.Button:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    BeginResizing(Value.Side)
                end
            end)
        end

        Library:Connect(UserInputService.InputEnded, function(Input)
            if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                if Resizing then
                    EndResizing()
                end
            end
        end)

        Library:Connect(RunService.RenderStepped, function()
            if not Resizing or not CurrentSide then 
                return 
            end

            local MouseLocation = UserInputService:GetMouseLocation()
            local dx = MouseLocation.X - StartMouse.X
            local dy = MouseLocation.Y - StartMouse.Y
        
            local x, y = StartPosition.X, StartPosition.Y
            local w, h = StartSize.X, StartSize.Y

            if CurrentSide == "L" then
                x = StartPosition.X + dx
                w = StartSize.X - dx
            elseif CurrentSide == "R" then
                w = StartSize.X + dx
            elseif CurrentSide == "T" then
                y = StartPosition.Y + dy
                h = StartSize.Y - dy
            elseif CurrentSide == "B" then
                h = StartSize.Y + dy
            end
        
            if w < Minimum.X then
                if CurrentSide == "L" then
                    x = x - (Minimum.X - w)
                end
                w = Minimum.X
            end
            if h < Minimum.Y then
                if CurrentSide == "T" then
                    y = y - (Minimum.Y - h)
                end
                h = Minimum.Y
            end
        
            Self:Tween({Position = UDim2.fromOffset(x, y)}, TweenInfo.new(0.65, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out))
            Self:Tween({Size = UDim2.fromOffset(w, h)}, TweenInfo.new(0.65, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out))
        end)
    end

    Library.IsMouseOverFrame = function(Self)
        if not Self.Instance then 
            return 
        end

        local Object = Self.Instance

        local MousePosition = Vector2.new(Mouse.X, Mouse.Y)

        return MousePosition.X >= Object.AbsolutePosition.X and MousePosition.X <= Object.AbsolutePosition.X + Object.AbsoluteSize.X 
        and MousePosition.Y >= Object.AbsolutePosition.Y and MousePosition.Y <= Object.AbsolutePosition.Y + Object.AbsoluteSize.Y
    end

    Library.SafeCall = function(Self, Function, ...)
        local Arguements = { ... }
        local Success, Result = pcall(Function, table.unpack(Arguements))

        if not Success then
            warn(Result)
            return false
        end

        return Success, Result
    end

    Library.Round = function(Self, Number, Float)
        local Multiplier = 1 / (Float or 1)
        return math.floor(Number * Multiplier) / Multiplier
    end

    Library.GetConfig = function(Self)
        local Config = { }

        local Success, Result = Library:SafeCall(function()
            for Index, Value in Library.Flags do 
                if type(Value) == "table" and Value.Key then
                    Config[Index] = {Key = tostring(Value.Key), Mode = Value.Mode}
                elseif type(Value) == "table" and Value.Color then
                    Config[Index] = {Color = "#" .. Value.HexValue, Alpha = Value.Alpha}
                else
                    Config[Index] = Value
                end
            end
        end)

        if not Success then
            warn("Failed to get config:\n"..Result)
            return
        end

        return HttpService:JSONEncode(Config)
    end

    Library.LoadConfig = function(Self, Config)
        local Decoded = HttpService:JSONDecode(Config)

        local Success, Result = Library:SafeCall(function()
            for Index, Value in Decoded do 
                local SetFunction = Library.SetFlags[Index]

                if not SetFunction then
                    continue
                end

                if type(Value) == "table" and Value.Key then 
                    SetFunction(Value)
                elseif type(Value) == "table" and Value.Color then
                    SetFunction(Value.Color, Value.Alpha)
                else
                    SetFunction(Value)
                end
            end
        end)

        return Success, Result
    end

    Library.GetConfigsList = function(Self, Element)
        local List: any = { }
        local ReturnList = { }

        List = listfiles(Library.Directory .. Library.Folders.Configs)

        for Index = 1, #List do 
            local File = List[Index]

            if File:sub(-5) == ".json" then
                local Position = File:find(".json", 1, true)
                local StartPosition = Position

                local Character = File:sub(Position, Position)
                while Character ~= "/" and Character ~= "\\" and Character ~= "" do
                    Position = Position - 1
                    Character = File:sub(Position, Position)
                end

                if Character == "/" or Character == "\\" then
                    table.insert(ReturnList, File:sub(Position + 1, StartPosition - 1))
                end
            end
        end

        Element:Refresh(ReturnList)
    end

    Library.AddToTheme = function(Self, Properties)
        local Object = Self.Instance

        local ThemeData = {
            Item = Object,
            Properties = Properties,
        }

        for Property, Value in ThemeData.Properties do
            if type(Value) == "string" then
                if not Library.Theme[Value] then
                    Object[Property] = Value 
                end

                Object[Property] = Library.Theme[Value]
            else
                Object[Property] = Value()
            end
        end

        table.insert(Library.ThemingStuff, ThemeData)
        Library.ThemeMap[Object] = ThemeData
        return Self
    end

    Library.ChangeItemTheme = function(Self, Properties)
        local Object = Self.Instance

        if not Library.ThemeMap[Object] then 
            return
        end

        Library.ThemeMap[Object].Properties = Properties
        Library.ThemeMap[Object] = Library.ThemeMap[Object]
    end

    Library.ChangeTheme = function(Self, Theme, Color)
        Library.Theme[Theme] = Color

        for _, Item in Library.ThemingStuff do
            for Property, Value in Item.Properties do
                if type(Value) == "string" and Value == Theme then
                    Item.Item[Property] = Color
                elseif type(Value) == "function" then
                    Item.Item[Property] = Value()
                end
            end
        end
    end

    Library.OnHover = function(Self, OnHoverEnter, OnHoverLeave)
        local Object = Self.Instance

        if not Object then 
            return 
        end 

        Library:Connect(Object.MouseEnter, OnHoverEnter)
        Library:Connect(Object.MouseLeave, OnHoverLeave)
    end

    Library.GetScreenScale = function(Self)
        local Scale = 1
    
        for _, Obj in Library.Holder.Instance:GetDescendants() do
            if Obj:IsA("UIScale") then
                Scale *= Obj.Scale
            end
        end
    
        return Scale
    end
    
    Library.PopupPosition = function(Self, Anchor, Popup, ExtraY)
        local Scale = Library:GetScreenScale()
        ExtraY = ExtraY or 0
    
        local X = Anchor.AbsolutePosition.X / Scale
        local Y = (Anchor.AbsolutePosition.Y + Anchor.AbsoluteSize.Y + GuiInset + ExtraY) / Scale
    
        return UDim2.fromOffset(X, Y)
    end

    Library.VisibleCheck = function(Self)
        local Object = Self.Instance 

        if not Object then 
            return 
        end

        local OriginalParent = Object.Parent

        Library:Connect(Object:GetPropertyChangedSignal("Visible"), function()
            local IsVisible = Object.Visible
            Object.Parent = IsVisible and OriginalParent or Library.UnusedHolder.Instance
        end)
    end

    Library.GetTheme = function(Self)
        local Config = { }

        local Success, Result = Library:SafeCall(function()
            for Index, Value in Library.Flags do 
                if type(Value) == "table" and Value.Color and Value.Flag:find("Theming") then
                    Config[Index] = {Color = "#" .. Value.HexValue, Alpha = Value.Alpha}
                end
            end
        end)

        if not Success then
            warn("Failed to get theme:\n"..Result)
            return
        end

        return HttpService:JSONEncode(Config)
    end

    Library.LoadTheme = function(Self, Config)
        local Decoded = HttpService:JSONDecode(Config)

        local Success, Result = Library:SafeCall(function()
            for Index, Value in Decoded do 
                local SetFunction = Library.SetFlags[Index]

                if not SetFunction then
                    continue
                end

                if type(Value) == "table" and Value.Color then
                    SetFunction(Value.Color, Value.Alpha)
                end
            end
        end)

        return Success, Result
    end

    Library.GetThemesList = function(Self, Element)
        local List: any = { }
        local ReturnList = { }

        List = listfiles(Library.Directory .. Library.Folders.Themes)

        for Index = 1, #List do 
            local File = List[Index]

            if File:sub(-5) == ".json" then
                local Position = File:find(".json", 1, true)
                local StartPosition = Position

                local Character = File:sub(Position, Position)
                while Character ~= "/" and Character ~= "\\" and Character ~= "" do
                    Position = Position - 1
                    Character = File:sub(Position, Position)
                end

                if Character == "/" or Character == "\\" then
                    table.insert(ReturnList, File:sub(Position + 1, StartPosition - 1))
                end
            end
        end

        Element:Refresh(ReturnList)
    end

    Library.Holder = Library:Create("ScreenGui", {
        Parent = gethui(),
        IgnoreGuiInset = true,
        Name = "\0",
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        ResetOnSpawn = false
    })

    Library.NotifHolder = Library:Create("ScreenGui", {
        Parent = gethui(),
        IgnoreGuiInset = true,
        Name = "\0",
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        ResetOnSpawn = false
    })

    Library.UnusedHolder = Library:Create("ScreenGui", {
        Parent = gethui(),
        Name = "\0",
        Enabled = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Global,
        ResetOnSpawn = false
    })

    Library.Holder.Instance.DisplayOrder = 60
    Library.NotifHolder.Instance.DisplayOrder = 70

    -- themes
    Library:Thread(function()
        writefile(Library.Directory .. Library.Folders.Themes .. "/Sky.json", '{"MenuKeybindModeDropdown":"Toggle","AccentTheming":{"Color":"#93eeff","Alpha":0},"BackgroundTheming":{"Color":"#141718","Alpha":0},"color":{"Color":"#ffffff","Alpha":0},"MenuKeybind":{"Key":"Enum.KeyCode.X","Mode":"Toggle"},"keybindModeDropdown":"Toggle","keybind2ModeDropdown":"Toggle","Hovered ElementTheming":{"Color":"#444949","Alpha":0},"keybind2ShowInKeybindsList":true,"target":"Head","OutlineTheming":{"Color":"#292d2e","Alpha":0},"keybind3ShowInKeybindsList":true,"InlineTheming":{"Color":"#1f2324","Alpha":0},"keybind":{"Key":"Enum.KeyCode.E","Mode":"Toggle"},"keybind3":{"Key":"Enum.KeyCode.R","Mode":"Toggle"},"keybind3ModeDropdown":"Toggle","ElementTheming":{"Color":"#2e3131","Alpha":0},"Element 2Theming":{"Color":"#454a4b","Alpha":0},"keybind2":{"Key":"Enum.KeyCode.F","Mode":"Toggle"},"ThemeName":"Sky","BorderTheming":{"Color":"#1a1d1d","Alpha":0},"AutoParry":false,"ConfigName":"","keybindShowInKeybindsList":true,"Inactive TextTheming":{"Color":"#868686","Alpha":0},"walkspeed":16,"TextTheming":{"Color":"#ffffff","Alpha":0},"MenuKeybindShowInKeybindsList":true,"textbox":"default"}')
        writefile(Library.Directory .. Library.Folders.Themes .. "/Magma.json", '{"MenuKeybindModeDropdown":"Toggle","AccentTheming":{"Color":"#e92b1a","Alpha":0},"BackgroundTheming":{"Color":"#221c1c","Alpha":0},"color":{"Color":"#ffffff","Alpha":0},"MenuKeybind":{"Key":"Enum.KeyCode.X","Mode":"Toggle"},"keybindModeDropdown":"Toggle","keybind2ModeDropdown":"Toggle","Hovered ElementTheming":{"Color":"#362a2a","Alpha":0},"keybind2ShowInKeybindsList":true,"target":"Head","OutlineTheming":{"Color":"#291d1d","Alpha":0},"keybind3ShowInKeybindsList":true,"InlineTheming":{"Color":"#1f1717","Alpha":0},"keybind":{"Key":"Enum.KeyCode.E","Mode":"Toggle"},"keybind3":{"Key":"Enum.KeyCode.R","Mode":"Toggle"},"keybind3ModeDropdown":"Toggle","ElementTheming":{"Color":"#292121","Alpha":0},"Element 2Theming":{"Color":"#363131","Alpha":0},"keybind2":{"Key":"Enum.KeyCode.F","Mode":"Toggle"},"ThemeName":"Magma","BorderTheming":{"Color":"#000000","Alpha":0},"AutoParry":true,"ConfigName":"","keybindShowInKeybindsList":true,"Inactive TextTheming":{"Color":"#867979","Alpha":0},"walkspeed":16,"TextTheming":{"Color":"#d0cfe3","Alpha":0},"MenuKeybindShowInKeybindsList":true,"textbox":"default"}')
        writefile(Library.Directory .. Library.Folders.Themes .. "/Sand.json", '{"MenuKeybindModeDropdown":"Toggle","AccentTheming":{"Color":"#ffe593","Alpha":0},"BackgroundTheming":{"Color":"#2d2e25","Alpha":0},"color":{"Color":"#ffffff","Alpha":0},"MenuKeybind":{"Key":"Enum.KeyCode.X","Mode":"Toggle"},"keybindModeDropdown":"Toggle","keybind2ModeDropdown":"Toggle","Hovered ElementTheming":{"Color":"#47473b","Alpha":0},"keybind2ShowInKeybindsList":true,"target":"Head","OutlineTheming":{"Color":"#585344","Alpha":0},"keybind3ShowInKeybindsList":true,"InlineTheming":{"Color":"#3f4137","Alpha":0},"keybind":{"Key":"Enum.KeyCode.E","Mode":"Toggle"},"keybind3":{"Key":"Enum.KeyCode.R","Mode":"Toggle"},"keybind3ModeDropdown":"Toggle","ElementTheming":{"Color":"#36362c","Alpha":0},"Element 2Theming":{"Color":"#414133","Alpha":0},"keybind2":{"Key":"Enum.KeyCode.F","Mode":"Toggle"},"ThemeName":"Sand","BorderTheming":{"Color":"#141403","Alpha":0},"AutoParry":false,"ConfigName":"","keybindShowInKeybindsList":true,"Inactive TextTheming":{"Color":"#888784","Alpha":0},"walkspeed":16,"TextTheming":{"Color":"#d0cfe3","Alpha":0},"MenuKeybindShowInKeybindsList":true,"textbox":"default"}')
        writefile(Library.Directory .. Library.Folders.Themes .. "/Navy.json", '{"MenuKeybindModeDropdown":"Toggle","AccentTheming":{"Color":"#0066ff","Alpha":0},"BackgroundTheming":{"Color":"#1c1e24","Alpha":0},"color":{"Color":"#ffffff","Alpha":0},"Watermark":true,"keybind2ModeDropdown":"Toggle","keybindModeDropdown":"Toggle","Hovered ElementTheming":{"Color":"#282b31","Alpha":0},"keybind2ShowInKeybindsList":true,"ThemeName":"Navy","InlineTheming":{"Color":"#202229","Alpha":0},"textbox":"default","OutlineTheming":{"Color":"#252a36","Alpha":0},"keybind":{"Key":"Enum.KeyCode.E","Mode":"Toggle"},"MenuKeybind":{"Key":"Enum.KeyCode.X","Mode":"Toggle"},"BorderTheming":{"Color":"#030303","Alpha":0},"keybind3":{"Key":"Enum.KeyCode.R","Mode":"Toggle"},"keybind3ModeDropdown":"Toggle","ElementTheming":{"Color":"#1d202b","Alpha":0},"Keybind list":true,"keybind2":{"Key":"Enum.KeyCode.F","Mode":"Toggle"},"AutoParry":true,"keybind3ShowInKeybindsList":true,"Element 2Theming":{"Color":"#3e414b","Alpha":0},"keybindShowInKeybindsList":true,"ConfigName":"","Inactive TextTheming":{"Color":"#65697e","Alpha":0},"walkspeed":34,"TextTheming":{"Color":"#a5a4bb","Alpha":0},"MenuKeybindShowInKeybindsList":true,"target":"Head"}')
    end)

    do
        local ColorpickerInfo = TweenInfo.new(Library.ColorpickerAnimation.Time, (Enum.EasingStyle :: any)[Library.ColorpickerAnimation.Style], (Enum.EasingDirection :: any)[Library.ColorpickerAnimation.Direction])

        Library.CreateColorpicker = function(Self, Data)
            local Colorpicker = {
                Hue = 0,
                Saturation = 0,
                Value = 0,

                Alpha = 0,

                Color = Color3.fromRGB(255, 255, 255),
                HexValue = "#FFFFFF",

                Flag = Data.Flag,
                IsOpen = false,

                Items = { }
            }

            local Items = { } do 
                Items["ColorpickerButton"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Data.Parent.Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Size = UDim2.new(0, 23, 0, 9),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(255, 57, 83)
                })
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["ColorpickerButton"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })                

                Items["ColorpickerWindow"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Library.Holder.Instance,
                    Visible = false,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 1049, 0, 216),
                    Size = UDim2.new(0, 240, 0, 190),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({BackgroundColor3 = 'Background'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["ColorpickerWindow"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = 'Border'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["ColorpickerWindow"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = 'Outline'})
                
                Items["CurrentColor"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["ColorpickerWindow"].Instance,
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 10, 1, -10),
                    Size = UDim2.new(1, -20, 0, 10),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(255, 57, 83)
                })
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["CurrentColor"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["CurrentColor"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = 'Outline'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["CurrentColor"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = 'Border'})
                
                Items["Alpha"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["ColorpickerWindow"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, -10, 0, 10),
                    Size = UDim2.new(0, 15, 1, -40),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(255, 57, 83)
                })
                
                Items["Fill"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Alpha"].Instance,
                    Size = UDim2.new(1, 0, 1, 0),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BorderSizePixel = 0
                })
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Fill"].Instance,
                    Rotation = -90,
                    Transparency = NumberSequence.new{
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(1, 1)
                }
                })
                
                Items["AlphaDragger"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Alpha"].Instance,
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Size = UDim2.new(1, 0, 0, 1),
                    BorderSizePixel = 0
                })
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["AlphaDragger"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"]
                }):AddToTheme({Color = 'Border'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Alpha"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = 'Border'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Alpha"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = 'Outline'})
                
                Items["Hue"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["ColorpickerWindow"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Text = "",
                    AutoButtonColor = false,
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, -35, 0, 10),
                    Size = UDim2.new(0, 15, 1, -40),
                    BorderSizePixel = 0
                })
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Hue"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
                    ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
                    ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
                    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
                    ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
                    ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
                }
                })
                
                Items["HueDragger"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Hue"].Instance,
                    Size = UDim2.new(1, 0, 0, 1),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BorderSizePixel = 0
                })
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["HueDragger"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"]
                }):AddToTheme({Color = 'Border'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Hue"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = 'Border'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Hue"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = 'Outline'})
                
                Items["Palette"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["ColorpickerWindow"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 10, 0, 10),
                    Size = UDim2.new(1, -70, 1, -40),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(255, 57, 83)
                })
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Palette"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = 'Border'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Palette"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = 'Outline'})
                
                Items["Saturation"] = Library:Create("Frame", {
                    Name = "\0",
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    Parent = Items["Palette"].Instance,
                    Size = UDim2.new(1, 1, 1, 0),
                    BorderSizePixel = 0
                })
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Saturation"].Instance,
                    Transparency = NumberSequence.new{
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(1, 0)
                }
                })
                
                Items["Value"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Palette"].Instance,
                    Size = UDim2.new(1, 1, 1, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                })
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Value"].Instance,
                    Rotation = 90,
                    Transparency = NumberSequence.new{
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(1, 0)
                }
                })
                
                Items["PaletteDragger"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Palette"].Instance,
                    Size = UDim2.new(0, 1, 0, 1),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BorderSizePixel = 0
                })
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["PaletteDragger"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"]
                }):AddToTheme({Color = 'Border'})                

                Colorpicker.Items = Items
            end

            function Colorpicker:SetVisibility(Bool)
                Items["ColorpickerButton"].Instance.Visible = Bool
            end

            function Colorpicker:Update(IsFromAlpha)
                local Hue, Saturation, Value = Colorpicker.Hue, Colorpicker.Saturation, Colorpicker.Value
                Colorpicker.Color = Color3.fromHSV(Hue, Saturation, Value)
                Colorpicker.HexValue = Colorpicker.Color:ToHex()
        
                Items["ColorpickerButton"]:Tween({BackgroundColor3 = Colorpicker.Color})
                Items["Palette"]:Tween({BackgroundColor3 = Color3.fromHSV(Hue, 1, 1)})

                Flags[Colorpicker.Flag] = {
                    Alpha = Colorpicker.Alpha,
                    Color = Colorpicker.Color,
                    HexValue = Colorpicker.HexValue,
                    Flag = Colorpicker.Flag,
                    Transparency = 1 - Colorpicker.Alpha
                }

                Items["CurrentColor"]:Tween({BackgroundColor3 = Colorpicker.Color})
    
                if not IsFromAlpha then 
                    Items["Alpha"]:Tween({BackgroundColor3 = Colorpicker.Color})
                end
    
                if Data.Callback then 
                    Library:SafeCall(Data.Callback, Colorpicker.Color, Colorpicker.Alpha)
                end
            end

            local Debounce = false 
            local ColorpickerWindow = Items["ColorpickerWindow"].Instance
            local ColorpickerButton = Items["ColorpickerButton"].Instance

            local IsSettings = Data.Section and Data.Section.IsSettings

            function Colorpicker:SetOpen(Bool)
                if Debounce then 
                    return 
                end

                Colorpicker.IsOpen = Bool

                Debounce = true 
                
                if Colorpicker.IsOpen then 
                    ColorpickerWindow.Position = Library:PopupPosition(ColorpickerButton, ColorpickerWindow, 0)

                    ColorpickerWindow.Visible = true
                    Items["ColorpickerWindow"]:Tween({
                        Position = Library:PopupPosition(ColorpickerButton, ColorpickerWindow, 10)
                    })

                    Items["ColorpickerWindow"]:FadeDescendants(true, function()
                        Debounce = false
                    end)

                    for Index, Value in Library.OpenFrames do
                        if Value ~= IsSettings then
                            Value:SetOpen(false)
                        end
                    end

                    Library.OpenFrames[Colorpicker] = Colorpicker 
                else
                    Items["ColorpickerWindow"]:Tween({
                        Position = Library:PopupPosition(ColorpickerButton, ColorpickerWindow, -10)
                    })

                    Items["ColorpickerWindow"]:FadeDescendants(false, function()
                        Debounce = false
                    end)

                    if Library.OpenFrames[Colorpicker] then 
                        Library.OpenFrames[Colorpicker] = nil
                    end
                end

                local Descendants = ColorpickerWindow:GetDescendants()
                table.insert(Descendants, ColorpickerWindow)

                for Index, Value in Descendants do 
                    if Value.ClassName:find("UI") then
                        continue
                    end

                    if IsSettings then
                        Value.ZIndex = Colorpicker.IsOpen and Library.ZIndexOrder.ColorpickerWindow + 4 or 1
                    else 
                        Value.ZIndex = Colorpicker.IsOpen and Library.ZIndexOrder.ColorpickerWindow or 1
                    end
                end
            end

            Items["ColorpickerWindow"]:VisibleCheck()
    
            local SlidingPalette = false
            local PaletteChanged
            
            function Colorpicker:SlidePalette(Input)
                if not Input or not SlidingPalette then
                    return
                end
    
                local ValueX = math.clamp(1 - (Input.Position.X - Items["Palette"].Instance.AbsolutePosition.X) / Items["Palette"].Instance.AbsoluteSize.X, 0, 1)
                local ValueY = math.clamp(1 - (Input.Position.Y - Items["Palette"].Instance.AbsolutePosition.Y) / Items["Palette"].Instance.AbsoluteSize.Y, 0, 1)
    
                Colorpicker.Saturation = ValueX
                Colorpicker.Value = ValueY
    
                local SlideX = math.clamp((Input.Position.X - Items["Palette"].Instance.AbsolutePosition.X) / Items["Palette"].Instance.AbsoluteSize.X, 0, 1)
                local SlideY = math.clamp((Input.Position.Y - Items["Palette"].Instance.AbsolutePosition.Y) / Items["Palette"].Instance.AbsoluteSize.Y, 0, 1)
    
                Items["PaletteDragger"]:Tween({Position = UDim2.new(SlideX, 0, SlideY, 0)}, ColorpickerInfo)
                Colorpicker:Update()
            end
            
            local SlidingHue = false
            local HueChanged
    
            function Colorpicker:SlideHue(Input)
                if not Input or not SlidingHue then
                    return
                end

                local ValueY = math.clamp((Input.Position.Y - Items["Hue"].Instance.AbsolutePosition.Y) / Items["Hue"].Instance.AbsoluteSize.Y, 0, 1)
    
                Colorpicker.Hue = ValueY
    
                local SlideY = math.clamp((Input.Position.Y - Items["Hue"].Instance.AbsolutePosition.Y) / Items["Hue"].Instance.AbsoluteSize.Y, 0, 0.99)
    
                Items["HueDragger"]:Tween({Position = UDim2.new(0, 0, SlideY, 0)}, ColorpickerInfo)
                Colorpicker:Update()
            end
    
            local SlidingAlpha = false 
            local AlphaChanged
    
            function Colorpicker:SlideAlpha(Input)
                if not Input or not SlidingAlpha then
                    return
                end
    
                local ValueY = math.clamp((Input.Position.Y - Items["Alpha"].Instance.AbsolutePosition.Y) / Items["Alpha"].Instance.AbsoluteSize.Y, 0, 1)
    
                Colorpicker.Alpha = ValueY
    
                local SlideY = math.clamp((Input.Position.Y - Items["Alpha"].Instance.AbsolutePosition.Y) / Items["Alpha"].Instance.AbsoluteSize.Y, 0, 0.99)
    
                Items["AlphaDragger"]:Tween({Position = UDim2.new(0, 0, SlideY, 0)}, ColorpickerInfo)
                Colorpicker:Update(true)
            end
    
            function Colorpicker:Set(Color, Alpha)
                if type(Color) == "table" then
                    Color = Color3.fromRGB(Color[1], Color[2], Color[3])
                elseif type(Color) == "string" then
                    Color = Color3.fromHex(Color)
                else
                    Color = Color -- Shit
                end 

                Colorpicker.Hue, Colorpicker.Saturation, Colorpicker.Value = Color:ToHSV()
                Colorpicker.Alpha = Alpha or 0  
    
                local PaletteValueX = math.clamp(1 - Colorpicker.Saturation, 0, 0.99)
                local PaletteValueY = math.clamp(1 - Colorpicker.Value, 0, 0.99)
    
                local AlphaPositionY = math.clamp(Colorpicker.Alpha, 0, 0.99)
                    
                local HuePositionY = math.clamp(Colorpicker.Hue, 0, 0.99)
    
                Items["PaletteDragger"]:Tween({Position = UDim2.new(PaletteValueX, 0, PaletteValueY, 0)}, ColorpickerInfo)
                Items["HueDragger"]:Tween({Position = UDim2.new(0, 0, HuePositionY, 0)}, ColorpickerInfo)
                Items["AlphaDragger"]:Tween({Position = UDim2.new(0, 0, AlphaPositionY, 0)}, ColorpickerInfo)
                Colorpicker:Update()
            end

            Items["ColorpickerButton"]:Connect("MouseButton1Down", function()
                Colorpicker:SetOpen(not Colorpicker.IsOpen)
            end)
    
            Items["Palette"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    SlidingPalette = true 
    
                    Colorpicker:SlidePalette(Input)
    
                    if PaletteChanged then
                        return
                    end
    
                    PaletteChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            SlidingPalette = false
    
                            PaletteChanged:Disconnect()
                            PaletteChanged = nil
                        end
                    end)
                end
            end)
    
            Items["Hue"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    SlidingHue = true 
    
                    Colorpicker:SlideHue(Input)
    
                    if HueChanged then
                        return
                    end
    
                    HueChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            SlidingHue = false
    
                            HueChanged:Disconnect()
                            HueChanged = nil
                        end
                    end)
                end
            end)
    
            Items["Alpha"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    SlidingAlpha = true 
    
                    Colorpicker:SlideAlpha(Input)
    
                    if AlphaChanged then
                        return
                    end
    
                    AlphaChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            SlidingAlpha = false
    
                            AlphaChanged:Disconnect()
                            AlphaChanged = nil
                        end
                    end)
                end
            end)
    
            Library:Connect(UserInputService.InputChanged, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                    if SlidingPalette then 
                        Colorpicker:SlidePalette(Input)
                    end
    
                    if SlidingHue then
                        Colorpicker:SlideHue(Input)
                    end
    
                    if SlidingAlpha then
                        Colorpicker:SlideAlpha(Input)
                    end
                end
            end)

            Library:Connect(UserInputService.InputBegan, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    if Colorpicker.IsOpen then
                        if Items["ColorpickerWindow"]:IsMouseOverFrame() then 
                            return 
                        end

                        Colorpicker:SetOpen(false)
                    end
                end
            end)

            if Data.Default then
                Colorpicker:Set(Data.Default, Data.Alpha)
            end
    
            SetFlags[Colorpicker.Flag] = function(Value, Alpha)
                Colorpicker:Set(Value, Alpha)
            end

            return Colorpicker, Items 
        end

        Library.CreateKeybind = function(Self, Data)
            local Keybind: any = {
                Flag = Data.Flag,
                IsOpen = false,

                Key = "",
                Mode = "",
                Value = "",

                Toggled = false,
                Picking = false,

                Items = { },
            }

            local Items = { } do
                Items["KeyButtonOutline"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Data.Parent.Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Size = UDim2.new(0, 0, 0, 13),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = Library.Theme["Border"]
                }):AddToTheme({BackgroundColor3 = 'Border'})
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["KeyButtonOutline"].Instance,
                    PaddingTop = UDim.new(0, 1),
                    PaddingBottom = UDim.new(0, 1),
                    PaddingRight = UDim.new(0, 1),
                    PaddingLeft = UDim.new(0, 1)
                })
                
                Items["KeyButton"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["KeyButtonOutline"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = "none",
                    AutoButtonColor = false,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = Library.Theme["Element 2"]
                }):AddToTheme({BackgroundColor3 = 'Element 2', TextColor3 = 'Text'})
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["KeyButton"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["KeyButton"].Instance,
                    PaddingBottom = UDim.new(0, 2),
                    PaddingRight = UDim.new(0, 5),
                    PaddingLeft = UDim.new(0, 6)
                })             
                
                Items["KeybindWindow"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Library.Holder.Instance,
                    Visible = false,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Size = UDim2.new(0, 200, 0, 50),
                    Position = UDim2.new(0.5749104022979736, 0, 0.8196721076965332, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({BackgroundColor3 = 'Background'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["KeybindWindow"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = 'Border'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["KeybindWindow"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = 'Outline'})
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["KeybindWindow"].Instance,
                    PaddingTop = UDim.new(0, 8),
                    PaddingBottom = UDim.new(0, 8),
                    PaddingRight = UDim.new(0, 8),
                    PaddingLeft = UDim.new(0, 8)
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["KeybindWindow"].Instance,
                    Padding = UDim.new(0, 8)
                })                
                
                Keybind.Items = Items
            end

            Items["KeyButton"]:OnHover(function()
                Items["KeyButton"]:Tween({BackgroundColor3 = Library.Theme["Hovered Element"]})
            end, function()
                Items["KeyButton"]:Tween({BackgroundColor3 = Library.Theme.Element})
            end)

            local Debounce = false
            local KeybindWindow = Items["KeybindWindow"].Instance
            local KeyButton = Items["KeyButton"].Instance

            local IsSettings = Data.Section and Data.Section.IsSettings

            function Keybind:SetOpen(Bool)
                if Debounce then 
                    return 
                end

                Keybind.IsOpen = Bool

                Debounce = true 
                
                if Keybind.IsOpen then 
                    KeybindWindow.Visible = true
                    KeybindWindow.Position = Library:PopupPosition(KeyButton, KeybindWindow, 0)

                    Items["KeybindWindow"]:Tween({
                        Position = Library:PopupPosition(KeyButton, KeybindWindow, 10)
                    })
                    
                    Items["KeybindWindow"]:FadeDescendants(true, function()
                        Debounce = false 
                    end)

                    for Index, Value in Library.OpenFrames do 
                        if Value ~= IsSettings then
                            Value:SetOpen(false)
                        end
                    end

                    Library.OpenFrames[Keybind] = Keybind 
                else
                    Items["KeybindWindow"]:Tween({
                        Position = Library:PopupPosition(KeyButton, KeybindWindow, -10)
                    })

                    Items["KeybindWindow"]:FadeDescendants(false, function()
                        Debounce = false
                    end)

                    if Library.OpenFrames[Keybind] then 
                        Library.OpenFrames[Keybind] = nil
                    end
                end

                local Descendants = KeybindWindow:GetDescendants()
                table.insert(Descendants, KeybindWindow)

                for Index, Value in Descendants do 
                    if Value.ClassName:find("UI") then
                        continue
                    end

                    if IsSettings then 
                        Value.ZIndex = Keybind.IsOpen and Library.ZIndexOrder.KeybindWindow or 1
                    else
                        Value.ZIndex = Keybind.IsOpen and Library.ZIndexOrder.KeybindWindow + 1 or 1
                    end
                end
            end

            Items["KeybindWindow"]:VisibleCheck()
    
            function Keybind:SetMode()
                Flags[Keybind.Flag] = {
                    Mode = Keybind.Mode,
                    Key = Keybind.Key,
                    Toggled = Keybind.Toggled
                }
    
                if Data.Callback then 
                    Library:SafeCall(Data.Callback, Keybind.Toggled)
                end
            end

            local KeybindObject 

            if Library.KeyList and Data.Name ~= "Menu Keybind" then 
                KeybindObject = Library.KeyList:Add("", "", "")
            end

            local Update = function()
                if KeybindObject then 
                    KeybindObject:Set(Data.Name, Keybind.Mode, Keybind.Value)
                    KeybindObject:SetStatus(Keybind.Toggled)
                end
            end

            local ModeDropdown = Library:Dropdown({
                Name = "Mode",
                Flag = Keybind.Flag .. "ModeDropdown",
                Parent = Items["KeybindWindow"],
                Items = { "Toggle", "Hold", "Always" },
                Default = "Toggle",
                Callback = function(Value)
                    Keybind.Mode = Value
                    Keybind:SetMode()

                    if Value == "Always" then 
                        Keybind:Press(true)
                    end

                    Update()
                end
            })

            local ShowInKeybindsList = Library:Toggle({
                Name = "Show in keybinds list",
                Flag = Keybind.Flag .. "ShowInKeybindsList",
                Parent = Items["KeybindWindow"],
                Default = true,
                Callback = function(Value)
                    if KeybindObject then 
                        KeybindObject:SetVis(Value)
                        Update()
                    end
                end
            })
    
            function Keybind:Press(Bool)
                if Keybind.Mode == "Toggle" then 
                    Keybind.Toggled = not Keybind.Toggled
                elseif Keybind.Mode == "Hold" then 
                    Keybind.Toggled = Bool
                elseif Keybind.Mode == "Always" then 
                    Keybind.Toggled = true
                end
    
                Flags[Keybind.Flag] = {
                    Mode = Keybind.Mode,
                    Key = Keybind.Key,
                    Toggled = Keybind.Toggled
                }
    
                if Data.Callback then 
                    Library:SafeCall(Data.Callback, Keybind.Toggled)
                end

                Update()
            end
    
            function Keybind:Set(Key) -- this is so shit but its whatever
                if string.find(tostring(Key), "Enum") then 
                    Keybind.Key = tostring(Key)
    
                    Key = Key.Name == "Backspace" and "none" or Key.Name
    
                    local KeyString = Keys[Keybind.Key] or string.gsub(Key, "Enum.", "") or "none"
                    local TextToDisplay = string.gsub(string.gsub(KeyString, "KeyCode.", ""), "UserInputType.", "") or "none"
    
                    Keybind.Value = TextToDisplay
                    Items["KeyButton"].Instance.Text = TextToDisplay:lower()
    
                    Flags[Keybind.Flag] = {
                        Mode = Keybind.Mode,
                        Key = Keybind.Key,
                        Toggled = Keybind.Toggled
                    }
    
                    if Data.Callback then 
                        Library:SafeCall(Data.Callback, Keybind.Toggled)
                    end

                    Update()
                elseif type(Key) == "table" then
                    local RealKey = Key.Key == "Backspace" and "none" or Key.Key
                    Keybind.Key = tostring(Key.Key)
    
                    if Key.Mode then
                        Keybind.Mode = Key.Mode
                        Keybind:SetMode()
                    else
                        Keybind.Mode = "Toggle"
                        Keybind:SetMode()
                    end
    
                    local KeyString = Keys[Keybind.Key] or string.gsub(tostring(RealKey), "Enum.", "") or RealKey
                    local TextToDisplay = KeyString and string.gsub(string.gsub(KeyString, "KeyCode.", ""), "UserInputType.", "") or "none"
    
                    TextToDisplay = string.gsub(string.gsub(KeyString, "KeyCode.", ""), "UserInputType.", "")
    
                    Keybind.Value = TextToDisplay
                    Items["KeyButton"].Instance.Text = TextToDisplay:lower()
    
                    if Data.Callback then 
                        Library:SafeCall(Data.Callback, Keybind.Toggled)
                    end
                    
                    Update()
                elseif table.find({"Toggle", "Hold", "Always"}, Key) then
                    Keybind.Mode = Key
                    Keybind:SetMode()
    
                    if Data.Callback then 
                        Library:SafeCall(Data.Callback, Keybind.Toggled)
                    end

                    Update()
                end

                Keybind.Picking = false
            end
    
            Items["KeyButton"]:Connect("MouseButton1Click", function()
                Keybind.Picking = true 
    
                Items["KeyButton"].Instance.Text = ". . ."
    
                local InputBegan
                InputBegan = UserInputService.InputBegan:Connect(function(Input)
                    if Input.UserInputType == Enum.UserInputType.Keyboard then 
                        Keybind:Set(Input.KeyCode)
                    else
                        Keybind:Set(Input.UserInputType)
                    end
    
                    InputBegan:Disconnect()
                    InputBegan = nil
                end)
            end)
    
            Library:Connect(UserInputService.InputBegan, function(Input, GPE)
                if Keybind.Value == "none" then
                    return
                end
    
                if not GPE then
                    if tostring(Input.KeyCode) == Keybind.Key then
                        if Keybind.Mode == "Toggle" then 
                            Keybind:Press()
                        elseif Keybind.Mode == "Hold" then 
                            Keybind:Press(true)
                        elseif Keybind.Mode == "Always" then 
                            Keybind:Press(true)
                        end
                    elseif tostring(Input.UserInputType) == Keybind.Key then
                        if Keybind.Mode == "Toggle" then 
                            Keybind:Press()
                        elseif Keybind.Mode == "Hold" then 
                            Keybind:Press(true)
                        elseif Keybind.Mode == "Always" then 
                            Keybind:Press(true)
                        end
                    end
                end

                if Input.UserInputType == Enum.UserInputType.MouseButton1 and Keybind.IsOpen then 
                    if not Items["KeybindWindow"]:IsMouseOverFrame() and not ModeDropdown.Items.OptionHolder:IsMouseOverFrame() then
                        Keybind:SetOpen(false)
                    end
                end
            end)
    
            Library:Connect(UserInputService.InputEnded, function(Input, GPE)
                if GPE then
                    return
                end

                if Keybind.Value == "None" then
                    return
                end
    
                if tostring(Input.KeyCode) == Keybind.Key then
                    if Keybind.Mode == "Hold" then 
                        Keybind:Press(false)
                    elseif Keybind.Mode == "Always" then 
                        Keybind:Press(true)
                    end
                elseif tostring(Input.UserInputType) == Keybind.Key then
                    if Keybind.Mode == "Hold" then 
                        Keybind:Press(false)
                    elseif Keybind.Mode == "Always" then 
                        Keybind:Press(true)
                    end
                end
            end)
    
            Items["KeyButton"]:Connect("MouseButton2Down", function()
                Keybind:SetOpen(not Keybind.IsOpen)
            end)
    
            if Data.Default then 
                Keybind:Set({
                    Mode = Data.Mode or "Toggle",
                    Key = Data.Default,
                })
            end
    
            SetFlags[Keybind.Flag] = function(Value)
                Keybind:Set(Value)
            end

            return Keybind, Items 
        end

        Library.Watermark = function(Self, Params)
            Params = Params or { }

            local Watermark = {
                Name = Params.Name or Params.name or "Watermark",

                Items = { }
            }

            local Items = { } do 
                Items["Watermark"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.Holder.Instance,
                    AnchorPoint = Vector2.new(0, 0),
                    Position = UDim2.new(0, 10, 0, GuiInset + 10),
                    Size = UDim2.new(0, 0, 0, 53),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({BackgroundColor3 = 'Background'})

                Items["Watermark"]:MakeDraggable()
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Watermark"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = 'Border'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Watermark"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = 'Outline'})
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Watermark"].Instance,
                    PaddingTop = UDim.new(0, 10),
                    PaddingBottom = UDim.new(0, 10),
                    PaddingRight = UDim.new(0, 10),
                    PaddingLeft = UDim.new(0, 10)
                })
                
                Items["Liner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Watermark"].Instance,
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, 1, 0, 0),
                    Size = UDim2.new(1, 2, 0, 2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({BackgroundColor3 = 'Accent'})
                
                Items["Glow"] = Library:Create("ImageLabel", {
                    Name = "\0",
                    Parent = Items["Liner"].Instance,
                    ImageColor3 = Library.Theme["Accent"],
                    ScaleType = Enum.ScaleType.Slice,
                    ImageTransparency = 0.800000011920929,
                    Size = UDim2.new(1, 25, 1, 25),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Image = "http://www.roblox.com/asset/?id=18245826428",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    BorderSizePixel = 0,
                    SliceCenter = Rect.new(Vector2.new(21, 21), Vector2.new(79, 79))
                }):AddToTheme({ImageColor3 = 'Accent'})
                
                Items["Inline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Watermark"].Instance,
                    Size = UDim2.new(0, 0, 0, 25),
                    Position = UDim2.new(0, 0, 0, 6),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = Library.Theme["Inline"]
                }):AddToTheme({BackgroundColor3 = 'Inline'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Inline"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = 'Outline'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Inline"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = 'Border'})
                
                Items["Holder"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Inline"].Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 0, 1, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                })
                
                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Holder"].Instance,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDim.new(0, 6),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Holder"].Instance,
                    PaddingRight = UDim.new(0, 8),
                    PaddingLeft = UDim.new(0, 8)
                })
                
                Items["Title"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Holder"].Instance,
                    TextColor3 = Library.Theme["Accent"],
                    Text = Watermark.Name,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY
                }):AddToTheme({TextColor3 = 'Accent'})
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Title"].Instance,
                    PaddingBottom = UDim.new(0, 2)
                })

                Watermark.Items = Items 
            end

            function Watermark:SetVisibility(Bool)
                Items["Watermark"].Instance.Visible = Bool
            end

            function Watermark:SetText(Text)
                Items["Title"].Instance.Text = tostring(Text)
            end
            
            function Watermark:Add(Text)
                Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Holder"].Instance,
                    Size = UDim2.new(0, 1, 1, -10),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({BackgroundColor3 = 'Outline'})
                
                local NewItem = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Holder"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Text,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY
                }):AddToTheme({TextColor3 = 'Text'})

                function NewItem:SetText(Text)
                    NewItem.Instance.Text = tostring(Text)
                end

                function NewItem:SetVisibility(Bool)
                    NewItem.Instance.Visible = Bool
                end

                return NewItem
            end

            Self.Watermark = Watermark
            return setmetatable(Watermark, Library)
        end

        local KeybindTweenInfo = TweenInfo.new(0.55, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out) -- this is only for the keybind list and should not be used anywhere else
        
        Library.KeybindList = function(Self)
            local KeybindList = {
                Items = {},
                Keys = {}
            }
        
            local Items = {} do
                Items["KeybindList"] = Library:Create("Frame", {
                    Name = "\0", 
                    Parent = Library.Holder.Instance, 
                    AnchorPoint = Vector2.new(0, 0.5), 
                    Position = UDim2.new(0, 10, 0.5, 0), 
                    Size = UDim2.new(0, 34, 0, 53), 
                    ClipsDescendants = true, 
                    BorderSizePixel = 0, 
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({BackgroundColor3 = "Background"})

                Items["KeybindList"]:MakeDraggable()
        
                Library:Create("UIStroke", {
                    Parent = Items["KeybindList"].Instance, 
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border, 
                    LineJoinMode = Enum.LineJoinMode.Miter, 
                    Color = Library.Theme["Border"], 
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = "Border"})

                Library:Create("UIStroke", {
                    Parent = Items["KeybindList"].Instance, 
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border, 
                    LineJoinMode = Enum.LineJoinMode.Miter, 
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = "Outline"})
        
                Library:Create("UIPadding", {
                    Parent = Items["KeybindList"].Instance, 
                    PaddingTop = UDim.new(0, 10), 
                    PaddingBottom = UDim.new(0, 12), 
                    PaddingRight = UDim.new(0, 10), 
                    PaddingLeft = UDim.new(0, 10)
                })
        
                Items["Liner"] = Library:Create("Frame", {
                    Parent = Items["KeybindList"].Instance, 
                    AnchorPoint = Vector2.new(1, 0), 
                    Position = UDim2.new(1, 1, 0, 0), 
                    Size = UDim2.new(1, 2, 0, 2), 
                    BorderSizePixel = 0, 
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({BackgroundColor3 = "Accent"})
        
                Items["Glow"] = Library:Create("ImageLabel", {
                    Parent = Items["Liner"].Instance, 
                    ImageColor3 = Library.Theme["Accent"], 
                    ScaleType = Enum.ScaleType.Slice, 
                    ImageTransparency = 0.8, 
                    Size = UDim2.new(1, 25, 1, 25), 
                    AnchorPoint = Vector2.new(0.5, 0.5), 
                    Image = "http://www.roblox.com/asset/?id=18245826428", 
                    BackgroundTransparency = 1, 
                    Position = UDim2.new(0.5, 0, 0.5, 0), 
                    BorderSizePixel = 0, 
                    SliceCenter = Rect.new(Vector2.new(21, 21), Vector2.new(79, 79))
                }):AddToTheme({ImageColor3 = "Accent"})
        
                Items["Inline"] = Library:Create("Frame", {
                    Parent = Items["KeybindList"].Instance, 
                    Size = UDim2.new(0, 8, 0, 25), 
                    Position = UDim2.new(0, 0, 0, 6), 
                    ClipsDescendants = true,
                    BorderSizePixel = 0, 
                    BackgroundColor3 = Library.Theme["Inline"]
                }):AddToTheme({BackgroundColor3 = "Inline"})
        
                Library:Create("UIStroke", {
                    Parent = Items["Inline"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border, 
                    LineJoinMode = Enum.LineJoinMode.Miter, 
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = "Outline"})

                Library:Create("UIStroke", {
                    Parent = Items["Inline"].Instance, 
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border, 
                    LineJoinMode = Enum.LineJoinMode.Miter, 
                    Color = Library.Theme["Border"], 
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = "Border"})
        
                Items["Content"] = Library:Create("Frame", {
                    Parent = Items["Inline"].Instance, 
                    BackgroundTransparency = 1, 
                    Position = UDim2.new(0, 0, 0, 0), 
                    Size = UDim2.new(0, 0, 0, 25), 
                    BorderSizePixel = 0
                })
            end
        
            Library.KeyList = KeybindList
            Self.KeybindList = KeybindList
        
            function KeybindList:SetVisibility(Bool)
                Items["KeybindList"].Instance.Visible = Bool
            end
        
            function KeybindList:UpdateSize()
                local Width = 0
                local Y = 6
                local Count = 0
        
                for Index, Value in KeybindList.Keys do
                    if Value.Showing then
                        local RowHeight = 14
        
                        Value.Object.Instance.Visible = true
                        Width = math.max(Width, Value.Object.Instance.TextBounds.X)
        
                        Value.Object:Tween({Position = UDim2.new(0, 8, 0, Y), Size = UDim2.new(0, Value.Object.Instance.TextBounds.X, 0, RowHeight), TextTransparency = 0}, KeybindTweenInfo)
        
                        Y += RowHeight + 4
                        Count += 1
                    end
                end
        
                local TargetHeight = Count > 0 and math.max(25, Y + 5) or 25
        
                Items["Content"].Instance.Size = UDim2.new(0, Width, 0, TargetHeight)
        
                Items["Inline"]:Tween({Size = UDim2.new(0, Width + 14, 0, TargetHeight)}, KeybindTweenInfo)
                Items["KeybindList"]:Tween({Size = UDim2.new(0, Width + 34, 0, TargetHeight + 28)}, KeybindTweenInfo)

                local ActiveKeys = { }

                for Index, Value in KeybindList.Keys do
                    if Value.Showing then
                        table.insert(ActiveKeys, Value.Object.Instance.Text)
                    end
                end
        
                if #ActiveKeys == 0 then 
                    Items["KeybindList"].Instance.Visible = false
                else
                    Items["KeybindList"].Instance.Visible = true
                end
            end
        
            function KeybindList:Add(Name, Mode, Key)
                local NewKeyText = Library:Create("TextLabel", {
                    Parent = Items["Content"].Instance, 
                    FontFace = Library.Font, 
                    TextSize = Library.FontSize, 
                    TextColor3 = Library.Theme["Text"], 
                    Text = Name .. " - " .. Mode .. " [" .. Key .. "]", 
                    BackgroundTransparency = 1, 
                    BorderSizePixel = 0, 
                    Size = UDim2.new(0, 0, 0, 14), 
                    Position = UDim2.new(0, -8, 0, 6), 
                    TextTransparency = 1, 
                    Visible = false, 
                    TextYAlignment = Enum.TextYAlignment.Center, 
                    TextXAlignment = Enum.TextXAlignment.Left
                }):AddToTheme({TextColor3 = "Text"})
        
                local CanShow = true
        
                local NewKey = {
                    Object = NewKeyText,
                    Showing = false
                }
        
                table.insert(KeybindList.Keys, NewKey)
        
                function NewKey:SetVis(Bool)
                    CanShow = Bool

                    if not Bool then
                        NewKey:SetStatus(false)
                    end
                end
        
                function NewKey:Set(Name, Mode, Key)
                    NewKey.Object.Instance.Text = Name .. " - " .. Mode .. " [" .. Key .. "]"

                    KeybindList:UpdateSize()
                end
        
                function NewKey:SetStatus(Bool)
                    Bool = Bool and CanShow
        
                    if NewKey.Showing == Bool then
                        return
                    end
        
                    NewKey.Showing = Bool
        
                    if Bool then
                        NewKeyText.Instance.Visible = true
                        NewKeyText.Instance.Position = UDim2.new(0, 0, 0, NewKeyText.Instance.Position.Y.Offset)
                        NewKeyText.Instance.TextTransparency = 1
        
                        KeybindList:UpdateSize()
                    else
                        NewKeyText:Tween({Position = UDim2.new(0, 0, 0, NewKeyText.Instance.Position.Y.Offset), TextTransparency = 1}, KeybindTweenInfo)
        
                        KeybindList:UpdateSize()
        
                        task.delay(KeybindTweenInfo.Time, function()
                            if not NewKey.Showing then
                                NewKeyText.Instance.Visible = false
                            end
                        end)
                    end
                end
        
                return NewKey
            end
        
            KeybindList:UpdateSize()
        
            return setmetatable(KeybindList, Library)
        end

        local NotifTweenInfo = TweenInfo.new(Library.NotifAnimation.Time, (Enum.EasingStyle :: any)[Library.NotifAnimation.Style], (Enum.EasingDirection :: any)[Library.NotifAnimation.Direction])

        Library.Notification = function(Self, Name, Duration, Color)
            Duration = Duration or 5
            Color = Color or Library.Theme.Accent
        
            local Notification = {
                Duration = Duration,
                Removing = false,
                Items = {}
            }
        
            local Padding = 8
            local Spacing = 8
        
            local function UpdatePositions()
                local Y = GuiInset + Padding + 5
            
                for Index, Value in Library.Notifications do
                    local Height = Value.Items["Notification"].Instance.AbsoluteSize.Y
            
                    Value.Items["Notification"]:Tween({Position = UDim2.new(0, Padding, 0, Y)}, NotifTweenInfo)
            
                    Y += Height + Spacing
                end
            end
        
            local Items = {} do
                Items["Notification"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.NotifHolder.Instance,
                    Size = UDim2.new(0, 0, 0, 25),
                    AnchorPoint = Vector2.new(0, 0),
                    Position = UDim2.new(0, -260, 0, GuiInset + Padding + 5),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = Library.Theme["Inline"]
                }):AddToTheme({BackgroundColor3 = "Inline"})
        
                Library:Create("UIStroke", {
                    Name = "\0", 
                    Parent = 
                    Items["Notification"].Instance, 
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border, 
                    LineJoinMode = Enum.LineJoinMode.Miter, 
                    Color = Library.Theme["Border"], 
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = "Border"})

                Library:Create("UIStroke", {
                    Name = "\0", 
                    Parent = Items["Notification"].Instance, 
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border, 
                    LineJoinMode = Enum.LineJoinMode.Miter, 
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = "Outline"})
        
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Notification"].Instance,
                    PaddingRight = UDim.new(0, 8),
                    PaddingLeft = UDim.new(0, 8)
                })
        
                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Notification"].Instance,
                    TextColor3 = Library.Theme["Accent"],
                    Text = Name,
                    AnchorPoint = Vector2.new(0, 0.5),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 3, 0.5, -1),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY
                }):AddToTheme({TextColor3 = "Text"})
        
                Items["Liner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Notification"].Instance,
                    Position = UDim2.new(0, -8, 0, 0),
                    Size = UDim2.new(0, 1, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color
                })
        
                Items["DurationLiner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Notification"].Instance,
                    Position = UDim2.new(0, -8, 0, 0),
                    Size = UDim2.new(1, 16, 0, 1),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Color
                })
        
                Notification.Items = Items
            end
        
            local FadeNotification = function(Transparency) -- cant use fadedescendants because that one saves the transparency and it breaks and looks really gay 
                Items["Notification"]:Tween({BackgroundTransparency = Transparency}, NotifTweenInfo)
        
                for _, Value in Items["Notification"].Instance:GetDescendants() do
                    if Value:IsA("TextLabel") then
                        Library:Tween({TextTransparency = Transparency}, NotifTweenInfo, Value)
                    elseif Value:IsA("Frame") then
                        Library:Tween({BackgroundTransparency = Transparency}, NotifTweenInfo, Value)
                    elseif Value:IsA("UIStroke") then
                        Library:Tween({Transparency = Transparency}, NotifTweenInfo, Value)
                    end
                end
            end
        
            table.insert(Library.Notifications, 1, Notification)
        
            task.wait()
        
            local Width = Items["Notification"].Instance.AbsoluteSize.X
            local Height = Items["Notification"].Instance.AbsoluteSize.Y
        
            Items["Notification"].Instance.Size = UDim2.new(0, Width, 0, Height)
            Items["Notification"].Instance.AutomaticSize = Enum.AutomaticSize.None
            Items["Notification"].Instance.BackgroundTransparency = 1
        
            for Index, Value in Items["Notification"].Instance:GetDescendants() do
                if Value:IsA("TextLabel") then
                    Value.TextTransparency = 1
                elseif Value:IsA("Frame") then
                    Value.BackgroundTransparency = 1
                elseif Value:IsA("UIStroke") then
                    Value.Transparency = 1
                end
            end
        
            UpdatePositions()
            FadeNotification(0)
        
            Items["DurationLiner"]:Tween({Size = UDim2.new(0, 0, 0, 1)}, TweenInfo.new(Duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out))
        
            task.spawn(function()
                local Tick = tick()
        
                while tick() - Tick < Duration and not Notification.Removing do
                    task.wait(0.05)
                end
        
                if Notification.Removing then return end
        
                Notification.Removing = true
        
                if not Library then return end 

                for Index, Value in Library.Notifications do
                    if Value == Notification then
                        table.remove(Library.Notifications, Index)
                        break
                    end
                end
        
                Items["Notification"]:Tween({Position = UDim2.new(0, -(Width + Padding + 20), 0, Items["Notification"].Instance.Position.Y.Offset)}, NotifTweenInfo)

                FadeNotification(1)
        
                task.delay(NotifTweenInfo.Time, function()
                    Items["Notification"].Instance:Destroy()
                    UpdatePositions()
                end)
            end)
        
            return Notification
        end
        
        Library.Window = function(Self, Params)
            Params = Params or { }

            local Window = {
                Name = Params.Name or Params.name or "Window",

                IsOpen = true,
                Pages = { },
                Items = { }
            }

            local Items = { } do 
                Items["Outline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.Holder.Instance,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    Size = UDim2.new(0, 613, 0, 453),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Border"]
                }):AddToTheme({BackgroundColor3 = 'Border'})

                Items["Outline"].Instance:SetAttribute("CityMainWindow", true)
                Items["Outline"]:MakeDraggable()
                if not IsMobile then Items["Outline"]:MakeResizeable(Vector2.new(440, 300)) end
                
                Items["Outline2"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Outline"].Instance,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({BackgroundColor3 = 'Outline'})
                
                Items["Background"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Outline2"].Instance,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({BackgroundColor3 = 'Background'})
                
                --[[
                Items["Title"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["Background"].Instance,
                    TextColor3 = Library.Theme["Accent"],
                    Text = Window.Name,
                    Position = UDim2.new(0, 8, 0, 8),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY
                }):AddToTheme({TextColor3 = 'Accent'})
                --]]
                
                Items["Liner"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    Size = UDim2.new(1, 0, 0, 2),
                    Position = UDim2.new(0, 0, 0, 30),
                    ZIndex = 2,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({BackgroundColor3 = 'Accent'})
                
                Items["Glow"] = Library:Create("ImageLabel", {
                    Name = "\0",
                    Parent = Items["Liner"].Instance,
                    ImageColor3 = Library.Theme["Accent"],
                    ScaleType = Enum.ScaleType.Slice,
                    ImageTransparency = 0.800000011920929,
                    Size = UDim2.new(1, 8, 1, 8),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Image = "http://www.roblox.com/asset/?id=18245826428",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0.5, 0, 0.5, 0),
                    BorderSizePixel = 0,
                    SliceCenter = Rect.new(Vector2.new(21, 21), Vector2.new(79, 79))
                }):AddToTheme({ImageColor3 = 'Accent'})
                
                Items["Pages"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    AnchorPoint = Vector2.new(1, 0),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, 0, 0, 0),
                    Size = UDim2.new(0, 0, 0, 30),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                })
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Pages"].Instance,
                    PaddingBottom = UDim.new(0, 4),
                    PaddingRight = UDim.new(0, 8),
                    PaddingLeft = UDim.new(0, 8)
                })
                
                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Pages"].Instance,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDim.new(0, 8),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Items["Content"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 0, 0, 30),
                    ClipsDescendants = true,
                    Size = UDim2.new(1, 0, 1, -30),
                    BorderSizePixel = 0
                })

                Window.Items = Items
            end

            local Debounce = false

            function Window:SetOpen(Bool)
                if Debounce then 
                    return 
                end

                for Index, Value in Window.Pages do 
                    if Value.Debounce then 
                        return 
                    end
                end

                Debounce = true 

                Window.IsOpen = Bool
                Items["Outline"]:FadeDescendants(Bool, function()
                    Debounce = false
                end)

                for Index, Value in Library.OpenFrames do 
                    Value:SetOpen(false)
                end
            end

            function Window:Center()
                local AbsPos = Items["Outline"].Instance.AbsolutePosition
                Items["Outline"].Instance.AnchorPoint = Vector2.new(0, 0)
                task.wait()
                Items["Outline"].Instance.Position = UDim2.new(0, AbsPos.X, 0, AbsPos.Y + GuiInset)
            end

            

            Items["Title"] = Library:Create("TextLabel", {
                Name = "CityTitle", Parent = Items["Background"].Instance,
                BackgroundTransparency = 1, Position = UDim2.fromOffset(18, 10),
                Size = UDim2.new(1, -120, 0, 26), FontFace = Library.Font,
                Text = Window.Name, TextSize = 20, TextXAlignment = Enum.TextXAlignment.Left,
                TextColor3 = Library.Theme.Accent,
            }):AddToTheme({TextColor3 = "Accent"})
            Items["Liner"].Instance.Position = UDim2.fromOffset(0, 86)
            Items["Liner"].Instance.Size = UDim2.new(1, 0, 0, 1)
            Items["Glow"].Instance.Visible = false
            Items["Pages"].Instance.AnchorPoint = Vector2.zero
            Items["Pages"].Instance.Position = UDim2.fromOffset(10, 44)
            Items["Pages"].Instance.Size = UDim2.new(1, -20, 0, 36)
            Items["Pages"].Instance.AutomaticSize = Enum.AutomaticSize.None
            Items["Content"].Instance.Position = UDim2.fromOffset(0, 87)
            Items["Content"].Instance.Size = UDim2.new(1, 0, 1, -87)
            return setmetatable(Window, Library)
        end

        local PageInfo = TweenInfo.new(Library.TabAnimation.Time, (Enum.EasingStyle :: any)[Library.TabAnimation.Style], (Enum.EasingDirection :: any)[Library.TabAnimation.Direction])

        Library.Page = function(Self, Params)
            Params = Params or { }

            local Page = {
                Name = Params.Name or Params.name or "Page",

                Window = Self,
                ColumnsData = { },
                Items = { },
                Active = false,
                Debounce = false
            }

            local Items = { } do 
                Items["Inactive"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Page.Window.Items["Pages"].Instance,
                    TextColor3 = Library.Theme["Inactive Text"],
                    Text = Page.Name,
                    AutoButtonColor = false,
                    Size = UDim2.new(0, 0, 0, 30),
                    BackgroundTransparency = 0,
                    BackgroundColor3 = Library.Theme.Element,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                }):AddToTheme({TextColor3 = 'Inactive Text'})         
                
                Library:Create("UICorner", {Parent = Items["Inactive"].Instance, CornerRadius = UDim.new(0, 7)})
                Library:Create("UIPadding", {Parent = Items["Inactive"].Instance,
                    PaddingLeft = UDim.new(0, 14), PaddingRight = UDim.new(0, 14)})
                Items["Page"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Library.UnusedHolder.Instance,
                    BackgroundTransparency = 1,
                    Visible = false,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0
                })
                
                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Page"].Instance,
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalFlex = Enum.UIFlexAlignment.Fill,
                    Padding = UDim.new(0, 11),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    VerticalFlex = Enum.UIFlexAlignment.Fill
                })
                
                Items["LeftColumn"] = Library:Create("ScrollingFrame", {
                    Name = "\0",
                    Parent = Items["Page"].Instance,
                    ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
                    Active = true,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    ScrollBarThickness = 0,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 100, 0, 100),
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.new(0, 0, 0, 0)
                })
                
                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["LeftColumn"].Instance,
                    Padding = UDim.new(0, 15),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["LeftColumn"].Instance,
                    PaddingTop = UDim.new(0, 19),
                    PaddingBottom = UDim.new(0, 15),
                    PaddingRight = UDim.new(0, 2),
                    PaddingLeft = UDim.new(0, 10)
                })                

                Items["RightColumn"] = Library:Create("ScrollingFrame", {
                    Name = "\0",
                    Parent = Items["Page"].Instance,
                    ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
                    Active = true,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    ScrollBarThickness = 0,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(0, 100, 0, 100),
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.new(0, 0, 0, 0)
                })
                
                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["RightColumn"].Instance,
                    Padding = UDim.new(0, 15),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["RightColumn"].Instance,
                    PaddingTop = UDim.new(0, 19),
                    PaddingBottom = UDim.new(0, 15),
                    PaddingRight = UDim.new(0, 10),
                    PaddingLeft = UDim.new(0, 2)
                })

                Page.ColumnsData[1] = Items["LeftColumn"]
                Page.ColumnsData[2] = Items["RightColumn"]

                Page.Items = Items
            end

            Items["Inactive"]:OnHover(function()
                if Page.Active then return end 
                
                Items["Inactive"]:Tween({TextColor3 = Library.Theme.Text})
            end, function()
                if Page.Active then return end 
                
                Items["Inactive"]:Tween({TextColor3 = Library.Theme["Inactive Text"]})
            end)

            function Page:Turn()
                local Old = Page.Window.Current 

                if Old == Page then 
                    return 
                end

                if Page.Debounce then 
                    return
                end

                if Old and Old.Debounce then 
                    return 
                end

                Page.Debounce = true 
                
                if Old then 
                    Old.Items["Page"].Instance.Position = UDim2.new(0, 0, 0, 0)
                    Old.Items["Inactive"]:ChangeItemTheme({TextColor3 = "Inactive Text"})
                    Old.Items["Inactive"]:Tween({TextColor3 = Library.Theme["Inactive Text"]})

                    Old.Items["Page"]:Tween({Position = UDim2.new(-1, 0, 0, 0)}, PageInfo)

                    Old.Items["Page"]:FadeDescendants(false, function()
                        Old.Items["Page"].Instance.Parent = Library.UnusedHolder.Instance
                    end)

                    Old.Active = false
                end

                Items["Page"].Instance.Position = UDim2.new(1, 0, 0, 0)
                
                Items["Page"].Instance.Parent = Page.Window.Items["Content"].Instance
                Items["Page"].Instance.Visible = true
                Items["Page"]:FadeDescendants(true, function()
                    Page.Debounce = false
                end)

                Items["Inactive"]:ChangeItemTheme({TextColor3 = "Accent"})
                Items["Inactive"]:Tween({TextColor3 = Library.Theme["Accent"]})

                Items["Page"]:Tween({Position = UDim2.new(0, 0, 0, 0)}, PageInfo)

                Page.Window.Current = Page
                Page.Active = true
            end

            Items["Inactive"]:Connect("Activated", function()
                Page:Turn()
            end)

            if #Page.Window.Pages == 0 then 
                Page:Turn()
            end

            table.insert(Page.Window.Pages, Page)
            return setmetatable(Page, Library)
        end

        Library.Section = function(Self, Params)
            Params = Params or { } 

            local Section = {
                Name = Params.Name or Params.name or "Section",
                Side = Params.Side or Params.side or 1,

                Window = Self.Window,
                Page = Self,
                Items = { },
            }

            local Items = { } do 
                Items["Section"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Section.Page.ColumnsData[Section.Side].Instance,
                    Size = UDim2.new(1, 0, 0, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = Library.Theme["Inline"]
                }):AddToTheme({BackgroundColor3 = 'Inline'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Section"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = 'Outline'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["Section"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = 'Border'})
                
                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["Section"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Section.Name,
                    Position = UDim2.new(0, 9, 0, -2),
                    Size = UDim2.new(0, 0, 0, 1),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({BackgroundColor3 = 'Background'})
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Text"].Instance,
                    PaddingRight = UDim.new(0, 4),
                    PaddingLeft = UDim.new(0, 4)
                })
                
                Items["Content"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Section"].Instance,
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 8, 0, 10),
                    Size = UDim2.new(1, -16, 0, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y
                })
                
                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Content"].Instance,
                    Padding = UDim.new(0, 8),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Section"].Instance,
                    PaddingBottom = UDim.new(0, 8)
                })                

                Section.Items = Items
                Self.Sections = Self.Sections or {}
                table.insert(Self.Sections, Section)
            end 

            function Section:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            return setmetatable(Section, Library)
        end

        Library.Toggle = function(Self, Params)
            Params = Params or { }

            local Toggle = {
                Name = Params.Name or Params.name or "Toggle",
                Flag = Params.Flag or Params.flag or (Params.Name or Params.name),
                Default = Params.Default or Params.default or false,
                Callback = Params.Callback or Params.callback or function() end,

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,

                Value = false,
                Items = { }
            }

            local Parent 

            if Params.Parent then 
                Parent = Params.Parent
            else
                Parent = Toggle.Section.Items["Content"]
            end

            local Items = { } do 
                Items["Toggle"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Parent.Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, IsMobile and 32 or 26),
                    BorderSizePixel = 0
                })
                
                Items["Outline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Toggle"].Instance,
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 0, 0.5, 0),
                    Size = UDim2.new(0, 12, 0, 12),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Border"]
                }):AddToTheme({BackgroundColor3 = 'Border'})
                
                Items["Indicator"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Outline"].Instance,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element 2"]
                }):AddToTheme({BackgroundColor3 = 'Element 2'})
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Indicator"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })
                
                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["Toggle"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Toggle.Name,
                    Position = UDim2.new(0, 18, 0, -1),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY
                }):AddToTheme({TextColor3 = 'Text'})       
                
                Items["SubElements"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Toggle"].Instance,
                    AnchorPoint = Vector2.new(1, 0),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, 0, 0, 0),
                    Size = UDim2.new(0, 0, 1, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                })
                
                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["SubElements"].Instance,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDim.new(0, 8),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })                
            
                Toggle.Items = Items
            end

            Items["Toggle"]:OnHover(function()
                if Toggle.Value then return end 
                Items["Indicator"]:Tween({BackgroundColor3 = Library.Theme["Hovered Element"]})
            end, function()
                if Toggle.Value then return end 
                Items["Indicator"]:Tween({BackgroundColor3 = Library.Theme["Element 2"]})
            end)

            function Toggle:Set(Bool)
                Toggle.Value = Bool 

                if Bool then 
                    Items["Indicator"]:ChangeItemTheme({BackgroundColor3 = "Accent"})
                    Items["Indicator"]:Tween({BackgroundColor3 = Library.Theme.Accent})
                else
                    Items["Indicator"]:ChangeItemTheme({BackgroundColor3 = "Element 2"})
                    Items["Indicator"]:Tween({BackgroundColor3 = Library.Theme["Element 2"]})
                end

                Flags[Toggle.Flag] = Bool
                Library:SafeCall(Toggle.Callback, Bool)
            end

            function Toggle:SetVisibility(Bool)
                Items["Toggle"].Instance.Visible = Bool 
            end

            function Toggle:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            function Toggle:Colorpicker(Data)
                Data = Data or { }

                local Colorpicker = {
                    Flag = Data.Flag or Data.flag or (Data.Name or Data.name or Toggle.Name),
                    Default = Data.Default or Data.default or Color3.fromRGB(255, 255, 255),
                    Callback = Data.Callback or Data.callback or function() end,
                    Alpha = Data.Alpha or Data.alpha or 0,

                    Window = Toggle.Window,
                    Page = Toggle.Page,
                    Section = Toggle.Section,
                }

                local NewColorpicker, ColorpickerItems = Library:CreateColorpicker({
                    Parent = Items["SubElements"],
                    Page = Colorpicker.Page,
                    Section = Colorpicker.Section,
                    Flag = Colorpicker.Flag,
                    Default = Colorpicker.Default,
                    Callback = Colorpicker.Callback,
                    Alpha = Colorpicker.Alpha
                })

                return NewColorpicker
            end

            function Toggle:Keybind(Data)
                Data = Data or { }

                local Keybind: any = {
                    Name = Data.Name or Data.name or Toggle.Name,
                    Flag = Data.Flag or Data.flag or (Data.Name or Data.name or Toggle.Name),
                    Default = Data.Default or Data.default or nil,
                    Callback = Data.Callback or Data.callback or function() end,
                    Mode = Data.Mode or Data.mode or "Toggle",

                    Window = Toggle.Window,
                    Page = Toggle.Page,
                    Section = Toggle.Section,
                }

                local NewKeybind, KeybindItems = Library:CreateKeybind({
                    Parent = Items["SubElements"],
                    Name = Keybind.Name,
                    Page = Keybind.Page,
                    Section = Keybind.Section,
                    Flag = Keybind.Flag,
                    Default = Keybind.Default,
                    Mode = Keybind.Mode,
                    Callback = Keybind.Callback
                })

                return NewKeybind
            end

            Items["Toggle"]:Connect("Activated", function()
                Toggle:Set(not Toggle.Value)
            end)

            Toggle:Set(Toggle.Default)

            SetFlags[Toggle.Flag] = function(Value)
                Toggle:Set(Value)
            end

            return setmetatable(Toggle, Library)
        end

        Library.Button = function(Self, Params)
            Params = Params or { }

            local Button = {
                Name = Params.Name or Params.name or "Button",
                Callback = Params.Callback or Params.callback or function() end,

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,
                Items = { }
            }

            local Parent 

            if Params.Parent then 
                Parent = Params.Parent
            else
                Parent = Button.Section.Items["Content"]
            end

            local Items = { } do 
                Items["Button"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Parent.Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Size = UDim2.new(1, 0, 0, 20),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Border"]
                }):AddToTheme({BackgroundColor3 = 'Border'})
                
                Items["Inline"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Button"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({BackgroundColor3 = 'Outline'})
                
                Items["RealButton"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Inline"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({BackgroundColor3 = 'Element'})
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["RealButton"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })
                
                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["RealButton"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Button.Name,
                    AutomaticSize = Enum.AutomaticSize.XY,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.new(0.5, 0, 0.5, -1),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ZIndex = 2
                }):AddToTheme({TextColor3 = 'Text'})
                
                Items["Accent"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["RealButton"].Instance,
                    Size = UDim2.new(0, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({BackgroundColor3 = 'Accent'})                

                Button.Items = Items
            end

            Items["RealButton"]:OnHover(function()
                Items["RealButton"]:Tween({BackgroundColor3 = Library.Theme["Hovered Element"]})
            end, function()
                Items["RealButton"]:Tween({BackgroundColor3 = Library.Theme.Element})
            end)

            function Button:Press()
                pcall(function() -- i have to do this so it doesnt error on unload
                    Library:SafeCall(Button.Callback)

                    Items["Accent"]:Tween({BackgroundTransparency = 0, Size = UDim2.new(1, 0, 1, 0)})
                    task.wait(Library.Animation.Time - 0.1)
                    Items["Accent"]:Tween({BackgroundTransparency = 1, Size = UDim2.new(0, 0, 1, 0)})
                end)
            end

            function Button:SetVisibility(Bool)
                Items["Button"].Instance.Visible = Bool
            end

            function Button:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            Items["RealButton"]:Connect("Activated", function()
                Button:Press()
            end)

            return setmetatable(Button, Library)
        end

        Library.Slider = function(Self, Params)
            Params = Params or { }

            local Slider = {
                Name = Params.Name or Params.name or "Slider",
                Flag = Params.Flag or Params.flag or (Params.Name or Params.name),
                Default = Params.Default or Params.default or 0,
                Min = Params.Min or Params.min or 0,
                Max = Params.Max or Params.max or 100,
                Callback = Params.Callback or Params.callback or function() end,
                Decimals = Params.Decimals or Params.decimals or 1,
                Suffix = Params.Suffix or Params.suffix or "",

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,

                Value = 0,
                Sliding = false,
                Items = { }
            }

            local Parent 

            if Params.Parent then 
                Parent = Params.Parent
            else
                Parent = Slider.Section.Items["Content"]
            end

            local Items = { } do 
                Items["Slider"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Parent.Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 30),
                    BorderSizePixel = 0
                })
                
                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["Slider"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Slider.Name,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY
                }):AddToTheme({TextColor3 = 'Text'})
                
                Items["RealSliderOutline"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Slider"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 0),
                    Size = UDim2.new(1, 0, 0, 9),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Border"]
                }):AddToTheme({BackgroundColor3 = 'Border'})
                
                Items["RealSlider"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["RealSliderOutline"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element 2"]
                }):AddToTheme({BackgroundColor3 = 'Element 2'})
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["RealSlider"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })
                
                Items["AccentHolder"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["RealSlider"].Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 1, 0),
                    BorderSizePixel = 0
                })
                
                Items["Accent"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["AccentHolder"].Instance,
                    Size = UDim2.new(0.5, 0, 1, 0),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Accent"]
                }):AddToTheme({BackgroundColor3 = 'Accent'})
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Accent"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })
                
                Items["Value"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["Slider"].Instance,
                    TextColor3 = Library.Theme["Inactive Text"],
                    Text = "2.5",
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, 1, 0, 0),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY
                }):AddToTheme({TextColor3 = 'Inactive Text'})                

                Slider.Items = Items 
            end

            Items["RealSlider"]:OnHover(function()
                Items["RealSlider"]:Tween({BackgroundColor3 = Library.Theme["Hovered Element"]})
            end, function()
                Items["RealSlider"]:Tween({BackgroundColor3 = Library.Theme.Element})
            end)

            function Slider:Set(Value)
                Slider.Value = Library:Round(math.clamp(Value, Slider.Min, Slider.Max), Slider.Decimals)

                Items["Accent"]:Tween({Size = UDim2.new((Slider.Value - Slider.Min) / (Slider.Max - Slider.Min), 0, 1, 0)}, TweenInfo.new(Library.Animation.Time, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out))
                Items["Value"].Instance.Text = string.format("%s%s", Slider.Value, Slider.Suffix)

                Flags[Slider.Flag] = Slider.Value
                Library:SafeCall(Slider.Callback, Slider.Value)
            end

            function Slider:SetVisibility(Bool)
                Items["Slider"].Instance.Visible = Bool
            end

            function Slider:GetSize(Input)
                local SizeX = (Input.Position.X - Items["RealSlider"].Instance.AbsolutePosition.X) / Items["RealSlider"].Instance.AbsoluteSize.X
                local Value = ((Slider.Max - Slider.Min) * SizeX) + Slider.Min

                return Value
            end

            function Slider:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            local InputChanged 
            
            Items["RealSlider"]:Connect("InputBegan", function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                    Items["Value"]:Tween({TextColor3 = Library.Theme.Text})
                    Slider.Sliding = true

                    local Value = Slider:GetSize(Input)

                    Slider:Set(Value)

                    if InputChanged then
                        return
                    end

                    InputChanged = Input.Changed:Connect(function()
                        if Input.UserInputState == Enum.UserInputState.End then
                            Items["Value"]:Tween({TextColor3 = Library.Theme["Inactive Text"]})
                            Slider.Sliding = false

                            InputChanged:Disconnect()
                            InputChanged = nil
                        end
                    end)
                end
            end)

            Library:Connect(UserInputService.InputChanged, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch then
                    if Slider.Sliding then
                        local Value = Slider:GetSize(Input)

                        Slider:Set(Value)
                    end
                end
            end)

            Slider:Set(Slider.Default)

            SetFlags[Slider.Flag] = function(Value)
                Slider:Set(Value)
            end

            return setmetatable(Slider, Library)
        end

        Library.Dropdown = function(Self, Params)
            Params = Params or { }

            local Dropdown: any = {
                Name = Params.Name or Params.name or "Dropdown",
                OptionItems = Params.Items or Params.items or { },
                Flag = Params.Flag or Params.flag or (Params.Name or Params.name),
                Default = Params.Default or Params.default or "",
                Callback = Params.Callback or Params.callback or function() end,
                Multi = Params.Multi or Params.multi or false,

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,

                Value = { },
                Options = { },
                IsOpen = false,
                Items = { }
            }

            local Parent 

            if Params.Parent then 
                Parent = Params.Parent
            else
                Parent = Dropdown.Section.Items["Content"]
            end

            local Items = { } do 
                Items["Dropdown"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Parent.Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 40),
                    BorderSizePixel = 0
                })
                
                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["Dropdown"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Dropdown.Name,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY
                }):AddToTheme({TextColor3 = 'Text'})
                
                Items["RealDropdownOutline"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Dropdown"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 0),
                    Size = UDim2.new(1, 0, 0, 20),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Border"]
                }):AddToTheme({BackgroundColor3 = 'Border'})
                
                Items["Inline"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["RealDropdownOutline"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({BackgroundColor3 = 'Outline'})
                
                Items["RealDropdown"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Items["Inline"].Instance,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({BackgroundColor3 = 'Element'})
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["RealDropdown"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })
                
                Items["Icon"] = Library:Create("ImageLabel", {
                    Name = "\0",
                    Parent = Items["RealDropdown"].Instance,
                    ImageColor3 = Library.Theme["Accent"],
                    AnchorPoint = Vector2.new(1, 0.5),
                    Image = "rbxassetid://98057726606591",
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, -1, 0.5, -1),
                    Size = UDim2.new(0, 16, 0, 16),
                    BorderSizePixel = 0
                }):AddToTheme({ImageColor3 = 'Accent'})
                
                Items["Value"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["RealDropdown"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = "none",
                    Size = UDim2.new(1, -24, 0, 0),
                    Position = UDim2.new(0, 4, 0.5, -1),
                    AnchorPoint = Vector2.new(0, 0.5),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    AutomaticSize = Enum.AutomaticSize.Y
                }):AddToTheme({TextColor3 = 'Text'})          
                
                Items["OptionHolder"] = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    Parent = Library.Holder.Instance,
                    Visible = false,
                    TextColor3 = Color3.fromRGB(0, 0, 0),
                    Text = "",
                    AutoButtonColor = false,
                    Size = UDim2.new(0, 200, 0, 50),
                    Position = UDim2.new(0, 792, 0, 649),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = Library.Theme["Background"]
                }):AddToTheme({BackgroundColor3 = 'Background'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["OptionHolder"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Border"],
                    BorderOffset = UDim.new(0, 1)
                }):AddToTheme({Color = 'Border'})
                
                Library:Create("UIStroke", {
                    Name = "\0",
                    Parent = Items["OptionHolder"].Instance,
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                    LineJoinMode = Enum.LineJoinMode.Miter,
                    Color = Library.Theme["Outline"]
                }):AddToTheme({Color = 'Outline'})
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["OptionHolder"].Instance,
                    PaddingTop = UDim.new(0, 8),
                    PaddingBottom = UDim.new(0, 8),
                    PaddingRight = UDim.new(0, 8),
                    PaddingLeft = UDim.new(0, 8)
                })

                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["OptionHolder"].Instance,
                    Padding = UDim.new(0, 8),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })

                Dropdown.Items = Items 
            end

            Items["RealDropdown"]:OnHover(function()
                Items["RealDropdown"]:Tween({BackgroundColor3 = Library.Theme["Hovered Element"]})
            end, function()
                Items["RealDropdown"]:Tween({BackgroundColor3 = Library.Theme.Element})
            end)

            function Dropdown:Set(Value)
                if Dropdown.Multi then 
                    if type(Value) ~= "table" then 
                        return
                    end

                    Dropdown.Value = Value

                    for Index, Value in Value do
                        local OptionData = Dropdown.Options[Value]
                         
                        if not OptionData then
                            continue
                        end

                        OptionData.IsSelected = true 
                        OptionData:ToggleState("Active")
                    end

                    Flags[Dropdown.Flag] = Value
                    Items["Value"].Instance.Text = table.concat(Value, ", ")
                else
                    if not Dropdown.Options[Value] then
                        return
                    end

                    local OptionData = Dropdown.Options[Value]

                    Dropdown.Value = Value

                    for Index, Value in Dropdown.Options do
                        if Value ~= OptionData then
                            Value.IsSelected = false 
                            Value:ToggleState("Inactive")
                        else
                            Value.IsSelected = true 
                            Value:ToggleState("Active")
                        end
                    end

                    Flags[Dropdown.Flag] = Value
                    Items["Value"].Instance.Text = Value
                end

                Library:SafeCall(Dropdown.Callback, Dropdown.Value)
            end

            function Dropdown:Add(Value)
                local OptionButton = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["OptionHolder"].Instance,
                    TextColor3 = Library.Theme["Inactive Text"],
                    Text = Value,
                    AutoButtonColor = false,
                    Size = UDim2.new(1, 0, 0, 0),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y
                }):AddToTheme({TextColor3 = 'Inactive Text'})

                local OptionData = {
                    Button = OptionButton,
                    Name = Value,
                    IsSelected = false
                }

                OptionButton:OnHover(function()
                    if OptionData.IsSelected then return end 

                    OptionButton:Tween({TextColor3 = Library.Theme.Text})
                end, function()
                    if OptionData.IsSelected then return end 

                    OptionButton:Tween({TextColor3 = Library.Theme["Inactive Text"]})
                end)
                
                function OptionData:ToggleState(Value)
                    if Value == "Active" then
                        OptionButton:ChangeItemTheme({TextColor3 = "Accent"})
                        OptionButton:Tween({TextColor3 = Library.Theme.Accent})
                    else
                        OptionButton:ChangeItemTheme({TextColor3 = "Inactive Text"})
                        OptionButton:Tween({TextColor3 = Library.Theme["Inactive Text"]})
                    end
                end

                function OptionData:Set()
                    Library:Thread(function()
                        Items["Value"]:Tween({TextTransparency = 1})
                        task.wait(0.1)
                        Items["Value"]:Tween({TextTransparency = 0})
                    end)

                    OptionData.IsSelected = not OptionData.IsSelected

                    if Dropdown.Multi then 
                        local Index = table.find(Dropdown.Value, OptionData.Name)

                        if Index then 
                            table.remove(Dropdown.Value, Index)
                        else
                            table.insert(Dropdown.Value, OptionData.Name)
                        end

                        OptionData:ToggleState(Index and "Inactive" or "Active")

                        Flags[Dropdown.Flag] = Dropdown.Value

                        local TextFormat = #Dropdown.Value > 0 and table.concat(Dropdown.Value, ", ") or "none"
                        Items["Value"].Instance.Text = TextFormat
                    else
                        if OptionData.IsSelected then 
                            Dropdown.Value = OptionData.Name
                            Flags[Dropdown.Flag] = OptionData.Name

                            OptionData.IsSelected = true
                            OptionData:ToggleState("Active")

                            for Index, Value in Dropdown.Options do 
                                if Value ~= OptionData then
                                    Value.IsSelected = false 
                                    Value:ToggleState("Inactive")
                                end
                            end

                            Items["Value"].Instance.Text = OptionData.Name
                        else
                            Dropdown.Value = nil
                            Flags[Dropdown.Flag] = nil

                            OptionData.IsSelected = false
                            OptionData:ToggleState("Inactive")

                            Items["Value"].Instance.Text = "none"
                        end
                    end

                    Library:SafeCall(Dropdown.Callback, Dropdown.Value)
                end

                OptionData.Button:Connect("MouseButton1Down", function()
                    OptionData:Set()
                end)

                Dropdown.Options[OptionData.Name] = OptionData
                return OptionData
            end

            function Dropdown:Remove(Option)
                if Dropdown.Options[Option] then
                    Dropdown.Options[Option].Button.Instance:Destroy()
                    Dropdown.Options[Option] = nil
                end
            end

            function Dropdown:Refresh(List)
                for Index, Value in Dropdown.Options do 
                    Dropdown:Remove(Value.Name)
                end

                for Index, Value in List do 
                    Dropdown:Add(Value)
                end
            end

            function Dropdown:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            function Dropdown:SetVisibility(Bool)
                Items["Dropdown"].Instance.Visible = Bool 
                if not Bool then
                    Dropdown.IsOpen = false
                    Items["OptionHolder"].Instance.Visible = false
                    Library.OpenFrames[Dropdown] = nil
                end
            end

            local Debounce = false 
            local OptionHolder = Items["OptionHolder"].Instance
            local RealDropdown = Items["RealDropdown"].Instance

            local IsSettings = Dropdown.Section and Dropdown.Section.IsSettings

            function Dropdown:SetOpen(Bool)
                if Debounce then 
                    return 
                end

                Dropdown.IsOpen = Bool

                Debounce = true 
                
                if Dropdown.IsOpen then 
                    Items["OptionHolder"].Instance.Visible = true

                    local Scale = Library:GetScreenScale()
                    OptionHolder.Position = Library:PopupPosition(RealDropdown, OptionHolder, 0)
                    OptionHolder.Size = UDim2.new(0, RealDropdown.AbsoluteSize.X / Scale, 0, 0)
                    
                    Items["OptionHolder"]:Tween({
                        Position = Library:PopupPosition(RealDropdown, OptionHolder, 10)
                    })
                    
                    Items["OptionHolder"]:FadeDescendants(true, function()
                        Debounce = false 
                    end)

                    for Index, Value in Library.OpenFrames do 
                        if Value ~= IsSettings and not Params.Parent then
                            Value:SetOpen(false)
                        end
                    end

                    Library.OpenFrames[Dropdown] = Dropdown 
                else
                    Items["OptionHolder"]:Tween({
                        Position = Library:PopupPosition(RealDropdown, OptionHolder, -10)
                    })

                    Items["OptionHolder"]:FadeDescendants(false, function()
                        Debounce = false
                    end)

                    if Library.OpenFrames[Dropdown] then 
                        Library.OpenFrames[Dropdown] = nil
                    end
                end

                local Descendants = OptionHolder:GetDescendants()
                table.insert(Descendants, OptionHolder)

                for Index, Value in Descendants do 
                    if Value.ClassName:find("UI") then
                        continue
                    end

                    if not Params.Parent then
                        Value.ZIndex = Dropdown.IsOpen and Library.ZIndexOrder.OptionHolder or 1
                    else
                        Value.ZIndex = Dropdown.IsOpen and Library.ZIndexOrder.OptionHolder + 3 or 1
                    end
                end
            end

            Items["OptionHolder"]:VisibleCheck()

            Library:Connect(UserInputService.InputBegan, function(Input)
                if Input.UserInputType == Enum.UserInputType.MouseButton1 then
                    if Dropdown.IsOpen and not Items["OptionHolder"]:IsMouseOverFrame() then
                        Dropdown:SetOpen(false)
                    end
                end
            end)

            Items["RealDropdown"]:Connect("MouseButton1Down", function()
                Dropdown:SetOpen(not Dropdown.IsOpen)
            end)

            for Index, Value in Dropdown.OptionItems do 
                Dropdown:Add(Value)
            end

            Dropdown:Set(Dropdown.Default)

            SetFlags[Dropdown.Flag] = function(Value)
                Dropdown:Set(Value)
            end

            return setmetatable(Dropdown, Library)
        end

        Library.List = function(Self, Params)
            Params = Params or { }

            local List: any = {
                OptionItems = Params.Items or Params.items or { },
                Flag = Params.Flag or Params.flag or (Params.Name or Params.name),
                Default = Params.Default or Params.default or "",
                Callback = Params.Callback or Params.callback or function() end,
                Multi = Params.Multi or Params.multi or false,

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,

                Value = { },
                Options = { },
                Items = { }
            }

            local Parent 

            if Params.Parent then 
                Parent = Params.Parent
            else
                Parent = List.Section.Items["Content"]
            end

            local Items = { } do 
                Items["List"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Parent.Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 200),
                    BorderSizePixel = 0
                })
                
                Items["SearchOutline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["List"].Instance,
                    Size = UDim2.new(1, 0, 0, 20),
                    Active = true,
                    Selectable = true,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Border"]
                }):AddToTheme({BackgroundColor3 = 'Border'})
                
                Items["SearchInline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["SearchOutline"].Instance,
                    Active = true,
                    Position = UDim2.new(0, 1, 0, 1),
                    Selectable = true,
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({BackgroundColor3 = 'Outline'})
                
                Items["SearchBackground"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["SearchInline"].Instance,
                    ClipsDescendants = true,
                    Size = UDim2.new(1, -2, 1, -2),
                    Position = UDim2.new(0, 1, 0, 1),
                    Selectable = true,
                    Active = true,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({BackgroundColor3 = 'Element'})
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["SearchBackground"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })
                
                Items["Input"] = Library:Create("TextBox", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["SearchBackground"].Instance,
                    AnchorPoint = Vector2.new(0, 0.5),
                    PlaceholderColor3 = Library.Theme["Inactive Text"],
                    PlaceholderText = "Search..",
                    Size = UDim2.new(1, -8, 0, 0),
                    TextColor3 = Library.Theme["Text"],
                    Text = "",
                    Position = UDim2.new(0, 4, 0.5, -1),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ClearTextOnFocus = false,
                    AutomaticSize = Enum.AutomaticSize.Y
                }):AddToTheme({TextColor3 = 'Text', PlaceholderColor3 = 'Inactive Text'})
                
                Items["ListOutline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["List"].Instance,
                    Position = UDim2.new(0, 0, 0, 25),
                    Size = UDim2.new(1, 0, 1, -25),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Border"]
                }):AddToTheme({BackgroundColor3 = 'Border'})
                
                Items["ListInline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["ListOutline"].Instance,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({BackgroundColor3 = 'Outline'})
                
                Items["ListBackground"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["ListInline"].Instance,
                    Position = UDim2.new(0, 1, 0, 1),
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({BackgroundColor3 = 'Element'})
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["ListBackground"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })
                
                Items["Holder"] = Library:Create("ScrollingFrame", {
                    Name = "\0",
                    Parent = Items["ListBackground"].Instance,
                    Active = true,
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.new(0, 0, 0, 0),
                    ScrollBarImageColor3 = Library.Theme["Accent"],
                    MidImage = "rbxassetid://81680855285439",
                    ScrollBarThickness = 2,
                    Size = UDim2.new(1, -16, 1, -16),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(0, 8, 0, 8),
                    BottomImage = "rbxassetid://81680855285439",
                    TopImage = "rbxassetid://81680855285439"
                }):AddToTheme({ScrollBarImageColor3 = 'Accent'})
                
                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["Holder"].Instance,
                    Padding = UDim.new(0, 8),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })
                
                Library:Create("UIPadding", {
                    Name = "\0",
                    Parent = Items["Holder"].Instance,
                    PaddingBottom = UDim.new(0, 8)
                })                

                List.Items = Items 
            end

            function List:Set(Value)
                if List.Multi then 
                    if type(Value) ~= "table" then 
                        return
                    end

                    List.Value = Value

                    for Index, Value in Value do
                        local OptionData = List.Options[Value]
                         
                        if not OptionData then
                            continue
                        end

                        OptionData.IsSelected = true 
                        OptionData:ToggleState("Active")
                    end

                    Flags[List.Flag] = Value
                else
                    if not List.Options[Value] then
                        return
                    end

                    local OptionData = List.Options[Value]

                    List.Value = Value

                    for Index, Value in List.Options do
                        if Value ~= OptionData then
                            Value.IsSelected = false 
                            Value:ToggleState("Inactive")
                        else
                            Value.IsSelected = true 
                            Value:ToggleState("Active")
                        end
                    end

                    Flags[List.Flag] = Value
                end

                Library:SafeCall(List.Callback, List.Value)
            end

            function List:Add(Value)
                local OptionButton = Library:Create("TextButton", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    Parent = Items["Holder"].Instance,
                    TextColor3 = Library.Theme["Inactive Text"],
                    Text = Value,
                    AutoButtonColor = false,
                    Size = UDim2.new(1, 0, 0, 0),
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y
                }):AddToTheme({TextColor3 = 'Inactive Text'})

                local OptionData = {
                    Button = OptionButton,
                    Name = Value,
                    IsSelected = false
                }

                OptionButton:OnHover(function()
                    if OptionData.IsSelected then return end 

                    OptionButton:Tween({TextColor3 = Library.Theme.Text})
                end, function()
                    if OptionData.IsSelected then return end 

                    OptionButton:Tween({TextColor3 = Library.Theme["Inactive Text"]})
                end)
                
                function OptionData:ToggleState(Value)
                    if Value == "Active" then
                        OptionButton:ChangeItemTheme({TextColor3 = "Accent"})
                        OptionButton:Tween({TextColor3 = Library.Theme.Accent})
                    else
                        OptionButton:ChangeItemTheme({TextColor3 = "Inactive Text"})
                        OptionButton:Tween({TextColor3 = Library.Theme["Inactive Text"]})
                    end
                end

                function OptionData:Set()
                    OptionData.IsSelected = not OptionData.IsSelected

                    if List.Multi then 
                        local Index = table.find(List.Value, OptionData.Name)

                        if Index then 
                            table.remove(List.Value, Index)
                        else
                            table.insert(List.Value, OptionData.Name)
                        end

                        OptionData:ToggleState(Index and "Inactive" or "Active")

                        Flags[List.Flag] = List.Value
                    else
                        if OptionData.IsSelected then 
                            List.Value = OptionData.Name
                            Flags[List.Flag] = OptionData.Name

                            OptionData.IsSelected = true
                            OptionData:ToggleState("Active")

                            for Index, Value in List.Options do 
                                if Value ~= OptionData then
                                    Value.IsSelected = false 
                                    Value:ToggleState("Inactive")
                                end
                            end
                        else
                            List.Value = nil
                            Flags[List.Flag] = nil

                            OptionData.IsSelected = false
                            OptionData:ToggleState("Inactive")
                        end
                    end

                    Library:SafeCall(List.Callback, List.Value)
                end

                OptionData.Button:Connect("MouseButton1Down", function()
                    OptionData:Set()
                end)

                List.Options[OptionData.Name] = OptionData
                return OptionData
            end

            function List:Remove(Option)
                if List.Options[Option] then
                    List.Options[Option].Button.Instance:Destroy()
                    List.Options[Option] = nil
                end
            end

            function List:Refresh(NewList)
                for Index, Value in List.Options do 
                    List:Remove(Value.Name)
                end

                for Index, Value in NewList do 
                    List:Add(Value)
                end
            end

            function List:SetVisibility(Bool)
                Items["List"].Instance.Visible = Bool 
            end

            for Index, Value in List.OptionItems do 
                List:Add(Value)
            end

            Items["Input"]:Connect("Changed", function(Property)
                if Property == "Text" then
                    for Index, Value in List.Options do
                        if string.find(string.lower(Value.Name), string.lower(Items["Input"].Instance.Text)) then
                            Value.Button.Instance.Visible = true
                        else
                            Value.Button.Instance.Visible = false
                        end
                    end
                end
            end)

            List:Set(List.Default)

            SetFlags[List.Flag] = function(Value)
                List:Set(Value)
            end

            return setmetatable(List, Library)
        end

        Library.Label = function(Self, Params)
            Params = Params or { }

            local Label = {
                Name = Params.Name or Params.name or "Label",

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,

                Items = { }
            }

            local Parent 

            if Params.Parent then 
                Parent = Params.Parent
            else
                Parent = Label.Section.Items["Content"]
            end

            local Items = { } do 
                Items["Label"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Parent.Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 16),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BorderSizePixel = 0
                })
                
                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["Label"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Label.Name,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.Y,
                    TextWrapped = true,
                    Size = UDim2.new(1, -4, 0, 16)
                }):AddToTheme({TextColor3 = 'Text'})
                
                Items["SubElements"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Label"].Instance,
                    AnchorPoint = Vector2.new(1, 0),
                    BackgroundTransparency = 1,
                    Position = UDim2.new(1, 0, 0, 0),
                    Size = UDim2.new(0, 0, 1, 0),
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.X
                })
                
                Library:Create("UIListLayout", {
                    Name = "\0",
                    Parent = Items["SubElements"].Instance,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    FillDirection = Enum.FillDirection.Horizontal,
                    Padding = UDim.new(0, 8),
                    SortOrder = Enum.SortOrder.LayoutOrder
                })                

                Label.Items = Items 
            end

            function Label:SetVisibility(Bool)
                Items["Label"].Instance.Visible = Bool 
            end

            function Label:SetText(Text)
                if setthreadidentity then setthreadidentity(8) end
                Items["Text"].Instance.Text = tostring(Text)
            end

            function Label:Colorpicker(Data)
                Data = Data or { }

                local Colorpicker = {
                    Flag = Data.Flag or Data.flag or (Data.Name or Data.name or Label.Name),
                    Default = Data.Default or Data.default or Color3.fromRGB(255, 255, 255),
                    Callback = Data.Callback or Data.callback or function() end,
                    Alpha = Data.Alpha or Data.alpha or 0,

                    Window = Label.Window,
                    Page = Label.Page,
                    Section = Label.Section,
                }

                local NewColorpicker, ColorpickerItems = Library:CreateColorpicker({
                    Parent = Items["SubElements"],
                    Page = Colorpicker.Page,
                    Section = Colorpicker.Section,
                    Flag = Colorpicker.Flag,
                    Default = Colorpicker.Default,
                    Callback = Colorpicker.Callback,
                    Alpha = Colorpicker.Alpha
                })

                return NewColorpicker
            end

            function Label:Keybind(Data)
                Data = Data or { }

                local Keybind: any = {
                    Name = Data.Name or Data.name or Label.Name,
                    Flag = Data.Flag or Data.flag or (Data.Name or Data.name or Label.Name),
                    Default = Data.Default or Data.default or nil,
                    Callback = Data.Callback or Data.callback or function() end,
                    Mode = Data.Mode or Data.mode or "Toggle",

                    Window = Label.Window,
                    Page = Label.Page,
                    Section = Label.Section,
                }

                local NewKeybind, KeybindItems = Library:CreateKeybind({
                    Parent = Items["SubElements"],
                    Name = Keybind.Name,
                    Page = Keybind.Page,
                    Section = Keybind.Section,
                    Flag = Keybind.Flag,
                    Default = Keybind.Default,
                    Mode = Keybind.Mode,
                    Callback = Keybind.Callback
                })

                return NewKeybind
            end

            Label:SetText(Label.Name)

            return setmetatable(Label, Library)
        end

        Library.Textbox = function(Self, Params)
            Params = Params or { }

            local Textbox = {
                Name = Params.Name or Params.name or "Textbox",
                Flag = Params.Flag or Params.flag or (Params.Name or Params.name),
                Default = Params.Default or Params.default or "",
                Callback = Params.Callback or Params.callback or function() end,
                Finished = Params.Finished or Params.finished or false,
                Placeholder = Params.Placeholder or Params.placeholder or "",
                Numeric = Params.Numeric or Params.numeric or false,

                Window = Self.Window,
                Page = Self.Page,
                Section = Self,
                Value = "",

                Items = { },
            }

            local Parent 

            if Params.Parent then 
                Parent = Params.Parent
            else
                Parent = Textbox.Section.Items["Content"]
            end

            local Items = { } do 
                Items["Textbox"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Parent.Instance,
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 40),
                    BorderSizePixel = 0
                })
                
                Items["Text"] = Library:Create("TextLabel", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["Textbox"].Instance,
                    TextColor3 = Library.Theme["Text"],
                    Text = Textbox.Name,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutomaticSize = Enum.AutomaticSize.XY
                }):AddToTheme({TextColor3 = 'Text'})
                
                Items["Outline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Textbox"].Instance,
                    Active = true,
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 0),
                    Size = UDim2.new(1, 0, 0, 20),
                    Selectable = true,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Border"]
                }):AddToTheme({BackgroundColor3 = 'Border'})
                
                Items["Inline"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Outline"].Instance,
                    Active = true,
                    Position = UDim2.new(0, 1, 0, 1),
                    Selectable = true,
                    Size = UDim2.new(1, -2, 1, -2),
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Outline"]
                }):AddToTheme({BackgroundColor3 = 'Outline'})
                
                Items["Background"] = Library:Create("Frame", {
                    Name = "\0",
                    Parent = Items["Inline"].Instance,
                    ClipsDescendants = true,
                    Size = UDim2.new(1, -2, 1, -2),
                    Position = UDim2.new(0, 1, 0, 1),
                    Selectable = true,
                    Active = true,
                    BorderSizePixel = 0,
                    BackgroundColor3 = Library.Theme["Element"]
                }):AddToTheme({BackgroundColor3 = 'Element'})
                
                Library:Create("UIGradient", {
                    Name = "\0",
                    Parent = Items["Background"].Instance,
                    Rotation = 90,
                    Color = ColorSequence.new{
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(163, 163, 163))
                }
                })
                
                Items["Input"] = Library:Create("TextBox", {
                    Name = "\0",
                    FontFace = Library.Font,
                    TextSize = Library.FontSize,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Items["Background"].Instance,
                    AnchorPoint = Vector2.new(0, 0.5),
                    PlaceholderColor3 = Library.Theme["Inactive Text"],
                    PlaceholderText = Textbox.Placeholder,
                    Size = UDim2.new(1, -8, 0, 0),
                    TextColor3 = Library.Theme["Text"],
                    Text = "",
                    Position = UDim2.new(0, 4, 0.5, -1),
                    BorderSizePixel = 0,
                    BackgroundTransparency = 1,
                    CursorPosition = -1,
                    ClearTextOnFocus = false,
                    AutomaticSize = Enum.AutomaticSize.Y
                }):AddToTheme({TextColor3 = 'Text', PlaceholderColor3 = 'Inactive Text'})                

                Textbox.Items = Items
            end

            Items["Background"]:OnHover(function()
                Items["Background"]:Tween({BackgroundColor3 = Library.Theme["Hovered Element"]})
            end, function()
                Items["Background"]:Tween({BackgroundColor3 = Library.Theme.Element})
            end)

            function Textbox:SetVisibility(Bool)
                Items["Textbox"].Instance.Visible = Bool
            end

            function Textbox:SetText(Text)
                Items["Text"].Instance.Text = tostring(Text)
            end

            function Textbox:Set(Value)
                if Textbox.Numeric and string.len(tostring(Value)) > 0 and not tonumber(Value) then
                    Value = Textbox.Value
                end

                Textbox.Value = Value
                Items["Input"].Instance.Text = Value
                Flags[Textbox.Flag] = Value

                Library:SafeCall(Textbox.Callback, Value)
            end

            if Textbox.Finished then 
                Items["Input"]:Connect("FocusLost", function(Bool)
                    if Bool then
                        Textbox:Set(Items["Input"].Instance.Text)
                    end
                end)
            else
                Items["Input"]:Connect("Changed", function(Property)
                    if Property == "Text" then
                        Textbox:Set(Items["Input"].Instance.Text)
                    end
                end)
            end

            Textbox:Set(Textbox.Default)

            SetFlags[Textbox.Flag] = function(Value)
                Textbox:Set(Value)
            end
            
            return setmetatable(Textbox, Library)
        end

        Library.Init = function(Self)
            local SettingsPage = Self:Page({Name = "settings"}) do 
                local ThemingSection = SettingsPage:Section({Name = "Theming", Side = 2}) do
                    for Index, Value in Library.Theme do 
                        ThemingSection:Label({Name = Index}):Colorpicker({
                            Name = Index,
                            Flag = Index.."Theming",
                            Default = Value,
                            Callback = function(Value)
                                Library.Theme[Index] = Value
                                Library:ChangeTheme(Index, Value)
                            end
                        })
                    end

                    local ThemeSelected 
                    local ThemeName
                    local ThemesFolder = Library.Directory .. Library.Folders.Themes .. "/"

                    local ThemesDropdown = ThemingSection:Dropdown({
                        Name = "Themes",
                        Flag = "Themes",
                        Default = "",
                        Items = { },
                        Callback = function(Value)
                            ThemeSelected = Value
                        end
                    })

                    ThemingSection:Textbox({
                        Name = "Theme name",
                        Flag = "ThemeName",
                        Default = "",
                        Callback = function(Value)
                            ThemeName = Value
                        end
                    })

                    ThemingSection:Button({
                        Name = "Save",
                        Callback = function()
                            if ThemeName then 
                                if ThemeName == "" then 
                                    return
                                end

                                if isfile(ThemesFolder .. ThemeName .. ".json") then 
                                    Library:Notification("Saved theme "..ThemeName, 3, Library.Theme.Accent)
                                    writefile(ThemesFolder .. ThemeName .. ".json", Library:GetConfig())
                                    return
                                end

                                writefile(ThemesFolder .. ThemeName .. ".json", Library:GetConfig())
                                Library:GetThemesList(ThemesDropdown)
                                Library:Notification("Created theme "..ThemeName, 3, Library.Theme.Accent)
                            end
                        end
                    })

                    ThemingSection:Button({
                        Name = "Load",
                        Callback = function()
                            if ThemeSelected then 
                                if not isfile(ThemesFolder .. ThemeSelected .. ".json") then
                                    Library:Notification("Theme does not exist", 3, Color3.fromRGB(255, 0, 0))
                                    return
                                end

                                local Success, Error = Library:LoadConfig(readfile(ThemesFolder .. ThemeSelected .. ".json"))

                                if Success then 
                                    Library:Notification("Loaded theme "..ThemeSelected .. " succesfully", 3, Library.Theme.Accent)
                                else
                                    Library:Notification("Failed to load theme "..ThemeSelected .. " report this to the devs: "..Error, 3, Color3.fromRGB(255, 0, 0))
                                end
                            end
                        end
                    })

                    ThemingSection:Button({
                        Name = "Delete",
                        Callback = function()
                            if ThemeSelected then 
                                if not isfile(ThemesFolder .. ThemeSelected .. ".json") then
                                    Library:Notification("Theme does not exist", 3, Color3.fromRGB(255, 0, 0))
                                    return
                                end

                                delfile(ThemesFolder .. ThemeSelected .. ".json")
                                Library:GetThemesList(ThemesDropdown)
                                Library:Notification("Deleted theme "..ThemeSelected, 3, Library.Theme.Accent)
                            end
                        end
                    })

                    Library:GetThemesList(ThemesDropdown)
                end
                
                local MenuSection = SettingsPage:Section({Name = "Menu", Side = 2}) do
                    MenuSection:Button({Name = "Exit", Callback = function()
                        Library:Exit()
                    end})

                    MenuSection:Label({ Name = "Menu Keybind" }):Keybind({
                        Name = "Menu Keybind",
                        Flag = "MenuKeybind",
                        Default = Library.MenuKeybind,
                        Mode = "Toggle",
                        Callback = function(Value)
                            Library.MenuKeybind = Library.Flags["MenuKeybind"].Key
                        end
                    })

                    if Self.Watermark then
                        MenuSection:Toggle({
                            Name = "Watermark",
                            Flag = "Watermark",
                            Default = true,
                            Callback = function(Value)
                                Self.Watermark:SetVisibility(Value)
                            end
                        })
                    end

                    if Self.KeybindList then 
                        MenuSection:Toggle({
                            Name = "Keybind list",
                            Flag = "Keybind list",
                            Default = true,
                            Callback = function(Value)
                                Self.KeybindList:SetVisibility(Value)
                            end
                        })
                    end
                end

                local ConfigName 
                local ConfigSelected 
                local ConfigsFolder = Library.Directory .. Library.Folders.Configs .. "/"

                local ConfigsSection = SettingsPage:Section({Name = "Profiles", Side = 1}) do
                    local ConfigsList = ConfigsSection:List({
                        Flag = "Configs",
                        Items = { },
                        Multi = false,
                        Callback = function(Value)
                            ConfigSelected = Value
                        end
                    })

                    ConfigsSection:Textbox({
                        Name = "Config name",
                        Flag = "ConfigName",
                        Placeholder = "Config name",
                        Callback = function(Value)
                            ConfigName = Value 
                        end
                    })

                    ConfigsSection:Button({
                        Name = "Create",
                        Callback = function()
                            if ConfigName then 
                                if ConfigName == "" then 
                                    return
                                end

                                if isfile(ConfigsFolder .. ConfigName .. ".json") then 
                                    Library:Notification("Config with the name "..ConfigName.." already exists", 3, Color3.fromRGB(255, 0, 0))
                                    return
                                end

                                writefile(ConfigsFolder .. ConfigName .. ".json", Library:GetConfig())
                                Library:GetConfigsList(ConfigsList)
                                Library:Notification("Created config "..ConfigName, 3, Library.Theme.Accent)
                            end
                        end
                    })

                    ConfigsSection:Button({
                        Name = "Load",
                        Callback = function()
                            if ConfigSelected then 
                                if not isfile(ConfigsFolder .. ConfigSelected .. ".json") then
                                    Library:Notification("Config does not exist", 3, Color3.fromRGB(255, 0, 0))
                                    return
                                end

                                local Success, Error = Library:LoadConfig(readfile(ConfigsFolder .. ConfigSelected .. ".json"))

                                if Success then 
                                    Library:Notification("Loaded config "..ConfigSelected .. " succesfully", 3, Library.Theme.Accent)
                                else
                                    Library:Notification("Failed to load config "..ConfigSelected .. " report this to the devs: "..Error, 3, Color3.fromRGB(255, 0, 0))
                                end
                            end
                        end
                    })

                    ConfigsSection:Button({
                        Name = "Delete",
                        Callback = function()
                            if ConfigSelected then 
                                if not isfile(ConfigsFolder .. ConfigSelected .. ".json") then
                                    Library:Notification("Config does not exist", 3, Color3.fromRGB(255, 0, 0))
                                    return
                                end

                                delfile(ConfigsFolder .. ConfigSelected .. ".json")
                                Library:GetConfigsList(ConfigsList)
                                Library:Notification("Deleted config "..ConfigSelected, 3, Library.Theme.Accent)
                            end
                        end
                    })

                    ConfigsSection:Button({
                        Name = "Overwrite",
                        Callback = function()
                            if ConfigSelected then 
                                if not isfile(ConfigsFolder .. ConfigSelected .. ".json") then
                                    Library:Notification("Config does not exist", 3, Color3.fromRGB(255, 0, 0))
                                    return
                                end

                                writefile(ConfigsFolder .. ConfigSelected .. ".json", Library:GetConfig())
                                Library:Notification("Overwrote config "..ConfigSelected, 3, Library.Theme.Accent)
                            end
                        end
                    })

                    Library:GetConfigsList(ConfigsList)
                end

                local AutoloadSection = SettingsPage:Section({Name = "Autoload", Side = 1}) do
                    AutoloadSection:Button({
                        Name = "Set selected as autoload",
                        Callback = function()
                            if ConfigSelected then 
                                if not isfile(ConfigsFolder .. ConfigSelected .. ".json") then
                                    Library:Notification("Config does not exist", 3, Color3.fromRGB(255, 0, 0))
                                    return
                                end

                                writefile(Library.Directory .. "/autoload.json", readfile(ConfigsFolder .. ConfigSelected .. ".json"))
                                Library:Notification("Set config "..ConfigSelected.." as autoload", 3, Library.Theme.Accent)
                            end
                        end
                    })

                    AutoloadSection:Button({
                        Name = "Remove autoload",
                        Callback = function()
                            writefile(Library.Directory .. "/autoload.json", "")
                            Library:Notification("Removed autoload", 3, Library.Theme.Accent)
                        end
                    })
                end

                local AutoloadContent = readfile(Library.Directory .. "/autoload.json")

                if AutoloadContent ~= "" then 
                    Library:LoadConfig(AutoloadContent)
                end
            end
        end
    end
end

CityEnv.Library = Library
return Library 

end)()
if CityEnv.CityPreview then pcall(CityEnv.CityPreview.stop) end
do
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local env = CityEnv
if env.CityESP then pcall(env.CityESP.stop) end
local state: any = {enabled = true, names = true, skeleton = true, boxes = true, health = true, held = true,
    stopped = false, visible = 0, blocked = 0, lines = 0, labels = 0, boxCount = 0,
    maxDistance = 1800, nameMode = "DisplayName", nameSize = 13, maxLabels = 12,
    avoidOverlap = true, nameDistance = false, lastError = nil, backend = "ScreenGui"}
local entries, connections, labels, placed = {}, {}, {}, {}
local green, red = Color3.fromRGB(73,232,174), Color3.fromRGB(255,125,98)
local gui = Instance.new("ScreenGui")
gui.Name, gui.ResetOnSpawn, gui.IgnoreGuiInset = "CityESPOverlayV3", false, true
gui.DisplayOrder, gui.ZIndexBehavior = 40, Enum.ZIndexBehavior.Sibling
gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
local r15 = {{"Head","UpperTorso"},{"UpperTorso","LowerTorso"},{"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},{"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},{"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},{"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"}}
local r6 = {{"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},{"Torso","Left Leg"},{"Torso","Right Leg"}}
local function frame(parent, name)
    local f = Instance.new("Frame")
    f.Name, f.BorderSizePixel, f.BackgroundTransparency, f.Parent = name, 0, 1, parent
    return f
end
local function label(parent, name)
    local t = Instance.new("TextLabel")
    t.Name, t.BackgroundTransparency, t.BorderSizePixel = name, 1, 0
    t.Font, t.TextSize, t.TextColor3 = Enum.Font.GothamMedium, 13, Color3.new(1,1,1)
    t.TextStrokeColor3, t.TextStrokeTransparency = Color3.new(0,0,0), 0.15
    t.Size, t.Parent = UDim2.fromOffset(220,20), parent
    return t
end
local function hide(e) e.root.Visible = false end
local function remove(p)
    local e = entries[p]
    if e then e.root:Destroy(); entries[p] = nil end
end
local function add(p)
    if p == Players.LocalPlayer or entries[p] then return end
    local root = frame(gui, tostring(p.UserId))
    root.Size, root.Visible = UDim2.fromScale(1,1), false
    local box = frame(root,"Box")
    local stroke = Instance.new("UIStroke")
    stroke.Thickness, stroke.Parent = 1.5, box
    local health = frame(root,"Health")
    health.BackgroundTransparency, health.BackgroundColor3 = 0.2, Color3.new(0,0,0)
    local fill = frame(health,"Fill")
    fill.BackgroundTransparency, fill.AnchorPoint, fill.Position = 0, Vector2.new(0,1), UDim2.new(0,1,1,-1)
    local e = {player=p,root=root,box=box,stroke=stroke,bar=health,fill=fill,
        hp=label(root,"HP"),text=label(root,"Name"),held=label(root,"Held"),lines={},parts={},projected={},
        nextScan=0,nextRay=p.UserId%17*0.015,blocked=false,caption="",nextCaption=0}
    for i=1,14 do
        local l=frame(root,"Bone"..i)
        l.BackgroundTransparency,l.AnchorPoint=0,Vector2.new(0.5,0.5)
        e.lines[i]=l
    end
    entries[p]=e
end
local function shortName(v)
    v=tostring(v):gsub("[%c]","")
    local ok,n=pcall(utf8.len,v)
    if not ok or not n then return "Player" end
    if n>24 then local cut=utf8.offset(v,25);return v:sub(1,cut-1).."..." end
    return v
end
local function renderEntry(p,e,camera,elapsed,params)
    local character=p.Character
    if e.character~=character or elapsed>=e.nextScan then
        e.character,e.nextScan=character,elapsed+0.5+(p.UserId%11)*0.013
        table.clear(e.parts)
        e.humanoid=character and character:FindFirstChildOfClass("Humanoid")
        e.heldText=""
        if character then
            for _,part in ipairs(character:GetChildren()) do
                if part:IsA("BasePart") and part.Name~="HumanoidRootPart" then e.parts[part.Name]=part
                elseif part:IsA("Tool") then e.heldText=shortName(part:GetAttribute("Weapon") or part.Name) end
            end
        end
    end
    local head,hum=e.parts.Head,e.humanoid
    if not head or not head.Parent or not hum or hum.Health<=0 then hide(e);return end
    local origin=camera.CFrame.Position
    e.distance=(head.Position-origin).Magnitude
    if e.distance>state.maxDistance then hide(e);return end
    local view=camera.ViewportSize
    local headPoint=camera:WorldToViewportPoint(head.Position)
    local margin=state.focal*8/math.max(headPoint.Z,0.1)
    if headPoint.Z < -8 or headPoint.X < -margin or headPoint.X > view.X+margin
        or headPoint.Y < -margin or headPoint.Y > view.Y+margin then hide(e);return end
    table.clear(e.projected)
    local minX,minY,maxX,maxY=math.huge,math.huge,-math.huge,-math.huge
    local right,up,look=camera.CFrame.RightVector,camera.CFrame.UpVector,camera.CFrame.LookVector
    -- Project each body center once; conservative camera-space extents replace eight corner projections.
    for name,part in pairs(e.parts) do
        if part.Parent then
            local point=camera:WorldToViewportPoint(part.Position)
            e.projected[name]=point
            local cf,size=part.CFrame,part.Size*0.5
            local x,y,z=cf.RightVector,cf.UpVector,cf.LookVector
            local rx=math.abs(right:Dot(x))*size.X+math.abs(right:Dot(y))*size.Y+math.abs(right:Dot(z))*size.Z
            local ry=math.abs(up:Dot(x))*size.X+math.abs(up:Dot(y))*size.Y+math.abs(up:Dot(z))*size.Z
            local rz=math.abs(look:Dot(x))*size.X+math.abs(look:Dot(y))*size.Y+math.abs(look:Dot(z))*size.Z
            if point.Z-rz<=0.1 then hide(e);return end
            local dx=(state.focal*rx+math.abs(point.X-view.X*0.5)*rz)/(point.Z-rz)
            local dy=(state.focal*ry+math.abs(point.Y-view.Y*0.5)*rz)/(point.Z-rz)
            minX,minY=math.min(minX,point.X-dx),math.min(minY,point.Y-dy)
            maxX,maxY=math.max(maxX,point.X+dx),math.max(maxY,point.Y+dy)
        end
    end
    if minX==math.huge or maxX<0 or minX>view.X or maxY<0 or minY>view.Y then hide(e);return end
    local width,height=math.max(4,maxX-minX),math.max(8,maxY-minY)
    if width>view.X*2 or height>view.Y*3 then hide(e);return end
    if elapsed>=e.nextRay and state.rayBudget>0 then
        state.rayBudget-=1
        e.nextRay=elapsed+0.2+(p.UserId%7)*0.01
        local hit=workspace:Raycast(origin,head.Position-origin,params)
        e.blocked=hit~=nil and not hit.Instance:IsDescendantOf(character)
    end
    local color=e.blocked and red or green
    e.color,e.top,e.center,e.root.Visible=color,minY,(minX+maxX)*0.5,true
    if e.blocked then state.blocked+=1 else state.visible+=1 end
    e.box.Visible=state.boxes
    if state.boxes then
        e.box.Position,e.box.Size=UDim2.fromOffset(minX,minY),UDim2.fromOffset(width,height)
        e.stroke.Color=color
        state.boxCount+=1
    end
    e.bar.Visible,e.hp.Visible=state.health,state.health
    if state.health then
        local ratio=math.clamp(hum.Health/math.max(1,hum.MaxHealth),0,1)
        e.bar.Position,e.bar.Size=UDim2.fromOffset(minX-7,minY),UDim2.fromOffset(4,height)
        e.fill.Size=UDim2.new(1,-2,ratio,-2*ratio)
        e.fill.BackgroundColor3=Color3.fromRGB(255,75,75):Lerp(green,ratio)
        local hp=math.ceil(hum.Health)
        if e.lastHP~=hp then e.lastHP=hp;e.hp.Text=tostring(hp) end
        e.hp.TextSize=11
        e.hp.Size,e.hp.Position=UDim2.fromOffset(36,16),UDim2.fromOffset(minX-45,minY-4)
    end
    e.held.Visible=state.held and e.heldText~=""
    if e.held.Visible then
        if e.held.Text~=e.heldText then e.held.Text=e.heldText end
        e.held.TextSize=math.max(10,state.nameSize-1)
        e.held.Position=UDim2.fromOffset(e.center-110,maxY+2)
    end
    local bones=e.parts.UpperTorso and r15 or r6
    for i,l in ipairs(e.lines) do
        local pair=state.skeleton and bones[i]
        local a=pair and e.projected[pair[1]]
        local b=pair and e.projected[pair[2]]
        local visible=a~=nil and b~=nil and a.Z>0.1 and b.Z>0.1
        if l.Visible~=visible then l.Visible=visible end
        if visible then
            local dx,dy=b.X-a.X,b.Y-a.Y
            l.Position=UDim2.fromOffset((a.X+b.X)*0.5,(a.Y+b.Y)*0.5)
            l.Size,l.Rotation=UDim2.fromOffset(math.sqrt(dx*dx+dy*dy),1.5),math.deg(math.atan2(dy,dx))
            if l.BackgroundColor3~=color then l.BackgroundColor3=color end
            state.lines+=1
        end
    end
    if state.names then labels[#labels+1]=e else e.text.Visible=false end
end
local function drawLabel(e,view)
    local caption=e.caption
    local text=e.text
    if state.elapsed>=e.nextCaption or e.nameMode~=state.nameMode or e.nameDistance~=state.nameDistance then
        caption=shortName(state.nameMode=="Username" and e.player.Name or e.player.DisplayName)
        if state.nameDistance then caption..=string.format(" [%d]",math.floor(e.distance)) end
        e.caption,e.nextCaption,e.nameMode,e.nameDistance=caption,state.elapsed+0.15,state.nameMode,state.nameDistance
    end
    if text.Text~=caption then text.Text=caption end
    text.TextSize,text.TextColor3=state.nameSize,e.color
    local w=math.min(220,math.max(40,text.TextBounds.X+8))
    local h=state.nameSize+6
    local x=math.clamp(e.center-w*0.5,2,math.max(2,view.X-w-2))
    local y=math.max(2,e.top-h-3)
    for _=1,4 do
        local collision=false
        if state.avoidOverlap then
            for _,r in ipairs(placed) do
                if x<r.x+r.w+3 and x+w+3>r.x and y<r.y+r.h+2 and y+h+2>r.y then collision=true;break end
            end
        end
        if not collision then
            text.Position,text.Size,text.Visible=UDim2.fromOffset(x,y),UDim2.fromOffset(w,h),true
            placed[#placed+1]={x=x,y=y,w=w,h=h};state.labels+=1;return
        end
        y-=h+3
        if y<2 then text.Visible=false;return end
    end
    text.Visible=false
end
function state.setEnabled(v)
    state.enabled=v==true
    if state.audit then state.audit(state.enabled) end
    if not state.enabled then for _,e in pairs(entries) do hide(e) end end
end
function state.stop()
    if state.stopped then return end
    state.stopped=true
    RunService:UnbindFromRenderStep("CityESPOverlay")
    for _,c in ipairs(connections) do c:Disconnect() end
    gui:Destroy()
    table.clear(entries)
    if env.CityESP==state then env.CityESP=nil end
end
env.CityESP=state
if CityReloadState then CityReloadState.onCleanup(state.stop) end
connections[#connections+1]=Players.PlayerAdded:Connect(add)
connections[#connections+1]=Players.PlayerRemoving:Connect(remove)
for _,p in ipairs(Players:GetPlayers()) do add(p) end
local params=RaycastParams.new()
params.FilterType,params.IgnoreWater=Enum.RaycastFilterType.Exclude,true
local elapsed,lastWarning,nextFilter=0,-10,0
local filterCamera,filterCharacter
RunService:BindToRenderStep("CityESPOverlay", Enum.RenderPriority.Last.Value, function(dt)
    if state.stopped then return end
    local started=os.clock()
    elapsed+=dt
    state.elapsed,state.rayBudget=elapsed,3
    state.visible,state.blocked,state.lines,state.labels,state.boxCount=0,0,0,0,0
    local camera=workspace.CurrentCamera
    if not state.enabled or not camera then for _,e in pairs(entries) do hide(e) end;return end
    local character=Players.LocalPlayer.Character
    if elapsed>=nextFilter or filterCamera~=camera or filterCharacter~=character then
        nextFilter,filterCamera,filterCharacter=elapsed+0.5,camera,character
        local excluded={camera}
        if character then excluded[#excluded+1]=character end
        for _,name in ipairs({"FX","CityCosmeticsLocal"}) do
            local f=workspace:FindFirstChild(name);if f then excluded[#excluded+1]=f end
        end
        params.FilterDescendantsInstances=excluded
    end
    local cf=camera.CFrame
    local unit=camera:WorldToViewportPoint(cf.Position+cf.LookVector*10+cf.UpVector)
    state.focal=math.abs(unit.Y-camera.ViewportSize.Y*0.5)*10
    table.clear(labels);table.clear(placed)
    for p,e in pairs(entries) do
        local ok,err=pcall(renderEntry,p,e,camera,elapsed,params)
        if not ok then
            hide(e);state.lastError=tostring(err)
            if elapsed-lastWarning>5 then lastWarning=elapsed;warn("CITY ESP: "..tostring(err)) end
        end
    end
    table.sort(labels,function(a,b) return a.distance<b.distance end)
    for _,e in ipairs(labels) do
        if state.labels<state.maxLabels then drawLabel(e,camera.ViewportSize) else e.text.Visible=false end
    end
    state.frameMs=(os.clock()-started)*1000
    state.averageMs=(state.averageMs or state.frameMs)*0.95+state.frameMs*0.05
end)
end


local env = CityEnv
local ESP = assert(env.CityESP, "ESP initialization failed")
local UI: any = {stopped = false}
env.CityMenu = UI
local Window = Library:Window({Name = "CITY  /  MOBILE V5.1"})
local overviewPage = Window:Page({Name = "总览"})
local aimPage = Window:Page({Name = "瞄准"})
local page = Window:Page({Name = "绘制"})
local cosmeticPage = Window:Page({Name = "套装"})
local settingsPage = Window:Page({Name = "设置"})
local section = page:Section({Name = "人物绘制", Side = 1})
local labelSection = page:Section({Name = "名字与密度", Side = 2})
local controls = overviewPage:Section({Name = "快捷操作", Side = 2})
UI.espToggle = section:Toggle({Name = "ESP 总开关", Flag = "esp", Default = true, Callback = ESP.setEnabled})
UI.nameToggle = section:Toggle({Name = "显示名字", Flag = "names", Default = true, Callback = function(v) ESP.names = v end})
UI.boneToggle = section:Toggle({Name = "显示骨骼", Flag = "bones", Default = true, Callback = function(v) ESP.skeleton = v end})
UI.boxToggle = section:Toggle({Name = "人物方框", Flag = "cityBoxes", Default = true, Callback = function(v) ESP.boxes = v end})
UI.healthToggle = section:Toggle({Name = "血量条与数值", Flag = "cityHealth", Default = true, Callback = function(v) ESP.health = v end})
UI.heldToggle = section:Toggle({Name = "手持武器 / 物品", Flag = "cityHeld", Default = true, Callback = function(v) ESP.held = v end})
section:Slider({Name = "绘制距离", Flag = "cityEspDistance", Min = 100, Max = 3000, Default = 1800,
    Callback = function(v) ESP.maxDistance = v end})
section:Label({Name = "青绿：可见  /  橙红：被遮挡"})
labelSection:Dropdown({Name = "名字内容", Flag = "cityNameMode", Items = {"昵称", "用户名"}, Default = "昵称", Multi = false,
    Callback = function(v) ESP.nameMode = v == "用户名" and "Username" or "DisplayName" end})
labelSection:Slider({Name = "名字字号", Flag = "cityNameSize", Min = 10, Max = 18, Default = 13,
    Callback = function(v) ESP.nameSize = v end})
labelSection:Slider({Name = "名字数量上限", Flag = "cityNameLimit", Min = 1, Max = 32, Default = 12,
    Callback = function(v) ESP.maxLabels = v end})
labelSection:Toggle({Name = "名字重叠避让", Flag = "cityNameAvoid", Default = true,
    Callback = function(v) ESP.avoidOverlap = v end})
labelSection:Toggle({Name = "名字附带距离", Flag = "cityNameDistance", Default = false,
    Callback = function(v) ESP.nameDistance = v end})
labelSection:Label({Name = "名字在头顶；手持在脚下；血条在左侧"})
controls:Label({Name = "右 Shift 或 CITY 悬浮按钮展开"})
local floatGui
function UI.stop()
    if UI.stopped then return end
    UI.stopped = true
    ESP.stop()
    if UI.cosmetics then UI.cosmetics.stop() end
    if UI.combat then UI.combat.stop() end
    if floatGui then floatGui:Destroy() end
    Library:Exit()
    if env.CityMenu == UI then env.CityMenu = nil end
end
controls:Button({Name = "全部卸载", Callback = function() task.defer(UI.stop) end})
UI.window = Window
local reloadState = CityReloadState
if reloadState then reloadState.onCleanup(UI.stop) end
floatGui = Instance.new("ScreenGui")
floatGui.Name = "CityMenuToggle"
floatGui.ResetOnSpawn = false
floatGui.DisplayOrder = 50
floatGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
floatGui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local button = Instance.new("TextButton")
button.Name = "Toggle"
button.Size = UDim2.fromOffset(66, 42)
button.Position = UDim2.new(0, 18, 0.42, 0)
button.BackgroundColor3 = Color3.fromRGB(21, 31, 45)
button.BorderColor3 = Color3.fromRGB(70, 70, 70)
button.TextColor3 = Color3.fromRGB(220, 220, 220)
button.TextSize = 15
button.Font = Enum.Font.GothamBold
button.Text = "CITY"
button.Parent = floatGui
Library:Create("UICorner", {Parent = button, CornerRadius = UDim.new(0, 10)})
Library:Create("UIStroke", {Parent = button, Color = Library.Theme.Accent, Thickness = 1})
local inputService = game:GetService("UserInputService")
Library.MenuKeybind = tostring(Enum.KeyCode.RightShift)
Library:Connect(inputService.InputBegan, function(input)
    if input.KeyCode == Enum.KeyCode.RightShift and not inputService:GetFocusedTextBox() then
        Window:SetOpen(not Window.IsOpen)
    end
end)
local dragging = false
local moved = false
local startInput
local startPosition
local pointer
Library:Connect(button.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        moved = false
        pointer = input
        startInput = input.Position
        startPosition = button.Position
    end
end)
Library:Connect(inputService.InputChanged, function(input)
    if dragging and (input == pointer or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - startInput
        if delta.Magnitude > 6 then moved = true end
        button.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end
end)
Library:Connect(inputService.InputEnded, function(input)
    if dragging and (input == pointer or input.UserInputType == Enum.UserInputType.MouseButton1) then
        dragging = false
        if not moved then Window:SetOpen(not Window.IsOpen) end
    end
end)


-- Local adapters keep module table values and function references intact.
local Combat: any = {
    enabled = false, noShake = false, stopped = false,
    radius = 160, speed = 18, maxDistance = 3000, teamCheck = true,
    aimPart = "Head", prediction = true, leadMs = 50, maxLeadStuds = 25,
    adaptive = true, touchFire = true, touchScope = true, nightVision = false, device = "Desktop",
    showCircle = true, target = nil, shakeCalls = 0, partFallback = true, scaleRadius = true,
    frames = 0, moves = 0, lastError = nil, errorReported = false,
    focused = true, maxTurnRate = 110, deadzone = 1.75, hardLock = false, controllerVersion = 6, acquisitionReason = "idle", acquisitionStats = {}, activationReason = "disabled", diagnostics = {},
}
UI.combat, env.CityCombat = Combat, Combat
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Input = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local circle = Drawing.new("Circle")
circle.Filled, circle.Thickness = false, 1
circle.Color, circle.Transparency, circle.Visible = Color3.fromRGB(73, 209, 191), 0.8, false
local patches = {}
local startedAt = os.clock()
local clientState, boltAction, recoilKey, gameControls
local weapons = game:GetService("ReplicatedStorage"):FindFirstChild("Weapons")
local controlsModule = game:GetService("ReplicatedStorage"):FindFirstChild("Controls")
if controlsModule then
    local ok, value = pcall(require, controlsModule)
    if ok then gameControls = value end
end
if weapons then
    local stateModule, boltModule = weapons:FindFirstChild("ClientState"), weapons:FindFirstChild("BoltAction")
    if stateModule then
        local ok, value = pcall(require, stateModule)
        if ok and type(value) == "table" then
            clientState = value
            local key = stateModule:GetAttribute("RK")
            if type(key) == "string" then recoilKey = key
            elseif type(value.RecoilKey) == "function" then
                local found, result = pcall(value.RecoilKey)
                if found then recoilKey = result end
            end
        end
    end
    if boltModule then
        local ok, value = pcall(require, boltModule)
        if ok then boltAction = value end
    end
end
Combat.weaponReady = clientState ~= nil and type(recoilKey) == "string"
local nextCameraLookup = 0
function Combat.cameraAdapter()
    if not clientState then return nil end
    local callback = recoilKey and rawget(clientState, recoilKey)
    if os.clock() >= nextCameraLookup or type(callback) ~= "function" then
        nextCameraLookup = os.clock() + 0.75
        local module = weapons and weapons:FindFirstChild("ClientState")
        local key = module and module:GetAttribute("RK")
        if type(key) ~= "string" and type(clientState.RecoilKey) == "function" then
            local ok, value = pcall(clientState.RecoilKey)
            if ok then key = value end
        end
        if type(key) == "string" then recoilKey = key; callback = rawget(clientState, key) end
    end
    Combat.weaponReady = type(callback) == "function"
    return Combat.weaponReady and callback or nil
end
local function note(kind, message)
    table.insert(Combat.diagnostics, {time = os.clock() - startedAt, timestamp = os.time(), kind = kind, message = tostring(message)})
    if #Combat.diagnostics > 96 then table.remove(Combat.diagnostics, 1) end
    if Combat.persistAudit then Combat.persistAudit() end
end
Combat.note = note
do
    local http = game:GetService("HttpService")
    local queued, saving, lastSaved = false, false, -math.huge
    local stamp = tostring(os.time()) .. "-" .. tostring(math.floor(os.clock() * 1000))
    local folderOK = false
    if type(makefolder) == "function" then
        local ok = pcall(makefolder, "CityAudit")
        folderOK = ok
        if type(isfolder) == "function" then
            local readOK, exists = pcall(isfolder, "CityAudit")
            folderOK = readOK and exists == true
        end
    end
    Combat.auditPath = (folderOK and "CityAudit/" or "") .. "city-v5-" .. stamp .. ".json"
    function Combat.auditSnapshot()
        return {schema = "city-v5-session/1", timestamp = os.time(), placeId = game.PlaceId,
            placeVersion = game.PlaceVersion, runtimeSeconds = os.clock() - startedAt,
            state = {aim = Combat.enabled, shake = Combat.noShake, esp = ESP.enabled,
                device = Combat.device, trigger = Combat.activationReason,
                acquisition = Combat.acquisitionReason, rejected = Combat.acquisitionStats},
            cosmetic = UI.cosmetics and UI.cosmetics.getDiagnostics(),
            performance = {espMs = ESP.averageMs},
            errors = {combat = Combat.lastError, esp = ESP.lastError},
            events = Combat.diagnostics, note = "Client timeline only; no server moderation result included."}
    end
    function Combat.persistAudit()
        if queued or type(writefile) ~= "function" then return end
        queued = true
        task.defer(function()
            if saving then queued = false; return end
            saving = true
            local waitTime = 0.35 - (os.clock() - lastSaved)
            if waitTime > 0 then task.wait(waitTime) end
            local ok, err = pcall(function()
                local content = http:JSONEncode(Combat.auditSnapshot())
                writefile(Combat.auditPath, content)
            end)
            if ok then Combat.auditError = nil else Combat.auditError = tostring(err) end
            lastSaved, saving, queued = os.clock(), false, false
        end)
    end
    ESP.audit = function(value) note("toggle", "esp=" .. tostring(value)) end
end

local function restore(name)
    local patch = patches[name]
    if not patch then return true end
    local ok, err = pcall(restorefunction, patch.target)
    if ok then patches[name] = nil else Combat.lastError = tostring(err); note("restore", err) end
    return ok
end
local function install(name, target, behavior)
    if patches[name] then return true end
    if type(target) ~= "function" or type(hookfunction) ~= "function" or type(restorefunction) ~= "function" then
        return false, "执行器缺少可恢复函数接口"
    end
    if type(isfunctionhooked) == "function" then
        local ok, hooked = pcall(isfunctionhooked, target)
        if not ok or hooked then return false, "函数已有其他适配，请先卸载旧版本" end
    end
    local original
    local wrapper = function(...) return behavior(original, ...) end
    local ok, value = pcall(hookfunction, target, wrapper)
    if not ok or type(value) ~= "function" then return false, tostring(value) end
    original = value
    patches[name] = {target = target, original = original, wrapper = wrapper}
    return true
end
local function fail(message)
    Combat.lastError = tostring(message)
    note("adapter", message)
    Library:Notification(tostring(message), 4, Color3.fromRGB(255, 125, 98))
end
function Combat.setNoShake(value)
    Combat.noShake = value == true
    note("toggle", "noShake=" .. tostring(Combat.noShake))
    if not value then restore("shake"); return end
    local ok, err = install("shake", boltAction and boltAction.ScopeShake, function(original, ...)
        if Combat.noShake and not Combat.stopped then
            Combat.shakeCalls = Combat.shakeCalls + 1
            local results = table.pack(original(...))
            if typeof(results[1]) == "CFrame" then results[1] = CFrame.identity end
            return table.unpack(results, 1, results.n)
        end
        return original(...)
    end)
    if not ok then Combat.noShake = false; fail(err or "抖动接口尚未就绪") end
end
function Combat.triggerAllowed(fireEnabled, scopeEnabled, firing, aiming)
    local fireActive = fireEnabled == true and firing == true
    local scopeActive = scopeEnabled == true and aiming == true
    return fireActive or scopeActive, fireActive and "fire" or scopeActive and "scope" or "idle"
end
function Combat.shouldActivate()
    if Combat.stopped or not Combat.enabled then return false, "disabled" end
    if Window.IsOpen or Input:GetFocusedTextBox() then return false, "menu" end
    if not Combat.focused then return false, "focus" end
    if Combat.device ~= "Touch" and type(isrbxactive) == "function" and not isrbxactive() then return false, "focus" end
    if not clientState or not clientState.Equipped or (Combat.device ~= "Touch" and clientState.CursorFree)
        or clientState.Reloading or clientState.Sprinting or clientState.Frozen
        or clientState.Spectating or clientState.FixedCamera or clientState.WardrobeOpen
        or clientState.RobloxCamera then return false, "weapon" end
    local firing = false
    if gameControls and type(gameControls.IsDown) == "function" then
        firing = gameControls.IsDown("Fire") == true
        if clientState.Vehicle and clientState.Vehicle.Driver then
            firing = firing or gameControls.IsDown("DriveFire") == true
        end
    end
    local aiming = clientState.Aiming == true
    if Combat.device == "Touch" and Combat.readTouchActions then
        local touchFiring,touchAiming,fireKnown,scopeKnown=Combat.readTouchActions()
        if fireKnown then firing=touchFiring else firing=firing or touchFiring end
        if scopeKnown then aiming=touchAiming else aiming=aiming or touchAiming end
    end
    return Combat.triggerAllowed(Combat.touchFire, Combat.touchScope, firing, aiming)
end

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true
local remainder = Vector2.zero
local vehicleSurface
if weapons then
    local module = weapons:FindFirstChild("VehicleSurface")
    if module then
        local ok, value = pcall(require, module)
        if ok then vehicleSurface = value end
    end
end
pcall(function() rayParams.CollisionGroup = "Bullet" end)
function Combat.clearSight(origin, destination, character)
    local direction = destination - origin
    if direction.Magnitude < 0.01 then return true end
    local exclusions = {workspace.CurrentCamera}
    if LocalPlayer.Character then table.insert(exclusions, LocalPlayer.Character) end
    for _, name in ipairs({"FX", "CityCosmeticsLocal", "ClientHitboxes"}) do
        local object = workspace:FindFirstChild(name)
        if object then exclusions[#exclusions + 1] = object end
    end
    local hit
    local complete = false
    for _ = 1, 24 do
        rayParams.FilterDescendantsInstances = exclusions
        hit = workspace:Raycast(origin, direction, rayParams)
        if not hit or hit.Instance:IsDescendantOf(character) then complete = true; break end
        local item = hit.Instance
        local skip = item.Name:sub(1, 6) == "Glass_"
        if not skip and item.Name:sub(1, 6) == "Armor_" and vehicleSurface then
            local ok, covers = pcall(vehicleSurface.Covers, item, hit.Position, direction,
                math.max(0, direction.Magnitude - hit.Distance))
            skip = ok and covers == false
        end
        if not skip then return false end
        table.insert(exclusions, item)
    end
    if not complete then return false end
    if vehicleSurface then
        local limit = hit and hit.Distance or direction.Magnitude
        local ownVehicle = clientState and clientState.Vehicle and clientState.Vehicle.Model
        local ok, point, part, distance = pcall(vehicleSurface.Raycast, origin, direction, limit, ownVehicle)
        if not ok then return false end
        if point and part and distance and distance < limit - 0.05
            and not part:IsDescendantOf(character) then return false end
    end
    return true
end
function Combat.followAlpha(dt)
    return 1 - math.exp(-math.clamp(Combat.speed, 1, 120) * math.clamp(dt, 0, 0.05))
end
function Combat.leadSeconds(distance)
    if Combat.hardLock then return 0 end
    if not Combat.prediction then return 0 end
    if not Combat.adaptive then return math.clamp(Combat.leadMs, 0, 300) / 1000 end
    -- Distance adjusts tracking compensation only; this weapon uses instantaneous rays.
    local blend = 1 - math.exp(-math.max(0, distance or 0) / 450)
    local response = 0.012 + 0.45 / math.max(Combat.speed, 1)
    return math.clamp(response * (0.35 + 0.65 * blend), 0.008, 0.12)
end

local aimParts = {
    Head = {"Head", "UpperTorso", "Torso", "HumanoidRootPart"},
    Chest = {"UpperTorso", "Torso", "HumanoidRootPart", "Head"},
    Abdomen = {"LowerTorso", "Torso", "HumanoidRootPart", "UpperTorso"},
    Root = {"HumanoidRootPart", "LowerTorso", "Torso", "UpperTorso"},
}
local trackingPart, trackingPosition
local trackingVelocity = Vector3.zero
local trackingLead = Vector3.zero
local trackingCamera, trackingFov
local nextAcquisition = 0
local pendingMouse = Vector2.zero
function Combat.resolveAimPart(character)
    for _, name in ipairs(aimParts[Combat.aimPart] or aimParts.Head) do
        local part = character:FindFirstChild(name)
        if part and part:IsA("BasePart") then return part end
    end
    return nil
end
local function finiteVector(value)
    return value.X == value.X and value.Y == value.Y and value.Z == value.Z
        and math.abs(value.X) < 1e6 and math.abs(value.Y) < 1e6 and math.abs(value.Z) < 1e6
end
-- Ordinary guns in this place are hitscan: lead is time compensation, not bullet drop.
function Combat.predictPosition(position, velocity, distance)
    if not Combat.prediction or not finiteVector(velocity) then return position end
    local lead = velocity * Combat.leadSeconds(distance)
    if lead.Magnitude > Combat.maxLeadStuds then lead = lead.Unit * Combat.maxLeadStuds end
    return position + lead
end
function Combat.resetTracking()
    Combat.target = nil
    Combat.lostSince = nil
    trackingPart, trackingPosition = nil, nil
    trackingVelocity, trackingLead = Vector3.zero, Vector3.zero
    remainder, pendingMouse = Vector2.zero, Vector2.zero
end
local function projectedAim(part, camera, dt)
    local character = part.Parent
    local root = character and character:FindFirstChild("HumanoidRootPart")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local seat = humanoid and humanoid.SeatPart
    local velocityPart = seat or (root and root:IsA("BasePart") and root or part)
    local velocity = velocityPart:GetVelocityAtPosition(part.Position)
    if not finiteVector(velocity) then velocity = Vector3.zero end
    if velocity.Magnitude > 250 then velocity = velocity.Unit * 250 end
    if humanoid and humanoid.FloorMaterial ~= Enum.Material.Air and not humanoid.SeatPart then
        velocity = Vector3.new(velocity.X, 0, velocity.Z)
    end
    local jumped = trackingPosition and (part.Position - trackingPosition).Magnitude > 12 + 250 * math.min(dt, 0.1)
    if velocity.Magnitude < 0.75 then velocity = Vector3.zero end
    if trackingPart ~= part or jumped then
        trackingVelocity, trackingLead = Vector3.zero, Vector3.zero
        remainder, pendingMouse = Vector2.zero, Vector2.zero
    end
    trackingVelocity = trackingVelocity:Lerp(velocity, 1 - math.exp(-18 * math.max(dt, 0)))
    trackingPart, trackingPosition = part, part.Position
    local desired = Combat.predictPosition(part.Position, jumped and Vector3.zero or trackingVelocity,
        (part.Position - camera.CFrame.Position).Magnitude) - part.Position
    local preview, onScreen = camera:WorldToViewportPoint(part.Position + desired)
    if not onScreen or preview.Z <= 0 or not Combat.clearSight(camera.CFrame.Position, part.Position + desired, character) then
        desired = Vector3.zero
    end
    trackingLead = trackingLead:Lerp(desired, 1 - math.exp(-22 * math.max(dt, 0)))
    local predicted = part.Position + trackingLead
    local point, visible = camera:WorldToViewportPoint(predicted)
    -- A visible body position remains usable when the filtered prediction crosses cover.
    if not visible or point.Z <= 0 or not Combat.clearSight(camera.CFrame.Position, predicted, character) then
        trackingLead = Vector3.zero
        predicted = part.Position
        point, visible = camera:WorldToViewportPoint(predicted)
        if not visible or point.Z <= 0 or not Combat.clearSight(camera.CFrame.Position, predicted, character) then return nil end
    end
    return Vector2.new(point.X, point.Y), predicted
end

function Combat.angleError(look, direction)
    local function angles(v)
        return math.atan2(v.Y, math.sqrt(v.X * v.X + v.Z * v.Z)), math.atan2(-v.X, -v.Z)
    end
    local pitch, yaw = angles(look)
    local targetPitch, targetYaw = angles(direction)
    return Vector2.new(targetPitch - pitch, (targetYaw - yaw + math.pi) % (2 * math.pi) - math.pi)
end
function Combat.angleStep(errorAngle, dt)
    if Combat.hardLock then return errorAngle end
    local correction = errorAngle * Combat.followAlpha(dt)
    local limit = math.rad(Combat.maxTurnRate) * math.clamp(dt, 0, 0.05)
    if correction.Magnitude > limit then correction = correction.Unit * limit end
    return correction
end
function Combat.quantizeAxis(request, residual, errorUnits)
    if math.abs(errorUnits) <= 0.75 then return 0, 0 end
    if residual * request < 0 then residual = 0 end
    local total = request + residual
    -- Never carry enough fractional input to cross the remaining angular error.
    local cap = math.floor(math.abs(errorUnits))
    local output = math.sign(total) * math.min(math.floor(math.abs(total)), cap, 80)
    if total * errorUnits <= 0 then return 0, 0 end
    return output, math.clamp(total - output, -1, 1)
end
function Combat.mouseStep(errorAngle, dt, gain)
    local correction = Combat.angleStep(errorAngle, dt)
    local errorUnits = Vector2.new(-errorAngle.Y / gain.X, -errorAngle.X / gain.Y)
    -- Native mouse input can arrive one frame late: account for the last issued delta.
    local outstanding = pendingMouse
    local request = Vector2.new(-correction.Y / gain.X, -correction.X / gain.Y)
    local function reserve(value, previous)
        if value * previous > 0 then return math.sign(value) * math.max(0, math.abs(value) - math.abs(previous)) end
        return value
    end
    request = Vector2.new(reserve(request.X, outstanding.X), reserve(request.Y, outstanding.Y))
    local x, rx = Combat.quantizeAxis(request.X, remainder.X, errorUnits.X)
    local y, ry = Combat.quantizeAxis(request.Y, remainder.Y, errorUnits.Y)
    remainder, pendingMouse = Vector2.new(rx, ry), Vector2.new(x, y)
    return x, y
end
local cameraConfig
local configModule = weapons and weapons:FindFirstChild("Config")
if configModule and configModule:IsA("ModuleScript") then
    local ok, value = pcall(require, configModule)
    if ok then cameraConfig = value end
end
function Combat.mouseGain()
    local settings = gameControls and gameControls.Settings
    if not settings or type(settings.LookSens) ~= "number" then return nil end
    local scale = settings.LookSens / 5
    local aiming = clientState and clientState.Aiming and not clientState.Rolling and not clientState.LaserFire
    if aiming then scale = scale * (tonumber(settings.AimSens) or 1) end
    if clientState and clientState.Scoped and type(clientState.ScopeFOV) == "number" then
        local hipFov = cameraConfig and cameraConfig.Global and cameraConfig.Global.HipFOV
        if type(hipFov) ~= "number" or hipFov <= 0 then return nil end
        scale = scale * clientState.ScopeFOV / hipFov
    elseif aiming and type(clientState.AimZoomK) == "number" then
        scale = scale * clientState.AimZoomK
    end
    scale = scale * Input.MouseDeltaSensitivity
    if scale ~= scale or scale <= 0 or scale == math.huge then return nil end
    return Vector2.new(0.008727, 0.00672) * scale
end

local function candidate(player, camera, center, limit)
    local function reject(reason)
        Combat.acquisitionStats[reason] = (Combat.acquisitionStats[reason] or 0) + 1
        return nil, nil, nil, reason
    end
    if not player or player.Parent ~= Players or player == LocalPlayer then return reject("invalid") end
    if Combat.teamCheck and not LocalPlayer.Neutral and not player.Neutral
        and LocalPlayer.Team ~= nil and player.Team == LocalPlayer.Team then return reject("team") end
    local character = player.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local preferred = character and Combat.resolveAimPart(character)
    if not character or not humanoid or not preferred then return reject("not_replicated") end
    if humanoid.Health <= 0 or character:FindFirstChildOfClass("ForceField") then return reject("invalid") end
    local candidates = {preferred}
    if Combat.partFallback then
        for _, name in ipairs({"UpperTorso", "Torso", "LowerTorso", "Head", "HumanoidRootPart"}) do
            local part = character:FindFirstChild(name)
            if part and part:IsA("BasePart") and not table.find(candidates, part) then candidates[#candidates + 1] = part end
        end
    end
    local lastReason = "occluded"
    for _, part in ipairs(candidates) do
        local delta = part.Position - camera.CFrame.Position
        if delta.Magnitude > Combat.maxDistance then return reject("distance") end
        local point, visible = camera:WorldToViewportPoint(part.Position)
        if visible and point.Z > 0 then
            local screen = Vector2.new(point.X, point.Y)
            local distance = (screen - center).Magnitude
            if distance <= limit then
                if Combat.clearSight(camera.CFrame.Position, part.Position, character) then return screen, distance, part end
                lastReason = "occluded"
            else lastReason = "fov" end
        else lastReason = "offscreen" end
    end
    return reject(lastReason)
end
function Combat.searchRadius(camera)
    local hip = cameraConfig and cameraConfig.Global and tonumber(cameraConfig.Global.HipFOV) or 70
    local scale = math.tan(math.rad(math.clamp(hip, 10, 120)) * 0.5)
        / math.tan(math.rad(math.clamp(camera.FieldOfView, 5, 120)) * 0.5)
    if not Combat.scaleRadius then scale = 1 end
    return math.min(camera.ViewportSize.Magnitude * 0.49, Combat.radius * math.clamp(scale, 0.5, 8))
end
function Combat.targetDeadzone(part, camera)
    local distance = math.max((part.Position - camera.CFrame.Position).Magnitude, 1)
    local focal = camera.ViewportSize.Y / (2 * math.tan(math.rad(camera.FieldOfView) * 0.5))
    local projectedHalf = focal * math.min(part.Size.X, part.Size.Y) / (2 * distance)
    return math.clamp(projectedHalf * 0.15, 0.1, Combat.deadzone)
end
function Combat.stop()
    if Combat.stopped then return end
    note("lifecycle", "unload")
    Combat.stopped = true
    Combat.enabled, Combat.noShake = false, false
    Combat.resetTracking()
    RunService:UnbindFromRenderStep("CityCombatAim")
    restore("shake")
    circle:Remove()
    if Combat.cleanupExtras then Combat.cleanupExtras() end
    if env.CityCombat == Combat then env.CityCombat = nil end
end
local function step(dt)
    Combat.frames = Combat.frames + 1
    local camera = workspace.CurrentCamera
    if not camera then circle.Visible = false; Combat.resetTracking(); return end
    local discontinuity = camera ~= trackingCamera
    trackingCamera, trackingFov = camera, camera.FieldOfView
    if dt <= 0 or dt > 0.25 or discontinuity then Combat.resetTracking(); nextAcquisition = 0; return end
    local center = camera.ViewportSize * 0.5
    local searchRadius = Combat.searchRadius(camera)
    circle.Position, circle.Radius = center, searchRadius
    circle.Visible = Combat.enabled and Combat.showCircle and not Window.IsOpen
    local character = LocalPlayer.Character
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    local active, reason = Combat.shouldActivate()
    Combat.activationReason = reason
    if not active or not humanoid or humanoid.Health <= 0 then
        Combat.resetTracking()
        return
    end
    rayParams.FilterDescendantsInstances = {character, camera}
    local point, selectedPart
    Combat.acquisitionStats = {}
    if Combat.target then
        local p, _, part, reason = candidate(Combat.target, camera, center, searchRadius * 1.2 + 6)
        point, selectedPart = p, part
        if p then
            Combat.lostSince = nil
        elseif reason == "occluded" or reason == "offscreen" or reason == "fov" then
            Combat.lostSince = Combat.lostSince or os.clock()
            if os.clock() - Combat.lostSince < 0.12 then
                Combat.acquisitionReason = reason
                remainder, pendingMouse = Vector2.zero, Vector2.zero
                return
            end
        end
    end
    if not point then
        Combat.resetTracking()
        if os.clock() < nextAcquisition then return end
        nextAcquisition = os.clock() + 0.08
        local best = searchRadius
        for _, player in ipairs(Players:GetPlayers()) do
            local p, distance, part = candidate(player, camera, center, best)
            if p then point, best, Combat.target, selectedPart = p, distance, player, part end
        end
    end
    if not selectedPart then
        Combat.acquisitionReason = "no_candidate"
        Combat.resetTracking(); return
    end
    Combat.acquisitionReason = "tracking"
    local predicted
    point, predicted = projectedAim(selectedPart, camera, dt)
    if not point then remainder, pendingMouse = Vector2.zero, Vector2.zero; return end
    local delta = point - center
    if delta.Magnitude <= Combat.targetDeadzone(selectedPart, camera) then remainder, pendingMouse = Vector2.zero, Vector2.zero; return end
    local errorAngle = Combat.angleError(camera.CFrame.LookVector, predicted - camera.CFrame.Position)
    local correction = Combat.angleStep(errorAngle, dt)
    -- Hard lock uses the synchronous camera adapter, avoiding delayed native mouse corrections.
    if Combat.hardLock or Combat.device == "Touch" then
        local recoil = Combat.cameraAdapter()
        if type(recoil) == "function" then
            recoil(correction.X, correction.Y)
            Combat.moves = Combat.moves + 1
        else
            Combat.lastError = "相机跟随接口暂未就绪"
            Combat.resetTracking()
        end
        remainder, pendingMouse = Vector2.zero, Vector2.zero
        return
    end
    local gain = Combat.mouseGain()
    if not gain then remainder, pendingMouse = Vector2.zero, Vector2.zero; return end
    local x, y = Combat.mouseStep(errorAngle, dt, gain)
    if x ~= 0 or y ~= 0 then mousemoverel(x, y); Combat.moves = Combat.moves + 1 end

end
RunService:BindToRenderStep("CityCombatAim", Enum.RenderPriority.Camera.Value - 1, function(dt)
    if Combat.stopped then return end
    local ok, err = pcall(step, dt)
    if not ok then
        Combat.lastError = tostring(err)
        Combat.enabled = false
        circle.Visible = false
        if not Combat.errorReported then
            Combat.errorReported = true
            warn("CITY aim: " .. tostring(err))
        end
    end
end)
local aimSection = aimPage:Section({Name = "目标与跟随", Side = 1})
local gunSection = aimPage:Section({Name = "镜头稳定", Side = 2})
UI.aimToggle = aimSection:Toggle({Name = "启用自瞄", Flag = "cityAim", Default = false,
    Callback = function(v)
        note("toggle", "aim=" .. tostring(v))
        nextAcquisition = 0
        Combat.enabled = v
        Combat.resetTracking()
        if not v and Combat.clearTouchActions then Combat.clearTouchActions() end
    end})
aimSection:Slider({Name = "自瞄范围", Flag = "cityAimRadius", Min = 30, Max = 500, Default = 160,
    Callback = function(v) Combat.radius = v end})
UI.speedSlider = aimSection:Slider({Name = "锁定强度（越高越紧）", Flag = "cityAimSpeed", Min = 1, Max = 120, Default = 18,
    Callback = function(v) Combat.speed = v end})
UI.hardLockToggle = aimSection:Toggle({Name = "锁死（即时跟随）", Flag = "cityHardLock", Default = false,
    Callback = function(v) Combat.hardLock = v; Combat.resetTracking() end})
aimSection:Label({Name = "锁死开启：跳过平滑；关闭恢复原强度"})
aimSection:Slider({Name = "最大距离", Flag = "cityAimDistance", Min = 50, Max = 5000, Default = 3000,
    Callback = function(v) Combat.maxDistance = v end})
aimSection:Toggle({Name = "忽略队友", Flag = "cityAimTeam", Default = true,
    Callback = function(v) Combat.teamCheck = v; Combat.resetTracking() end})
aimSection:Toggle({Name = "显示范围圈", Flag = "cityAimCircle", Default = true,
    Callback = function(v) Combat.showCircle = v end})
aimSection:Toggle({Name = "开镜范围按视野缩放", Flag = "cityScaleRadiusV5", Default = true,
    Callback = function(v) Combat.scaleRadius = v end})
aimSection:Toggle({Name = "首选部位不可见时切换可见部位", Flag = "cityPartFallbackV5", Default = true,
    Callback = function(v) Combat.partFallback = v; Combat.resetTracking() end})
aimSection:Label({Name = "远处人物尚未复制到客户端时不能选中"})
local predictionSection = aimPage:Section({Name = "位置与预判", Side = 2})
local touchSection = aimPage:Section({Name = "按住触发", Side = 1})
UI.fireAimToggle = touchSection:Toggle({Name = "开火时自瞄", Flag = "cityTouchFire", Default = true,
    Callback = function(v) Combat.touchFire = v; Combat.resetTracking() end})
UI.scopeAimToggle = touchSection:Toggle({Name = "开镜时自瞄", Flag = "cityTouchScope", Default = true,
    Callback = function(v) Combat.touchScope = v; Combat.resetTracking() end})
touchSection:Label({Name = "两项同时开启：任一状态均可触发"})
touchSection:Label({Name = "触屏：开启总开关后，长按开镜 / 开火即跟随"})
touchSection:Label({Name = "松开触屏按钮即停止；无需额外自瞄按钮"})
local partLabels = {["头部"] = "Head", ["胸部"] = "Chest", ["腹部"] = "Abdomen", ["根部"] = "Root"}
UI.aimPartDropdown = predictionSection:Dropdown({
    Name = "自瞄位置", Flag = "cityAimPart", Items = {"头部", "胸部", "腹部", "根部"},
    Default = "头部", Multi = false,
    Callback = function(v) Combat.aimPart = partLabels[v] or "Head"; Combat.resetTracking() end,
})
UI.predictionToggle = predictionSection:Toggle({
    Name = "移动预判", Flag = "cityPrediction", Default = true,
    Callback = function(v) Combat.prediction = v; Combat.resetTracking() end,
})
UI.leadSlider = predictionSection:Slider({
    Name = "手动提前量（关闭自适应时）", Flag = "cityLeadMs", Min = 0, Max = 300, Default = 50,
    Callback = function(v) Combat.leadMs = v; Combat.resetTracking() end,
})
UI.adaptiveToggle = predictionSection:Toggle({
    Name = "距离自适应预判", Flag = "cityAdaptiveLead", Default = true,
    Callback = function(v) Combat.adaptive = v; Combat.resetTracking() end,
})
predictionSection:Label({Name = "自适应：近距离少补偿，远距离渐增并限幅"})
predictionSection:Label({Name = "瞄在目标前方过多时，降低提前量"})
predictionSection:Label({Name = "远距离可选胸部；不含火箭弹道预判"})
UI.shakeToggle = gunSection:Toggle({Name = "开镜防抖（默认关闭）", Flag = "cityNoShake", Default = false, Callback = Combat.setNoShake})
gunSection:Label({Name = Combat.weaponReady and "相机接口：已就绪" or "相机接口：等待游戏加载"})
gunSection:Label({Name = "防抖默认关闭；不改弹道与武器散布"})



-- Reversible lighting overrides and input-mode-specific activation.
local Lighting = game:GetService("Lighting")
local nightValues = {Brightness = 2.5, Ambient = Color3.fromRGB(180,180,180),
    OutdoorAmbient = Color3.fromRGB(180,180,180), ClockTime = 14,
    FogEnd = 100000, GlobalShadows = false, ExposureCompensation = 0.3}
local nightOriginal = {}
local extraConnections = {}
local lightingGuard = false
function Combat.setNightVision(value)
    if value == Combat.nightVision then return end
    Combat.nightVision = value
    lightingGuard = true
    for key, target in pairs(nightValues) do
        if value then
            nightOriginal[key] = Lighting[key]
            Lighting[key] = target
        elseif nightOriginal[key] ~= nil then
            Lighting[key] = nightOriginal[key]
        end
    end
    lightingGuard = false
end
for key, target in pairs(nightValues) do
    table.insert(extraConnections, Lighting:GetPropertyChangedSignal(key):Connect(function()
        if lightingGuard or not Combat.nightVision then return end
        if Lighting[key] ~= target then
            nightOriginal[key] = Lighting[key]
            lightingGuard = true
            Lighting[key] = target
            lightingGuard = false
        end
    end))
end
-- Track real game controls, not a second aim-enable button. Each touch owns its own state.
do
    local playerGui=LocalPlayer:WaitForChild("PlayerGui")
    local activeTouches={}
    local actionButtons={}
    local actionNames={fire="fire",shoot="fire",shootbutton="fire",firebutton="fire",buttonfire="fire",drivefire="fire",
        aim="scope",ads="scope",scope="scope",aimbutton="scope",scopebutton="scope",adsbutton="scope",
        buttonaim="scope",buttonscope="scope",["开火"]="fire",["射击"]="fire",["开镜"]="scope",["瞄准"]="scope"}
    local function visible(button)
        if not button:IsDescendantOf(playerGui) then return false end
        local node=button
        while node and node~=playerGui do
            if node:IsA("GuiObject") and not node.Visible then return false end
            if node:IsA("ScreenGui") and not node.Enabled then return false end
            node=node.Parent
        end
        return true
    end
    local function actionOf(button)
        local node=button
        local action
        while node and node~=playerGui do
            if node==floatGui or node==Library.Holder.Instance or node==Library.NotifHolder.Instance
                or node==Library.UnusedHolder.Instance or node.Name=="CityESPOverlayV3" then return nil end
            if not action then
                local name=node.Name:lower():gsub("[%s_%-]", "")
                action=actionNames[name]
                if not action and node:IsA("TextButton") then action=actionNames[node.Text] end
            end
            node=node.Parent
        end
        return action
    end
    local function register(object)
        if object:IsA("GuiButton") then
            local action=actionOf(object)
            if action then actionButtons[object]=action end
        end
    end
    for _,object in ipairs(playerGui:GetDescendants()) do register(object) end
    table.insert(extraConnections,playerGui.DescendantAdded:Connect(register))
    table.insert(extraConnections,playerGui.DescendantRemoving:Connect(function(object)
        actionButtons[object]=nil
        for input,held in pairs(activeTouches) do if held.button==object then activeTouches[input]=nil end end
    end))
    function Combat.clearTouchActions()
        table.clear(activeTouches)
        Combat.touchDiagnostics=nil
    end
    function Combat.readTouchActions()
        local firing,aiming,fireKnown,scopeKnown=false,false,false,false
        for button,action in pairs(actionButtons) do
            if visible(button) then
                if action=="fire" then fireKnown=true else scopeKnown=true end
            end
        end
        for input,held in pairs(activeTouches) do
            if input.UserInputState==Enum.UserInputState.End or input.UserInputState==Enum.UserInputState.Cancel
                or not visible(held.button) then activeTouches[input]=nil
            elseif held.action=="fire" then firing=true else aiming=true end
        end
        local diagnostics=Combat.touchDiagnostics or {}
        diagnostics.fireButton,diagnostics.scopeButton=fireKnown,scopeKnown
        diagnostics.fireHeld,diagnostics.scopeHeld=firing,aiming
        Combat.touchDiagnostics=diagnostics
        return firing,aiming,fireKnown,scopeKnown
    end
    local lastTouch=-math.huge
    local function detectDevice(inputType)
        local previous=Combat.device
        if inputType==Enum.UserInputType.Touch or (Input.TouchEnabled and not Input.MouseEnabled) then
            lastTouch=os.clock();Combat.device="Touch"
        elseif inputType==Enum.UserInputType.Keyboard or not Input.TouchEnabled
            or (os.clock()-lastTouch>1 and (inputType==Enum.UserInputType.MouseMovement
            or inputType==Enum.UserInputType.MouseButton1 or inputType==Enum.UserInputType.MouseButton2)) then
            Combat.device="Desktop"
        end
        if Combat.device~=previous then Combat.resetTracking();Combat.clearTouchActions() end
    end
    Combat.detectDevice=detectDevice
    table.insert(extraConnections,Input.LastInputTypeChanged:Connect(detectDevice))
    table.insert(extraConnections,Input.InputBegan:Connect(function(input)
        if input.UserInputType~=Enum.UserInputType.Touch then return end
        detectDevice(input.UserInputType)
        if Window.IsOpen then return end
        -- Processed touches are expected: the game's own fire/scope UI consumes them.
        for _,object in ipairs(playerGui:GetGuiObjectsAtPosition(input.Position.X,input.Position.Y)) do
            local button=object
            while button and button~=playerGui and not button:IsA("GuiButton") do button=button.Parent end
            if button and button:IsA("GuiButton") and visible(button) then
                local action=actionButtons[button] or actionOf(button)
                if action then actionButtons[button]=action;activeTouches[input]={button=button,action=action} end
                break
            end
        end
    end))
    table.insert(extraConnections,Input.InputEnded:Connect(function(input) activeTouches[input]=nil end))
    table.insert(extraConnections,Input.WindowFocusReleased:Connect(function()
        Combat.focused=false;Combat.clearTouchActions();Combat.resetTracking()
    end))
    table.insert(extraConnections,Input.WindowFocused:Connect(function() Combat.focused=true end))
    table.insert(extraConnections,LocalPlayer.CharacterAdded:Connect(function()
        Combat.clearTouchActions();Combat.resetTracking()
    end))
    Combat.cleanupTouch=function() Combat.clearTouchActions();table.clear(actionButtons) end
    detectDevice(Input:GetLastInputType())
end

-- Appearance lives in independent client-created models, outside the replicated character.
do
    local Cosmetic: any = {enabled = false, stopped = false, agentColor = "Black", secretBlack = false, trackerEnabled = true, shotEffects = true, shotSounds = true, screenOnKill = false, assetStatus = {}, version = 6, profile = "Moon", variant = "Bone", killEffects = true, status = "已关闭", applications = 0, shots = 0}
    UI.cosmetics = Cosmetic
    local Replicated = game:GetService("ReplicatedStorage")
    local Collection = game:GetService("CollectionService")
    local Debris = game:GetService("Debris")
    local catalog, registry, effects, poignee, moonStyle, moonSound
    local folder, bodyModel, gunModel, bodySource, gunSource, shotTool, shotConnection
    local lastGunSignature, nextGunRetry = nil, 0
    local links, hidden, effectNodes, bodyParts = {}, {}, {}, {}
    local bodyNames = {
        Head = true, Torso = true, UpperTorso = true, LowerTorso = true,
        LeftUpperArm = true, LeftLowerArm = true, LeftHand = true,
        RightUpperArm = true, RightLowerArm = true, RightHand = true,
        LeftUpperLeg = true, LeftLowerLeg = true, LeftFoot = true,
        RightUpperLeg = true, RightLowerLeg = true, RightFoot = true,
        ["Left Arm"] = true, ["Right Arm"] = true, ["Left Leg"] = true, ["Right Leg"] = true,
    }
    local profiles = {
        Moon = {label = "月亮", skin = "ShootingStars", message = "Eclipsed", color = Color3.fromRGB(139,154,177)},
        Sun = {label = "太阳", skin = "SolarWind", message = "Irradiated", color = Color3.fromRGB(255,174,58)},
        Skeleton = {label = "骷髅", message = "SixFeetUnder", color = Color3.fromRGB(222,222,205)},
        Agent = {label = "SECRET AGENT PACK", skin = "SecretAgent", message = "BlewCover", color = Color3.fromRGB(230,30,40)},
    }
    local look = {color = profiles.Moon.color, material = Enum.Material.Neon, noHead = true}
    for _, display in ipairs(Collection:GetTagged("VitrineSunMoon")) do
        local moon = display:FindFirstChild("Moon")
        local torso = moon and (moon:FindFirstChild("UpperTorso") or moon:FindFirstChild("Torso"))
        if torso and torso:IsA("BasePart") then
            local head = moon:FindFirstChild("Head")
            look.color, look.material = torso.Color, torso.Material
            look.noHead = not head or not head:IsA("BasePart") or head.Transparency >= 1
            break
        end
    end
    local function makeVisualOnly(object)
        local all = object:GetDescendants()
        table.insert(all, 1, object)
        for _, item in ipairs(all) do
            for _, tag in ipairs(item:GetTags()) do item:RemoveTag(tag) end
            if item:IsA("BasePart") then
                item.Anchored, item.CanCollide, item.CanTouch, item.CanQuery = true, false, false, false
                item.Massless, item.CastShadow, item.LocalTransparencyModifier = true, false, 0
            elseif item:IsA("LuaSourceContainer") or item:IsA("JointInstance") or item:IsA("Constraint")
                or item:IsA("WeldConstraint") or item:IsA("BodyMover") or item:IsA("ObjectValue")
                or item:IsA("Humanoid") or item:IsA("Animator") or item:IsA("Sound") then
                item:Destroy()
            end
        end
    end
    local function hide(part, group)
        local state = hidden[part]
        if not state then
            state = {original = part.LocalTransparencyModifier, group = group}
            hidden[part] = state
        elseif part.LocalTransparencyModifier ~= 1 then
            state.original = part.LocalTransparencyModifier
        end
        if part.LocalTransparencyModifier ~= 1 then part.LocalTransparencyModifier = 1 end
    end
    local function clearGroup(group)
        for i = #links, 1, -1 do
            if links[i].group == group then table.remove(links, i) end
        end
        for i = #effectNodes, 1, -1 do
            if effectNodes[i].group == group then table.remove(effectNodes, i) end
        end
        for part, state in pairs(hidden) do
            if state.group == group then
                pcall(function()
                    if part.LocalTransparencyModifier == 1 then part.LocalTransparencyModifier = state.original end
                end)
                hidden[part] = nil
            end
        end
    end
    local function stripPartClone(copy)
        for _, item in ipairs(copy:GetDescendants()) do
            if item:IsA("BasePart") or item:IsA("ParticleEmitter") or item:IsA("Trail") or item:IsA("Beam")
                or item.Name == "SkinOrigine" or item.Name:sub(1, 4) == "Skin" or item:IsA("SurfaceAppearance")
                or item:IsA("BillboardGui") or item:IsA("SurfaceGui") then item:Destroy() end
        end
        for name in pairs(copy:GetAttributes()) do
            if name:sub(1, 4) == "Skin" or name == "GlintColor" then copy:SetAttribute(name, nil) end
        end
    end
    local function clonePart(source, parent, group, recolor)
        local copy = source:Clone()
        assert(copy, "显示部件无法复制：" .. source.Name)
        makeVisualOnly(copy)
        stripPartClone(copy)
        if recolor then
            copy.Color, copy.Material, copy.MaterialVariant = look.color, look.material, ""
            if copy:IsA("MeshPart") then copy.TextureID = "" end
            if source.Name == "Head" and look.noHead then copy.Transparency = 1 end
            for _, item in ipairs(copy:GetDescendants()) do
                if item:IsA("SurfaceAppearance") or item:IsA("Decal") or item:IsA("Texture") then item:Destroy()
                elseif item:IsA("SpecialMesh") then item.TextureId, item.VertexColor = "", Vector3.one end
            end
        end
        copy.Parent = parent
        table.insert(links, {source = source, copy = copy, group = group, offset = CFrame.identity, body = recolor})
        hide(source, group)
        return copy
    end
    local function addCostume(template, anchor, perPart)
        local copy = template:Clone()
        local templateCF = copy.CFrame
        local pieces = {copy}
        for _, item in ipairs(copy:GetDescendants()) do
            if item:IsA("BasePart") then pieces[#pieces + 1] = item end
        end
        local offset = template:GetAttribute("Offset")
        if typeof(offset) ~= "CFrame" then offset = CFrame.identity end
        local scale = Vector3.one
        local ref = template:GetAttribute("RefSize")
        if typeof(ref) == "Vector3" and math.min(ref.X, ref.Y, ref.Z) > 0 then scale = anchor.Size / ref end
        local targetSize = perPart and anchor.Size * (tonumber(template:GetAttribute("PartScale")) or 1.1) or copy.Size * scale
        local area = function(v) return v.X * v.Y + v.X * v.Z + v.Y * v.Z end
        local rateScale = perPart and area(targetSize) / math.max(area(copy.Size), 0.001) or 1
        local spin = {}
        for _, part in ipairs(pieces) do spin[part] = tonumber(part:GetAttribute("Spin")) or 0 end
        makeVisualOnly(copy)
        copy.Name, copy.Size, copy.Transparency = "CityMoon_" .. template.Name, targetSize, 1
        for _, part in ipairs(pieces) do
            local relative = templateCF:ToObjectSpace(part.CFrame)
            local cf = offset * (relative.Rotation + relative.Position * scale)
            part.CFrame = anchor.CFrame * cf
            table.insert(links, {source = anchor, copy = part, group = "body", offset = cf, spin = math.rad(spin[part]), phase = 0, effect = true})
        end
        for _, item in ipairs(copy:GetDescendants()) do
            if item:IsA("ParticleEmitter") then
                item.Rate = (tonumber(item:GetAttribute("BaseRate")) or item.Rate) * rateScale
                table.insert(effectNodes, {object = item, group = "body", enabled = item.Enabled})
            end
        end
        copy.Parent = bodyModel
    end
    local function warnAsset(component, detail)
        Cosmetic.assetStatus[component] = tostring(detail)
    end
    local function optionalModule(parent, name)
        local module = parent and parent:FindFirstChild(name)
        if not module then return nil end
        local ok, value = pcall(require, module)
        if ok and type(value) == "table" then return value end
        return nil
    end
    local agentManifest = {
        body = "Invisible", skin = "SecretAgent", weapon = "G36",
        message = "BlewCover", kill = "Agent", tracer = "Agent", sound = "Agent",
        killTemplate = "Death.Death_Agent",
    }
    local secretFX, trackerGui, trackerLabel, trackerFill, trackerAmount, trackerIcon
    local trackerSet, trackerSteps = nil, {}
    local function destroyTracker()
        if trackerGui then trackerGui:Destroy() end
        trackerGui, trackerLabel, trackerFill, trackerAmount, trackerIcon = nil, nil, nil, nil, nil
    end
    local function applySecret(object)
        if Cosmetic.profile ~= "Agent" or not Cosmetic.secretBlack or not secretFX then return end
        local ok, err = pcall(secretFX.Apply, object, true)
        if not ok then Cosmetic.assetStatus.secretFX = "暗色效果失败：" .. tostring(err) end
    end
    local function findPath(parent, value)
        if type(value) ~= "string" or value == "" then return nil end
        local node = parent
        for segment in tostring(value or ""):gmatch("[^%.]+") do
            node = node and node:FindFirstChild(segment)
        end
        return node
    end
    local function weaponId(source)
        local character = LocalPlayer.Character
        local tool = character and character:FindFirstChildOfClass("Tool")
        local name = tool and tool:GetAttribute("Weapon")
        if type(name) == "string" then return name end
        if tool then return tool.Name end
        return source and source.Name or ""
    end
    local function jointC1(part)
        local rig = part:FindFirstAncestorOfClass("Model")
        for _, node in ipairs(rig and rig:GetDescendants() or part:GetChildren()) do
            if node:IsA("Motor6D") and node.Part1 == part then return node.Name, node.C1 end
            if node:IsA("AnimationConstraint") then
                local attachment = node.Attachment1
                if attachment and attachment.Parent == part then return node.Name, attachment.CFrame end
            end
        end
        return nil
    end
    local function bodyOffset(copy, source)
        local name, localCF = jointC1(copy)
        local sourceName, sourceCF = jointC1(source)
        if name and sourceName == name and sourceCF then return sourceCF * localCF:Inverse() end
        return CFrame.identity
    end
    local function resolveAgentAssets()
        local profile = profiles.Agent
        profile.skin, profile.message = agentManifest.skin, agentManifest.message
        Cosmetic.assetStatus = {}
        local skins = Replicated:FindFirstChild("AgentSkins")
        assert(skins and skins:FindFirstChild(Cosmetic.agentColor), "当前客户端没有 Agent " .. Cosmetic.agentColor .. " 模型")
        Cosmetic.assetStatus.body = "Invisible / " .. Cosmetic.agentColor
        local definition = catalog.Skins and catalog.Skins[agentManifest.skin]
        Cosmetic.assetStatus.camo = definition and "SecretAgent：仅 G36 整枪替换" or "SecretAgent 目录缺失"
        local model
        if definition and type(catalog.SkinVisual) == "function" then
            local ok, result = pcall(catalog.SkinVisual, agentManifest.weapon, {Skin = agentManifest.skin})
            if ok then model = result end
        end
        Cosmetic.assetStatus.gunModel = model and "G36_SecretAgent 已找到" or "G36_SecretAgent 尚未复制"
        local messages = optionalModule(Replicated, "KillMessages")
        Cosmetic.assetStatus.killScreen = messages and messages.ById and messages.ById[agentManifest.message]
            and "BlewCover / Agent 档案屏幕" or "BlewCover 屏幕目录缺失"
        local defs = optionalModule(Replicated, "KillEffects")
        local config = defs and defs.Effects and defs.Effects.Agent
        local source = config and findPath(Replicated:FindFirstChild("FX"), config.Template)
        if not source then
            local fallback = Replicated:FindFirstChild("KillFX")
            source = fallback and fallback:FindFirstChild("Agent")
        end
        Cosmetic.assetStatus.killFX = source and "Agent 原生击杀资源已找到" or "Agent 击杀资源缺失"
        local fx = Replicated:FindFirstChild("FX")
        local nativeTracer = fx and findPath(fx, "Tracers.Agent.Tracer")
        Cosmetic.assetStatus.tracer = nativeTracer and "Agent 双层曳光" or (moonStyle and "原生 TracerStyle" or "曳光缺失")
        Cosmetic.assetStatus.shotSound = moonSound and "Agent / 98642574363925" or "Agent 枪声目录缺失"
        secretFX = optionalModule(Replicated, "SecretFX")
        Cosmetic.assetStatus.secretFX = secretFX and "暗色效果可选" or "SecretFX 不可用"
        local wardrobe = optionalModule(Replicated, "WardrobeCatalog")
        trackerSet, trackerSteps = nil, {}
        if wardrobe then
            local familyId = agentManifest.body
            for key, entry in pairs(wardrobe.KillLockSets or {}) do
                if type(entry) == "table" and (key == agentManifest.body or entry.skin == agentManifest.body) then
                    trackerSet, familyId = entry, key
                    break
                end
            end
            local family = wardrobe.Families and (wardrobe.Families[familyId] or wardrobe.Families[agentManifest.body])
            if trackerSet then
                for _, style in ipairs(family and family.styles or {}) do
                    local required = trackerSet.locks and tonumber(trackerSet.locks[style.id])
                    if required then trackerSteps[#trackerSteps + 1] = {name = style.name, kills = required} end
                end
                table.sort(trackerSteps, function(a, b) return a.kills < b.kills end)
            end
        end
        Cosmetic.assetStatus.tracker = trackerSet and type(trackerSet.stat) == "string" and "读取真实计数，不改解锁状态" or "WardrobeCatalog 进度定义缺失"
    end
    local function updateAgentTracker()
        if not Cosmetic.enabled or Cosmetic.profile ~= "Agent" or not Cosmetic.trackerEnabled then destroyTracker(); return end
        if not trackerSet or type(trackerSet.stat) ~= "string" then return end
        if not trackerGui or not trackerGui.Parent then
            destroyTracker()
            local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
            local original = playerGui and playerGui:FindFirstChild("AgentTracker")
            local template = original and original:FindFirstChild("Tracker")
            trackerGui = Instance.new("ScreenGui")
            trackerGui.Name, trackerGui.ResetOnSpawn, trackerGui.IgnoreGuiInset = "UrbanAgentProgress", false, true
            trackerGui.DisplayOrder = 45
            if template then
                local root = template:Clone()
                for _, node in ipairs(root:GetDescendants()) do if node:IsA("LuaSourceContainer") then node:Destroy() end end
                root.Name, root.Visible = "Progress", true
                if root:IsA("CanvasGroup") then root.GroupTransparency = 0 end
                root.AnchorPoint, root.Position = Vector2.new(0, 0), UDim2.fromOffset(12, 58)
                root.Size, root.Parent = UDim2.fromOffset(260, 84), trackerGui
                local panel = root:FindFirstChild("Panel")
                trackerLabel = panel and panel:FindFirstChild("Title")
                local bar = panel and panel:FindFirstChild("Bar")
                trackerFill, trackerAmount = bar and bar:FindFirstChild("Fill"), bar and bar:FindFirstChild("Amount")
                local badge = panel and panel:FindFirstChild("Badge")
                trackerIcon = badge and badge:FindFirstChild("Icon")
            end
            if not trackerLabel then
                trackerGui:ClearAllChildren()
                local panel = Instance.new("Frame")
                panel.Name, panel.BackgroundColor3, panel.BackgroundTransparency = "Progress", Color3.fromRGB(22, 26, 33), 0.15
                panel.Size, panel.Position, panel.Parent = UDim2.fromOffset(260, 74), UDim2.fromOffset(12, 58), trackerGui
                trackerLabel = Instance.new("TextLabel")
                trackerLabel.Text, trackerLabel.Font, trackerLabel.TextSize, trackerLabel.TextWrapped = "", Enum.Font.Gotham, 13, true
                trackerLabel.TextColor3, trackerLabel.BackgroundTransparency = Color3.new(1, 1, 1), 1
                trackerLabel.Size, trackerLabel.Position, trackerLabel.Parent = UDim2.new(1, -12, 0, 58), UDim2.fromOffset(6, 4), panel
                trackerFill, trackerAmount, trackerIcon = nil, nil, nil
            end
            trackerGui.Parent = playerGui
        end
        local root = trackerGui:FindFirstChild("Progress")
        if root then root.Visible = not (clientState and (clientState.WardrobeOpen or clientState.BetaReveal)) end
        local count = tonumber(LocalPlayer:GetAttribute(trackerSet.stat))
        if not count then
            trackerLabel.Text = "AGENT · 真实统计尚未同步"
            if trackerAmount then trackerAmount.Text = "等待统计" end
            if trackerFill then trackerFill.Size = UDim2.fromScale(0, 1) end
            return
        end
        count = math.max(0, count)
        local target
        for _, entry in ipairs(trackerSteps) do if count < entry.kills then target = entry; break end end
        local title = target and ("AGENT · " .. tostring(target.name)) or "AGENT · 当前配色进度已完成"
        local amount = target and string.format("%d / %d %s KILLS", count, target.kills, tostring(trackerSet.weapon or "")) or (tostring(count) .. " KILLS")
        trackerLabel.Text = trackerAmount and title or title .. "\n" .. amount
        if trackerAmount then trackerAmount.Text = amount end
        if trackerFill then trackerFill.Size = UDim2.fromScale(target and math.clamp(count / math.max(1, target.kills), 0, 1) or 1, 1) end
        if trackerIcon and trackerSet.icon then trackerIcon.Image = trackerSet.icon end
    end
    local function buildAgentGun(source)
        local name = weaponId(source)
        if name ~= agentManifest.weapon then
            Cosmetic.assetStatus.camo = "SecretAgent 仅适配 G36；当前武器 " .. name
            return
        end
        local ok, template = pcall(catalog.SkinVisual, name, {Skin = agentManifest.skin})
        if not ok or not template or not template:IsA("Model") or not template.PrimaryPart then
            Cosmetic.assetStatus.gunModel = "G36_SecretAgent 缺失，保留原枪"
            return
        end
        local anchor = source:IsA("Model") and source.PrimaryPart or source:FindFirstChildWhichIsA("BasePart", true)
        if not anchor then Cosmetic.assetStatus.gunModel = "当前枪械显示根部件缺失"; return end
        local copy = template:Clone()
        gunModel = copy
        local templateRoot = copy.PrimaryPart
        local templateRootCF = templateRoot.CFrame
        local visualFolder = Replicated:FindFirstChild("WeaponVisuals")
        local baseModel = visualFolder and visualFolder:FindFirstChild(name)
        local baseRoot = baseModel and (baseModel:IsA("Model") and baseModel.PrimaryPart or baseModel:FindFirstChildWhichIsA("BasePart", true))
        local mods = {Skin = agentManifest.skin}
        local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
        local encoded = tool and tool:GetAttribute("Mods")
        if encoded and type(catalog.Decode) == "function" then
            local decoded, value = pcall(catalog.Decode, encoded)
            if decoded and type(value) == "table" then mods = table.clone(value); mods.Skin = agentManifest.skin end
        end
        copy:SetAttribute("SkinShot", true)
        if type(catalog.Apply) == "function" then
            local applied, err = pcall(catalog.Apply, copy, name, mods)
            if not applied then warnAsset("attachments", tostring(err)) end
        end
        local unique, duplicate = {}, {}
        for _, part in ipairs(source:GetDescendants()) do
            if part:IsA("BasePart") then
                if unique[part.Name] then duplicate[part.Name] = true else unique[part.Name] = part end
            end
        end
        makeVisualOnly(copy)
        local count = 0
        for _, part in ipairs(copy:GetDescendants()) do
            if part:IsA("BasePart") then
                local live = not duplicate[part.Name] and unique[part.Name] or nil
                local canonical = baseModel and baseModel:FindFirstChild(part.Name, true)
                local relative = templateRootCF:ToObjectSpace(part.CFrame)
                local offset
                if live and canonical and canonical:IsA("BasePart") and baseRoot then
                    offset = baseRoot.CFrame:ToObjectSpace(canonical.CFrame):Inverse() * relative
                else live, offset = anchor, relative end
                part.CFrame = live.CFrame * offset
                links[#links + 1] = {source = live, copy = part, group = "gun", offset = offset, effect = true}
                count += 1
            elseif part:IsA("ParticleEmitter") then
                effectNodes[#effectNodes + 1] = {object = part, group = "gun", enabled = part.Enabled}
            end
        end
        assert(count > 0, "G36 专属模型没有部件")
        applySecret(copy)
        copy.Name, copy.Parent = "UrbanG36SecretAgent", folder
        for _, part in ipairs(source:GetDescendants()) do if part:IsA("BasePart") then hide(part, "gun") end end
        Cosmetic.assetStatus.gunModel = "G36_SecretAgent 已应用 / " .. count .. " 个部件"
        Cosmetic.assetStatus.camo = "SecretAgent 专属模型，保留原材质贴图"
        Cosmetic.applications += 1
    end
    local function agentTracer(origin, destination)
        local template = findPath(Replicated:FindFirstChild("FX"), "Tracers.Agent.Tracer")
        if not template then return false end
        local beams = {}
        for _, node in ipairs(template:GetDescendants()) do if node:IsA("Beam") then beams[#beams + 1] = node end end
        if #beams == 0 then return false end
        local holder = Instance.new("Part")
        holder.Name, holder.Size, holder.Transparency, holder.CFrame = "UrbanAgentTracer", Vector3.one * 0.05, 1, CFrame.new(origin)
        holder.Anchored, holder.CanCollide, holder.CanTouch, holder.CanQuery, holder.CastShadow = true, false, false, false, false
        local first, last = Instance.new("Attachment"), Instance.new("Attachment")
        first.Parent, last.Parent, last.Position = holder, holder, destination - origin
        for _, beam in ipairs(beams) do
            local copy = beam:Clone()
            copy.Attachment0, copy.Attachment1, copy.Enabled, copy.Parent = first, last, true, holder
        end
        applySecret(holder)
        holder.Parent = folder
        Debris:AddItem(holder, 0.12)
        return true
    end
    local function buildAgentBody(character)
        clearGroup("body")
        if bodyModel then bodyModel:Destroy() end
        local skins = Replicated:FindFirstChild("AgentSkins")
        local template = skins and skins:FindFirstChild(Cosmetic.agentColor)
        assert(template and template:IsA("Model"), "Agent 配色模型缺失")
        local model = template:Clone()
        assert(model, "Agent 模型无法复制")
        bodyModel = model
        local appearanceHumanoid = model:FindFirstChildOfClass("Humanoid")
        local attachments = {}
        local firstSource = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("UpperTorso")
        assert(firstSource and firstSource:IsA("BasePart"), "角色骨架尚未加载")
        local templateRoot = model:FindFirstChild(firstSource.Name)
        if templateRoot and templateRoot:IsA("BasePart") then
            local ratio = firstSource.Size.Y / math.max(templateRoot.Size.Y, 0.01)
            model:ScaleTo(math.clamp(model:GetScale() * ratio, 0.5, 2))
        end
        for _, node in ipairs(model:GetDescendants()) do
            if node:IsA("BasePart") then node.Anchored = true
            elseif node:IsA("JointInstance") or node:IsA("WeldConstraint") or node:IsA("Constraint") then
                pcall(function() node.Enabled = false end)
            end
        end
        bodySource, bodyParts = character, {}
        for _, part in ipairs(character:GetChildren()) do
            if part:IsA("BasePart") and bodyNames[part.Name] then bodyParts[part.Name] = part end
        end
        for _, copy in ipairs(model:GetChildren()) do
            if copy:IsA("BasePart") then
                local source = character:FindFirstChild(copy.Name)
                if source and source:IsA("BasePart") then
                    local offset = bodyOffset(copy, source)
                    copy.CFrame = source.CFrame * offset
                    links[#links + 1] = {source = source, copy = copy, group = "body", offset = offset, body = true}
                    if copy.Name ~= "HumanoidRootPart" then hide(source, "body") end
                    for _, attachment in ipairs(copy:GetChildren()) do
                        if attachment:IsA("Attachment") then
                            attachments[attachment.Name] = {source = source, offset = offset, localCF = attachment.CFrame}
                        end
                    end
                else copy:Destroy() end
            end
        end
        for _, accessory in ipairs(model:GetChildren()) do
            if accessory:IsA("Accessory") then
                local handle = accessory:FindFirstChild("Handle")
                local attachment = handle and handle:FindFirstChildOfClass("Attachment")
                local anchor = attachment and attachments[attachment.Name]
                if handle and handle:IsA("BasePart") and anchor then
                    local offset = anchor.offset * anchor.localCF * attachment.CFrame:Inverse()
                    handle.CFrame = anchor.source.CFrame * offset
                    links[#links + 1] = {source = anchor.source, copy = handle, group = "body", offset = offset, effect = true}
                elseif handle and handle:IsA("BasePart") and templateRoot and templateRoot:IsA("BasePart") then
                    local original = template:FindFirstChild(firstSource.Name)
                    local originalHandle = template:FindFirstChild(accessory.Name)
                    originalHandle = originalHandle and originalHandle:FindFirstChild("Handle")
                    local offset = original and originalHandle and original.CFrame:ToObjectSpace(originalHandle.CFrame) or CFrame.identity
                    handle.CFrame = firstSource.CFrame * offset
                    links[#links + 1] = {source = firstSource, copy = handle, group = "body", offset = offset, effect = true}
                else
                    warnAsset(accessory.Name, "附件连接点缺失")
                    accessory:Destroy()
                end
            end
        end
        -- Keep the cloned Humanoid for classic clothing rendering; strip all executable/physics drivers.
        for _, node in ipairs(model:GetDescendants()) do
            for _, tag in ipairs(node:GetTags()) do node:RemoveTag(tag) end
            if node:IsA("LuaSourceContainer") or node:IsA("JointInstance") or node:IsA("Constraint")
                or node:IsA("WeldConstraint") or node:IsA("BodyMover") or node:IsA("Animator")
                or node:IsA("ObjectValue") or node:IsA("Sound") then
                node:Destroy()
            elseif node:IsA("BasePart") then
                node.Anchored, node.CanCollide, node.CanTouch, node.CanQuery = true, false, false, false
                node.Massless, node.CastShadow, node.LocalTransparencyModifier = true, false, 0
            elseif node:IsA("ParticleEmitter") then
                effectNodes[#effectNodes + 1] = {object = node, group = "body", enabled = node.Enabled}
            end
        end
        if not appearanceHumanoid then appearanceHumanoid = Instance.new("Humanoid"); appearanceHumanoid.Parent = model end
        appearanceHumanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
        appearanceHumanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
        appearanceHumanoid.BreakJointsOnDeath, appearanceHumanoid.RequiresNeck = false, false
        pcall(function() appearanceHumanoid.EvaluateStateMachine = false end)
        applySecret(model)
        model.Name, model.Parent = "CityLocalAgent", folder
        Cosmetic.applications += 1
    end

    local function buildBody(character)
        if Cosmetic.profile == "Agent" then buildAgentBody(character); return end
        clearGroup("body")
        if bodyModel then bodyModel:Destroy() end
        bodyModel = Instance.new("Model")
        bodyModel.Name, bodyModel.Parent = "CityLocalCharacter", folder
        local skeletons = Replicated:FindFirstChild("SkeletonSkins")
        local skeleton = Cosmetic.profile == "Skeleton" and skeletons and skeletons:FindFirstChild(Cosmetic.variant)
        if Cosmetic.profile == "Skeleton" then assert(skeleton, "骷髅颜色资源未就绪") end
        bodySource = character
        bodyParts = {}
        for _, part in ipairs(character:GetChildren()) do
            if part:IsA("BasePart") and bodyNames[part.Name] then
                bodyParts[part.Name] = part
                if skeleton then
                    local template = skeleton:FindFirstChild(part.Name)
                    assert(template and template:IsA("BasePart"), "骷髅只适配 R15：" .. part.Name)
                    local copy = template:Clone()
                    makeVisualOnly(copy)
                    local scale = part.Size.Y / math.max(0.01, template.Size.Y)
                    copy.Size = template.Size * scale
                    copy.CFrame, copy.Parent = part.CFrame, bodyModel
                    table.insert(links, {source = part, copy = copy, group = "body", offset = CFrame.identity, body = true})
                    hide(part, "body")
                else
                    clonePart(part, bodyModel, "body", true)
                end
            end
        end
        local assets = Replicated:FindFirstChild("CostumeFX")
        local head, moon = character:FindFirstChild("Head"), assets and assets:FindFirstChild(Cosmetic.profile)
        if head and head:IsA("BasePart") and moon and moon:IsA("BasePart") then addCostume(moon, head, false) end
        local specks = assets and assets:FindFirstChild(Cosmetic.profile .. "Specks")
        if specks and specks:IsA("BasePart") then
            local skip = "," .. tostring(specks:GetAttribute("SkipParts") or "Head"):gsub("%s", "") .. ","
            for _, part in ipairs(character:GetChildren()) do
                if part:IsA("BasePart") and bodyNames[part.Name] and not skip:find("," .. part.Name .. ",", 1, true) then addCostume(specks, part, true) end
            end
        end
    end
    local function buildGun(source)
        clearGroup("gun")
        if gunModel then gunModel:Destroy() end
        gunModel, gunSource = nil, source
        if not source or not profiles[Cosmetic.profile].skin then return end
        if Cosmetic.profile == "Agent" then
            nextGunRetry = os.clock() + 2
            buildAgentGun(source)
            return
        end
        gunModel = Instance.new("Model")
        gunModel.Name, gunModel.Parent = "CityMoonWeapon", folder
        local reverse = {}
        for _, part in ipairs(source:GetDescendants()) do
            local oldDecor, ancestor = false, part
            while ancestor ~= source and ancestor do
                if ancestor.Name == "SkinAura" or ancestor.Name == "TagPlaque" or ancestor.Name:sub(1, 10) == "SkinDecor_" then
                    oldDecor = true
                    break
                end
                ancestor = ancestor.Parent
            end
            if part:IsA("BasePart") and not oldDecor then
                local copy = clonePart(part, gunModel, "gun", false)
                reverse[copy] = part
                if source:IsA("Model") and source.PrimaryPart == part then gunModel.PrimaryPart = copy end
            end
        end
        gunModel.PrimaryPart = gunModel.PrimaryPart or gunModel:FindFirstChildWhichIsA("BasePart")
        assert(gunModel.PrimaryPart, "武器显示模型没有可用部件")
        catalog.SkinTool(gunModel, {Skin = profiles[Cosmetic.profile].skin})
        for _, part in ipairs(gunModel:GetDescendants()) do
            if part:IsA("BasePart") and not reverse[part] then
                local anchor = gunModel.PrimaryPart
                for _, weld in ipairs(part:GetDescendants()) do
                    if weld:IsA("JointInstance") or weld:IsA("WeldConstraint") then
                        if reverse[weld.Part0] then anchor = weld.Part0; break end
                        if reverse[weld.Part1] then anchor = weld.Part1; break end
                    end
                end
                part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = true, false, false, false
                table.insert(links, {source = reverse[anchor], copy = part, group = "gun", offset = anchor.CFrame:ToObjectSpace(part.CFrame)})
            end
        end
        for _, item in ipairs(gunModel:GetDescendants()) do
            if item:IsA("JointInstance") or item:IsA("WeldConstraint") then item:Destroy()
            elseif item:IsA("ParticleEmitter") then table.insert(effectNodes, {object = item, group = "gun", enabled = item.Enabled}) end
        end
        Cosmetic.applications = Cosmetic.applications + 1
    end
    local function localShot()
        if not Cosmetic.enabled or not folder or not shotTool or shotTool.Parent ~= LocalPlayer.Character then return end
        if not Cosmetic.shotEffects and not Cosmetic.shotSounds then return end
        if not moonStyle and not moonSound then return end
        local handle = poignee.Of(shotTool)
        local muzzle = gunModel and gunModel:FindFirstChild("Muzzle", true)
            or (handle and handle:FindFirstChild("Muzzle"))
        local camera = workspace.CurrentCamera
        if not camera or not muzzle or not muzzle:IsA("Attachment") then return end
        Cosmetic.shots = Cosmetic.shots + 1
        local origin, view = muzzle.WorldPosition, camera.ViewportSize * 0.5
        local ray = camera:ViewportPointToRay(view.X, view.Y)
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {LocalPlayer.Character, folder, camera, workspace:FindFirstChild("FX")}
        params.IgnoreWater = true
        local hit = workspace:Raycast(ray.Origin, ray.Direction * 1500, params)
        local destination = hit and hit.Position or ray.Origin + ray.Direction * 1500
        if Cosmetic.shotEffects then
            local custom = Cosmetic.profile == "Agent" and agentTracer(origin, destination)
            if not custom and moonStyle then
                effects.Tracer(origin, destination, false, nil, profiles[Cosmetic.profile].color, moonStyle)
            end
        end
        local holder = Instance.new("Part")
        holder.Name, holder.Size, holder.Transparency = "CityMoonShot", Vector3.one * 0.05, 1
        holder.Anchored, holder.CanCollide, holder.CanTouch, holder.CanQuery = true, false, false, false
        holder.CFrame, holder.Parent = muzzle.WorldCFrame * CFrame.Angles(-math.pi / 2, 0, 0), folder
        Debris:AddItem(holder, 3)
        if Cosmetic.shotEffects and moonStyle and moonStyle.flash then
            local flash = moonStyle.flash:Clone()
            makeVisualOnly(flash)
            applySecret(flash)
            flash.Parent = holder
            for _, item in ipairs(flash:GetDescendants()) do
                if item:IsA("ParticleEmitter") then item:Emit(tonumber(item:GetAttribute("EmitCount")) or 3) end
            end
        end
        if not moonSound or not Cosmetic.shotSounds then return end
        local sound = Instance.new("Sound")
        sound.SoundId = "rbxassetid://" .. tostring(moonSound.Sound)
        local variance = tonumber(moonSound.PitchVar) or 0
        sound.Volume, sound.PlaybackSpeed = moonSound.Volume or 1, (moonSound.Speed or 1) * (1 + (math.random() * 2 - 1) * variance)
        sound.RollOffMaxDistance, sound.Parent = 120, holder
        sound:Play()
    end
    local function disconnectShot()
        if shotConnection then shotConnection:Disconnect(); shotConnection = nil end
        shotTool = nil
    end
    local function protectedState(character)
        local values = {}
        for _, name in ipairs({"TracerFX", "KillFX", "SkyFX", "KillMsg", "ShotSound"}) do
            values[#values + 1] = "P|" .. name .. "|" .. tostring(LocalPlayer:GetAttribute(name))
        end
        if character then
            values[#values + 1] = "C|CostumeFX|" .. tostring(character:GetAttribute("CostumeFX"))
            for _, item in ipairs(character:GetDescendants()) do
                if not item:FindFirstAncestorWhichIsA("Tool") then
                    if item:IsA("MeshPart") then values[#values + 1] = "M|" .. item.Name .. "|" .. item.MeshId .. "|" .. item.TextureID
                    elseif item:IsA("SpecialMesh") then values[#values + 1] = "H|" .. item.MeshId .. "|" .. item.TextureId
                    elseif item:IsA("Shirt") then values[#values + 1] = "S|" .. item.ShirtTemplate
                    elseif item:IsA("Pants") then values[#values + 1] = "P|" .. item.PantsTemplate
                    elseif item:IsA("ShirtGraphic") then values[#values + 1] = "G|" .. item.Graphic
                    elseif item:IsA("Decal") and item.Name == "face" then values[#values + 1] = "F|" .. item.Texture end
                end
            end
            for _, item in ipairs(character:GetChildren()) do
                if item:IsA("Tool") then
                    for _, name in ipairs({"Weapon", "Mods", "ShotSound"}) do
                        values[#values + 1] = "T|" .. item.Name .. "|" .. name .. "|" .. tostring(item:GetAttribute(name))
                    end
                end
            end
        end
        table.sort(values)
        return table.concat(values, "\n")
    end
    local previewGui, previewConnection, previewHandle
    local transforms = {}
    local function stopTransform(character)
        local state=transforms[character]
        if not state then return end
        transforms[character]=nil
        state.model:Destroy()
        for part,alpha in pairs(state.hidden) do
            if part.Parent and part.LocalTransparencyModifier==1 then part.LocalTransparencyModifier=alpha end
        end
    end
    local function clearTransforms()
        local all={}
        for character in pairs(transforms) do all[#all+1]=character end
        for _,character in ipairs(all) do stopTransform(character) end
    end
    local function skeletonTransform(character)
        if not character or transforms[character] or not folder then return end
        local assets=Replicated:FindFirstChild("FX")
        local death=assets and assets:FindFirstChild("Death")
        local template=death and death:FindFirstChild("SqueletteKill")
        local lower=character:FindFirstChild("LowerTorso")
        if not template or not lower then return end
        local model=template:Clone()
        makeVisualOnly(model)
        local sourceRoot=lower:FindFirstChild("RootRigAttachment")
        local copyRoot=model.LowerTorso:FindFirstChild("RootRigAttachment")
        if not sourceRoot or not copyRoot then model:Destroy();return end
        local scale=math.clamp(lower.Size.Y/model.LowerTorso.Size.Y,0.5,2)
        for _,part in ipairs(model:GetChildren()) do
            if part:IsA("BasePart") then
                part.Size*=scale
                for _,a in ipairs(part:GetChildren()) do if a:IsA("Attachment") then a.Position*=scale end end
            end
        end
        local joints={
            {"UpperTorso","LowerTorso","WaistRigAttachment"},{"Head","UpperTorso","NeckRigAttachment"},
            {"LeftUpperArm","UpperTorso","LeftShoulderRigAttachment"},{"LeftLowerArm","LeftUpperArm","LeftElbowRigAttachment"},{"LeftHand","LeftLowerArm","LeftWristRigAttachment"},
            {"RightUpperArm","UpperTorso","RightShoulderRigAttachment"},{"RightLowerArm","RightUpperArm","RightElbowRigAttachment"},{"RightHand","RightLowerArm","RightWristRigAttachment"},
            {"LeftUpperLeg","LowerTorso","LeftHipRigAttachment"},{"LeftLowerLeg","LeftUpperLeg","LeftKneeRigAttachment"},{"LeftFoot","LeftLowerLeg","LeftAnkleRigAttachment"},
            {"RightUpperLeg","LowerTorso","RightHipRigAttachment"},{"RightLowerLeg","RightUpperLeg","RightKneeRigAttachment"},{"RightFoot","RightLowerLeg","RightAnkleRigAttachment"}}
        local state={model=model,root=lower,offset=CFrame.new(sourceRoot.Position-copyRoot.Position),hidden={},joints={},start=os.clock()}
        for _,joint in ipairs(joints) do
            local child,parent=model:FindFirstChild(joint[1]),model:FindFirstChild(joint[2])
            local sourceChild,sourceParent=character:FindFirstChild(joint[1]),character:FindFirstChild(joint[2])
            local ca=child and child:FindFirstChild(joint[3])
            local pa=parent and parent:FindFirstChild(joint[3])
            local sca=sourceChild and sourceChild:FindFirstChild(joint[3])
            local spa=sourceParent and sourceParent:FindFirstChild(joint[3])
            if ca and pa and sca and spa then
                state.joints[#state.joints+1]={child=child,parent=parent,ca=ca.CFrame:Inverse(),pa=pa.CFrame,sc=sourceChild,sp=sourceParent,sca=sca.CFrame,spa=spa.CFrame}
            end
        end
        for _,v in ipairs(character:GetDescendants()) do
            if v:IsA("BasePart") then state.hidden[v]=v.LocalTransparencyModifier end
        end
        model.Name,model.Parent="CitySkeletonTransform",folder
        transforms[character]=state
    end
    table.insert(extraConnections,RunService.RenderStepped:Connect(function()
        for character,state in pairs(transforms) do
            local hum=character:FindFirstChildOfClass("Humanoid")
            local revived=os.clock()-state.start>0.5 and hum and hum.Health>0 and character:GetAttribute("Downed")~=true
            if not character.Parent or not state.root.Parent or not folder or revived or os.clock()-state.start>45 then
                stopTransform(character)
            else
                state.model.LowerTorso.CFrame=state.root.CFrame*state.offset
                for _,joint in ipairs(state.joints) do
                    if joint.sc.Parent and joint.sp.Parent then
                        local rotation=(joint.sp.CFrame*joint.spa):ToObjectSpace(joint.sc.CFrame*joint.sca).Rotation
                        joint.child.CFrame=joint.parent.CFrame*joint.pa*rotation*joint.ca
                    end
                end
                for part in pairs(state.hidden) do if part.Parent then part.LocalTransparencyModifier=1 end end
            end
        end
    end))
    local function closePreview()
        if previewConnection then previewConnection:Disconnect();previewConnection=nil end
        if type(previewHandle)=="function" then pcall(previewHandle)
        elseif type(previewHandle)=="table" then
            local stop=previewHandle.Stop or previewHandle.stop or previewHandle.Destroy or previewHandle.Cleanup
            if stop then pcall(stop,previewHandle) end
        end
        previewHandle=nil
        if previewGui then previewGui:Destroy();previewGui=nil end
    end
    local activeKillModels = {}
    local function playKillEffect(position, victim)
        if not folder then return end
        local id = Cosmetic.profile
        local defs = optionalModule(Replicated, "KillEffects")
        local config = defs and defs.Effects and defs.Effects[id]
        assert(config, "击杀特效目录不存在：" .. id)
        local source = findPath(Replicated:FindFirstChild("FX"), config.Template)
        if not source then
            local old = Replicated:FindFirstChild("KillFX")
            source = old and old:FindFirstChild(id)
        end
        assert(source, "击杀模板尚未复制：" .. tostring(config.Template))
        local copy = source:Clone()
        local root = copy:IsA("BasePart") and copy or (copy:IsA("Model") and copy.PrimaryPart)
            or copy:FindFirstChildWhichIsA("BasePart", true)
        if not root then copy:Destroy(); error("击杀模板无根部件") end
        local camera = workspace.CurrentCamera
        local distance = camera and (camera.CFrame.Position - position).Magnitude or 0
        local scale = defs.ScaleFor(distance, config)
        local old = root.CFrame
        local target = CFrame.new(position + (config.Offset or Vector3.zero) * scale) * old.Rotation
        local nodes = copy:GetDescendants()
        table.insert(nodes, 1, copy)
        local emitters = {}
        local offsets = {}
        for _, node in ipairs(nodes) do
            for _, tag in ipairs(node:GetTags()) do node:RemoveTag(tag) end
            if node:IsA("BasePart") then
                offsets[node] = old:ToObjectSpace(node.CFrame)
                node.Anchored, node.CanCollide, node.CanTouch, node.CanQuery, node.CastShadow = true, false, false, false, false
            elseif node:IsA("LuaSourceContainer") or node:IsA("JointInstance") or node:IsA("Constraint")
                or node:IsA("WeldConstraint") or node:IsA("BodyMover") or node:IsA("Sound") then
                node:Destroy()
            end
        end
        for _, node in ipairs(nodes) do
            if node:IsA("BasePart") then
                local offset = offsets[node]
                node.Size = node.Size * scale
                node.CFrame = target * (offset.Rotation + offset.Position * scale)
            elseif node:IsA("Attachment") then node.Position = node.Position * scale
            elseif node:IsA("ParticleEmitter") then
                local points = {}
                for i, point in ipairs(node.Size.Keypoints) do
                    points[i] = NumberSequenceKeypoint.new(point.Time, point.Value * scale, point.Envelope * scale)
                end
                node.Size = NumberSequence.new(points)
                node.Speed = NumberRange.new(node.Speed.Min * scale, node.Speed.Max * scale)
                node.Acceleration = node.Acceleration * scale
                emitters[#emitters + 1] = {node = node, enabled = node.Enabled}
                node.Enabled = false
            elseif node:IsA("Beam") then node.Width0 *= scale; node.Width1 *= scale
            elseif node:IsA("Light") then node.Range = math.min(60, node.Range * scale) end
        end
        applySecret(copy)
        copy.Name, copy.Parent = "UrbanKill_" .. id, folder
        while #activeKillModels >= 6 do local oldModel = table.remove(activeKillModels, 1); if oldModel.Parent then oldModel:Destroy() end end
        activeKillModels[#activeKillModels + 1] = copy
        if config.Sound and Cosmetic.shotSounds then
            local sound = Instance.new("Sound")
            sound.SoundId = "rbxassetid://" .. tostring(config.Sound)
            local factor = type(defs.SoundVolumeFor) == "function" and defs.SoundVolumeFor(distance, false, config) or 1
            sound.Volume, sound.TimePosition = (config.Volume or 1) * factor, config.SoundStart or 0
            sound.RollOffMinDistance, sound.RollOffMaxDistance = config.SoundNear or 20, config.SoundFar or 250
            sound.Parent = root
            sound:Play()
        end
        local duration = 3
        for _, entry in ipairs(emitters) do
            local node = entry.node
            local delay = math.clamp(tonumber(node:GetAttribute("EmitDelay")) or 0, 0, 8)
            local count = tonumber(node:GetAttribute("EmitCount"))
            if count == nil then count = entry.enabled and 10 or 0 end
            duration = math.max(duration, delay + node.Lifetime.Max + 0.3)
            if count > 0 then
                task.delay(delay, function()
                    if copy.Parent and node.Parent then node:Emit(math.clamp(math.floor(count), 0, 200)) end
                end)
            end
        end
        Debris:AddItem(copy, math.clamp(duration, 5, 20))
        Cosmetic.killPreviews = (Cosmetic.killPreviews or 0) + 1
        if id == "Skeleton" and victim then skeletonTransform(victim) end
    end
    function Cosmetic.previewKill()
        assert(Cosmetic.enabled,"请先开启本地美化")
        local camera=workspace.CurrentCamera
        local pos=camera.CFrame.Position+camera.CFrame.LookVector*12
        playKillEffect(pos)
        if Cosmetic.profile=="Skeleton" then
            local assets=Replicated:FindFirstChild("FX")
            local template=assets and assets:FindFirstChild("Death") and assets.Death:FindFirstChild("SqueletteKill")
            if template then
                local dummy=template:Clone()
                makeVisualOnly(dummy)
                dummy.Name,dummy.Parent="CityTransformPreview",folder
                dummy:PivotTo(CFrame.new(pos))
                skeletonTransform(dummy)
                Debris:AddItem(dummy,5)
            end
        end
    end
    function Cosmetic.previewScreen(context)
        closePreview()
        context = type(context) == "table" and context or {}
        local messages = optionalModule(Replicated, "KillMessages")
        local messageId = profiles[Cosmetic.profile].message
        local entry = messages and messages.ById and messages.ById[messageId]
        assert(entry, "击杀屏幕目录缺失：" .. tostring(messageId))
        local playerGui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local source = game:GetService("StarterGui"):FindFirstChild("DeathScreen")
            or (playerGui and playerGui:FindFirstChild("DeathScreen"))
        assert(source and source:FindFirstChild("Bandeau"), "DeathScreen.Bandeau 尚未复制")
        previewGui = Instance.new("ScreenGui")
        previewGui.Name, previewGui.ResetOnSpawn, previewGui.IgnoreGuiInset = "UrbanPackPreview", false, true
        previewGui.DisplayOrder, previewGui.Parent = 120, playerGui
        local root = source.Bandeau:Clone()
        for _, node in ipairs(root:GetDescendants()) do
            if node:IsA("LuaSourceContainer") then node:Destroy()
            elseif node:IsA("Sound") then node:Stop() end
        end
        root.AnchorPoint, root.Position, root.Size = Vector2.new(0.5, 0.5), UDim2.fromScale(0.5, 0.5), UDim2.fromScale(1, 0.42)
        root.Visible, root.Parent = true, previewGui
        local killer = context.killer or LocalPlayer.DisplayName
        local textLabel = root:FindFirstChild("Text")
        local formatted = messages.Format(messageId, killer, messages.LocalLang(), function(name)
            return string.format('<font color="#%s">%s</font>', entry.color:ToHex(), messages.Escape(name))
        end)
        if textLabel then textLabel.RichText, textLabel.Text = true, formatted end
        local themes = root:FindFirstChild("Themes")
        local theme = themes and themes:FindFirstChild(entry.theme)
        assert(theme, "屏幕主题缺失：" .. tostring(entry.theme))
        for _, node in ipairs(themes:GetChildren()) do if node:IsA("GuiObject") then node.Visible = node == theme end end
        for _, node in ipairs(root:GetChildren()) do
            if node:IsA("GuiObject") and node.Name:sub(1, 5) == "Liser" then node.BackgroundColor3 = entry.color end
        end
        local dossier = theme:FindFirstChild("Dossier", true)
        local dossierMode = dossier ~= nil and (entry.theme == "Agent" or theme:GetAttribute("Dossier"))
        if dossierMode then
            local animator = optionalModule(Replicated, "DossierKillScreen")
            assert(animator and type(animator.Play) == "function", "DossierKillScreen.Play 不可用")
            dossier.Parent, dossier.AnchorPoint = previewGui, Vector2.new(0.5, 0.5)
            dossier.Position, dossier.Size, dossier.Visible = UDim2.fromScale(0.5, 0.5), UDim2.fromScale(0.96, 0.94), true
            root.Visible = false
            previewHandle = animator.Play(dossier, {
                victim = context.victim or LocalPlayer.DisplayName,
                victimId = context.victimId or LocalPlayer.UserId,
                accountAge = context.accountAge or LocalPlayer.AccountAge,
                killer = killer, weapon = context.weapon or weaponId(gunSource), sons = Cosmetic.shotSounds,
                typed = messages.Format(messages.DEFAULT, killer, messages.LocalLang()), message = formatted,
            })
            Cosmetic.assetStatus.killScreen = "BlewCover / DossierKillScreen 已播放"
        end
        local animated = {}
        if not dossierMode then
            for index, node in ipairs(theme:GetDescendants()) do
                if node:IsA("ImageLabel") or node:IsA("ImageButton") then
                    animated[#animated + 1] = {object = node, rotation = node.Rotation, position = node.Position,
                        alpha = node.ImageTransparency, spin = tonumber(node:GetAttribute("Spin")) or 0,
                        rise = tonumber(node:GetAttribute("Rise")) or 0, twinkle = node:GetAttribute("Twinkle"), phase = index * 0.71}
                elseif node:IsA("Sound") and Cosmetic.shotSounds then
                    task.delay(tonumber(node:GetAttribute("Delai")) or 0, function() if node.Parent then node:Play() end end)
                end
            end
        end
        local elapsed = 0
        previewConnection = RunService.RenderStepped:Connect(function(dt)
            elapsed += dt
            for _, entry in ipairs(animated) do
                local node = entry.object
                if node.Parent then
                    node.Rotation = entry.rotation + elapsed * entry.spin
                    if entry.twinkle then node.ImageTransparency = entry.alpha + (1 - entry.alpha) * (math.sin(elapsed * 2 + entry.phase) * 0.5 + 0.5) end
                    if entry.rise > 0 then node.Position = UDim2.new(entry.position.X.Scale, entry.position.X.Offset, 1.3 - (elapsed * entry.rise + entry.phase) % 1 * 1.6, 0) end
                end
            end
            if elapsed > 8 then closePreview() end
        end)
        local close = Instance.new("TextButton")
        close.Name, close.Text, close.TextSize = "Close", "关闭预览", 16
        close.Size, close.Position = UDim2.fromOffset(112, 40), UDim2.new(1, -124, 0, 12)
        close.BackgroundColor3, close.TextColor3, close.ZIndex, close.Parent = Color3.fromRGB(22, 27, 38), Color3.new(1, 1, 1), 100, previewGui
        close.Activated:Connect(closePreview)
    end
    local function showFeed(victimName)
        local playerGui=LocalPlayer:FindFirstChildOfClass("PlayerGui")
        local feed=playerGui and playerGui:FindFirstChild("KillFeed")
        local holder=feed and feed:FindFirstChild("Frame")
        local template=holder and holder:FindFirstChild("Frame1")
        local styles=feed and feed:FindFirstChild("Styles")
        if not template or not styles then return end
        local lineModule=(require :: any)(Replicated:FindFirstChild("KillFeedLine"))
        local messages=(require :: any)(Replicated:FindFirstChild("KillMessages"))
        local style=styles:FindFirstChild(Cosmetic.profile)
        local line=lineModule.Build(template,messages.Escape(LocalPlayer.DisplayName),messages.Escape(victimName),style)
        line.row.Name,line.row.Parent,line.row.Visible="CityLocalFeed",holder,true
        line.fit()
        lineModule.Enter(line)
        task.delay(4,function()
            if line.row.Parent then lineModule.Leave(line);Debris:AddItem(line.row,1) end
        end)
        if folder then
            local connection
            connection=folder.Destroying:Connect(function() connection:Disconnect();line.row:Destroy() end)
            task.delay(6,function() if connection.Connected then connection:Disconnect() end end)
        end
    end
    function Cosmetic.previewFeed() showFeed("Preview") end
    Cosmetic.closePreview=closePreview
    local killRemote=Replicated:FindFirstChild("Remotes") and Replicated.Remotes:FindFirstChild("KillFeed")
    if killRemote then table.insert(extraConnections,killRemote.OnClientEvent:Connect(function(data)
        if not Cosmetic.enabled or not Cosmetic.killEffects or type(data)~="table" or tonumber(data.k)~=LocalPlayer.UserId then return end
        local ok,err=pcall(function()
            local victim=Players:GetPlayerByUserId(tonumber(data.v) or 0)
            local root=victim and victim.Character and victim.Character:FindFirstChild("HumanoidRootPart")
            if root then playKillEffect(root.Position,victim.Character) end
            showFeed(tostring(data.vn or "Player"))
            if Cosmetic.screenOnKill then
                Cosmetic.previewScreen({victim = data.vn or "Player", victimId = tonumber(data.v),
                    accountAge = victim and victim.AccountAge, weapon = weaponId(gunSource), killer = LocalPlayer.DisplayName})
            end
        end)
        if not ok then Cosmetic.lastError=tostring(err) end
    end)) end

    local function cleanup()
        closePreview()
        destroyTracker()
        table.clear(activeKillModels)
        lastGunSignature, nextGunRetry = nil, 0
        clearTransforms()
        disconnectShot()
        clearGroup("body"); clearGroup("gun")
        if folder then folder:Destroy() end
        folder, bodyModel, gunModel, bodySource, gunSource = nil, nil, nil, nil, nil
        bodyParts = {}
    end
    local function handleError(message)
        Cosmetic.enabled, Cosmetic.lastError = false, tostring(message)
        cleanup()
        if UI.moonToggle then UI.moonToggle:Set(false) end
        Cosmetic.status = "加载失败，已还原显示"
        Library:Notification("套装美化：" .. tostring(message), 4, Library.Theme.Accent)
    end
    function Cosmetic.refresh()
        if not Cosmetic.enabled or Cosmetic.stopped then return end
        if folder and not folder.Parent then cleanup() end
        if not folder then
            folder = Instance.new("Folder")
            folder.Name, folder.Parent = "CityCosmeticsLocal", workspace.CurrentCamera or workspace
        end
        local character = LocalPlayer.Character
        local rigRoot = character and (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso"))
        if character and (not rigRoot or not rigRoot:IsA("BasePart") or not character:FindFirstChildOfClass("Humanoid")) then
            if bodySource ~= character then cleanup() end
            Cosmetic.status = "等待角色骨架加载"
            return
        end
        local originalState
        local bodyChanged = character ~= bodySource or not bodyModel or not bodyModel.Parent
        if character and not bodyChanged then
            for name, part in pairs(bodyParts) do
                if character:FindFirstChild(name) ~= part then bodyChanged = true; break end
            end
            if not bodyChanged then
                for _, part in ipairs(character:GetChildren()) do
                    if part:IsA("BasePart") and bodyNames[part.Name] and bodyParts[part.Name] ~= part then bodyChanged = true; break end
                end
            end
        end
        if character and bodyChanged then originalState = protectedState(character); buildBody(character)
        elseif not character and bodySource then
            clearGroup("body")
            if bodyModel then bodyModel:Destroy() end
            bodyModel, bodySource = nil, nil
        end
        local visual = character and registry[character]
        if visual and not visual.Parent then visual = nil end
        local currentTool = character and character:FindFirstChildOfClass("Tool")
        local signature = weaponId(visual) .. "|" .. tostring(currentTool and currentTool:GetAttribute("Mods") or "")
        local retryAgent = Cosmetic.profile == "Agent" and weaponId(visual) == "G36" and not gunModel and os.clock() >= nextGunRetry
        if visual ~= gunSource or signature ~= lastGunSignature or (gunModel and not gunModel.Parent) or retryAgent then
            originalState = originalState or protectedState(character)
            lastGunSignature = signature
            local ok, err = pcall(buildGun, visual)
            if not ok then
                clearGroup("gun")
                if gunModel then gunModel:Destroy() end
                gunModel = nil
                nextGunRetry = os.clock() + 2
                Cosmetic.assetStatus.gunModel = "单项失败，已保留原枪：" .. tostring(err)
            end
        end
        local trackerOK, trackerError = pcall(updateAgentTracker)
        if not trackerOK then
            destroyTracker()
            Cosmetic.assetStatus.tracker = "进度显示暂停：" .. tostring(trackerError)
        end
        local tool = character and character:FindFirstChildOfClass("Tool")
        if tool ~= shotTool then
            disconnectShot()
            shotTool = tool
            if tool then shotConnection = tool:GetAttributeChangedSignal("ShotFX"):Connect(function()
                local ok, err = pcall(localShot)
                if not ok then Cosmetic.lastError = tostring(err) end
            end) end
        end
        if character then
            for _, item in ipairs(character:GetChildren()) do
                if item:IsA("Accessory") then
                    for _, part in ipairs(item:GetDescendants()) do if part:IsA("BasePart") then hide(part, "body") end end
                end
            end
        end
        if originalState and LocalPlayer.Character == character then
            Cosmetic.sourceUnchanged = protectedState(character) == originalState
            assert(Cosmetic.sourceUnchanged, "原角色或武器状态发生变化，已停止美化")
        end
        Cosmetic.status = character and (profiles[Cosmetic.profile].label .. (Cosmetic.profile == "Skeleton" and (" / " .. Cosmetic.variant) or Cosmetic.profile == "Agent" and (" / " .. Cosmetic.agentColor) or "") .. " 本地显示已应用") or "等待角色生成"
    end
    Cosmetic.assetStatusReport = function() return Cosmetic.assetStatus end
    function Cosmetic.getDiagnostics()
        return {version = Cosmetic.version, profile = Cosmetic.profile, variant = Cosmetic.variant, enabled = Cosmetic.enabled, status = Cosmetic.status,
            sourceUnchanged = Cosmetic.sourceUnchanged, applications = Cosmetic.applications, agentColor = Cosmetic.agentColor, secretBlack = Cosmetic.secretBlack, assets = Cosmetic.assetStatus,
            shots = Cosmetic.shots, error = Cosmetic.lastError}
    end
    function Cosmetic.setEnabled(value)
        if Cosmetic.stopped then return end
        if value == true then
            local previous = CityEnv.CityActiveCosmeticOwner
            if previous and previous ~= Cosmetic and type(previous.setEnabled) == "function" then pcall(previous.setEnabled, false) end
            CityEnv.CityActiveCosmeticOwner = Cosmetic
        elseif CityEnv.CityActiveCosmeticOwner == Cosmetic then CityEnv.CityActiveCosmeticOwner = nil end
        Cosmetic.enabled = value == true
        note("toggle", "cosmetic=" .. tostring(Cosmetic.enabled) .. ":" .. Cosmetic.profile)
        if not Cosmetic.enabled then cleanup(); Cosmetic.status = "已关闭"; return end
        local ok, err = pcall(function()
            local function load(name)
                local module = weapons and weapons:FindFirstChild(name)
                assert(module, "显示模块缺失：" .. name)
                local success, result = pcall(require, module)
                assert(success, tostring(result))
                return result
            end
            catalog, registry, effects, poignee = load("ModCatalog"), load("VisualRegistry"), load("Effects"), load("Poignee")
            local profile = profiles[Cosmetic.profile]
            local styleOK, style = pcall(effects.TracerStyle, Cosmetic.profile)
            moonStyle = styleOK and style or nil
            moonSound = catalog.ShotSounds and catalog.ShotSounds[Cosmetic.profile]
            if Cosmetic.profile == "Agent" then resolveAgentAssets()
            else assert(moonStyle and moonSound, "商城套装效果未就绪") end
            if profile.skin then assert(catalog.Skins[profile.skin], "商城枪械涂装未就绪") end
            look.color, look.material, look.noHead = profile.color, Enum.Material.Neon, true
            for _,display in ipairs(Collection:GetTagged("VitrineSunMoon")) do
                local model = display:FindFirstChild(Cosmetic.profile)
                local torso = model and (model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso"))
                if torso and torso:IsA("BasePart") then
                    local head = model:FindFirstChild("Head")
                    look.color, look.material = torso.Color, torso.Material
                    look.noHead = not head or head.Transparency >= 1
                    break
                end
            end
            if Cosmetic.profile ~= "Skeleton" and Cosmetic.profile ~= "Agent" then
                assert(Replicated:FindFirstChild("CostumeFX") and Replicated.CostumeFX:FindFirstChild(Cosmetic.profile), "角色特效资源未就绪")
            end
            Cosmetic.lastError = nil
            Cosmetic.refresh()
        end)
        if not ok then handleError(err) end
    end
    function Cosmetic.stop()
        if Cosmetic.stopped then return end
        if CityEnv.CityActiveCosmeticOwner == Cosmetic then CityEnv.CityActiveCosmeticOwner = nil end
        Cosmetic.enabled, Cosmetic.stopped = false, true
        cleanup()
        RunService:UnbindFromRenderStep("CityCosmeticsLocal")
    end
    function Cosmetic.select(profile, variant)
        if not profiles[profile] then return end
        local enabled = Cosmetic.enabled
        cleanup()
        Cosmetic.profile, Cosmetic.variant = profile, variant or Cosmetic.variant
        Cosmetic.assetStatus = {}
        note("pack", profile .. ":" .. (profile == "Agent" and Cosmetic.agentColor or Cosmetic.variant))
        if UI.agentColor then UI.agentColor:SetVisibility(profile == "Agent") end
        if UI.agentTheme then UI.agentTheme:SetVisibility(profile == "Agent") end
        if UI.agentTracker then UI.agentTracker:SetVisibility(profile == "Agent") end
        if UI.skeletonColor then
            if profile ~= "Skeleton" then UI.skeletonColor:SetOpen(false) end
            UI.skeletonColor:SetVisibility(profile == "Skeleton")
        end
        Cosmetic.setEnabled(enabled)
    end
    local moonSection = cosmeticPage:Section({Name = "商城套装 / 本地显示", Side = 1})
    moonSection:Dropdown({Name = "套装", Flag = "cityPackV3", Items = {"月亮 MOON", "太阳 SUN", "骷髅 SKELETON", "SECRET AGENT PACK"}, Default = "月亮 MOON", Multi = false,
        Callback = function(v) Cosmetic.select(v == "SECRET AGENT PACK" and "Agent" or v == "太阳 SUN" and "Sun" or v == "骷髅 SKELETON" and "Skeleton" or "Moon") end})
    UI.skeletonColor = moonSection:Dropdown({Name = "骷髅颜色", Flag = "citySkeletonColor", Items = {"Bone", "Moss", "Red", "Black", "Pearl", "Ember", "Gold"}, Default = "Bone", Multi = false,
        Callback = function(v) Cosmetic.select(Cosmetic.profile, v) end})
    UI.skeletonColor:SetVisibility(Cosmetic.profile == "Skeleton")
    UI.agentColor = moonSection:Dropdown({Name = "特工配色", Flag = "cityAgentColorV5", Items = {"Black", "White", "Red", "Brown", "Pinstripe"}, Default = "Black", Multi = false,
        Callback = function(v) Cosmetic.agentColor = v; if Cosmetic.profile == "Agent" then Cosmetic.select("Agent") end end})
    UI.agentColor:SetVisibility(Cosmetic.profile == "Agent")
    UI.agentTheme = moonSection:Toggle({Name = "特工暗色特效", Flag = "cityAgentSecretV6", Default = false,
        Callback = function(v) Cosmetic.secretBlack = v; if Cosmetic.enabled and Cosmetic.profile == "Agent" then Cosmetic.select("Agent") end end})
    UI.agentTracker = moonSection:Toggle({Name = "特工击杀进度（只读）", Flag = "cityAgentTrackerV6", Default = true,
        Callback = function(v) Cosmetic.trackerEnabled = v; if not v then destroyTracker() end end})
    UI.agentTheme:SetVisibility(Cosmetic.profile == "Agent")
    UI.agentTracker:SetVisibility(Cosmetic.profile == "Agent")
    UI.moonToggle = moonSection:Toggle({Name = "开启本地美化", Flag = "cityPackEnabledV3", Default = false, Callback = Cosmetic.setEnabled})
    moonSection:Toggle({Name = "自身击杀本地特效", Flag = "cityLocalKillFX", Default = true, Callback = function(v) Cosmetic.killEffects = v end})
    moonSection:Label({Name = "太阳：SolarWind / 火焰 / 曳光 / 枪声"})
    moonSection:Label({Name = "骷髅：七色外观 / 曳光 / 枪声 / 播报"})
    moonSection:Label({Name = "特工：五配色 / G36 整枪 / 原生曳光 / 档案屏幕"})
    local audioSection = cosmeticPage:Section({Name = "特效与声音", Side = 2})
    audioSection:Toggle({Name = "本地曳光与枪口特效", Flag = "cityLocalShotFXV6", Default = true, Callback = function(v) Cosmetic.shotEffects = v end})
    audioSection:Toggle({Name = "套装声音", Flag = "cityLocalSoundsV6", Default = true, Callback = function(v) Cosmetic.shotSounds = v end})
    audioSection:Toggle({Name = "击杀后展示屏幕（遮挡视野）", Flag = "cityLocalScreenV6", Default = false, Callback = function(v) Cosmetic.screenOnKill = v end})
    local moonInfo = cosmeticPage:Section({Name = "套装预览", Side = 2})
    UI.moonStatus = moonInfo:Label({Name = "状态：已关闭"})
    UI.assetLabel = moonInfo:Label({Name = "资源：选择套装后检查"})
    local function preview(fn)
        local ok,err = pcall(fn)
        if not ok then closePreview();Cosmetic.lastError=tostring(err);Library:Notification(tostring(err),4,Library.Theme.Accent) end
    end
    moonInfo:Button({Name = "预览击杀特效", Callback = function() preview(Cosmetic.previewKill) end})
    moonInfo:Button({Name = "预览击杀屏幕", Callback = function() preview(Cosmetic.previewScreen) end})
    moonInfo:Button({Name = "预览击杀播报", Callback = function() preview(Cosmetic.previewFeed) end})
    moonInfo:Button({Name = "关闭屏幕预览", Callback = closePreview})
    moonInfo:Label({Name = "重生 / 换枪自动应用；关闭恢复外观"})
    moonInfo:Label({Name = "击杀屏幕供本机预览；不改变商城库存"})
    local elapsed = 0
    table.insert(extraConnections, RunService.Heartbeat:Connect(function(dt)
    if setthreadidentity then setthreadidentity(8) end
        elapsed = elapsed + dt
        if elapsed < 0.25 then return end
        elapsed = 0
        if Cosmetic.enabled then
            local ok, err = pcall(Cosmetic.refresh)
            if not ok then handleError(err) end
        end
        if UI.moonToggle and UI.moonToggle.Value ~= Cosmetic.enabled then UI.moonToggle:Set(Cosmetic.enabled) end
        UI.moonStatus:SetText("状态：" .. Cosmetic.status)
        if UI.assetLabel then
            local items = {}
            for key, value in pairs(Cosmetic.assetStatus) do items[#items + 1] = key .. "=" .. tostring(value) end
            table.sort(items)
            UI.assetLabel:SetText("资源：" .. (#items > 0 and table.concat(items, " / ") or "按需加载"))
        end
    end))
    local moveParts, moveFrames = {}, {}
    RunService:BindToRenderStep("CityCosmeticsLocal", Enum.RenderPriority.Last.Value - 1, function(dt)
        if not Cosmetic.enabled or Cosmetic.stopped then return end
        local ok, err = pcall(function()
            local camera = workspace.CurrentCamera
            if folder and camera and folder.Parent ~= camera then folder.Parent = camera end
            local head = bodySource and bodySource:FindFirstChild("Head")
            local near = camera and head and (camera.CFrame.Position - head.Position).Magnitude < 1.6
            local bodyHidden = near or (clientState and (clientState.Scoped or clientState.Spectating))
            local gunHidden = clientState and clientState.Scoped
            table.clear(moveParts); table.clear(moveFrames)
            for _, link in ipairs(links) do
                if link.source and link.source.Parent and link.copy.Parent then
                    local cf = link.source.CFrame * link.offset
                    if link.spin and link.spin ~= 0 then
                        link.phase = (link.phase or 0) + link.spin * math.min(dt, 0.05)
                        cf = cf * CFrame.Angles(0, link.phase, 0)
                    end
                    moveParts[#moveParts + 1], moveFrames[#moveFrames + 1] = link.copy, cf
                    local alpha = (link.group == "body" and bodyHidden or link.group == "gun" and gunHidden) and 1 or 0
                    if link.copy.LocalTransparencyModifier ~= alpha then link.copy.LocalTransparencyModifier = alpha end
                    if not link.effect then hide(link.source, link.group) end
                end
            end
            if #moveParts > 0 then workspace:BulkMoveTo(moveParts, moveFrames, Enum.BulkMoveMode.FireCFrameChanged) end
            for part, state in pairs(hidden) do if part.Parent then hide(part, state.group) end end
            for _, node in ipairs(effectNodes) do
                if node.object.Parent then node.object.Enabled = node.enabled and not (node.group == "body" and bodyHidden or node.group == "gun" and gunHidden) end
            end
        end)
        if not ok then handleError(err) end
    end)
end


controls:Button({Name = "保存功能时间线", Callback = function() Combat.persistAudit(); Library:Notification(Combat.auditPath or "等待本地写入结果", 4, Library.Theme.Accent) end})
controls:Label({Name = "新版运行日志：CityAudit 中按会话保存"})
local visualSection = settingsPage:Section({Name = "环境显示", Side = 1})
UI.nightToggle = visualSection:Toggle({Name = "夜视", Flag = "cityNightVision", Default = false,
    Callback = Combat.setNightVision})
local statusSection = overviewPage:Section({Name = "运行状态", Side = 1})
UI.deviceLabel = statusSection:Label({Name = "设备：检测中"})
UI.triggerLabel = statusSection:Label({Name = "触发：待机"})
UI.espLabel = statusSection:Label({Name = "ESP：准备中"})
UI.adapterLabel = statusSection:Label({Name = "武器适配：未开启"})
UI.errorLabel = statusSection:Label({Name = "最近错误：无"})
UI.targetLabel = statusSection:Label({Name = "选敌：等待触发"})
statusSection:Label({Name = "已删除无后座与无散布；旧配置不再加载这两项"})
local appearance = settingsPage:Section({Name = "外观与布局", Side = 2})
UI.panelScale = 1
local panelScale = Library:Create("UIScale", {Parent = Window.Items.Outline.Instance, Scale = 1})
local function styleSection(item)
    local frame, title, content = item.Items.Section.Instance, item.Items.Text.Instance, item.Items.Content.Instance
    Library:Create("UICorner", {Parent = frame, CornerRadius = UDim.new(0, 8)})
    title.Position, title.Size = UDim2.fromOffset(12, 10), UDim2.new(1, -24, 0, 20)
    title.AutomaticSize, title.BackgroundTransparency = Enum.AutomaticSize.None, 1
    title.TextSize, title.TextColor3 = 15, Library.Theme.Accent
    content.Position, content.Size = UDim2.fromOffset(12, 39), UDim2.new(1, -24, 0, 0)
    local list = content:FindFirstChildOfClass("UIListLayout")
    if list then list.Padding = UDim.new(0, 10) end
end
local function fitPanel(viewOverride)
    local camera = workspace.CurrentCamera
    if not camera or UI.stopped then return end
    local view = typeof(viewOverride) == "Vector2" and viewOverride or camera.ViewportSize
    local scale = math.clamp(UI.panelScale, 0.65, 1.2)
    if view.Y < 500 then scale = math.min(scale, math.clamp(view.Y / 470, 0.65, 1)) end
    local width = math.min(740, math.max(180, view.X - 24) / scale)
    local height = math.min(620, math.max(160, view.Y - 32) / scale)
    panelScale.Instance.Scale = scale
    local outline = Window.Items.Outline.Instance
    outline.AnchorPoint = Vector2.new(0.5, 0.5)
    outline.Position, outline.Size = UDim2.fromScale(0.5, 0.5), UDim2.fromOffset(width, height)
    UI.compact = width < 610
    for _, tab in ipairs(Window.Pages) do
        tab.Items.RightColumn.Instance.Visible = not UI.compact
        for _, item in ipairs(tab.Sections or {}) do
            item.Items.Section.Instance.Parent = tab.ColumnsData[UI.compact and 1 or item.Side].Instance
        end
    end
end
UI.fitPanel = fitPanel
appearance:Slider({Name = "界面缩放", Flag = "cityPanelScale", Min = 65, Max = 120, Default = 100,
    Callback = function(v) UI.panelScale = v / 100; fitPanel() end})
appearance:Button({Name = "面板居中", Callback = fitPanel})
appearance:Label({Name = "窄屏自动单列；各列可独立滚动"})
appearance:Label({Name = "菜单展开时 ESP 仍保持显示"})
controls:Button({Name = "关闭面板", Callback = function() Window:SetOpen(false) end})
controls:Button({Name = "导出本地诊断", Callback = function()
    local report = {place = game.PlaceId, version = game.PlaceVersion, device = Combat.device,
        moon = UI.cosmetics and UI.cosmetics.getDiagnostics(),
        trigger = Combat.activationReason, aimError = Combat.lastError, espError = ESP.lastError,
        espFrameMs = ESP.frameMs, espAverageMs = ESP.averageMs, controllerVersion = Combat.controllerVersion,
        touch = Combat.touchDiagnostics,
        shakeCalls = Combat.shakeCalls, acquisition = Combat.acquisitionReason, acquisitionStats = Combat.acquisitionStats, events = Combat.diagnostics}
    local ok, err = pcall(function()
        writefile(Library.Directory .. "/city-diagnostics.json", game:GetService("HttpService"):JSONEncode(report))
    end)
    Library:Notification(ok and "已导出 city-diagnostics.json" or tostring(err), 4, Library.Theme.Accent)
end})
local headerStatus = Library:Create("TextLabel", {Parent = Window.Items.Background.Instance,
    Name = "CityStatus", BackgroundTransparency = 1, Text = "READY", TextSize = 12,
    FontFace = Library.Font, TextColor3 = Library.Theme["Inactive Text"], TextXAlignment = Enum.TextXAlignment.Right,
    Position = UDim2.new(1, -174, 0, 14), Size = UDim2.fromOffset(126, 20)})
local minimize = Library:Create("TextButton", {Parent = Window.Items.Background.Instance,
    Name = "Minimize", BackgroundColor3 = Library.Theme.Element, Text = "-", TextSize = 22,
    TextColor3 = Library.Theme.Text, FontFace = Library.Font, AutoButtonColor = false,
    Position = UDim2.new(1, -42, 0, 10), Size = UDim2.fromOffset(28, 28), BorderSizePixel = 0})
Library:Create("UICorner", {Parent = minimize.Instance, CornerRadius = UDim.new(0, 7)})
table.insert(extraConnections, minimize.Instance.Activated:Connect(function() Window:SetOpen(false) end))
local reasons = {disabled = "已关闭", idle = "等待开火 / 开镜", menu = "菜单或输入中", focus = "窗口失焦",
    weapon = "等待可用武器", fire = "开火触发", scope = "开镜触发"}
local statusElapsed = 0
table.insert(extraConnections, RunService.Heartbeat:Connect(function(dt)
    if setthreadidentity then setthreadidentity(8) end
    statusElapsed = statusElapsed + dt
    if statusElapsed < 0.25 then return end
    statusElapsed = 0
    local device = Combat.device == "Touch" and "触屏" or "键鼠"
    UI.deviceLabel:SetText("设备：" .. device)
    UI.triggerLabel:SetText("触发：" .. (reasons[Combat.activationReason] or "待机"))
    local rejection = {}
    for key, count in pairs(Combat.acquisitionStats) do rejection[#rejection + 1] = key .. ":" .. count end
    table.sort(rejection)
    UI.targetLabel:SetText("选敌：" .. Combat.acquisitionReason .. (#rejection > 0 and (" / " .. table.concat(rejection, " ")) or ""))
    UI.espLabel:SetText(string.format("ESP：%d 人 / %d 框 / %d 名字", ESP.visible + ESP.blocked, ESP.boxCount, ESP.labels))
    UI.adapterLabel:SetText("武器适配：" .. (Combat.noShake and "镜头防抖已开启" or "未开启"))
    local message = Combat.lastError or ESP.lastError or (UI.cosmetics and UI.cosmetics.lastError)
    UI.errorLabel:SetText("最近错误：" .. (message and tostring(message):sub(1, 70) or "无"))
    headerStatus.Instance.Text = device .. "  /  " .. (Combat.enabled and "AIM ON" or "READY")
    if UI.shakeToggle.Value ~= Combat.noShake then UI.shakeToggle:Set(Combat.noShake) end
end))
table.insert(extraConnections, (game:GetService("GuiService") :: any).ErrorMessageChanged:Connect(function(message)
    if message and tostring(message) ~= "" then note("disconnect", message) end
end))
local viewportConnection
local function watchCamera()
    if viewportConnection then viewportConnection:Disconnect() end
    local camera = workspace.CurrentCamera
    if camera then viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(fitPanel) end
    fitPanel()
end
table.insert(extraConnections, workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera))
for _, item in ipairs({Window.Items.Outline, Window.Items.Outline2, Window.Items.Background}) do
    Library:Create("UICorner", {Parent = item.Instance, CornerRadius = UDim.new(0, 12)})
end
local sectionOrder = { ["运行状态"] = 1, ["快捷操作"] = 2, ["按住触发"] = 1, ["目标与跟随"] = 2, ["位置与预判"] = 3, ["镜头稳定"] = 4, ["人物绘制"] = 1, ["名字与密度"] = 2 }
for _, tab in ipairs(Window.Pages) do
    for index, item in ipairs(tab.Sections or {}) do
        styleSection(item)
        item.Items.Section.Instance.LayoutOrder = sectionOrder[item.Name] or index
    end
    for _, column in ipairs(tab.ColumnsData) do
        column.Instance.ScrollBarThickness = 3
        column.Instance.ScrollBarImageColor3 = Library.Theme.Accent
        local list = column.Instance:FindFirstChildOfClass("UIListLayout")
        if list then list.Padding = UDim.new(0, 14) end
    end
end
function Combat.cleanupExtras()
    if UI.cosmetics then UI.cosmetics.stop() end
    Combat.setNightVision(false)
    for _, connection in ipairs(extraConnections) do connection:Disconnect() end
    if viewportConnection then viewportConnection:Disconnect() end
    if Combat.cleanupTouch then Combat.cleanupTouch() end
end
overviewPage:Turn()
watchCamera()
note("lifecycle", "v5_ready")

print("CITY v5.1 ready: hook removals, range acquisition diagnostics, Agent pack, reorganized mobile UI")
