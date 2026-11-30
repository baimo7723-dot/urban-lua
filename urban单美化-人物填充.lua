-- URBAN standalone appearance, Fluent edition.
local CityEnv = (type(getgenv) == "function" and getgenv()) or _G
local old = CityEnv.CityUrbanCosmetics
if old and type(old.stop) == "function" then pcall(old.stop) end
if not game:IsLoaded() then game.Loaded:Wait() end
local Players, RunService = game:GetService("Players"), game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
assert(LocalPlayer, "请进入游戏后运行")
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui", 15)
assert(PlayerGui, "PlayerGui 尚未加载")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local weapons = ReplicatedStorage:WaitForChild("Weapons", 15)
assert(weapons, "当前游戏缺少套装显示模块")
local clientState
local stateModule = weapons:FindFirstChild("ClientState")
if stateModule then
    local ok, value = pcall(require, stateModule)
    if ok and type(value) == "table" then clientState = value end
end
local UI: any = {stopped = false, events = {}, version = 7.1}
local extraConnections = {}
local function listen(signal, callback)
    local connection = signal:Connect(callback)
    extraConnections[#extraConnections + 1] = connection
    return connection
end
local function note(kind, message)
    UI.events[#UI.events + 1] = {timestamp = os.time(), kind = kind, message = tostring(message)}
    if #UI.events > 40 then table.remove(UI.events, 1) end
end
--[[MIT License

Copyright (c) 2023 dawid

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
]]
local Fluent = (function()
local factories, cache, nodes = {}, {}, {}
local Node = {}
function Node:GetChildren() local t = {}; for _, child in pairs(self.children) do t[#t+1]=child end; table.sort(t,function(a,b)return a.Name<b.Name end); return t end
for _, path in ipairs({"","Acrylic","Components","Creator","Elements","Icons","Packages","Themes","Acrylic/AcrylicBlur","Acrylic/AcrylicPaint","Acrylic/CreateAcrylic","Acrylic/Utils","Components/Assets","Components/Button","Components/Dialog","Components/Element","Components/Notification","Components/Section","Components/Tab","Components/Textbox","Components/TitleBar","Components/Window","Elements/Button","Elements/Colorpicker","Elements/Dropdown","Elements/Input","Elements/Keybind","Elements/Paragraph","Elements/Slider","Elements/Toggle","Packages/Flipper","Themes/Amethyst","Themes/Aqua","Themes/Dark","Themes/Darker","Themes/Light","Themes/Rose","Packages/Flipper/BaseMotor","Packages/Flipper/GroupMotor","Packages/Flipper/Instant","Packages/Flipper/isMotor","Packages/Flipper/Linear","Packages/Flipper/Signal","Packages/Flipper/SingleMotor","Packages/Flipper/Spring"}) do
 local parent = path:match("^(.*)/[^/]+$") or ""
 local name = path:match("([^/]+)$") or "Fluent"
 local node = setmetatable({Name=name,children={}},{__index=function(self,k) return Node[k] or self.children[k] end})
 nodes[path]=node
 if path ~= "" then node.Parent=nodes[parent]; node.Parent.children[name]=node end
end
local moduleRequire
moduleRequire = function(node)
 if cache[node] ~= nil then return cache[node] end
 assert(factories[node], "Fluent module missing: " .. tostring(node and node.Name))
 local value=factories[node](moduleRequire,node)
 cache[node]=value
 return value
end
factories[nodes["Acrylic/AcrylicBlur"]]=function(require,script)
local Creator = require(script.Parent.Parent.Creator)
local createAcrylic = require(script.Parent.CreateAcrylic)
local viewportPointToWorld, getOffset = unpack(require(script.Parent.Utils))

local BlurFolder = Instance.new("Folder", game:GetService("Workspace").CurrentCamera)

local function createAcrylicBlur(distance)
	local cleanups = {}

	distance = distance or 0.001
	local positions = {
		topLeft = Vector2.new(),
		topRight = Vector2.new(),
		bottomRight = Vector2.new(),
	}
	local model = createAcrylic()
	model.Parent = BlurFolder

	local function updatePositions(size, position)
		positions.topLeft = position
		positions.topRight = position + Vector2.new(size.X, 0)
		positions.bottomRight = position + size
	end

	local function render()
		local res = game:GetService("Workspace").CurrentCamera
		if res then
			res = res.CFrame
		end
		local cond = res
		if not cond then
			cond = CFrame.new()
		end

		local camera = cond
		local topLeft = positions.topLeft
		local topRight = positions.topRight
		local bottomRight = positions.bottomRight

		local topLeft3D = viewportPointToWorld(topLeft, distance)
		local topRight3D = viewportPointToWorld(topRight, distance)
		local bottomRight3D = viewportPointToWorld(bottomRight, distance)

		local width = (topRight3D - topLeft3D).Magnitude
		local height = (topRight3D - bottomRight3D).Magnitude

		model.CFrame =
			CFrame.fromMatrix((topLeft3D + bottomRight3D) / 2, camera.XVector, camera.YVector, camera.ZVector)
		model.Mesh.Scale = Vector3.new(width, height, 0)
	end

	local function onChange(rbx)
		local offset = getOffset()
		local size = rbx.AbsoluteSize - Vector2.new(offset, offset)
		local position = rbx.AbsolutePosition + Vector2.new(offset / 2, offset / 2)

		updatePositions(size, position)
		task.spawn(render)
	end

	local function renderOnChange()
		local camera = game:GetService("Workspace").CurrentCamera
		if not camera then
			return
		end

		table.insert(cleanups, camera:GetPropertyChangedSignal("CFrame"):Connect(render))
		table.insert(cleanups, camera:GetPropertyChangedSignal("ViewportSize"):Connect(render))
		table.insert(cleanups, camera:GetPropertyChangedSignal("FieldOfView"):Connect(render))
		task.spawn(render)
	end

	model.Destroying:Connect(function()
		for _, item in cleanups do
			pcall(function()
				item:Disconnect()
			end)
		end
	end)

	renderOnChange()

	return onChange, model
end

return function(distance)
	local Blur = {}
	local onChange, model = createAcrylicBlur(distance)

	local comp = Creator.New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
	})

	Creator.AddSignal(comp:GetPropertyChangedSignal("AbsolutePosition"), function()
		onChange(comp)
	end)

	Creator.AddSignal(comp:GetPropertyChangedSignal("AbsoluteSize"), function()
		onChange(comp)
	end)

	Blur.AddParent = function(Parent)
		Creator.AddSignal(Parent:GetPropertyChangedSignal("Visible"), function()
			Blur.SetVisibility(Parent.Visible)
		end)
	end

	Blur.SetVisibility = function(Value)
		model.Transparency = Value and 0.98 or 1
	end

	Blur.Frame = comp
	Blur.Model = model

	return Blur
end

end
factories[nodes["Acrylic/AcrylicPaint"]]=function(require,script)
local Creator = require(script.Parent.Parent.Creator)
local AcrylicBlur = require(script.Parent.AcrylicBlur)

local New = Creator.New

return function(props)
	local AcrylicPaint = {}

	AcrylicPaint.Frame = New("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 0.9,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BorderSizePixel = 0,
	}, {
		New("ImageLabel", {
			Image = "rbxassetid://8992230677",
			ScaleType = "Slice",
			SliceCenter = Rect.new(Vector2.new(99, 99), Vector2.new(99, 99)),
			AnchorPoint = Vector2.new(0.5, 0.5),
			Size = UDim2.new(1, 120, 1, 116),
			Position = UDim2.new(0.5, 0, 0.5, 0),
			BackgroundTransparency = 1,
			ImageColor3 = Color3.fromRGB(0, 0, 0),
			ImageTransparency = 0.7,
		}),

		New("UICorner", {
			CornerRadius = UDim.new(0, 8),
		}),

		New("Frame", {
			BackgroundTransparency = 0.45,
			Size = UDim2.fromScale(1, 1),
			Name = "Background",
			ThemeTag = {
				BackgroundColor3 = "AcrylicMain",
			},
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 8),
			}),
		}),

		New("Frame", {
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.4,
			Size = UDim2.fromScale(1, 1),
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 8),
			}),

			New("UIGradient", {
				Rotation = 90,
				ThemeTag = {
					Color = "AcrylicGradient",
				},
			}),
		}),

		New("ImageLabel", {
			Image = "rbxassetid://9968344105",
			ImageTransparency = 0.98,
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.new(0, 128, 0, 128),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 8),
			}),
		}),

		New("ImageLabel", {
			Image = "rbxassetid://9968344227",
			ImageTransparency = 0.9,
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.new(0, 128, 0, 128),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ThemeTag = {
				ImageTransparency = "AcrylicNoise",
			},
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 8),
			}),
		}),

		New("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 8),
			}),
			New("UIStroke", {
				Transparency = 0.5,
				Thickness = 1,
				ThemeTag = {
					Color = "AcrylicBorder",
				},
			}),
		}),
	})

	local Blur

	if require(script.Parent.Parent).UseAcrylic then
		Blur = AcrylicBlur()
		Blur.Frame.Parent = AcrylicPaint.Frame
		AcrylicPaint.Model = Blur.Model
		AcrylicPaint.AddParent = Blur.AddParent
		AcrylicPaint.SetVisibility = Blur.SetVisibility
	end

	return AcrylicPaint
end

end
factories[nodes["Acrylic/CreateAcrylic"]]=function(require,script)
local Root = script.Parent.Parent
local Creator = require(Root.Creator)

local function createAcrylic()
	local Part = Creator.New("Part", {
		Name = "Body",
		Color = Color3.new(0, 0, 0),
		Material = Enum.Material.Glass,
		Size = Vector3.new(1, 1, 0),
		Anchored = true,
		CanCollide = false,
		Locked = true,
		CastShadow = false,
		Transparency = 0.98,
	}, {
		Creator.New("SpecialMesh", {
			MeshType = Enum.MeshType.Brick,
			Offset = Vector3.new(0, 0, -0.000001),
		}),
	})

	return Part
end

return createAcrylic

end
factories[nodes["Acrylic"]]=function(require,script)
local Acrylic = {
	AcrylicBlur = require(script.AcrylicBlur),
	CreateAcrylic = require(script.CreateAcrylic),
	AcrylicPaint = require(script.AcrylicPaint),
}

function Acrylic.init()
	local baseEffect = Instance.new("DepthOfFieldEffect")
	baseEffect.FarIntensity = 0
	baseEffect.InFocusRadius = 0.1
	baseEffect.NearIntensity = 1

	local depthOfFieldDefaults = {}

	function Acrylic.Enable()
		for _, effect in pairs(depthOfFieldDefaults) do
			effect.Enabled = false
		end
		baseEffect.Parent = game:GetService("Lighting")
	end

	function Acrylic.Disable()
		for _, effect in pairs(depthOfFieldDefaults) do
			effect.Enabled = effect.enabled
		end
		baseEffect.Parent = nil
	end

	local function registerDefaults()
		local function register(object)
			if object:IsA("DepthOfFieldEffect") then
				depthOfFieldDefaults[object] = { enabled = object.Enabled }
			end
		end

		for _, child in pairs(game:GetService("Lighting"):GetChildren()) do
			register(child)
		end

		if game:GetService("Workspace").CurrentCamera then
			for _, child in pairs(game:GetService("Workspace").CurrentCamera:GetChildren()) do
				register(child)
			end
		end
	end

	registerDefaults()
	Acrylic.Enable()
end

return Acrylic

end
factories[nodes["Acrylic/Utils"]]=function(require,script)
local function map(value, inMin, inMax, outMin, outMax)
	return (value - inMin) * (outMax - outMin) / (inMax - inMin) + outMin
end

local function viewportPointToWorld(location, distance)
	local unitRay = game:GetService("Workspace").CurrentCamera:ScreenPointToRay(location.X, location.Y)
	return unitRay.Origin + unitRay.Direction * distance
end

local function getOffset()
	local viewportSizeY = game:GetService("Workspace").CurrentCamera.ViewportSize.Y
	return map(viewportSizeY, 0, 2560, 8, 56)
end

return { viewportPointToWorld, getOffset }

end
factories[nodes["Components/Assets"]]=function(require,script)
return {
	Close = "rbxassetid://9886659671",
	Min = "rbxassetid://9886659276",
	Max = "rbxassetid://9886659406",
	Restore = "rbxassetid://9886659001",
}

end
factories[nodes["Components/Button"]]=function(require,script)
local Root = script.Parent.Parent
local Flipper = require(Root.Packages.Flipper)
local Creator = require(Root.Creator)
local New = Creator.New

local Spring = Flipper.Spring.new

return function(Theme, Parent, DialogCheck)
	DialogCheck = DialogCheck or false
	local Button = {}

	Button.Title = New("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
		TextColor3 = Color3.fromRGB(200, 200, 200),
		TextSize = 14,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ThemeTag = {
			TextColor3 = "Text",
		},
	})

	Button.HoverFrame = New("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ThemeTag = {
			BackgroundColor3 = "Hover",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 4),
		}),
	})

	Button.Frame = New("TextButton", {
		Size = UDim2.new(0, 0, 0, 32),
		Parent = Parent,
		ThemeTag = {
			BackgroundColor3 = "DialogButton",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 4),
		}),
		New("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Transparency = 0.65,
			ThemeTag = {
				Color = "DialogButtonBorder",
			},
		}),
		Button.HoverFrame,
		Button.Title,
	})

	local Motor, SetTransparency = Creator.SpringMotor(1, Button.HoverFrame, "BackgroundTransparency", DialogCheck)
	Creator.AddSignal(Button.Frame.MouseEnter, function()
		SetTransparency(0.97)
	end)
	Creator.AddSignal(Button.Frame.MouseLeave, function()
		SetTransparency(1)
	end)
	Creator.AddSignal(Button.Frame.MouseButton1Down, function()
		SetTransparency(1)
	end)
	Creator.AddSignal(Button.Frame.MouseButton1Up, function()
		SetTransparency(0.97)
	end)

	return Button
end

end
factories[nodes["Components/Dialog"]]=function(require,script)
local UserInputService = game:GetService("UserInputService")
local Mouse = game:GetService("Players").LocalPlayer:GetMouse()
local Camera = game:GetService("Workspace").CurrentCamera

local Root = script.Parent.Parent
local Flipper = require(Root.Packages.Flipper)
local Creator = require(Root.Creator)

local Spring = Flipper.Spring.new
local Instant = Flipper.Instant.new
local New = Creator.New

local Dialog = {
	Window = nil,
}

function Dialog:Init(Window)
	Dialog.Window = Window
	return Dialog
end

function Dialog:Create()
	local NewDialog = {
		Buttons = 0,
	}

	NewDialog.TintFrame = New("TextButton", {
		Text = "",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.fromRGB(0, 0, 0),
		BackgroundTransparency = 1,
		Parent = Dialog.Window.Root,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 8),
		}),
	})

	local TintMotor, TintTransparency = Creator.SpringMotor(1, NewDialog.TintFrame, "BackgroundTransparency", true)

	NewDialog.ButtonHolder = New("Frame", {
		Size = UDim2.new(1, -40, 1, -40),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		BackgroundTransparency = 1,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 10),
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	})

	NewDialog.ButtonHolderFrame = New("Frame", {
		Size = UDim2.new(1, 0, 0, 70),
		Position = UDim2.new(0, 0, 1, -70),
		ThemeTag = {
			BackgroundColor3 = "DialogHolder",
		},
	}, {
		New("Frame", {
			Size = UDim2.new(1, 0, 0, 1),
			ThemeTag = {
				BackgroundColor3 = "DialogHolderLine",
			},
		}),
		NewDialog.ButtonHolder,
	})

	NewDialog.Title = New("TextLabel", {
		FontFace = Font.new(
			"rbxasset://fonts/families/GothamSSm.json",
			Enum.FontWeight.SemiBold,
			Enum.FontStyle.Normal
		),
		Text = "Dialog",
		TextColor3 = Color3.fromRGB(240, 240, 240),
		TextSize = 22,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, 0, 0, 22),
		Position = UDim2.fromOffset(20, 25),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		ThemeTag = {
			TextColor3 = "Text",
		},
	})

	NewDialog.Scale = New("UIScale", {
		Scale = 1,
	})

	local ScaleMotor, Scale = Creator.SpringMotor(1.1, NewDialog.Scale, "Scale")

	NewDialog.Root = New("CanvasGroup", {
		Size = UDim2.fromOffset(300, 165),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		GroupTransparency = 1,
		Parent = NewDialog.TintFrame,
		ThemeTag = {
			BackgroundColor3 = "Dialog",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 8),
		}),
		New("UIStroke", {
			Transparency = 0.5,
			ThemeTag = {
				Color = "DialogBorder",
			},
		}),
		NewDialog.Scale,
		NewDialog.Title,
		NewDialog.ButtonHolderFrame,
	})

	local RootMotor, RootTransparency = Creator.SpringMotor(1, NewDialog.Root, "GroupTransparency")

	function NewDialog:Open()
		require(Root).DialogOpen = true
		NewDialog.Scale.Scale = 1.1
		TintTransparency(0.75)
		RootTransparency(0)
		Scale(1)
	end

	function NewDialog:Close()
		require(Root).DialogOpen = false
		TintTransparency(1)
		RootTransparency(1)
		Scale(1.1)
		NewDialog.Root.UIStroke:Destroy()
		task.wait(0.15)
		NewDialog.TintFrame:Destroy()
	end

	function NewDialog:Button(Title, Callback)
		NewDialog.Buttons = NewDialog.Buttons + 1
		Title = Title or "Button"
		Callback = Callback or function() end

		local Button = require(Root.Components.Button)("", NewDialog.ButtonHolder, true)
		Button.Title.Text = Title

		for _, Btn in next, NewDialog.ButtonHolder:GetChildren() do
			if Btn:IsA("TextButton") then
				Btn.Size =
					UDim2.new(1 / NewDialog.Buttons, -(((NewDialog.Buttons - 1) * 10) / NewDialog.Buttons), 0, 32)
			end
		end

		Creator.AddSignal(Button.Frame.Activated, function()
			require(Root):SafeCallback(Callback)
			pcall(function()
				NewDialog:Close()
			end)
		end)

		return Button
	end

	return NewDialog
end

return Dialog

end
factories[nodes["Components/Element"]]=function(require,script)
local Root = script.Parent.Parent
local Flipper = require(Root.Packages.Flipper)
local Creator = require(Root.Creator)
local New = Creator.New

local Spring = Flipper.Spring.new

return function(Title, Desc, Parent, Hover)
	local Element = {}

	Element.TitleLabel = New("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Medium, Enum.FontStyle.Normal),
		Text = Title,
		TextColor3 = Color3.fromRGB(240, 240, 240),
		TextSize = 13,
		TextWrapped = true,
		AutomaticSize = Enum.AutomaticSize.Y,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		ThemeTag = {
			TextColor3 = "Text",
		},
	})

	Element.DescLabel = New("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
		Text = Desc,
		TextColor3 = Color3.fromRGB(200, 200, 200),
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 14),
		ThemeTag = {
			TextColor3 = "SubText",
		},
	})

	Element.LabelHolder = New("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(10, 0),
		Size = UDim2.new(1, -28, 0, 0),
	}, {
		New("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
		}),
		New("UIPadding", {
			PaddingBottom = UDim.new(0, 13),
			PaddingTop = UDim.new(0, 13),
		}),
		Element.TitleLabel,
		Element.DescLabel,
	})

	Element.Border = New("UIStroke", {
		Transparency = 0.5,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = Color3.fromRGB(0, 0, 0),
		ThemeTag = {
			Color = "ElementBorder",
		},
	})

	Element.Frame = New("TextButton", {
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 0.89,
		BackgroundColor3 = Color3.fromRGB(130, 130, 130),
		Parent = Parent,
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = "",
		LayoutOrder = 7,
		ThemeTag = {
			BackgroundColor3 = "Element",
			BackgroundTransparency = "ElementTransparency",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 4),
		}),
		Element.Border,
		Element.LabelHolder,
	})

	function Element:SetTitle(Set)
		Element.TitleLabel.Text = Set
	end

	function Element:SetDesc(Set)
		if Set == nil then
			Set = ""
		end
		if Set == "" then
			Element.DescLabel.Visible = false
		else
			Element.DescLabel.Visible = true
		end
		Element.DescLabel.Text = Set
	end

	function Element:Destroy()
		Element.Frame:Destroy()
	end

	Element:SetTitle(Title)
	Element:SetDesc(Desc)

	if Hover then
		local Themes = Root.Themes
		local Motor, SetTransparency = Creator.SpringMotor(
			Creator.GetThemeProperty("ElementTransparency"),
			Element.Frame,
			"BackgroundTransparency",
			false,
			true
		)

		Creator.AddSignal(Element.Frame.MouseEnter, function()
			SetTransparency(Creator.GetThemeProperty("ElementTransparency") - Creator.GetThemeProperty("HoverChange"))
		end)
		Creator.AddSignal(Element.Frame.MouseLeave, function()
			SetTransparency(Creator.GetThemeProperty("ElementTransparency"))
		end)
		Creator.AddSignal(Element.Frame.MouseButton1Down, function()
			SetTransparency(Creator.GetThemeProperty("ElementTransparency") + Creator.GetThemeProperty("HoverChange"))
		end)
		Creator.AddSignal(Element.Frame.MouseButton1Up, function()
			SetTransparency(Creator.GetThemeProperty("ElementTransparency") - Creator.GetThemeProperty("HoverChange"))
		end)
	end

	return Element
end

end
factories[nodes["Components/Notification"]]=function(require,script)
local Root = script.Parent.Parent
local Flipper = require(Root.Packages.Flipper)
local Creator = require(Root.Creator)
local Acrylic = require(Root.Acrylic)

local Spring = Flipper.Spring.new
local Instant = Flipper.Instant.new
local New = Creator.New

local Notification = {}

function Notification:Init(GUI)
	Notification.Holder = New("Frame", {
		Position = UDim2.new(1, -30, 1, -30),
		Size = UDim2.new(0, 310, 1, -30),
		AnchorPoint = Vector2.new(1, 1),
		BackgroundTransparency = 1,
		Parent = GUI,
	}, {
		New("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			Padding = UDim.new(0, 20),
		}),
	})
end

function Notification:New(Config)
	Config.Title = Config.Title or "Title"
	Config.Content = Config.Content or "Content"
	Config.SubContent = Config.SubContent or ""
	Config.Duration = Config.Duration or nil
	Config.Buttons = Config.Buttons or {}
	local NewNotification = {
		Closed = false,
	}

	NewNotification.AcrylicPaint = Acrylic.AcrylicPaint()

	NewNotification.Title = New("TextLabel", {
		Position = UDim2.new(0, 14, 0, 17),
		Text = Config.Title,
		RichText = true,
		TextColor3 = Color3.fromRGB(255, 255, 255),
		TextTransparency = 0,
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
		TextSize = 13,
		TextXAlignment = "Left",
		TextYAlignment = "Center",
		Size = UDim2.new(1, -12, 0, 12),
		TextWrapped = true,
		BackgroundTransparency = 1,
		ThemeTag = {
			TextColor3 = "Text",
		},
	})

	NewNotification.ContentLabel = New("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
		Text = Config.Content,
		TextColor3 = Color3.fromRGB(240, 240, 240),
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		TextWrapped = true,
		ThemeTag = {
			TextColor3 = "Text",
		},
	})

	NewNotification.SubContentLabel = New("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
		Text = Config.SubContent,
		TextColor3 = Color3.fromRGB(240, 240, 240),
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 14),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		TextWrapped = true,
		ThemeTag = {
			TextColor3 = "SubText",
		},
	})

	NewNotification.LabelHolder = New("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(14, 40),
		Size = UDim2.new(1, -28, 0, 0),
	}, {
		New("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 3),
		}),
		NewNotification.ContentLabel,
		NewNotification.SubContentLabel,
	})

	NewNotification.CloseButton = New("TextButton", {
		Text = "",
		Position = UDim2.new(1, -14, 0, 13),
		Size = UDim2.fromOffset(20, 20),
		AnchorPoint = Vector2.new(1, 0),
		BackgroundTransparency = 1,
	}, {
		New("ImageLabel", {
			Image = require(script.Parent.Assets).Close,
			Size = UDim2.fromOffset(16, 16),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			ThemeTag = {
				ImageColor3 = "Text",
			},
		}),
	})

	NewNotification.Root = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 1, 0),
		Position = UDim2.fromScale(1, 0),
	}, {
		NewNotification.AcrylicPaint.Frame,
		NewNotification.Title,
		NewNotification.CloseButton,
		NewNotification.LabelHolder,
	})

	if Config.Content == "" then
		NewNotification.ContentLabel.Visible = false
	end

	if Config.SubContent == "" then
		NewNotification.SubContentLabel.Visible = false
	end

	NewNotification.Holder = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 200),
		Parent = Notification.Holder,
	}, {
		NewNotification.Root,
	})

	local RootMotor = Flipper.GroupMotor.new({
		Scale = 1,
		Offset = 60,
	})

	RootMotor:onStep(function(Values)
		NewNotification.Root.Position = UDim2.new(Values.Scale, Values.Offset, 0, 0)
	end)

	Creator.AddSignal(NewNotification.CloseButton.Activated, function()
		NewNotification:Close()
	end)

	function NewNotification:Open()
		local ContentSize = NewNotification.LabelHolder.AbsoluteSize.Y
		NewNotification.Holder.Size = UDim2.new(1, 0, 0, 58 + ContentSize)

		RootMotor:setGoal({
			Scale = Spring(0, { frequency = 5 }),
			Offset = Spring(0, { frequency = 5 }),
		})
	end

	function NewNotification:Close()
		if not NewNotification.Closed then
			NewNotification.Closed = true
			task.spawn(function()
				RootMotor:setGoal({
					Scale = Spring(1, { frequency = 5 }),
					Offset = Spring(60, { frequency = 5 }),
				})
				task.wait(0.4)
				if require(Root).UseAcrylic then
					NewNotification.AcrylicPaint.Model:Destroy()
				end
				NewNotification.Holder:Destroy()
			end)
		end
	end

	NewNotification:Open()
	if Config.Duration then
		task.delay(Config.Duration, function()
			NewNotification:Close()
		end)
	end
	return NewNotification
end

return Notification

end
factories[nodes["Components/Section"]]=function(require,script)
local Root = script.Parent.Parent
local Creator = require(Root.Creator)

local New = Creator.New

return function(Title, Parent)
	local Section = {}

	Section.Layout = New("UIListLayout", {
		Padding = UDim.new(0, 5),
	})

	Section.Container = New("Frame", {
		Size = UDim2.new(1, 0, 0, 26),
		Position = UDim2.fromOffset(0, 24),
		BackgroundTransparency = 1,
	}, {
		Section.Layout,
	})

	Section.Root = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 26),
		LayoutOrder = 7,
		Parent = Parent,
	}, {
		New("TextLabel", {
			RichText = true,
			Text = Title,
			TextTransparency = 0,
			FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
			TextSize = 18,
			TextXAlignment = "Left",
			TextYAlignment = "Center",
			Size = UDim2.new(1, -16, 0, 18),
			Position = UDim2.fromOffset(0, 2),
			ThemeTag = {
				TextColor3 = "Text",
			},
		}),
		Section.Container,
	})

	Creator.AddSignal(Section.Layout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		Section.Container.Size = UDim2.new(1, 0, 0, Section.Layout.AbsoluteContentSize.Y)
		Section.Root.Size = UDim2.new(1, 0, 0, Section.Layout.AbsoluteContentSize.Y + 25)
	end)
	return Section
end

end
factories[nodes["Components/Tab"]]=function(require,script)
local Root = script.Parent.Parent
local Flipper = require(Root.Packages.Flipper)
local Creator = require(Root.Creator)

local New = Creator.New
local Spring = Flipper.Spring.new
local Instant = Flipper.Instant.new
local Components = Root.Components

local TabModule = {
	Window = nil,
	Tabs = {},
	Containers = {},
	SelectedTab = 0,
	TabCount = 0,
}

function TabModule:Init(Window)
	TabModule.Window = Window
	return TabModule
end

function TabModule:GetCurrentTabPos()
	local TabHolderPos = TabModule.Window.TabHolder.AbsolutePosition.Y
	local TabPos = TabModule.Tabs[TabModule.SelectedTab].Frame.AbsolutePosition.Y

	return TabPos - TabHolderPos
end

function TabModule:New(Title, Icon, Parent)
	local Library = require(Root)
	local Window = TabModule.Window
	local Elements = Library.Elements

	TabModule.TabCount = TabModule.TabCount + 1
	local TabIndex = TabModule.TabCount

	local Tab = {
		Selected = false,
		Name = Title,
		Type = "Tab",
	}

	if Library:GetIcon(Icon) then
		Icon = Library:GetIcon(Icon)
	end

	if Icon == "" or nil then
		Icon = nil
	end

	Tab.Frame = New("TextButton", {
		Size = UDim2.new(1, 0, 0, 34),
		BackgroundTransparency = 1,
		Parent = Parent,
		ThemeTag = {
			BackgroundColor3 = "Tab",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 6),
		}),
		New("TextLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = Icon and UDim2.new(0, 30, 0.5, 0) or UDim2.new(0, 12, 0.5, 0),
			Text = Title,
			RichText = true,
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextTransparency = 0,
			FontFace = Font.new(
				"rbxasset://fonts/families/GothamSSm.json",
				Enum.FontWeight.Regular,
				Enum.FontStyle.Normal
			),
			TextSize = 12,
			TextXAlignment = "Left",
			TextYAlignment = "Center",
			Size = UDim2.new(1, -12, 1, 0),
			BackgroundTransparency = 1,
			ThemeTag = {
				TextColor3 = "Text",
			},
		}),
		New("ImageLabel", {
			AnchorPoint = Vector2.new(0, 0.5),
			Size = UDim2.fromOffset(16, 16),
			Position = UDim2.new(0, 8, 0.5, 0),
			BackgroundTransparency = 1,
			Image = Icon and Icon or nil,
			ThemeTag = {
				ImageColor3 = "Text",
			},
		}),
	})

	local ContainerLayout = New("UIListLayout", {
		Padding = UDim.new(0, 5),
		SortOrder = Enum.SortOrder.LayoutOrder,
	})

	Tab.ContainerFrame = New("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Parent = Window.ContainerHolder,
		Visible = false,
		BottomImage = "rbxassetid://6889812791",
		MidImage = "rbxassetid://6889812721",
		TopImage = "rbxassetid://6276641225",
		ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
		ScrollBarImageTransparency = 0.95,
		ScrollBarThickness = 3,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromScale(0, 0),
		ScrollingDirection = Enum.ScrollingDirection.Y,
	}, {
		ContainerLayout,
		New("UIPadding", {
			PaddingRight = UDim.new(0, 10),
			PaddingLeft = UDim.new(0, 1),
			PaddingTop = UDim.new(0, 1),
			PaddingBottom = UDim.new(0, 1),
		}),
	})

	Creator.AddSignal(ContainerLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		Tab.ContainerFrame.CanvasSize = UDim2.new(0, 0, 0, ContainerLayout.AbsoluteContentSize.Y + 2)
	end)

	Tab.Motor, Tab.SetTransparency = Creator.SpringMotor(1, Tab.Frame, "BackgroundTransparency")

	Creator.AddSignal(Tab.Frame.MouseEnter, function()
		Tab.SetTransparency(Tab.Selected and 0.85 or 0.89)
	end)
	Creator.AddSignal(Tab.Frame.MouseLeave, function()
		Tab.SetTransparency(Tab.Selected and 0.89 or 1)
	end)
	Creator.AddSignal(Tab.Frame.MouseButton1Down, function()
		Tab.SetTransparency(0.92)
	end)
	Creator.AddSignal(Tab.Frame.MouseButton1Up, function()
		Tab.SetTransparency(Tab.Selected and 0.85 or 0.89)
	end)
	Creator.AddSignal(Tab.Frame.Activated, function()
		TabModule:SelectTab(TabIndex)
	end)

	TabModule.Containers[TabIndex] = Tab.ContainerFrame
	TabModule.Tabs[TabIndex] = Tab

	Tab.Container = Tab.ContainerFrame
	Tab.ScrollFrame = Tab.Container

	function Tab:AddSection(SectionTitle)
		local Section = { Type = "Section" }

		local SectionFrame = require(Components.Section)(SectionTitle, Tab.Container)
		Section.Container = SectionFrame.Container
		Section.ScrollFrame = Tab.Container

		setmetatable(Section, Elements)
		return Section
	end

	setmetatable(Tab, Elements)
	return Tab
end

function TabModule:SelectTab(Tab)
	local Window = TabModule.Window

	TabModule.SelectedTab = Tab

	for _, TabObject in next, TabModule.Tabs do
		TabObject.SetTransparency(1)
		TabObject.Selected = false
	end
	TabModule.Tabs[Tab].SetTransparency(0.89)
	TabModule.Tabs[Tab].Selected = true

	Window.TabDisplay.Text = TabModule.Tabs[Tab].Name
	Window.SelectorPosMotor:setGoal(Spring(TabModule:GetCurrentTabPos(), { frequency = 6 }))

	task.spawn(function()
		Window.ContainerHolder.Parent = Window.ContainerAnim
		
		Window.ContainerPosMotor:setGoal(Spring(15, { frequency = 10 }))
		Window.ContainerBackMotor:setGoal(Spring(1, { frequency = 10 }))
		task.wait(0.12)
		for _, Container in next, TabModule.Containers do
			Container.Visible = false
		end
		TabModule.Containers[Tab].Visible = true
		Window.ContainerPosMotor:setGoal(Spring(0, { frequency = 5 }))
		Window.ContainerBackMotor:setGoal(Spring(0, { frequency = 8 }))
		task.wait(0.12)
		Window.ContainerHolder.Parent = Window.ContainerCanvas
	end)
end

return TabModule

end
factories[nodes["Components/Textbox"]]=function(require,script)
local TextService = game:GetService("TextService")
local Root = script.Parent.Parent
local Flipper = require(Root.Packages.Flipper)
local Creator = require(Root.Creator)
local New = Creator.New

return function(Parent, Acrylic)
	Acrylic = Acrylic or false
	local Textbox = {}

	Textbox.Input = New("TextBox", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
		TextColor3 = Color3.fromRGB(200, 200, 200),
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromOffset(10, 0),
		ThemeTag = {
			TextColor3 = "Text",
			PlaceholderColor3 = "SubText",
		},
	})

	Textbox.Container = New("Frame", {
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Position = UDim2.new(0, 6, 0, 0),
		Size = UDim2.new(1, -12, 1, 0),
	}, {
		Textbox.Input,
	})

	Textbox.Indicator = New("Frame", {
		Size = UDim2.new(1, -4, 0, 1),
		Position = UDim2.new(0, 2, 1, 0),
		AnchorPoint = Vector2.new(0, 1),
		BackgroundTransparency = Acrylic and 0.5 or 0,
		ThemeTag = {
			BackgroundColor3 = Acrylic and "InputIndicator" or "DialogInputLine",
		},
	})

	Textbox.Frame = New("Frame", {
		Size = UDim2.new(0, 0, 0, 30),
		BackgroundTransparency = Acrylic and 0.9 or 0,
		Parent = Parent,
		ThemeTag = {
			BackgroundColor3 = Acrylic and "Input" or "DialogInput",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 4),
		}),
		New("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Transparency = Acrylic and 0.5 or 0.65,
			ThemeTag = {
				Color = Acrylic and "InElementBorder" or "DialogButtonBorder",
			},
		}),
		Textbox.Indicator,
		Textbox.Container,
	})

	local function Update()
		local PADDING = 2
		local Reveal = Textbox.Container.AbsoluteSize.X

		if not Textbox.Input:IsFocused() or Textbox.Input.TextBounds.X <= Reveal - 2 * PADDING then
			Textbox.Input.Position = UDim2.new(0, PADDING, 0, 0)
		else
			local Cursor = Textbox.Input.CursorPosition
			if Cursor ~= -1 then
				local subtext = string.sub(Textbox.Input.Text, 1, Cursor - 1)
				local width = TextService:GetTextSize(
					subtext,
					Textbox.Input.TextSize,
					Textbox.Input.Font,
					Vector2.new(math.huge, math.huge)
				).X

				local CurrentCursorPos = Textbox.Input.Position.X.Offset + width
				if CurrentCursorPos < PADDING then
					Textbox.Input.Position = UDim2.fromOffset(PADDING - width, 0)
				elseif CurrentCursorPos > Reveal - PADDING - 1 then
					Textbox.Input.Position = UDim2.fromOffset(Reveal - width - PADDING - 1, 0)
				end
			end
		end
	end

	task.spawn(Update)

	Creator.AddSignal(Textbox.Input:GetPropertyChangedSignal("Text"), Update)
	Creator.AddSignal(Textbox.Input:GetPropertyChangedSignal("CursorPosition"), Update)

	Creator.AddSignal(Textbox.Input.Focused, function()
		Update()
		Textbox.Indicator.Size = UDim2.new(1, -2, 0, 2)
		Textbox.Indicator.Position = UDim2.new(0, 1, 1, 0)
		Textbox.Indicator.BackgroundTransparency = 0
		Creator.OverrideTag(Textbox.Frame, { BackgroundColor3 = Acrylic and "InputFocused" or "DialogHolder" })
		Creator.OverrideTag(Textbox.Indicator, { BackgroundColor3 = "Accent" })
	end)

	Creator.AddSignal(Textbox.Input.FocusLost, function()
		Update()
		Textbox.Indicator.Size = UDim2.new(1, -4, 0, 1)
		Textbox.Indicator.Position = UDim2.new(0, 2, 1, 0)
		Textbox.Indicator.BackgroundTransparency = 0.5
		Creator.OverrideTag(Textbox.Frame, { BackgroundColor3 = Acrylic and "Input" or "DialogInput" })
		Creator.OverrideTag(Textbox.Indicator, { BackgroundColor3 = Acrylic and "InputIndicator" or "DialogInputLine" })
	end)

	return Textbox
end

end
factories[nodes["Components/TitleBar"]]=function(require,script)
local Root = script.Parent.Parent
local Assets = require(script.Parent.Assets)
local Creator = require(Root.Creator)
local Flipper = require(Root.Packages.Flipper)

local New = Creator.New
local AddSignal = Creator.AddSignal

return function(Config)
	local TitleBar = {}

	local Library = require(Root)

	local function BarButton(Icon, Pos, Parent, Callback)
		local Button = {
			Callback = Callback or function() end,
		}

		Button.Frame = New("TextButton", {
			Size = UDim2.new(0, 34, 1, -8),
			AnchorPoint = Vector2.new(1, 0),
			BackgroundTransparency = 1,
			Parent = Parent,
			Position = Pos,
			Text = "",
			ThemeTag = {
				BackgroundColor3 = "Text",
			},
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 7),
			}),
			New("ImageLabel", {
				Image = Icon,
				Size = UDim2.fromOffset(16, 16),
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Name = "Icon",
				ThemeTag = {
					ImageColor3 = "Text",
				},
			}),
		})

		local Motor, SetTransparency = Creator.SpringMotor(1, Button.Frame, "BackgroundTransparency")

		AddSignal(Button.Frame.MouseEnter, function()
			SetTransparency(0.94)
		end)
		AddSignal(Button.Frame.MouseLeave, function()
			SetTransparency(1, true)
		end)
		AddSignal(Button.Frame.MouseButton1Down, function()
			SetTransparency(0.96)
		end)
		AddSignal(Button.Frame.MouseButton1Up, function()
			SetTransparency(0.94)
		end)
		AddSignal(Button.Frame.Activated, Button.Callback)

		Button.SetCallback = function(Func)
			Button.Callback = Func
		end

		return Button
	end

	TitleBar.Frame = New("Frame", {
		Size = UDim2.new(1, 0, 0, 42),
		BackgroundTransparency = 1,
		Parent = Config.Parent,
	}, {
		New("Frame", {
			Size = UDim2.new(1, -16, 1, 0),
			Position = UDim2.new(0, 16, 0, 0),
			BackgroundTransparency = 1,
		}, {
			New("UIListLayout", {
				Padding = UDim.new(0, 5),
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			New("TextLabel", {
				RichText = true,
				Text = Config.Title,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Regular,
					Enum.FontStyle.Normal
				),
				TextSize = 12,
				TextXAlignment = "Left",
				TextYAlignment = "Center",
				Size = UDim2.fromScale(0, 1),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				ThemeTag = {
					TextColor3 = "Text",
				},
			}),
			New("TextLabel", {
				RichText = true,
				Text = Config.SubTitle,
				TextTransparency = 0.4,
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Regular,
					Enum.FontStyle.Normal
				),
				TextSize = 12,
				TextXAlignment = "Left",
				TextYAlignment = "Center",
				Size = UDim2.fromScale(0, 1),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundTransparency = 1,
				ThemeTag = {
					TextColor3 = "Text",
				},
			}),
		}),
		New("Frame", {
			BackgroundTransparency = 0.5,
			Size = UDim2.new(1, 0, 0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			ThemeTag = {
				BackgroundColor3 = "TitleBarLine",
			},
		}),
	})

	TitleBar.CloseButton = BarButton(Assets.Close, UDim2.new(1, -4, 0, 4), TitleBar.Frame, function() Library:Destroy() end)
	TitleBar.MaxButton = BarButton(Assets.Max, UDim2.new(1, -40, 0, 4), TitleBar.Frame, function()
		Config.Window.Maximize(not Config.Window.Maximized)
	end)
	TitleBar.MinButton = BarButton(Assets.Min, UDim2.new(1, -80, 0, 4), TitleBar.Frame, function()
		Library.Window:Minimize()
	end)

	return TitleBar
end

end
factories[nodes["Components/Window"]]=function(require,script)
-- i will rewrite this someday
local UserInputService = game:GetService("UserInputService")
local Mouse = game:GetService("Players").LocalPlayer:GetMouse()
local Camera = game:GetService("Workspace").CurrentCamera

local Root = script.Parent.Parent
local Flipper = require(Root.Packages.Flipper)
local Creator = require(Root.Creator)
local Acrylic = require(Root.Acrylic)
local Assets = require(script.Parent.Assets)
local Components = script.Parent

local Spring = Flipper.Spring.new
local Instant = Flipper.Instant.new
local New = Creator.New

return function(Config)
	local Library = require(Root)

	local Window = {
		Minimized = false,
		Maximized = false,
		Size = Config.Size,
		CurrentPos = 0,
		TabWidth = 0,
		Position = UDim2.fromOffset(
			Camera.ViewportSize.X / 2 - Config.Size.X.Offset / 2,
			Camera.ViewportSize.Y / 2 - Config.Size.Y.Offset / 2
		),
	}

	local Dragging, DragInput, MousePos, StartPos = false
	local Resizing, ResizePos = false
	local MinimizeNotif = false

	Window.AcrylicPaint = Acrylic.AcrylicPaint()
	Window.TabWidth = Config.TabWidth

	local Selector = New("Frame", {
		Size = UDim2.fromOffset(4, 0),
		BackgroundColor3 = Color3.fromRGB(76, 194, 255),
		Position = UDim2.fromOffset(0, 17),
		AnchorPoint = Vector2.new(0, 0.5),
		ThemeTag = {
			BackgroundColor3 = "Accent",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 2),
		}),
	})

	local ResizeStartFrame = New("Frame", {
		Size = UDim2.fromOffset(20, 20),
		BackgroundTransparency = 1,
		Position = UDim2.new(1, -20, 1, -20),
	})

	Window.TabHolder = New("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ScrollBarImageTransparency = 1,
		ScrollBarThickness = 0,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromScale(0, 0),
		ScrollingDirection = Enum.ScrollingDirection.Y,
	}, {
		New("UIListLayout", {
			Padding = UDim.new(0, 4),
		}),
	})

	local TabFrame = New("Frame", {
		Size = UDim2.new(0, Window.TabWidth, 1, -66),
		Position = UDim2.new(0, 12, 0, 54),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
	}, {
		Window.TabHolder,
		Selector,
	})

	Window.TabDisplay = New("TextLabel", {
		RichText = true,
		Text = "Tab",
		TextTransparency = 0,
		FontFace = Font.new("rbxassetid://12187365364", Enum.FontWeight.SemiBold, Enum.FontStyle.Normal),
		TextSize = 28,
		TextXAlignment = "Left",
		TextYAlignment = "Center",
		Size = UDim2.new(1, -16, 0, 28),
		Position = UDim2.fromOffset(Window.TabWidth + 26, 56),
		BackgroundTransparency = 1,
		ThemeTag = {
			TextColor3 = "Text",
		},
	})

	Window.ContainerHolder = New("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	})

	Window.ContainerAnim = New("CanvasGroup", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	})

	Window.ContainerCanvas = New("Frame", {
		Size = UDim2.new(1, -Window.TabWidth - 32, 1, -102),
		Position = UDim2.fromOffset(Window.TabWidth + 26, 90),
		BackgroundTransparency = 1,
	}, {
		Window.ContainerAnim,
		Window.ContainerHolder
	})

	Window.Root = New("Frame", {
		BackgroundTransparency = 1,
		Size = Window.Size,
		Position = Window.Position,
		Parent = Config.Parent,
	}, {
		Window.AcrylicPaint.Frame,
		Window.TabDisplay,
		Window.ContainerCanvas,
		TabFrame,
		ResizeStartFrame,
	})

	Window.TitleBar = require(script.Parent.TitleBar)({
		Title = Config.Title,
		SubTitle = Config.SubTitle,
		Parent = Window.Root,
		Window = Window,
	})

	if require(Root).UseAcrylic then
		Window.AcrylicPaint.AddParent(Window.Root)
	end

	local SizeMotor = Flipper.GroupMotor.new({
		X = Window.Size.X.Offset,
		Y = Window.Size.Y.Offset,
	})

	local PosMotor = Flipper.GroupMotor.new({
		X = Window.Position.X.Offset,
		Y = Window.Position.Y.Offset,
	})

	Window.SelectorPosMotor = Flipper.SingleMotor.new(17)
	Window.SelectorSizeMotor = Flipper.SingleMotor.new(0)
	Window.ContainerBackMotor = Flipper.SingleMotor.new(0)
	Window.ContainerPosMotor = Flipper.SingleMotor.new(94)

	SizeMotor:onStep(function(values)
		Window.Root.Size = UDim2.new(0, values.X, 0, values.Y)
	end)

	PosMotor:onStep(function(values)
		Window.Root.Position = UDim2.new(0, values.X, 0, values.Y)
	end)

	local LastValue = 0
	local LastTime = 0
	Window.SelectorPosMotor:onStep(function(Value)
		Selector.Position = UDim2.new(0, 0, 0, Value + 17)
		local Now = tick()
		local DeltaTime = math.max(1 / 240, Now - LastTime)

		if LastValue ~= nil then
			Window.SelectorSizeMotor:setGoal(Spring((math.abs(Value - LastValue) / (DeltaTime * 60)) + 16))
			LastValue = Value
		end
		LastTime = Now
	end)

	Window.SelectorSizeMotor:onStep(function(Value)
		Selector.Size = UDim2.new(0, 4, 0, Value)
	end)

	Window.ContainerBackMotor:onStep(function(Value)
		Window.ContainerAnim.GroupTransparency = Value
	end)

	Window.ContainerPosMotor:onStep(function(Value)
		Window.ContainerAnim.Position = UDim2.fromOffset(0, Value)
	end)

	function Window:Fit(size, position)
        Camera = workspace.CurrentCamera or Camera
        Window.Size, Window.Position = size, position
        Window.TabWidth = Camera.ViewportSize.X < 520 and 82 or 118
        TabFrame.Size = UDim2.new(0, Window.TabWidth, 1, -66)
        Window.TabDisplay.Position = UDim2.fromOffset(Window.TabWidth + 26, 56)
        Window.ContainerCanvas.Size = UDim2.new(1, -Window.TabWidth - 32, 1, -102)
        Window.ContainerCanvas.Position = UDim2.fromOffset(Window.TabWidth + 26, 90)
        SizeMotor:setGoal({X = Instant(size.X.Offset), Y = Instant(size.Y.Offset)})
        PosMotor:setGoal({X = Instant(position.X.Offset), Y = Instant(position.Y.Offset)})
    end
    local OldSizeX
	local OldSizeY
	Window.Maximize = function(Value, NoPos, Instant)
		Window.Maximized = Value
		Camera = workspace.CurrentCamera or Camera
		Window.TitleBar.MaxButton.Frame.Icon.Image = Value and Assets.Restore or Assets.Max

		if Value then
			OldSizeX = Window.Size.X.Offset
			OldSizeY = Window.Size.Y.Offset
		end
		local SizeX = Value and Camera.ViewportSize.X or OldSizeX
		local SizeY = Value and Camera.ViewportSize.Y or OldSizeY
		SizeMotor:setGoal({
			X = Flipper[Instant and "Instant" or "Spring"].new(SizeX, { frequency = 6 }),
			Y = Flipper[Instant and "Instant" or "Spring"].new(SizeY, { frequency = 6 }),
		})
		Window.Size = UDim2.fromOffset(SizeX, SizeY)

		if not NoPos then
			PosMotor:setGoal({
				X = Spring(Value and 0 or Window.Position.X.Offset, { frequency = 6 }),
				Y = Spring(Value and 0 or Window.Position.Y.Offset, { frequency = 6 }),
			})
		end
	end

	Creator.AddSignal(Window.TitleBar.Frame.InputBegan, function(Input)
		if
			Input.UserInputType == Enum.UserInputType.MouseButton1
			or Input.UserInputType == Enum.UserInputType.Touch
		then
			Dragging = true
			MousePos = Input.Position
			StartPos = Window.Root.Position

			if Window.Maximized then
				StartPos = UDim2.fromOffset(
					Mouse.X - (Mouse.X * ((OldSizeX - 100) / Window.Root.AbsoluteSize.X)),
					Mouse.Y - (Mouse.Y * (OldSizeY / Window.Root.AbsoluteSize.Y))
				)
			end

			Input.Changed:Connect(function()
				if Input.UserInputState == Enum.UserInputState.End then
					Dragging = false
				end
			end)
		end
	end)

	Creator.AddSignal(Window.TitleBar.Frame.InputChanged, function(Input)
		if
			Input.UserInputType == Enum.UserInputType.MouseMovement
			or Input.UserInputType == Enum.UserInputType.Touch
		then
			DragInput = Input
		end
	end)

	Creator.AddSignal(ResizeStartFrame.InputBegan, function(Input)
		if
			Input.UserInputType == Enum.UserInputType.MouseButton1
			or Input.UserInputType == Enum.UserInputType.Touch
		then
			Resizing = true
			ResizePos = Input.Position
		end
	end)

	Creator.AddSignal(UserInputService.InputChanged, function(Input)
		if Input == DragInput and Dragging then
			local Delta = Input.Position - MousePos
			Window.Position = UDim2.fromOffset(StartPos.X.Offset + Delta.X, StartPos.Y.Offset + Delta.Y)
			PosMotor:setGoal({
				X = Instant(Window.Position.X.Offset),
				Y = Instant(Window.Position.Y.Offset),
			})

			if Window.Maximized then
				Window.Maximize(false, true, true)
			end
		end

		if
			(Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch)
			and Resizing
		then
			local Delta = Input.Position - ResizePos
			local StartSize = Window.Size

			local TargetSize = Vector3.new(StartSize.X.Offset, StartSize.Y.Offset, 0) + Vector3.new(1, 1, 0) * Delta
			local TargetSizeClamped =
				Vector2.new(math.clamp(TargetSize.X, math.min(470, Camera.ViewportSize.X - 20), math.max(280, Camera.ViewportSize.X - 20)), math.clamp(TargetSize.Y, math.min(300, Camera.ViewportSize.Y - 20), math.max(220, Camera.ViewportSize.Y - 20)))

			SizeMotor:setGoal({
				X = Flipper.Instant.new(TargetSizeClamped.X),
				Y = Flipper.Instant.new(TargetSizeClamped.Y),
			})
		end
	end)

	Creator.AddSignal(UserInputService.InputEnded, function(Input)
		if Resizing == true or Input.UserInputType == Enum.UserInputType.Touch then
			Resizing = false
			Window.Size = UDim2.fromOffset(SizeMotor:getValue().X, SizeMotor:getValue().Y)
		end
	end)

	Creator.AddSignal(Window.TabHolder.UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		Window.TabHolder.CanvasSize = UDim2.new(0, 0, 0, Window.TabHolder.UIListLayout.AbsoluteContentSize.Y)
	end)

	Creator.AddSignal(UserInputService.InputBegan, function(Input)
		if
			type(Library.MinimizeKeybind) == "table"
			and Library.MinimizeKeybind.Type == "Keybind"
			and not UserInputService:GetFocusedTextBox()
		then
			if Input.KeyCode.Name == Library.MinimizeKeybind.Value then
				Window:Minimize()
			end
		elseif Input.KeyCode == Library.MinimizeKey and not UserInputService:GetFocusedTextBox() then
			Window:Minimize()
		end
	end)

	function Window:Minimize()
		MinimizeNotif = true
		Window.Minimized = not Window.Minimized
		Window.Root.Visible = not Window.Minimized
		if not MinimizeNotif then
			MinimizeNotif = true
			local Key = Library.MinimizeKeybind and Library.MinimizeKeybind.Value or Library.MinimizeKey.Name
			Library:Notify({
				Title = "Interface",
				Content = "Press " .. Key .. " to toggle the interface.",
				Duration = 6
			})
		end
	end

	function Window:Destroy()
		if require(Root).UseAcrylic then
			Window.AcrylicPaint.Model:Destroy()
		end
		Window.Root:Destroy()
	end

	local DialogModule = require(Components.Dialog):Init(Window)
	function Window:Dialog(Config)
		local Dialog = DialogModule:Create()
		Dialog.Title.Text = Config.Title

		local Content = New("TextLabel", {
			FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
			Text = Config.Content,
			TextColor3 = Color3.fromRGB(240, 240, 240),
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Size = UDim2.new(1, -40, 1, 0),
			Position = UDim2.fromOffset(20, 60),
			BackgroundTransparency = 1,
			Parent = Dialog.Root,
			ClipsDescendants = false,
			ThemeTag = {
				TextColor3 = "Text",
			},
		})

		New("UISizeConstraint", {
			MinSize = Vector2.new(300, 165),
			MaxSize = Vector2.new(620, math.huge),
			Parent = Dialog.Root,
		})

		Dialog.Root.Size = UDim2.fromOffset(Content.TextBounds.X + 40, 165)
		if Content.TextBounds.X + 40 > Window.Size.X.Offset - 120 then
			Dialog.Root.Size = UDim2.fromOffset(Window.Size.X.Offset - 120, 165)
			Content.TextWrapped = true
			Dialog.Root.Size = UDim2.fromOffset(Window.Size.X.Offset - 120, Content.TextBounds.Y + 150)
		end

		for _, Button in next, Config.Buttons do
			Dialog:Button(Button.Title, Button.Callback)
		end

		Dialog:Open()
	end

	local TabModule = require(Components.Tab):Init(Window)
	function Window:AddTab(TabConfig)
		return TabModule:New(TabConfig.Title, TabConfig.Icon, Window.TabHolder)
	end

	function Window:SelectTab(Tab)
		TabModule:SelectTab(Tab)
	end

	Creator.AddSignal(Window.TabHolder:GetPropertyChangedSignal("CanvasPosition"), function()
		LastValue = TabModule:GetCurrentTabPos() + 16
		LastTime = 0
		Window.SelectorPosMotor:setGoal(Instant(TabModule:GetCurrentTabPos()))
	end)

	return Window
end

end
factories[nodes["Creator"]]=function(require,script)
local Root = script.Parent
local Themes = require(Root.Themes)
local Flipper = require(Root.Packages.Flipper)

local Creator = {
	Registry = {},
	Signals = {},
	Motors = setmetatable({}, {__mode = "k"}),
	TransparencyMotors = {},
	DefaultProperties = {
		ScreenGui = {
			ResetOnSpawn = false,
			ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		},
		Frame = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
		},
		ScrollingFrame = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			ScrollBarImageColor3 = Color3.new(0, 0, 0),
		},
		TextLabel = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			Font = Enum.Font.SourceSans,
			Text = "",
			TextColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 1,
			TextSize = 14,
		},
		TextButton = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			AutoButtonColor = false,
			Font = Enum.Font.SourceSans,
			Text = "",
			TextColor3 = Color3.new(0, 0, 0),
			TextSize = 14,
		},
		TextBox = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			ClearTextOnFocus = false,
			Font = Enum.Font.SourceSans,
			Text = "",
			TextColor3 = Color3.new(0, 0, 0),
			TextSize = 14,
		},
		ImageLabel = {
			BackgroundTransparency = 1,
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
		},
		ImageButton = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			AutoButtonColor = false,
		},
		CanvasGroup = {
			BackgroundColor3 = Color3.new(1, 1, 1),
			BorderColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0,
		},
	},
}

local function ApplyCustomProps(Object, Props)
	if Props.ThemeTag then
		Creator.AddThemeObject(Object, Props.ThemeTag)
	end
end

function Creator.AddSignal(Signal, Function)
	table.insert(Creator.Signals, Signal:Connect(Function))
end

function Creator.Disconnect()
	for motor in pairs(Creator.Motors) do motor:stop() end
	table.clear(Creator.Motors)
	for Idx = #Creator.Signals, 1, -1 do
		local Connection = table.remove(Creator.Signals, Idx)
		Connection:Disconnect()
	end
end

function Creator.GetThemeProperty(Property)
	if Themes[require(Root).Theme][Property] then
		return Themes[require(Root).Theme][Property]
	end
	return Themes["Dark"][Property]
end

function Creator.UpdateTheme()
	for Instance, Object in next, Creator.Registry do
		for Property, ColorIdx in next, Object.Properties do
			Instance[Property] = Creator.GetThemeProperty(ColorIdx)
		end
	end

	for _, Motor in next, Creator.TransparencyMotors do
		Motor:setGoal(Flipper.Instant.new(Creator.GetThemeProperty("ElementTransparency")))
	end
end

function Creator.AddThemeObject(Object, Properties)
	local Idx = #Creator.Registry + 1
	local Data = {
		Object = Object,
		Properties = Properties,
		Idx = Idx,
	}

	Creator.Registry[Object] = Data
	Object.Destroying:Connect(function() Creator.Registry[Object] = nil end)
	Creator.UpdateTheme()
	return Object
end

function Creator.OverrideTag(Object, Properties)
	Creator.Registry[Object].Properties = Properties
	Creator.UpdateTheme()
end

function Creator.New(Name, Properties, Children)
	local Object = Instance.new(Name)

	-- Default properties
	for Name, Value in next, Creator.DefaultProperties[Name] or {} do
		Object[Name] = Value
	end

	-- Properties
	for Name, Value in next, Properties or {} do
		if Name ~= "ThemeTag" then
			Object[Name] = Value
		end
	end

	-- Children
	for _, Child in next, Children or {} do
		Child.Parent = Object
	end

	ApplyCustomProps(Object, Properties)
	return Object
end

function Creator.SpringMotor(Initial, Instance, Prop, IgnoreDialogCheck, ResetOnThemeChange)
	IgnoreDialogCheck = IgnoreDialogCheck or false
	ResetOnThemeChange = ResetOnThemeChange or false
	local Motor = Flipper.SingleMotor.new(Initial)
	Creator.Motors[Motor] = true
	Instance.Destroying:Connect(function()
		Motor:stop()
		Creator.Motors[Motor] = nil
		local index = table.find(Creator.TransparencyMotors, Motor)
		if index then table.remove(Creator.TransparencyMotors, index) end
	end)
	Motor:onStep(function(value)
		Instance[Prop] = value
	end)

	if ResetOnThemeChange then
		table.insert(Creator.TransparencyMotors, Motor)
	end

	local function SetValue(Value, Ignore)
		Ignore = Ignore or false
		if not IgnoreDialogCheck then
			if not Ignore then
				if Prop == "BackgroundTransparency" and require(Root).DialogOpen then
					return
				end
			end
		end
		Motor:setGoal(Flipper.Spring.new(Value, { frequency = 8 }))
	end

	return Motor, SetValue
end

return Creator

end
factories[nodes["Elements/Button"]]=function(require,script)
local Root = script.Parent.Parent
local Creator = require(Root.Creator)

local New = Creator.New
local Components = Root.Components

local Element = {}
Element.__index = Element
Element.__type = "Button"

function Element:New(Config)
	assert(Config.Title, "Button - Missing Title")
	Config.Callback = Config.Callback or function() end

	local ButtonFrame = require(Components.Element)(Config.Title, Config.Description, self.Container, true)

	local ButtonIco = New("ImageLabel", {
		Image = "rbxassetid://10709791437",
		Size = UDim2.fromOffset(16, 16),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		BackgroundTransparency = 1,
		Parent = ButtonFrame.Frame,
		ThemeTag = {
			ImageColor3 = "Text",
		},
	})

	Creator.AddSignal(ButtonFrame.Frame.Activated, function()
		self.Library:SafeCallback(Config.Callback)
	end)

	return ButtonFrame
end

return Element

end
factories[nodes["Elements/Colorpicker"]]=function(require,script)
local UserInputService = game:GetService("UserInputService")
local TouchInputService = game:GetService("TouchInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local RenderStepped = RunService.RenderStepped
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local Root = script.Parent.Parent
local Creator = require(Root.Creator)

local New = Creator.New
local Components = Root.Components

local Element = {}
Element.__index = Element
Element.__type = "Colorpicker"

function Element:New(Idx, Config)
	local Library = self.Library
	assert(Config.Title, "Colorpicker - Missing Title")
	assert(Config.Default, "AddColorPicker: Missing default value.")

	local Colorpicker = {
		Value = Config.Default,
		Transparency = Config.Transparency or 0,
		Type = "Colorpicker",
		Title = type(Config.Title) == "string" and Config.Title or "Colorpicker",
		Callback = Config.Callback or function(Color) end,
	}

	function Colorpicker:SetHSVFromRGB(Color)
		local H, S, V = Color3.toHSV(Color)
		Colorpicker.Hue = H
		Colorpicker.Sat = S
		Colorpicker.Vib = V
	end

	Colorpicker:SetHSVFromRGB(Colorpicker.Value)

	local ColorpickerFrame = require(Components.Element)(Config.Title, Config.Description, self.Container, true)
	Colorpicker.Frame = ColorpickerFrame.Frame

	Colorpicker.SetTitle = ColorpickerFrame.SetTitle
	Colorpicker.SetDesc = ColorpickerFrame.SetDesc

	local DisplayFrameColor = New("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Colorpicker.Value,
		Parent = ColorpickerFrame.Frame,
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 4),
		}),
	})

	local DisplayFrame = New("ImageLabel", {
		Size = UDim2.fromOffset(26, 26),
		Position = UDim2.new(1, -10, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		Parent = ColorpickerFrame.Frame,
		Image = "http://www.roblox.com/asset/?id=14204231522",
		ImageTransparency = 0.45,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(40, 40),
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 4),
		}),
		DisplayFrameColor,
	})

	local function CreateColorDialog()
		local Dialog = require(Components.Dialog):Create()
		Dialog.Title.Text = Colorpicker.Title
		Dialog.Root.Size = UDim2.fromOffset(430, 330)

		local Hue, Sat, Vib = Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib
		local Transparency = Colorpicker.Transparency

		local function CreateInput()
			local Box = require(Components.Textbox)()
			Box.Frame.Parent = Dialog.Root
			Box.Frame.Size = UDim2.new(0, 90, 0, 32)

			return Box
		end

		local function CreateInputLabel(Text, Pos)
			return New("TextLabel", {
				FontFace = Font.new(
					"rbxasset://fonts/families/GothamSSm.json",
					Enum.FontWeight.Medium,
					Enum.FontStyle.Normal
				),
				Text = Text,
				TextColor3 = Color3.fromRGB(240, 240, 240),
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				Size = UDim2.new(1, 0, 0, 32),
				Position = Pos,
				BackgroundTransparency = 1,
				Parent = Dialog.Root,
				ThemeTag = {
					TextColor3 = "Text",
				},
			})
		end

		local function GetRGB()
			local Value = Color3.fromHSV(Hue, Sat, Vib)
			return { R = math.floor(Value.r * 255), G = math.floor(Value.g * 255), B = math.floor(Value.b * 255) }
		end

		local SatCursor = New("ImageLabel", {
			Size = UDim2.new(0, 18, 0, 18),
			ScaleType = Enum.ScaleType.Fit,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Image = "http://www.roblox.com/asset/?id=4805639000",
		})

		local SatVibMap = New("ImageLabel", {
			Size = UDim2.fromOffset(180, 160),
			Position = UDim2.fromOffset(20, 55),
			Image = "rbxassetid://4155801252",
			BackgroundColor3 = Colorpicker.Value,
			BackgroundTransparency = 0,
			Parent = Dialog.Root,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 4),
			}),
			SatCursor,
		})

		local OldColorFrame = New("Frame", {
			BackgroundColor3 = Colorpicker.Value,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = Colorpicker.Transparency,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 4),
			}),
		})

		local OldColorFrameChecker = New("ImageLabel", {
			Image = "http://www.roblox.com/asset/?id=14204231522",
			ImageTransparency = 0.45,
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.fromOffset(40, 40),
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(112, 220),
			Size = UDim2.fromOffset(88, 24),
			Parent = Dialog.Root,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 4),
			}),
			New("UIStroke", {
				Thickness = 2,
				Transparency = 0.75,
			}),
			OldColorFrame,
		})

		local DialogDisplayFrame = New("Frame", {
			BackgroundColor3 = Colorpicker.Value,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 0,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 4),
			}),
		})

		local DialogDisplayFrameChecker = New("ImageLabel", {
			Image = "http://www.roblox.com/asset/?id=14204231522",
			ImageTransparency = 0.45,
			ScaleType = Enum.ScaleType.Tile,
			TileSize = UDim2.fromOffset(40, 40),
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(20, 220),
			Size = UDim2.fromOffset(88, 24),
			Parent = Dialog.Root,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(0, 4),
			}),
			New("UIStroke", {
				Thickness = 2,
				Transparency = 0.75,
			}),
			DialogDisplayFrame,
		})

		local SequenceTable = {}

		for Color = 0, 1, 0.1 do
			table.insert(SequenceTable, ColorSequenceKeypoint.new(Color, Color3.fromHSV(Color, 1, 1)))
		end

		local HueSliderGradient = New("UIGradient", {
			Color = ColorSequence.new(SequenceTable),
			Rotation = 90,
		})

		local HueDragHolder = New("Frame", {
			Size = UDim2.new(1, 0, 1, -10),
			Position = UDim2.fromOffset(0, 5),
			BackgroundTransparency = 1,
		})

		local HueDrag = New("ImageLabel", {
			Size = UDim2.fromOffset(14, 14),
			Image = "http://www.roblox.com/asset/?id=12266946128",
			Parent = HueDragHolder,
			ThemeTag = {
				ImageColor3 = "DialogInput",
			},
		})

		local HueSlider = New("Frame", {
			Size = UDim2.fromOffset(12, 190),
			Position = UDim2.fromOffset(210, 55),
			Parent = Dialog.Root,
		}, {
			New("UICorner", {
				CornerRadius = UDim.new(1, 0),
			}),
			HueSliderGradient,
			HueDragHolder,
		})

		local HexInput = CreateInput()
		HexInput.Frame.Position = UDim2.fromOffset(Config.Transparency and 260 or 240, 55)
		CreateInputLabel("Hex", UDim2.fromOffset(Config.Transparency and 360 or 340, 55))

		local RedInput = CreateInput()
		RedInput.Frame.Position = UDim2.fromOffset(Config.Transparency and 260 or 240, 95)
		CreateInputLabel("Red", UDim2.fromOffset(Config.Transparency and 360 or 340, 95))

		local GreenInput = CreateInput()
		GreenInput.Frame.Position = UDim2.fromOffset(Config.Transparency and 260 or 240, 135)
		CreateInputLabel("Green", UDim2.fromOffset(Config.Transparency and 360 or 340, 135))

		local BlueInput = CreateInput()
		BlueInput.Frame.Position = UDim2.fromOffset(Config.Transparency and 260 or 240, 175)
		CreateInputLabel("Blue", UDim2.fromOffset(Config.Transparency and 360 or 340, 175))

		local AlphaInput
		if Config.Transparency then
			AlphaInput = CreateInput()
			AlphaInput.Frame.Position = UDim2.fromOffset(260, 215)
			CreateInputLabel("Alpha", UDim2.fromOffset(360, 215))
		end

		local TransparencySlider, TransparencyDrag, TransparencyColor
		if Config.Transparency then
			local TransparencyDragHolder = New("Frame", {
				Size = UDim2.new(1, 0, 1, -10),
				Position = UDim2.fromOffset(0, 5),
				BackgroundTransparency = 1,
			})

			TransparencyDrag = New("ImageLabel", {
				Size = UDim2.fromOffset(14, 14),
				Image = "http://www.roblox.com/asset/?id=12266946128",
				Parent = TransparencyDragHolder,
				ThemeTag = {
					ImageColor3 = "DialogInput",
				},
			})

			TransparencyColor = New("Frame", {
				Size = UDim2.fromScale(1, 1),
			}, {
				New("UIGradient", {
					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1),
					}),
					Rotation = 270,
				}),
				New("UICorner", {
					CornerRadius = UDim.new(1, 0),
				}),
			})

			TransparencySlider = New("Frame", {
				Size = UDim2.fromOffset(12, 190),
				Position = UDim2.fromOffset(230, 55),
				Parent = Dialog.Root,
				BackgroundTransparency = 1,
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(1, 0),
				}),
				New("ImageLabel", {
					Image = "http://www.roblox.com/asset/?id=14204231522",
					ImageTransparency = 0.45,
					ScaleType = Enum.ScaleType.Tile,
					TileSize = UDim2.fromOffset(40, 40),
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 1),
					Parent = Dialog.Root,
				}, {
					New("UICorner", {
						CornerRadius = UDim.new(1, 0),
					}),
				}),
				TransparencyColor,
				TransparencyDragHolder,
			})
		end

		local function Display()
			SatVibMap.BackgroundColor3 = Color3.fromHSV(Hue, 1, 1)
			HueDrag.Position = UDim2.new(0, -1, Hue, -6)
			SatCursor.Position = UDim2.new(Sat, 0, 1 - Vib, 0)
			DialogDisplayFrame.BackgroundColor3 = Color3.fromHSV(Hue, Sat, Vib)

			HexInput.Input.Text = "#" .. Color3.fromHSV(Hue, Sat, Vib):ToHex()
			RedInput.Input.Text = GetRGB()["R"]
			GreenInput.Input.Text = GetRGB()["G"]
			BlueInput.Input.Text = GetRGB()["B"]

			if Config.Transparency then
				TransparencyColor.BackgroundColor3 = Color3.fromHSV(Hue, Sat, Vib)
				DialogDisplayFrame.BackgroundTransparency = Transparency
				TransparencyDrag.Position = UDim2.new(0, -1, 1 - Transparency, -6)
				AlphaInput.Input.Text = require(Root):Round((1 - Transparency) * 100, 0) .. "%"
			end
		end

		Creator.AddSignal(HexInput.Input.FocusLost, function(Enter)
			if Enter then
				local Success, Result = pcall(Color3.fromHex, HexInput.Input.Text)
				if Success and typeof(Result) == "Color3" then
					Hue, Sat, Vib = Color3.toHSV(Result)
				end
			end
			Display()
		end)

		Creator.AddSignal(RedInput.Input.FocusLost, function(Enter)
			if Enter then
				local CurrentColor = GetRGB()
				local Success, Result = pcall(Color3.fromRGB, RedInput.Input.Text, CurrentColor["G"], CurrentColor["B"])
				if Success and typeof(Result) == "Color3" then
					if tonumber(RedInput.Input.Text) <= 255 then
						Hue, Sat, Vib = Color3.toHSV(Result)
					end
				end
			end
			Display()
		end)

		Creator.AddSignal(GreenInput.Input.FocusLost, function(Enter)
			if Enter then
				local CurrentColor = GetRGB()
				local Success, Result =
					pcall(Color3.fromRGB, CurrentColor["R"], GreenInput.Input.Text, CurrentColor["B"])
				if Success and typeof(Result) == "Color3" then
					if tonumber(GreenInput.Input.Text) <= 255 then
						Hue, Sat, Vib = Color3.toHSV(Result)
					end
				end
			end
			Display()
		end)

		Creator.AddSignal(BlueInput.Input.FocusLost, function(Enter)
			if Enter then
				local CurrentColor = GetRGB()
				local Success, Result =
					pcall(Color3.fromRGB, CurrentColor["R"], CurrentColor["G"], BlueInput.Input.Text)
				if Success and typeof(Result) == "Color3" then
					if tonumber(BlueInput.Input.Text) <= 255 then
						Hue, Sat, Vib = Color3.toHSV(Result)
					end
				end
			end
			Display()
		end)

		if Config.Transparency then
			Creator.AddSignal(AlphaInput.Input.FocusLost, function(Enter)
				if Enter then
					pcall(function()
						local Value = tonumber(AlphaInput.Input.Text)
						if Value >= 0 and Value <= 100 then
							Transparency = 1 - Value * 0.01
						end
					end)
				end
				Display()
			end)
		end

		Creator.AddSignal(SatVibMap.InputBegan, function(Input)
			if
				Input.UserInputType == Enum.UserInputType.MouseButton1
				or Input.UserInputType == Enum.UserInputType.Touch
			then
				while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
					local MinX = SatVibMap.AbsolutePosition.X
					local MaxX = MinX + SatVibMap.AbsoluteSize.X
					local MouseX = math.clamp(Mouse.X, MinX, MaxX)

					local MinY = SatVibMap.AbsolutePosition.Y
					local MaxY = MinY + SatVibMap.AbsoluteSize.Y
					local MouseY = math.clamp(Mouse.Y, MinY, MaxY)

					Sat = (MouseX - MinX) / (MaxX - MinX)
					Vib = 1 - ((MouseY - MinY) / (MaxY - MinY))
					Display()

					RenderStepped:Wait()
				end
			end
		end)

		Creator.AddSignal(HueSlider.InputBegan, function(Input)
			if
				Input.UserInputType == Enum.UserInputType.MouseButton1
				or Input.UserInputType == Enum.UserInputType.Touch
			then
				while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
					local MinY = HueSlider.AbsolutePosition.Y
					local MaxY = MinY + HueSlider.AbsoluteSize.Y
					local MouseY = math.clamp(Mouse.Y, MinY, MaxY)

					Hue = ((MouseY - MinY) / (MaxY - MinY))
					Display()

					RenderStepped:Wait()
				end
			end
		end)

		if Config.Transparency then
			Creator.AddSignal(TransparencySlider.InputBegan, function(Input)
				if Input.UserInputType == Enum.UserInputType.MouseButton1 then
					while UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) do
						local MinY = TransparencySlider.AbsolutePosition.Y
						local MaxY = MinY + TransparencySlider.AbsoluteSize.Y
						local MouseY = math.clamp(Mouse.Y, MinY, MaxY)

						Transparency = 1 - ((MouseY - MinY) / (MaxY - MinY))
						Display()

						RenderStepped:Wait()
					end
				end
			end)
		end

		Display()

		Dialog:Button("Done", function()
			Colorpicker:SetValue({ Hue, Sat, Vib }, Transparency)
		end)
		Dialog:Button("Cancel")
		Dialog:Open()
	end

	function Colorpicker:Display()
		Colorpicker.Value = Color3.fromHSV(Colorpicker.Hue, Colorpicker.Sat, Colorpicker.Vib)

		DisplayFrameColor.BackgroundColor3 = Colorpicker.Value
		DisplayFrameColor.BackgroundTransparency = Colorpicker.Transparency

		Element.Library:SafeCallback(Colorpicker.Callback, Colorpicker.Value)
		Element.Library:SafeCallback(Colorpicker.Changed, Colorpicker.Value)
	end

	function Colorpicker:SetValue(HSV, Transparency)
		local Color = Color3.fromHSV(HSV[1], HSV[2], HSV[3])

		Colorpicker.Transparency = Transparency or 0
		Colorpicker:SetHSVFromRGB(Color)
		Colorpicker:Display()
	end

	function Colorpicker:SetValueRGB(Color, Transparency)
		Colorpicker.Transparency = Transparency or 0
		Colorpicker:SetHSVFromRGB(Color)
		Colorpicker:Display()
	end

	function Colorpicker:OnChanged(Func)
		Colorpicker.Changed = Func
		Func(Colorpicker.Value)
	end

	function Colorpicker:Destroy()
		ColorpickerFrame:Destroy()
		Library.Options[Idx] = nil
	end

	Creator.AddSignal(ColorpickerFrame.Frame.Activated, function()
		CreateColorDialog()
	end)

	Colorpicker:Display()

	Library.Options[Idx] = Colorpicker
	return Colorpicker
end

return Element

end
factories[nodes["Elements/Dropdown"]]=function(require,script)
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Mouse = game:GetService("Players").LocalPlayer:GetMouse()
local Camera = game:GetService("Workspace").CurrentCamera

local Root = script.Parent.Parent
local Creator = require(Root.Creator)
local Flipper = require(Root.Packages.Flipper)

local New = Creator.New
local Components = Root.Components

local Element = {}
Element.__index = Element
Element.__type = "Dropdown"

function Element:New(Idx, Config)
	local Library = self.Library

	local Dropdown = {
		Values = Config.Values,
		Value = Config.Default,
		Multi = Config.Multi,
		Buttons = {},
		Opened = false,
		Type = "Dropdown",
		Callback = Config.Callback or function() end,
	}

	local DropdownFrame = require(Components.Element)(Config.Title, Config.Description, self.Container, false)
	Dropdown.Frame = DropdownFrame.Frame
	DropdownFrame.DescLabel.Size = UDim2.new(1, -170, 0, 14)
	DropdownFrame.TitleLabel.Size = UDim2.new(1, -170, 0, 14)

	Dropdown.SetTitle = DropdownFrame.SetTitle
	Dropdown.SetDesc = DropdownFrame.SetDesc

	local DropdownDisplay = New("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
		Text = "Value",
		TextColor3 = Color3.fromRGB(240, 240, 240),
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, -30, 0, 14),
		Position = UDim2.new(0, 8, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ThemeTag = {
			TextColor3 = "Text",
		},
	})

	local DropdownIco = New("ImageLabel", {
		Image = "rbxassetid://10709790948",
		Size = UDim2.fromOffset(16, 16),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -8, 0.5, 0),
		BackgroundTransparency = 1,
		ThemeTag = {
			ImageColor3 = "SubText",
		},
	})

	local DropdownInner = New("TextButton", {
		Size = UDim2.fromOffset(160, 30),
		Position = UDim2.new(1, -10, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 0.9,
		Parent = DropdownFrame.Frame,
		ThemeTag = {
			BackgroundColor3 = "DropdownFrame",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 5),
		}),
		New("UIStroke", {
			Transparency = 0.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			ThemeTag = {
				Color = "InElementBorder",
			},
		}),
		DropdownIco,
		DropdownDisplay,
	})

	local DropdownListLayout = New("UIListLayout", {
		Padding = UDim.new(0, 3),
	})

	local DropdownScrollFrame = New("ScrollingFrame", {
		Size = UDim2.new(1, -5, 1, -10),
		Position = UDim2.fromOffset(5, 5),
		BackgroundTransparency = 1,
		BottomImage = "rbxassetid://6889812791",
		MidImage = "rbxassetid://6889812721",
		TopImage = "rbxassetid://6276641225",
		ScrollBarImageColor3 = Color3.fromRGB(255, 255, 255),
		ScrollBarImageTransparency = 0.95,
		ScrollBarThickness = 4,
		BorderSizePixel = 0,
		CanvasSize = UDim2.fromScale(0, 0),
	}, {
		DropdownListLayout,
	})

	local DropdownHolderFrame = New("Frame", {
		Size = UDim2.fromScale(1, 0.6),
		ThemeTag = {
			BackgroundColor3 = "DropdownHolder",
		},
	}, {
		DropdownScrollFrame,
		New("UICorner", {
			CornerRadius = UDim.new(0, 7),
		}),
		New("UIStroke", {
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			ThemeTag = {
				Color = "DropdownBorder",
			},
		}),
		New("ImageLabel", {
			BackgroundTransparency = 1,
			Image = "http://www.roblox.com/asset/?id=5554236805",
			ScaleType = Enum.ScaleType.Slice,
			SliceCenter = Rect.new(23, 23, 277, 277),
			Size = UDim2.fromScale(1, 1) + UDim2.fromOffset(30, 30),
			Position = UDim2.fromOffset(-15, -15),
			ImageColor3 = Color3.fromRGB(0, 0, 0),
			ImageTransparency = 0.1,
		}),
	})

	local DropdownHolderCanvas = New("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(170, 300),
		Parent = self.Library.GUI,
		Visible = false,
	}, {
		DropdownHolderFrame,
		New("UISizeConstraint", {
			MinSize = Vector2.new(170, 0),
		}),
	})
	table.insert(Library.OpenFrames, DropdownHolderCanvas)

	local function RecalculateListPosition()
		Camera = workspace.CurrentCamera or Camera
		local Add = 0
		if Camera.ViewportSize.Y - DropdownInner.AbsolutePosition.Y < DropdownHolderCanvas.AbsoluteSize.Y - 5 then
			Add = DropdownHolderCanvas.AbsoluteSize.Y
				- 5
				- (Camera.ViewportSize.Y - DropdownInner.AbsolutePosition.Y)
				+ 40
		end
		DropdownHolderCanvas.Position =
			UDim2.fromOffset(DropdownInner.AbsolutePosition.X - 1, DropdownInner.AbsolutePosition.Y - 5 - Add)
	end

	local ListSizeX = 0
	local function RecalculateListSize()
		if #Dropdown.Values > 10 then
			DropdownHolderCanvas.Size = UDim2.fromOffset(ListSizeX, 392)
		else
			DropdownHolderCanvas.Size = UDim2.fromOffset(ListSizeX, DropdownListLayout.AbsoluteContentSize.Y + 10)
		end
	end

	local function RecalculateCanvasSize()
		DropdownScrollFrame.CanvasSize = UDim2.fromOffset(0, DropdownListLayout.AbsoluteContentSize.Y)
	end

	RecalculateListPosition()
	RecalculateListSize()

	Creator.AddSignal(DropdownInner:GetPropertyChangedSignal("AbsolutePosition"), RecalculateListPosition)

	Creator.AddSignal(DropdownInner.Activated, function()
		Dropdown:Open()
	end)

	Creator.AddSignal(UserInputService.InputBegan, function(Input)
		if
			Input.UserInputType == Enum.UserInputType.MouseButton1
			or Input.UserInputType == Enum.UserInputType.Touch
		then
			local AbsPos, AbsSize = DropdownHolderFrame.AbsolutePosition, DropdownHolderFrame.AbsoluteSize
			if
				Input.Position.X < AbsPos.X
				or Input.Position.X > AbsPos.X + AbsSize.X
				or Input.Position.Y < (AbsPos.Y - 20 - 1)
				or Input.Position.Y > AbsPos.Y + AbsSize.Y
			then
				Dropdown:Close()
			end
		end
	end)

	local ScrollFrame = self.ScrollFrame
	function Dropdown:Open()
		Dropdown.Opened = true
		ScrollFrame.ScrollingEnabled = false
		DropdownHolderCanvas.Visible = true
		TweenService:Create(
			DropdownHolderFrame,
			TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{ Size = UDim2.fromScale(1, 1) }
		):Play()
	end

	function Dropdown:Close()
		Dropdown.Opened = false
		ScrollFrame.ScrollingEnabled = true
		DropdownHolderFrame.Size = UDim2.fromScale(1, 0.6)
		DropdownHolderCanvas.Visible = false
	end

	function Dropdown:Display()
		local Values = Dropdown.Values
		local Str = ""

		if Config.Multi then
			for Idx, Value in next, Values do
				if Dropdown.Value[Value] then
					Str = Str .. Value .. ", "
				end
			end
			Str = Str:sub(1, #Str - 2)
		else
			Str = Dropdown.Value or ""
		end

		DropdownDisplay.Text = (Str == "" and "--" or Str)
	end

	function Dropdown:GetActiveValues()
		if Config.Multi then
			local T = {}

			for Value, Bool in next, Dropdown.Value do
				table.insert(T, Value)
			end

			return T
		else
			return Dropdown.Value and 1 or 0
		end
	end

	function Dropdown:BuildDropdownList()
		local Values = Dropdown.Values
		local Buttons = {}

		for _, Element in next, DropdownScrollFrame:GetChildren() do
			if not Element:IsA("UIListLayout") then
				Element:Destroy()
			end
		end

		local Count = 0

		for Idx, Value in next, Values do
			local Table = {}

			Count = Count + 1

			local ButtonSelector = New("Frame", {
				Size = UDim2.fromOffset(4, 14),
				BackgroundColor3 = Color3.fromRGB(76, 194, 255),
				Position = UDim2.fromOffset(-1, 16),
				AnchorPoint = Vector2.new(0, 0.5),
				ThemeTag = {
					BackgroundColor3 = "Accent",
				},
			}, {
				New("UICorner", {
					CornerRadius = UDim.new(0, 2),
				}),
			})

			local ButtonLabel = New("TextLabel", {
				FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
				Text = Value,
				TextColor3 = Color3.fromRGB(200, 200, 200),
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(1, 1),
				Position = UDim2.fromOffset(10, 0),
				Name = "ButtonLabel",
				ThemeTag = {
					TextColor3 = "Text",
				},
			})

			local Button = New("TextButton", {
				Size = UDim2.new(1, -5, 0, 32),
				BackgroundTransparency = 1,
				ZIndex = 23,
				Text = "",
				Parent = DropdownScrollFrame,
				ThemeTag = {
					BackgroundColor3 = "DropdownOption",
				},
			}, {
				ButtonSelector,
				ButtonLabel,
				New("UICorner", {
					CornerRadius = UDim.new(0, 6),
				}),
			})

			local Selected

			if Config.Multi then
				Selected = Dropdown.Value[Value]
			else
				Selected = Dropdown.Value == Value
			end

			local BackMotor, SetBackTransparency = Creator.SpringMotor(1, Button, "BackgroundTransparency")
			local SelMotor, SetSelTransparency = Creator.SpringMotor(1, ButtonSelector, "BackgroundTransparency")
			local SelectorSizeMotor = Flipper.SingleMotor.new(6)

			SelectorSizeMotor:onStep(function(value)
				ButtonSelector.Size = UDim2.new(0, 4, 0, value)
			end)

			Creator.AddSignal(Button.MouseEnter, function()
				SetBackTransparency(Selected and 0.85 or 0.89)
			end)
			Creator.AddSignal(Button.MouseLeave, function()
				SetBackTransparency(Selected and 0.89 or 1)
			end)
			Creator.AddSignal(Button.MouseButton1Down, function()
				SetBackTransparency(0.92)
			end)
			Creator.AddSignal(Button.MouseButton1Up, function()
				SetBackTransparency(Selected and 0.85 or 0.89)
			end)

			function Table:UpdateButton()
				if Config.Multi then
					Selected = Dropdown.Value[Value]
					if Selected then
						SetBackTransparency(0.89)
					end
				else
					Selected = Dropdown.Value == Value
					SetBackTransparency(Selected and 0.89 or 1)
				end

				SelectorSizeMotor:setGoal(Flipper.Spring.new(Selected and 14 or 6, { frequency = 6 }))
				SetSelTransparency(Selected and 0 or 1)
			end

			Creator.AddSignal(Button.Activated, function()
				if
					true
				then
					local Try = not Selected

					if Dropdown:GetActiveValues() == 1 and not Try and not Config.AllowNull then
					else
						if Config.Multi then
							Selected = Try
							Dropdown.Value[Value] = Selected and true or nil
						else
							Selected = Try
							Dropdown.Value = Selected and Value or nil

							for _, OtherButton in next, Buttons do
								OtherButton:UpdateButton()
							end
						end

						Table:UpdateButton()
						Dropdown:Display()

						Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
						Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
						if not Dropdown.Multi then Dropdown:Close() end
					end
				end
			end)

			Table:UpdateButton()
			Dropdown:Display()

			Buttons[Button] = Table
		end

		ListSizeX = 0
		for Button, Table in next, Buttons do
			if Button.ButtonLabel then
				if Button.ButtonLabel.TextBounds.X > ListSizeX then
					ListSizeX = Button.ButtonLabel.TextBounds.X
				end
			end
		end
		ListSizeX = ListSizeX + 30

		RecalculateCanvasSize()
		RecalculateListSize()
	end

	function Dropdown:SetValues(NewValues)
		if NewValues then
			Dropdown.Values = NewValues
		end

		Dropdown:BuildDropdownList()
	end

	function Dropdown:OnChanged(Func)
		Dropdown.Changed = Func
		Func(Dropdown.Value)
	end

	function Dropdown:SetValue(Val)
		if Dropdown.Multi then
			local nTable = {}

			for Value, Bool in next, Val do
				if table.find(Dropdown.Values, Value) then
					nTable[Value] = true
				end
			end

			Dropdown.Value = nTable
		else
			if not Val then
				Dropdown.Value = nil
			elseif table.find(Dropdown.Values, Val) then
				Dropdown.Value = Val
			end
		end

		Dropdown:BuildDropdownList()

		Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
		Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
	end

	function Dropdown:Destroy()
		DropdownFrame:Destroy()
		Library.Options[Idx] = nil
	end

	Dropdown:BuildDropdownList()
	Dropdown:Display()

	local Defaults = {}

	if type(Config.Default) == "string" then
		local Idx = table.find(Dropdown.Values, Config.Default)
		if Idx then
			table.insert(Defaults, Idx)
		end
	elseif type(Config.Default) == "table" then
		for _, Value in next, Config.Default do
			local Idx = table.find(Dropdown.Values, Value)
			if Idx then
				table.insert(Defaults, Idx)
			end
		end
	elseif type(Config.Default) == "number" and Dropdown.Values[Config.Default] ~= nil then
		table.insert(Defaults, Config.Default)
	end

	if next(Defaults) then
		for i = 1, #Defaults do
			local Index = Defaults[i]
			if Config.Multi then
				Dropdown.Value[Dropdown.Values[Index]] = true
			else
				Dropdown.Value = Dropdown.Values[Index]
			end

			if not Config.Multi then
				break
			end
		end

		Dropdown:BuildDropdownList()
		Dropdown:Display()
	end

	Library.Options[Idx] = Dropdown
	return Dropdown
end

return Element

end
factories[nodes["Elements"]]=function(require,script)
local Elements = {}

for _, Theme in next, script:GetChildren() do
	table.insert(Elements, require(Theme))
end

return Elements

end
factories[nodes["Elements/Input"]]=function(require,script)
local Root = script.Parent.Parent
local Creator = require(Root.Creator)

local New = Creator.New
local AddSignal = Creator.AddSignal
local Components = Root.Components

local Element = {}
Element.__index = Element
Element.__type = "Input"

function Element:New(Idx, Config)
	local Library = self.Library
	assert(Config.Title, "Input - Missing Title")
	Config.Callback = Config.Callback or function() end

	local Input = {
		Value = Config.Default or "",
		Numeric = Config.Numeric or false,
		Finished = Config.Finished or false,
		Callback = Config.Callback or function(Value) end,
		Type = "Input",
	}

	local InputFrame = require(Components.Element)(Config.Title, Config.Description, self.Container, false)
	Input.Frame = InputFrame.Frame

	Input.SetTitle = InputFrame.SetTitle
	Input.SetDesc = InputFrame.SetDesc

	local Textbox = require(Components.Textbox)(InputFrame.Frame, true)
	Textbox.Frame.Position = UDim2.new(1, -10, 0.5, 0)
	Textbox.Frame.AnchorPoint = Vector2.new(1, 0.5)
	Textbox.Frame.Size = UDim2.fromOffset(160, 30)
	Textbox.Input.Text = Config.Default or ""
	Textbox.Input.PlaceholderText = Config.Placeholder or ""

	local Box = Textbox.Input

	function Input:SetValue(Text)
		if Config.MaxLength and #Text > Config.MaxLength then
			Text = Text:sub(1, Config.MaxLength)
		end

		if Input.Numeric then
			if (not tonumber(Text)) and Text:len() > 0 then
				Text = Input.Value
			end
		end

		Input.Value = Text
		Box.Text = Text

		Library:SafeCallback(Input.Callback, Input.Value)
		Library:SafeCallback(Input.Changed, Input.Value)
	end

	if Input.Finished then
		AddSignal(Box.FocusLost, function(enter)
			if not enter then
				return
			end
			Input:SetValue(Box.Text)
		end)
	else
		AddSignal(Box:GetPropertyChangedSignal("Text"), function()
			Input:SetValue(Box.Text)
		end)
	end

	function Input:OnChanged(Func)
		Input.Changed = Func
		Func(Input.Value)
	end

	function Input:Destroy()
		InputFrame:Destroy()
		Library.Options[Idx] = nil
	end

	Library.Options[Idx] = Input
	return Input
end

return Element

end
factories[nodes["Elements/Keybind"]]=function(require,script)
local UserInputService = game:GetService("UserInputService")

local Root = script.Parent.Parent
local Creator = require(Root.Creator)

local New = Creator.New
local Components = Root.Components

local Element = {}
Element.__index = Element
Element.__type = "Keybind"

function Element:New(Idx, Config)
	local Library = self.Library
	assert(Config.Title, "KeyBind - Missing Title")
	assert(Config.Default, "KeyBind - Missing default value.")

	local Keybind = {
		Value = Config.Default,
		Toggled = false,
		Mode = Config.Mode or "Toggle",
		Type = "Keybind",
		Callback = Config.Callback or function(Value) end,
		ChangedCallback = Config.ChangedCallback or function(New) end,
	}

	local Picking = false

	local KeybindFrame = require(Components.Element)(Config.Title, Config.Description, self.Container, true)
	Keybind.Frame = KeybindFrame.Frame

	Keybind.SetTitle = KeybindFrame.SetTitle
	Keybind.SetDesc = KeybindFrame.SetDesc

	local KeybindDisplayLabel = New("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal),
		Text = Config.Default,
		TextColor3 = Color3.fromRGB(240, 240, 240),
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Center,
		Size = UDim2.new(0, 0, 0, 14),
		Position = UDim2.new(0, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		ThemeTag = {
			TextColor3 = "Text",
		},
	})

	local KeybindDisplayFrame = New("TextButton", {
		Size = UDim2.fromOffset(0, 30),
		Position = UDim2.new(1, -10, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundTransparency = 0.9,
		Parent = KeybindFrame.Frame,
		AutomaticSize = Enum.AutomaticSize.X,
		ThemeTag = {
			BackgroundColor3 = "Keybind",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 5),
		}),
		New("UIPadding", {
			PaddingLeft = UDim.new(0, 8),
			PaddingRight = UDim.new(0, 8),
		}),
		New("UIStroke", {
			Transparency = 0.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			ThemeTag = {
				Color = "InElementBorder",
			},
		}),
		KeybindDisplayLabel,
	})

	function Keybind:GetState()
		if UserInputService:GetFocusedTextBox() and Keybind.Mode ~= "Always" then
			return false
		end

		if Keybind.Mode == "Always" then
			return true
		elseif Keybind.Mode == "Hold" then
			if Keybind.Value == "None" then
				return false
			end

			local Key = Keybind.Value

			if Key == "MouseLeft" or Key == "MouseRight" then
				return Key == "MouseLeft" and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
					or Key == "MouseRight"
						and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
			else
				return UserInputService:IsKeyDown(Enum.KeyCode[Keybind.Value])
			end
		else
			return Keybind.Toggled
		end
	end

	function Keybind:SetValue(Key, Mode)
		Key = Key or Keybind.Key
		Mode = Mode or Keybind.Mode

		KeybindDisplayLabel.Text = Key
		Keybind.Value = Key
		Keybind.Mode = Mode
	end

	function Keybind:OnClick(Callback)
		Keybind.Clicked = Callback
	end

	function Keybind:OnChanged(Callback)
		Keybind.Changed = Callback
		Callback(Keybind.Value)
	end

	function Keybind:DoClick()
		Library:SafeCallback(Keybind.Callback, Keybind.Toggled)
		Library:SafeCallback(Keybind.Clicked, Keybind.Toggled)
	end

	function Keybind:Destroy()
		KeybindFrame:Destroy()
		Library.Options[Idx] = nil
	end

	Creator.AddSignal(KeybindDisplayFrame.InputBegan, function(Input)
		if
			Input.UserInputType == Enum.UserInputType.MouseButton1
			or Input.UserInputType == Enum.UserInputType.Touch
		then
			Picking = true
			KeybindDisplayLabel.Text = "..."

			wait(0.2)

			local Event
			Event = UserInputService.InputBegan:Connect(function(Input)
				local Key

				if Input.UserInputType == Enum.UserInputType.Keyboard then
					Key = Input.KeyCode.Name
				elseif Input.UserInputType == Enum.UserInputType.MouseButton1 then
					Key = "MouseLeft"
				elseif Input.UserInputType == Enum.UserInputType.MouseButton2 then
					Key = "MouseRight"
				end

				local EndedEvent
				EndedEvent = UserInputService.InputEnded:Connect(function(Input)
					if
						Input.KeyCode.Name == Key
						or Key == "MouseLeft" and Input.UserInputType == Enum.UserInputType.MouseButton1
						or Key == "MouseRight" and Input.UserInputType == Enum.UserInputType.MouseButton2
					then
						Picking = false

						KeybindDisplayLabel.Text = Key
						Keybind.Value = Key

						Library:SafeCallback(Keybind.ChangedCallback, Input.KeyCode or Input.UserInputType)
						Library:SafeCallback(Keybind.Changed, Input.KeyCode or Input.UserInputType)

						Event:Disconnect()
						EndedEvent:Disconnect()
					end
				end)
			end)
		end
	end)

	Creator.AddSignal(UserInputService.InputBegan, function(Input)
		if not Picking and not UserInputService:GetFocusedTextBox() then
			if Keybind.Mode == "Toggle" then
				local Key = Keybind.Value

				if Key == "MouseLeft" or Key == "MouseRight" then
					if
						Key == "MouseLeft" and Input.UserInputType == Enum.UserInputType.MouseButton1
						or Key == "MouseRight" and Input.UserInputType == Enum.UserInputType.MouseButton2
					then
						Keybind.Toggled = not Keybind.Toggled
						Keybind:DoClick()
					end
				elseif Input.UserInputType == Enum.UserInputType.Keyboard then
					if Input.KeyCode.Name == Key then
						Keybind.Toggled = not Keybind.Toggled
						Keybind:DoClick()
					end
				end
			end
		end
	end)

	Library.Options[Idx] = Keybind
	return Keybind
end

return Element

end
factories[nodes["Elements/Paragraph"]]=function(require,script)
local Root = script.Parent.Parent
local Components = Root.Components
local Flipper = require(Root.Packages.Flipper)
local Creator = require(Root.Creator)

local Paragraph = {}
Paragraph.__index = Paragraph
Paragraph.__type = "Paragraph"

function Paragraph:New(Config)
	assert(Config.Title, "Paragraph - Missing Title")
	Config.Content = Config.Content or ""

	local Paragraph = require(Components.Element)(Config.Title, Config.Content, Paragraph.Container, false)
	Paragraph.Frame.BackgroundTransparency = 0.92
	Paragraph.Border.Transparency = 0.6

	return Paragraph
end

return Paragraph

end
factories[nodes["Elements/Slider"]]=function(require,script)
local UserInputService = game:GetService("UserInputService")
local Root = script.Parent.Parent
local Creator = require(Root.Creator)

local New = Creator.New
local Components = Root.Components

local Element = {}
Element.__index = Element
Element.__type = "Slider"

function Element:New(Idx, Config)
	local Library = self.Library
	assert(Config.Title, "Slider - Missing Title.")
	assert(Config.Default, "Slider - Missing default value.")
	assert(Config.Min, "Slider - Missing minimum value.")
	assert(Config.Max, "Slider - Missing maximum value.")
	assert(Config.Rounding, "Slider - Missing rounding value.")

	local Slider = {
		Value = nil,
		Min = Config.Min,
		Max = Config.Max,
		Rounding = Config.Rounding,
		Callback = Config.Callback or function(Value) end,
		Type = "Slider",
	}

	local Dragging = false

	local SliderFrame = require(Components.Element)(Config.Title, Config.Description, self.Container, false)
	Slider.Frame = SliderFrame.Frame
	SliderFrame.DescLabel.Size = UDim2.new(1, -170, 0, 14)

	Slider.SetTitle = SliderFrame.SetTitle
	Slider.SetDesc = SliderFrame.SetDesc

	local SliderDot = New("ImageLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, -7, 0.5, 0),
		Size = UDim2.fromOffset(14, 14),
		Image = "http://www.roblox.com/asset/?id=12266946128",
		ThemeTag = {
			ImageColor3 = "Accent",
		},
	})

	local SliderRail = New("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(7, 0),
		Size = UDim2.new(1, -14, 1, 0),
	}, {
		SliderDot,
	})

	local SliderFill = New("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		ThemeTag = {
			BackgroundColor3 = "Accent",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(1, 0),
		}),
	})

	local SliderDisplay = New("TextLabel", {
		FontFace = Font.new("rbxasset://fonts/families/GothamSSm.json"),
		Text = "Value",
		TextSize = 12,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Right,
		BackgroundColor3 = Color3.fromRGB(255, 255, 255),
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 100, 0, 14),
		Position = UDim2.new(0, -4, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		ThemeTag = {
			TextColor3 = "SubText",
		},
	})

	local SliderInner = New("Frame", {
		Size = UDim2.new(1, 0, 0, 4),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		BackgroundTransparency = 0.4,
		Parent = SliderFrame.Frame,
		ThemeTag = {
			BackgroundColor3 = "SliderRail",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(1, 0),
		}),
		New("UISizeConstraint", {
			MaxSize = Vector2.new(150, math.huge),
		}),
		SliderDisplay,
		SliderFill,
		SliderRail,
	})

	Creator.AddSignal(SliderDot.InputBegan, function(Input)
		if
			Input.UserInputType == Enum.UserInputType.MouseButton1
			or Input.UserInputType == Enum.UserInputType.Touch
		then
			Dragging = true
		end
	end)

	Creator.AddSignal(SliderDot.InputEnded, function(Input)
		if
			Input.UserInputType == Enum.UserInputType.MouseButton1
			or Input.UserInputType == Enum.UserInputType.Touch
		then
			Dragging = false
		end
	end)

	Creator.AddSignal(UserInputService.InputChanged, function(Input)
		if
			Dragging
			and (
				Input.UserInputType == Enum.UserInputType.MouseMovement
				or Input.UserInputType == Enum.UserInputType.Touch
			)
		then
			local SizeScale =
				math.clamp((Input.Position.X - SliderRail.AbsolutePosition.X) / SliderRail.AbsoluteSize.X, 0, 1)
			Slider:SetValue(Slider.Min + ((Slider.Max - Slider.Min) * SizeScale))
		end
	end)

	function Slider:OnChanged(Func)
		Slider.Changed = Func
		Func(Slider.Value)
	end

	function Slider:SetValue(Value)
		self.Value = Library:Round(math.clamp(Value, Slider.Min, Slider.Max), Slider.Rounding)
		SliderDot.Position = UDim2.new((self.Value - Slider.Min) / (Slider.Max - Slider.Min), -7, 0.5, 0)
		SliderFill.Size = UDim2.fromScale((self.Value - Slider.Min) / (Slider.Max - Slider.Min), 1)
		SliderDisplay.Text = tostring(self.Value)

		Library:SafeCallback(Slider.Callback, self.Value)
		Library:SafeCallback(Slider.Changed, self.Value)
	end

	function Slider:Destroy()
		SliderFrame:Destroy()
		Library.Options[Idx] = nil
	end

	Slider:SetValue(Config.Default)

	Library.Options[Idx] = Slider
	return Slider
end

return Element

end
factories[nodes["Elements/Toggle"]]=function(require,script)
local TweenService = game:GetService("TweenService")
local Root = script.Parent.Parent
local Creator = require(Root.Creator)

local New = Creator.New
local Components = Root.Components

local Element = {}
Element.__index = Element
Element.__type = "Toggle"

function Element:New(Idx, Config)
	local Library = self.Library
	assert(Config.Title, "Toggle - Missing Title")

	local Toggle = {
		Value = Config.Default or false,
		Callback = Config.Callback or function(Value) end,
		Type = "Toggle",
	}

	local ToggleFrame = require(Components.Element)(Config.Title, Config.Description, self.Container, true)
	Toggle.Frame = ToggleFrame.Frame
	ToggleFrame.DescLabel.Size = UDim2.new(1, -54, 0, 14)
	ToggleFrame.TitleLabel.Size = UDim2.new(1, -54, 0, 14)

	Toggle.SetTitle = ToggleFrame.SetTitle
	Toggle.SetDesc = ToggleFrame.SetDesc

	local ToggleCircle = New("ImageLabel", {
		AnchorPoint = Vector2.new(0, 0.5),
		Size = UDim2.fromOffset(14, 14),
		Position = UDim2.new(0, 2, 0.5, 0),
		Image = "http://www.roblox.com/asset/?id=12266946128",
		ImageTransparency = 0.5,
		ThemeTag = {
			ImageColor3 = "ToggleSlider",
		},
	})

	local ToggleBorder = New("UIStroke", {
		Transparency = 0.5,
		ThemeTag = {
			Color = "ToggleSlider",
		},
	})

	local ToggleSlider = New("Frame", {
		Size = UDim2.fromOffset(36, 18),
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Parent = ToggleFrame.Frame,
		BackgroundTransparency = 1,
		ThemeTag = {
			BackgroundColor3 = "Accent",
		},
	}, {
		New("UICorner", {
			CornerRadius = UDim.new(0, 9),
		}),
		ToggleBorder,
		ToggleCircle,
	})

	function Toggle:OnChanged(Func)
		Toggle.Changed = Func
		Func(Toggle.Value)
	end

	function Toggle:SetValue(Value)
		Value = not not Value
		Toggle.Value = Value

		Creator.OverrideTag(ToggleBorder, { Color = Toggle.Value and "Accent" or "ToggleSlider" })
		Creator.OverrideTag(ToggleCircle, { ImageColor3 = Toggle.Value and "ToggleToggled" or "ToggleSlider" })
		TweenService:Create(
			ToggleCircle,
			TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
			{ Position = UDim2.new(0, Toggle.Value and 19 or 2, 0.5, 0) }
		):Play()
		TweenService:Create(
			ToggleSlider,
			TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
			{ BackgroundTransparency = Toggle.Value and 0 or 1 }
		):Play()
		ToggleCircle.ImageTransparency = Toggle.Value and 0 or 0.5

		Library:SafeCallback(Toggle.Callback, Toggle.Value)
		Library:SafeCallback(Toggle.Changed, Toggle.Value)
	end

	function Toggle:Destroy()
		ToggleFrame:Destroy()
		Library.Options[Idx] = nil
	end

	Creator.AddSignal(ToggleFrame.Frame.Activated, function()
		Toggle:SetValue(not Toggle.Value)
	end)

	Toggle:SetValue(Toggle.Value)

	Library.Options[Idx] = Toggle
	return Toggle
end

return Element

end
factories[nodes["Icons"]]=function(require,script)
-- This file was @generated by Tarmac. It is not intended for manual editing.
return {
	assets = {
		["lucide-accessibility"] = "rbxassetid://10709751939",
		["lucide-activity"] = "rbxassetid://10709752035",
		["lucide-air-vent"] = "rbxassetid://10709752131",
		["lucide-airplay"] = "rbxassetid://10709752254",
		["lucide-alarm-check"] = "rbxassetid://10709752405",
		["lucide-alarm-clock"] = "rbxassetid://10709752630",
		["lucide-alarm-clock-off"] = "rbxassetid://10709752508",
		["lucide-alarm-minus"] = "rbxassetid://10709752732",
		["lucide-alarm-plus"] = "rbxassetid://10709752825",
		["lucide-album"] = "rbxassetid://10709752906",
		["lucide-alert-circle"] = "rbxassetid://10709752996",
		["lucide-alert-octagon"] = "rbxassetid://10709753064",
		["lucide-alert-triangle"] = "rbxassetid://10709753149",
		["lucide-align-center"] = "rbxassetid://10709753570",
		["lucide-align-center-horizontal"] = "rbxassetid://10709753272",
		["lucide-align-center-vertical"] = "rbxassetid://10709753421",
		["lucide-align-end-horizontal"] = "rbxassetid://10709753692",
		["lucide-align-end-vertical"] = "rbxassetid://10709753808",
		["lucide-align-horizontal-distribute-center"] = "rbxassetid://10747779791",
		["lucide-align-horizontal-distribute-end"] = "rbxassetid://10747784534",
		["lucide-align-horizontal-distribute-start"] = "rbxassetid://10709754118",
		["lucide-align-horizontal-justify-center"] = "rbxassetid://10709754204",
		["lucide-align-horizontal-justify-end"] = "rbxassetid://10709754317",
		["lucide-align-horizontal-justify-start"] = "rbxassetid://10709754436",
		["lucide-align-horizontal-space-around"] = "rbxassetid://10709754590",
		["lucide-align-horizontal-space-between"] = "rbxassetid://10709754749",
		["lucide-align-justify"] = "rbxassetid://10709759610",
		["lucide-align-left"] = "rbxassetid://10709759764",
		["lucide-align-right"] = "rbxassetid://10709759895",
		["lucide-align-start-horizontal"] = "rbxassetid://10709760051",
		["lucide-align-start-vertical"] = "rbxassetid://10709760244",
		["lucide-align-vertical-distribute-center"] = "rbxassetid://10709760351",
		["lucide-align-vertical-distribute-end"] = "rbxassetid://10709760434",
		["lucide-align-vertical-distribute-start"] = "rbxassetid://10709760612",
		["lucide-align-vertical-justify-center"] = "rbxassetid://10709760814",
		["lucide-align-vertical-justify-end"] = "rbxassetid://10709761003",
		["lucide-align-vertical-justify-start"] = "rbxassetid://10709761176",
		["lucide-align-vertical-space-around"] = "rbxassetid://10709761324",
		["lucide-align-vertical-space-between"] = "rbxassetid://10709761434",
		["lucide-anchor"] = "rbxassetid://10709761530",
		["lucide-angry"] = "rbxassetid://10709761629",
		["lucide-annoyed"] = "rbxassetid://10709761722",
		["lucide-aperture"] = "rbxassetid://10709761813",
		["lucide-apple"] = "rbxassetid://10709761889",
		["lucide-archive"] = "rbxassetid://10709762233",
		["lucide-archive-restore"] = "rbxassetid://10709762058",
		["lucide-armchair"] = "rbxassetid://10709762327",
		["lucide-arrow-big-down"] = "rbxassetid://10747796644",
		["lucide-arrow-big-left"] = "rbxassetid://10709762574",
		["lucide-arrow-big-right"] = "rbxassetid://10709762727",
		["lucide-arrow-big-up"] = "rbxassetid://10709762879",
		["lucide-arrow-down"] = "rbxassetid://10709767827",
		["lucide-arrow-down-circle"] = "rbxassetid://10709763034",
		["lucide-arrow-down-left"] = "rbxassetid://10709767656",
		["lucide-arrow-down-right"] = "rbxassetid://10709767750",
		["lucide-arrow-left"] = "rbxassetid://10709768114",
		["lucide-arrow-left-circle"] = "rbxassetid://10709767936",
		["lucide-arrow-left-right"] = "rbxassetid://10709768019",
		["lucide-arrow-right"] = "rbxassetid://10709768347",
		["lucide-arrow-right-circle"] = "rbxassetid://10709768226",
		["lucide-arrow-up"] = "rbxassetid://10709768939",
		["lucide-arrow-up-circle"] = "rbxassetid://10709768432",
		["lucide-arrow-up-down"] = "rbxassetid://10709768538",
		["lucide-arrow-up-left"] = "rbxassetid://10709768661",
		["lucide-arrow-up-right"] = "rbxassetid://10709768787",
		["lucide-asterisk"] = "rbxassetid://10709769095",
		["lucide-at-sign"] = "rbxassetid://10709769286",
		["lucide-award"] = "rbxassetid://10709769406",
		["lucide-axe"] = "rbxassetid://10709769508",
		["lucide-axis-3d"] = "rbxassetid://10709769598",
		["lucide-baby"] = "rbxassetid://10709769732",
		["lucide-backpack"] = "rbxassetid://10709769841",
		["lucide-baggage-claim"] = "rbxassetid://10709769935",
		["lucide-banana"] = "rbxassetid://10709770005",
		["lucide-banknote"] = "rbxassetid://10709770178",
		["lucide-bar-chart"] = "rbxassetid://10709773755",
		["lucide-bar-chart-2"] = "rbxassetid://10709770317",
		["lucide-bar-chart-3"] = "rbxassetid://10709770431",
		["lucide-bar-chart-4"] = "rbxassetid://10709770560",
		["lucide-bar-chart-horizontal"] = "rbxassetid://10709773669",
		["lucide-barcode"] = "rbxassetid://10747360675",
		["lucide-baseline"] = "rbxassetid://10709773863",
		["lucide-bath"] = "rbxassetid://10709773963",
		["lucide-battery"] = "rbxassetid://10709774640",
		["lucide-battery-charging"] = "rbxassetid://10709774068",
		["lucide-battery-full"] = "rbxassetid://10709774206",
		["lucide-battery-low"] = "rbxassetid://10709774370",
		["lucide-battery-medium"] = "rbxassetid://10709774513",
		["lucide-beaker"] = "rbxassetid://10709774756",
		["lucide-bed"] = "rbxassetid://10709775036",
		["lucide-bed-double"] = "rbxassetid://10709774864",
		["lucide-bed-single"] = "rbxassetid://10709774968",
		["lucide-beer"] = "rbxassetid://10709775167",
		["lucide-bell"] = "rbxassetid://10709775704",
		["lucide-bell-minus"] = "rbxassetid://10709775241",
		["lucide-bell-off"] = "rbxassetid://10709775320",
		["lucide-bell-plus"] = "rbxassetid://10709775448",
		["lucide-bell-ring"] = "rbxassetid://10709775560",
		["lucide-bike"] = "rbxassetid://10709775894",
		["lucide-binary"] = "rbxassetid://10709776050",
		["lucide-bitcoin"] = "rbxassetid://10709776126",
		["lucide-bluetooth"] = "rbxassetid://10709776655",
		["lucide-bluetooth-connected"] = "rbxassetid://10709776240",
		["lucide-bluetooth-off"] = "rbxassetid://10709776344",
		["lucide-bluetooth-searching"] = "rbxassetid://10709776501",
		["lucide-bold"] = "rbxassetid://10747813908",
		["lucide-bomb"] = "rbxassetid://10709781460",
		["lucide-bone"] = "rbxassetid://10709781605",
		["lucide-book"] = "rbxassetid://10709781824",
		["lucide-book-open"] = "rbxassetid://10709781717",
		["lucide-bookmark"] = "rbxassetid://10709782154",
		["lucide-bookmark-minus"] = "rbxassetid://10709781919",
		["lucide-bookmark-plus"] = "rbxassetid://10709782044",
		["lucide-bot"] = "rbxassetid://10709782230",
		["lucide-box"] = "rbxassetid://10709782497",
		["lucide-box-select"] = "rbxassetid://10709782342",
		["lucide-boxes"] = "rbxassetid://10709782582",
		["lucide-briefcase"] = "rbxassetid://10709782662",
		["lucide-brush"] = "rbxassetid://10709782758",
		["lucide-bug"] = "rbxassetid://10709782845",
		["lucide-building"] = "rbxassetid://10709783051",
		["lucide-building-2"] = "rbxassetid://10709782939",
		["lucide-bus"] = "rbxassetid://10709783137",
		["lucide-cake"] = "rbxassetid://10709783217",
		["lucide-calculator"] = "rbxassetid://10709783311",
		["lucide-calendar"] = "rbxassetid://10709789505",
		["lucide-calendar-check"] = "rbxassetid://10709783474",
		["lucide-calendar-check-2"] = "rbxassetid://10709783392",
		["lucide-calendar-clock"] = "rbxassetid://10709783577",
		["lucide-calendar-days"] = "rbxassetid://10709783673",
		["lucide-calendar-heart"] = "rbxassetid://10709783835",
		["lucide-calendar-minus"] = "rbxassetid://10709783959",
		["lucide-calendar-off"] = "rbxassetid://10709788784",
		["lucide-calendar-plus"] = "rbxassetid://10709788937",
		["lucide-calendar-range"] = "rbxassetid://10709789053",
		["lucide-calendar-search"] = "rbxassetid://10709789200",
		["lucide-calendar-x"] = "rbxassetid://10709789407",
		["lucide-calendar-x-2"] = "rbxassetid://10709789329",
		["lucide-camera"] = "rbxassetid://10709789686",
		["lucide-camera-off"] = "rbxassetid://10747822677",
		["lucide-car"] = "rbxassetid://10709789810",
		["lucide-carrot"] = "rbxassetid://10709789960",
		["lucide-cast"] = "rbxassetid://10709790097",
		["lucide-charge"] = "rbxassetid://10709790202",
		["lucide-check"] = "rbxassetid://10709790644",
		["lucide-check-circle"] = "rbxassetid://10709790387",
		["lucide-check-circle-2"] = "rbxassetid://10709790298",
		["lucide-check-square"] = "rbxassetid://10709790537",
		["lucide-chef-hat"] = "rbxassetid://10709790757",
		["lucide-cherry"] = "rbxassetid://10709790875",
		["lucide-chevron-down"] = "rbxassetid://10709790948",
		["lucide-chevron-first"] = "rbxassetid://10709791015",
		["lucide-chevron-last"] = "rbxassetid://10709791130",
		["lucide-chevron-left"] = "rbxassetid://10709791281",
		["lucide-chevron-right"] = "rbxassetid://10709791437",
		["lucide-chevron-up"] = "rbxassetid://10709791523",
		["lucide-chevrons-down"] = "rbxassetid://10709796864",
		["lucide-chevrons-down-up"] = "rbxassetid://10709791632",
		["lucide-chevrons-left"] = "rbxassetid://10709797151",
		["lucide-chevrons-left-right"] = "rbxassetid://10709797006",
		["lucide-chevrons-right"] = "rbxassetid://10709797382",
		["lucide-chevrons-right-left"] = "rbxassetid://10709797274",
		["lucide-chevrons-up"] = "rbxassetid://10709797622",
		["lucide-chevrons-up-down"] = "rbxassetid://10709797508",
		["lucide-chrome"] = "rbxassetid://10709797725",
		["lucide-circle"] = "rbxassetid://10709798174",
		["lucide-circle-dot"] = "rbxassetid://10709797837",
		["lucide-circle-ellipsis"] = "rbxassetid://10709797985",
		["lucide-circle-slashed"] = "rbxassetid://10709798100",
		["lucide-citrus"] = "rbxassetid://10709798276",
		["lucide-clapperboard"] = "rbxassetid://10709798350",
		["lucide-clipboard"] = "rbxassetid://10709799288",
		["lucide-clipboard-check"] = "rbxassetid://10709798443",
		["lucide-clipboard-copy"] = "rbxassetid://10709798574",
		["lucide-clipboard-edit"] = "rbxassetid://10709798682",
		["lucide-clipboard-list"] = "rbxassetid://10709798792",
		["lucide-clipboard-signature"] = "rbxassetid://10709798890",
		["lucide-clipboard-type"] = "rbxassetid://10709798999",
		["lucide-clipboard-x"] = "rbxassetid://10709799124",
		["lucide-clock"] = "rbxassetid://10709805144",
		["lucide-clock-1"] = "rbxassetid://10709799535",
		["lucide-clock-10"] = "rbxassetid://10709799718",
		["lucide-clock-11"] = "rbxassetid://10709799818",
		["lucide-clock-12"] = "rbxassetid://10709799962",
		["lucide-clock-2"] = "rbxassetid://10709803876",
		["lucide-clock-3"] = "rbxassetid://10709803989",
		["lucide-clock-4"] = "rbxassetid://10709804164",
		["lucide-clock-5"] = "rbxassetid://10709804291",
		["lucide-clock-6"] = "rbxassetid://10709804435",
		["lucide-clock-7"] = "rbxassetid://10709804599",
		["lucide-clock-8"] = "rbxassetid://10709804784",
		["lucide-clock-9"] = "rbxassetid://10709804996",
		["lucide-cloud"] = "rbxassetid://10709806740",
		["lucide-cloud-cog"] = "rbxassetid://10709805262",
		["lucide-cloud-drizzle"] = "rbxassetid://10709805371",
		["lucide-cloud-fog"] = "rbxassetid://10709805477",
		["lucide-cloud-hail"] = "rbxassetid://10709805596",
		["lucide-cloud-lightning"] = "rbxassetid://10709805727",
		["lucide-cloud-moon"] = "rbxassetid://10709805942",
		["lucide-cloud-moon-rain"] = "rbxassetid://10709805838",
		["lucide-cloud-off"] = "rbxassetid://10709806060",
		["lucide-cloud-rain"] = "rbxassetid://10709806277",
		["lucide-cloud-rain-wind"] = "rbxassetid://10709806166",
		["lucide-cloud-snow"] = "rbxassetid://10709806374",
		["lucide-cloud-sun"] = "rbxassetid://10709806631",
		["lucide-cloud-sun-rain"] = "rbxassetid://10709806475",
		["lucide-cloudy"] = "rbxassetid://10709806859",
		["lucide-clover"] = "rbxassetid://10709806995",
		["lucide-code"] = "rbxassetid://10709810463",
		["lucide-code-2"] = "rbxassetid://10709807111",
		["lucide-codepen"] = "rbxassetid://10709810534",
		["lucide-codesandbox"] = "rbxassetid://10709810676",
		["lucide-coffee"] = "rbxassetid://10709810814",
		["lucide-cog"] = "rbxassetid://10709810948",
		["lucide-coins"] = "rbxassetid://10709811110",
		["lucide-columns"] = "rbxassetid://10709811261",
		["lucide-command"] = "rbxassetid://10709811365",
		["lucide-compass"] = "rbxassetid://10709811445",
		["lucide-component"] = "rbxassetid://10709811595",
		["lucide-concierge-bell"] = "rbxassetid://10709811706",
		["lucide-connection"] = "rbxassetid://10747361219",
		["lucide-contact"] = "rbxassetid://10709811834",
		["lucide-contrast"] = "rbxassetid://10709811939",
		["lucide-cookie"] = "rbxassetid://10709812067",
		["lucide-copy"] = "rbxassetid://10709812159",
		["lucide-copyleft"] = "rbxassetid://10709812251",
		["lucide-copyright"] = "rbxassetid://10709812311",
		["lucide-corner-down-left"] = "rbxassetid://10709812396",
		["lucide-corner-down-right"] = "rbxassetid://10709812485",
		["lucide-corner-left-down"] = "rbxassetid://10709812632",
		["lucide-corner-left-up"] = "rbxassetid://10709812784",
		["lucide-corner-right-down"] = "rbxassetid://10709812939",
		["lucide-corner-right-up"] = "rbxassetid://10709813094",
		["lucide-corner-up-left"] = "rbxassetid://10709813185",
		["lucide-corner-up-right"] = "rbxassetid://10709813281",
		["lucide-cpu"] = "rbxassetid://10709813383",
		["lucide-croissant"] = "rbxassetid://10709818125",
		["lucide-crop"] = "rbxassetid://10709818245",
		["lucide-cross"] = "rbxassetid://10709818399",
		["lucide-crosshair"] = "rbxassetid://10709818534",
		["lucide-crown"] = "rbxassetid://10709818626",
		["lucide-cup-soda"] = "rbxassetid://10709818763",
		["lucide-curly-braces"] = "rbxassetid://10709818847",
		["lucide-currency"] = "rbxassetid://10709818931",
		["lucide-database"] = "rbxassetid://10709818996",
		["lucide-delete"] = "rbxassetid://10709819059",
		["lucide-diamond"] = "rbxassetid://10709819149",
		["lucide-dice-1"] = "rbxassetid://10709819266",
		["lucide-dice-2"] = "rbxassetid://10709819361",
		["lucide-dice-3"] = "rbxassetid://10709819508",
		["lucide-dice-4"] = "rbxassetid://10709819670",
		["lucide-dice-5"] = "rbxassetid://10709819801",
		["lucide-dice-6"] = "rbxassetid://10709819896",
		["lucide-dices"] = "rbxassetid://10723343321",
		["lucide-diff"] = "rbxassetid://10723343416",
		["lucide-disc"] = "rbxassetid://10723343537",
		["lucide-divide"] = "rbxassetid://10723343805",
		["lucide-divide-circle"] = "rbxassetid://10723343636",
		["lucide-divide-square"] = "rbxassetid://10723343737",
		["lucide-dollar-sign"] = "rbxassetid://10723343958",
		["lucide-download"] = "rbxassetid://10723344270",
		["lucide-download-cloud"] = "rbxassetid://10723344088",
		["lucide-droplet"] = "rbxassetid://10723344432",
		["lucide-droplets"] = "rbxassetid://10734883356",
		["lucide-drumstick"] = "rbxassetid://10723344737",
		["lucide-edit"] = "rbxassetid://10734883598",
		["lucide-edit-2"] = "rbxassetid://10723344885",
		["lucide-edit-3"] = "rbxassetid://10723345088",
		["lucide-egg"] = "rbxassetid://10723345518",
		["lucide-egg-fried"] = "rbxassetid://10723345347",
		["lucide-electricity"] = "rbxassetid://10723345749",
		["lucide-electricity-off"] = "rbxassetid://10723345643",
		["lucide-equal"] = "rbxassetid://10723345990",
		["lucide-equal-not"] = "rbxassetid://10723345866",
		["lucide-eraser"] = "rbxassetid://10723346158",
		["lucide-euro"] = "rbxassetid://10723346372",
		["lucide-expand"] = "rbxassetid://10723346553",
		["lucide-external-link"] = "rbxassetid://10723346684",
		["lucide-eye"] = "rbxassetid://10723346959",
		["lucide-eye-off"] = "rbxassetid://10723346871",
		["lucide-factory"] = "rbxassetid://10723347051",
		["lucide-fan"] = "rbxassetid://10723354359",
		["lucide-fast-forward"] = "rbxassetid://10723354521",
		["lucide-feather"] = "rbxassetid://10723354671",
		["lucide-figma"] = "rbxassetid://10723354801",
		["lucide-file"] = "rbxassetid://10723374641",
		["lucide-file-archive"] = "rbxassetid://10723354921",
		["lucide-file-audio"] = "rbxassetid://10723355148",
		["lucide-file-audio-2"] = "rbxassetid://10723355026",
		["lucide-file-axis-3d"] = "rbxassetid://10723355272",
		["lucide-file-badge"] = "rbxassetid://10723355622",
		["lucide-file-badge-2"] = "rbxassetid://10723355451",
		["lucide-file-bar-chart"] = "rbxassetid://10723355887",
		["lucide-file-bar-chart-2"] = "rbxassetid://10723355746",
		["lucide-file-box"] = "rbxassetid://10723355989",
		["lucide-file-check"] = "rbxassetid://10723356210",
		["lucide-file-check-2"] = "rbxassetid://10723356100",
		["lucide-file-clock"] = "rbxassetid://10723356329",
		["lucide-file-code"] = "rbxassetid://10723356507",
		["lucide-file-cog"] = "rbxassetid://10723356830",
		["lucide-file-cog-2"] = "rbxassetid://10723356676",
		["lucide-file-diff"] = "rbxassetid://10723357039",
		["lucide-file-digit"] = "rbxassetid://10723357151",
		["lucide-file-down"] = "rbxassetid://10723357322",
		["lucide-file-edit"] = "rbxassetid://10723357495",
		["lucide-file-heart"] = "rbxassetid://10723357637",
		["lucide-file-image"] = "rbxassetid://10723357790",
		["lucide-file-input"] = "rbxassetid://10723357933",
		["lucide-file-json"] = "rbxassetid://10723364435",
		["lucide-file-json-2"] = "rbxassetid://10723364361",
		["lucide-file-key"] = "rbxassetid://10723364605",
		["lucide-file-key-2"] = "rbxassetid://10723364515",
		["lucide-file-line-chart"] = "rbxassetid://10723364725",
		["lucide-file-lock"] = "rbxassetid://10723364957",
		["lucide-file-lock-2"] = "rbxassetid://10723364861",
		["lucide-file-minus"] = "rbxassetid://10723365254",
		["lucide-file-minus-2"] = "rbxassetid://10723365086",
		["lucide-file-output"] = "rbxassetid://10723365457",
		["lucide-file-pie-chart"] = "rbxassetid://10723365598",
		["lucide-file-plus"] = "rbxassetid://10723365877",
		["lucide-file-plus-2"] = "rbxassetid://10723365766",
		["lucide-file-question"] = "rbxassetid://10723365987",
		["lucide-file-scan"] = "rbxassetid://10723366167",
		["lucide-file-search"] = "rbxassetid://10723366550",
		["lucide-file-search-2"] = "rbxassetid://10723366340",
		["lucide-file-signature"] = "rbxassetid://10723366741",
		["lucide-file-spreadsheet"] = "rbxassetid://10723366962",
		["lucide-file-symlink"] = "rbxassetid://10723367098",
		["lucide-file-terminal"] = "rbxassetid://10723367244",
		["lucide-file-text"] = "rbxassetid://10723367380",
		["lucide-file-type"] = "rbxassetid://10723367606",
		["lucide-file-type-2"] = "rbxassetid://10723367509",
		["lucide-file-up"] = "rbxassetid://10723367734",
		["lucide-file-video"] = "rbxassetid://10723373884",
		["lucide-file-video-2"] = "rbxassetid://10723367834",
		["lucide-file-volume"] = "rbxassetid://10723374172",
		["lucide-file-volume-2"] = "rbxassetid://10723374030",
		["lucide-file-warning"] = "rbxassetid://10723374276",
		["lucide-file-x"] = "rbxassetid://10723374544",
		["lucide-file-x-2"] = "rbxassetid://10723374378",
		["lucide-files"] = "rbxassetid://10723374759",
		["lucide-film"] = "rbxassetid://10723374981",
		["lucide-filter"] = "rbxassetid://10723375128",
		["lucide-fingerprint"] = "rbxassetid://10723375250",
		["lucide-flag"] = "rbxassetid://10723375890",
		["lucide-flag-off"] = "rbxassetid://10723375443",
		["lucide-flag-triangle-left"] = "rbxassetid://10723375608",
		["lucide-flag-triangle-right"] = "rbxassetid://10723375727",
		["lucide-flame"] = "rbxassetid://10723376114",
		["lucide-flashlight"] = "rbxassetid://10723376471",
		["lucide-flashlight-off"] = "rbxassetid://10723376365",
		["lucide-flask-conical"] = "rbxassetid://10734883986",
		["lucide-flask-round"] = "rbxassetid://10723376614",
		["lucide-flip-horizontal"] = "rbxassetid://10723376884",
		["lucide-flip-horizontal-2"] = "rbxassetid://10723376745",
		["lucide-flip-vertical"] = "rbxassetid://10723377138",
		["lucide-flip-vertical-2"] = "rbxassetid://10723377026",
		["lucide-flower"] = "rbxassetid://10747830374",
		["lucide-flower-2"] = "rbxassetid://10723377305",
		["lucide-focus"] = "rbxassetid://10723377537",
		["lucide-folder"] = "rbxassetid://10723387563",
		["lucide-folder-archive"] = "rbxassetid://10723384478",
		["lucide-folder-check"] = "rbxassetid://10723384605",
		["lucide-folder-clock"] = "rbxassetid://10723384731",
		["lucide-folder-closed"] = "rbxassetid://10723384893",
		["lucide-folder-cog"] = "rbxassetid://10723385213",
		["lucide-folder-cog-2"] = "rbxassetid://10723385036",
		["lucide-folder-down"] = "rbxassetid://10723385338",
		["lucide-folder-edit"] = "rbxassetid://10723385445",
		["lucide-folder-heart"] = "rbxassetid://10723385545",
		["lucide-folder-input"] = "rbxassetid://10723385721",
		["lucide-folder-key"] = "rbxassetid://10723385848",
		["lucide-folder-lock"] = "rbxassetid://10723386005",
		["lucide-folder-minus"] = "rbxassetid://10723386127",
		["lucide-folder-open"] = "rbxassetid://10723386277",
		["lucide-folder-output"] = "rbxassetid://10723386386",
		["lucide-folder-plus"] = "rbxassetid://10723386531",
		["lucide-folder-search"] = "rbxassetid://10723386787",
		["lucide-folder-search-2"] = "rbxassetid://10723386674",
		["lucide-folder-symlink"] = "rbxassetid://10723386930",
		["lucide-folder-tree"] = "rbxassetid://10723387085",
		["lucide-folder-up"] = "rbxassetid://10723387265",
		["lucide-folder-x"] = "rbxassetid://10723387448",
		["lucide-folders"] = "rbxassetid://10723387721",
		["lucide-form-input"] = "rbxassetid://10723387841",
		["lucide-forward"] = "rbxassetid://10723388016",
		["lucide-frame"] = "rbxassetid://10723394389",
		["lucide-framer"] = "rbxassetid://10723394565",
		["lucide-frown"] = "rbxassetid://10723394681",
		["lucide-fuel"] = "rbxassetid://10723394846",
		["lucide-function-square"] = "rbxassetid://10723395041",
		["lucide-gamepad"] = "rbxassetid://10723395457",
		["lucide-gamepad-2"] = "rbxassetid://10723395215",
		["lucide-gauge"] = "rbxassetid://10723395708",
		["lucide-gavel"] = "rbxassetid://10723395896",
		["lucide-gem"] = "rbxassetid://10723396000",
		["lucide-ghost"] = "rbxassetid://10723396107",
		["lucide-gift"] = "rbxassetid://10723396402",
		["lucide-gift-card"] = "rbxassetid://10723396225",
		["lucide-git-branch"] = "rbxassetid://10723396676",
		["lucide-git-branch-plus"] = "rbxassetid://10723396542",
		["lucide-git-commit"] = "rbxassetid://10723396812",
		["lucide-git-compare"] = "rbxassetid://10723396954",
		["lucide-git-fork"] = "rbxassetid://10723397049",
		["lucide-git-merge"] = "rbxassetid://10723397165",
		["lucide-git-pull-request"] = "rbxassetid://10723397431",
		["lucide-git-pull-request-closed"] = "rbxassetid://10723397268",
		["lucide-git-pull-request-draft"] = "rbxassetid://10734884302",
		["lucide-glass"] = "rbxassetid://10723397788",
		["lucide-glass-2"] = "rbxassetid://10723397529",
		["lucide-glass-water"] = "rbxassetid://10723397678",
		["lucide-glasses"] = "rbxassetid://10723397895",
		["lucide-globe"] = "rbxassetid://10723404337",
		["lucide-globe-2"] = "rbxassetid://10723398002",
		["lucide-grab"] = "rbxassetid://10723404472",
		["lucide-graduation-cap"] = "rbxassetid://10723404691",
		["lucide-grape"] = "rbxassetid://10723404822",
		["lucide-grid"] = "rbxassetid://10723404936",
		["lucide-grip-horizontal"] = "rbxassetid://10723405089",
		["lucide-grip-vertical"] = "rbxassetid://10723405236",
		["lucide-hammer"] = "rbxassetid://10723405360",
		["lucide-hand"] = "rbxassetid://10723405649",
		["lucide-hand-metal"] = "rbxassetid://10723405508",
		["lucide-hard-drive"] = "rbxassetid://10723405749",
		["lucide-hard-hat"] = "rbxassetid://10723405859",
		["lucide-hash"] = "rbxassetid://10723405975",
		["lucide-haze"] = "rbxassetid://10723406078",
		["lucide-headphones"] = "rbxassetid://10723406165",
		["lucide-heart"] = "rbxassetid://10723406885",
		["lucide-heart-crack"] = "rbxassetid://10723406299",
		["lucide-heart-handshake"] = "rbxassetid://10723406480",
		["lucide-heart-off"] = "rbxassetid://10723406662",
		["lucide-heart-pulse"] = "rbxassetid://10723406795",
		["lucide-help-circle"] = "rbxassetid://10723406988",
		["lucide-hexagon"] = "rbxassetid://10723407092",
		["lucide-highlighter"] = "rbxassetid://10723407192",
		["lucide-history"] = "rbxassetid://10723407335",
		["lucide-home"] = "rbxassetid://10723407389",
		["lucide-hourglass"] = "rbxassetid://10723407498",
		["lucide-ice-cream"] = "rbxassetid://10723414308",
		["lucide-image"] = "rbxassetid://10723415040",
		["lucide-image-minus"] = "rbxassetid://10723414487",
		["lucide-image-off"] = "rbxassetid://10723414677",
		["lucide-image-plus"] = "rbxassetid://10723414827",
		["lucide-import"] = "rbxassetid://10723415205",
		["lucide-inbox"] = "rbxassetid://10723415335",
		["lucide-indent"] = "rbxassetid://10723415494",
		["lucide-indian-rupee"] = "rbxassetid://10723415642",
		["lucide-infinity"] = "rbxassetid://10723415766",
		["lucide-info"] = "rbxassetid://10723415903",
		["lucide-inspect"] = "rbxassetid://10723416057",
		["lucide-italic"] = "rbxassetid://10723416195",
		["lucide-japanese-yen"] = "rbxassetid://10723416363",
		["lucide-joystick"] = "rbxassetid://10723416527",
		["lucide-key"] = "rbxassetid://10723416652",
		["lucide-keyboard"] = "rbxassetid://10723416765",
		["lucide-lamp"] = "rbxassetid://10723417513",
		["lucide-lamp-ceiling"] = "rbxassetid://10723416922",
		["lucide-lamp-desk"] = "rbxassetid://10723417016",
		["lucide-lamp-floor"] = "rbxassetid://10723417131",
		["lucide-lamp-wall-down"] = "rbxassetid://10723417240",
		["lucide-lamp-wall-up"] = "rbxassetid://10723417356",
		["lucide-landmark"] = "rbxassetid://10723417608",
		["lucide-languages"] = "rbxassetid://10723417703",
		["lucide-laptop"] = "rbxassetid://10723423881",
		["lucide-laptop-2"] = "rbxassetid://10723417797",
		["lucide-lasso"] = "rbxassetid://10723424235",
		["lucide-lasso-select"] = "rbxassetid://10723424058",
		["lucide-laugh"] = "rbxassetid://10723424372",
		["lucide-layers"] = "rbxassetid://10723424505",
		["lucide-layout"] = "rbxassetid://10723425376",
		["lucide-layout-dashboard"] = "rbxassetid://10723424646",
		["lucide-layout-grid"] = "rbxassetid://10723424838",
		["lucide-layout-list"] = "rbxassetid://10723424963",
		["lucide-layout-template"] = "rbxassetid://10723425187",
		["lucide-leaf"] = "rbxassetid://10723425539",
		["lucide-library"] = "rbxassetid://10723425615",
		["lucide-life-buoy"] = "rbxassetid://10723425685",
		["lucide-lightbulb"] = "rbxassetid://10723425852",
		["lucide-lightbulb-off"] = "rbxassetid://10723425762",
		["lucide-line-chart"] = "rbxassetid://10723426393",
		["lucide-link"] = "rbxassetid://10723426722",
		["lucide-link-2"] = "rbxassetid://10723426595",
		["lucide-link-2-off"] = "rbxassetid://10723426513",
		["lucide-list"] = "rbxassetid://10723433811",
		["lucide-list-checks"] = "rbxassetid://10734884548",
		["lucide-list-end"] = "rbxassetid://10723426886",
		["lucide-list-minus"] = "rbxassetid://10723426986",
		["lucide-list-music"] = "rbxassetid://10723427081",
		["lucide-list-ordered"] = "rbxassetid://10723427199",
		["lucide-list-plus"] = "rbxassetid://10723427334",
		["lucide-list-start"] = "rbxassetid://10723427494",
		["lucide-list-video"] = "rbxassetid://10723427619",
		["lucide-list-x"] = "rbxassetid://10723433655",
		["lucide-loader"] = "rbxassetid://10723434070",
		["lucide-loader-2"] = "rbxassetid://10723433935",
		["lucide-locate"] = "rbxassetid://10723434557",
		["lucide-locate-fixed"] = "rbxassetid://10723434236",
		["lucide-locate-off"] = "rbxassetid://10723434379",
		["lucide-lock"] = "rbxassetid://10723434711",
		["lucide-log-in"] = "rbxassetid://10723434830",
		["lucide-log-out"] = "rbxassetid://10723434906",
		["lucide-luggage"] = "rbxassetid://10723434993",
		["lucide-magnet"] = "rbxassetid://10723435069",
		["lucide-mail"] = "rbxassetid://10734885430",
		["lucide-mail-check"] = "rbxassetid://10723435182",
		["lucide-mail-minus"] = "rbxassetid://10723435261",
		["lucide-mail-open"] = "rbxassetid://10723435342",
		["lucide-mail-plus"] = "rbxassetid://10723435443",
		["lucide-mail-question"] = "rbxassetid://10723435515",
		["lucide-mail-search"] = "rbxassetid://10734884739",
		["lucide-mail-warning"] = "rbxassetid://10734885015",
		["lucide-mail-x"] = "rbxassetid://10734885247",
		["lucide-mails"] = "rbxassetid://10734885614",
		["lucide-map"] = "rbxassetid://10734886202",
		["lucide-map-pin"] = "rbxassetid://10734886004",
		["lucide-map-pin-off"] = "rbxassetid://10734885803",
		["lucide-maximize"] = "rbxassetid://10734886735",
		["lucide-maximize-2"] = "rbxassetid://10734886496",
		["lucide-medal"] = "rbxassetid://10734887072",
		["lucide-megaphone"] = "rbxassetid://10734887454",
		["lucide-megaphone-off"] = "rbxassetid://10734887311",
		["lucide-meh"] = "rbxassetid://10734887603",
		["lucide-menu"] = "rbxassetid://10734887784",
		["lucide-message-circle"] = "rbxassetid://10734888000",
		["lucide-message-square"] = "rbxassetid://10734888228",
		["lucide-mic"] = "rbxassetid://10734888864",
		["lucide-mic-2"] = "rbxassetid://10734888430",
		["lucide-mic-off"] = "rbxassetid://10734888646",
		["lucide-microscope"] = "rbxassetid://10734889106",
		["lucide-microwave"] = "rbxassetid://10734895076",
		["lucide-milestone"] = "rbxassetid://10734895310",
		["lucide-minimize"] = "rbxassetid://10734895698",
		["lucide-minimize-2"] = "rbxassetid://10734895530",
		["lucide-minus"] = "rbxassetid://10734896206",
		["lucide-minus-circle"] = "rbxassetid://10734895856",
		["lucide-minus-square"] = "rbxassetid://10734896029",
		["lucide-monitor"] = "rbxassetid://10734896881",
		["lucide-monitor-off"] = "rbxassetid://10734896360",
		["lucide-monitor-speaker"] = "rbxassetid://10734896512",
		["lucide-moon"] = "rbxassetid://10734897102",
		["lucide-more-horizontal"] = "rbxassetid://10734897250",
		["lucide-more-vertical"] = "rbxassetid://10734897387",
		["lucide-mountain"] = "rbxassetid://10734897956",
		["lucide-mountain-snow"] = "rbxassetid://10734897665",
		["lucide-mouse"] = "rbxassetid://10734898592",
		["lucide-mouse-pointer"] = "rbxassetid://10734898476",
		["lucide-mouse-pointer-2"] = "rbxassetid://10734898194",
		["lucide-mouse-pointer-click"] = "rbxassetid://10734898355",
		["lucide-move"] = "rbxassetid://10734900011",
		["lucide-move-3d"] = "rbxassetid://10734898756",
		["lucide-move-diagonal"] = "rbxassetid://10734899164",
		["lucide-move-diagonal-2"] = "rbxassetid://10734898934",
		["lucide-move-horizontal"] = "rbxassetid://10734899414",
		["lucide-move-vertical"] = "rbxassetid://10734899821",
		["lucide-music"] = "rbxassetid://10734905958",
		["lucide-music-2"] = "rbxassetid://10734900215",
		["lucide-music-3"] = "rbxassetid://10734905665",
		["lucide-music-4"] = "rbxassetid://10734905823",
		["lucide-navigation"] = "rbxassetid://10734906744",
		["lucide-navigation-2"] = "rbxassetid://10734906332",
		["lucide-navigation-2-off"] = "rbxassetid://10734906144",
		["lucide-navigation-off"] = "rbxassetid://10734906580",
		["lucide-network"] = "rbxassetid://10734906975",
		["lucide-newspaper"] = "rbxassetid://10734907168",
		["lucide-octagon"] = "rbxassetid://10734907361",
		["lucide-option"] = "rbxassetid://10734907649",
		["lucide-outdent"] = "rbxassetid://10734907933",
		["lucide-package"] = "rbxassetid://10734909540",
		["lucide-package-2"] = "rbxassetid://10734908151",
		["lucide-package-check"] = "rbxassetid://10734908384",
		["lucide-package-minus"] = "rbxassetid://10734908626",
		["lucide-package-open"] = "rbxassetid://10734908793",
		["lucide-package-plus"] = "rbxassetid://10734909016",
		["lucide-package-search"] = "rbxassetid://10734909196",
		["lucide-package-x"] = "rbxassetid://10734909375",
		["lucide-paint-bucket"] = "rbxassetid://10734909847",
		["lucide-paintbrush"] = "rbxassetid://10734910187",
		["lucide-paintbrush-2"] = "rbxassetid://10734910030",
		["lucide-palette"] = "rbxassetid://10734910430",
		["lucide-palmtree"] = "rbxassetid://10734910680",
		["lucide-paperclip"] = "rbxassetid://10734910927",
		["lucide-party-popper"] = "rbxassetid://10734918735",
		["lucide-pause"] = "rbxassetid://10734919336",
		["lucide-pause-circle"] = "rbxassetid://10735024209",
		["lucide-pause-octagon"] = "rbxassetid://10734919143",
		["lucide-pen-tool"] = "rbxassetid://10734919503",
		["lucide-pencil"] = "rbxassetid://10734919691",
		["lucide-percent"] = "rbxassetid://10734919919",
		["lucide-person-standing"] = "rbxassetid://10734920149",
		["lucide-phone"] = "rbxassetid://10734921524",
		["lucide-phone-call"] = "rbxassetid://10734920305",
		["lucide-phone-forwarded"] = "rbxassetid://10734920508",
		["lucide-phone-incoming"] = "rbxassetid://10734920694",
		["lucide-phone-missed"] = "rbxassetid://10734920845",
		["lucide-phone-off"] = "rbxassetid://10734921077",
		["lucide-phone-outgoing"] = "rbxassetid://10734921288",
		["lucide-pie-chart"] = "rbxassetid://10734921727",
		["lucide-piggy-bank"] = "rbxassetid://10734921935",
		["lucide-pin"] = "rbxassetid://10734922324",
		["lucide-pin-off"] = "rbxassetid://10734922180",
		["lucide-pipette"] = "rbxassetid://10734922497",
		["lucide-pizza"] = "rbxassetid://10734922774",
		["lucide-plane"] = "rbxassetid://10734922971",
		["lucide-play"] = "rbxassetid://10734923549",
		["lucide-play-circle"] = "rbxassetid://10734923214",
		["lucide-plus"] = "rbxassetid://10734924532",
		["lucide-plus-circle"] = "rbxassetid://10734923868",
		["lucide-plus-square"] = "rbxassetid://10734924219",
		["lucide-podcast"] = "rbxassetid://10734929553",
		["lucide-pointer"] = "rbxassetid://10734929723",
		["lucide-pound-sterling"] = "rbxassetid://10734929981",
		["lucide-power"] = "rbxassetid://10734930466",
		["lucide-power-off"] = "rbxassetid://10734930257",
		["lucide-printer"] = "rbxassetid://10734930632",
		["lucide-puzzle"] = "rbxassetid://10734930886",
		["lucide-quote"] = "rbxassetid://10734931234",
		["lucide-radio"] = "rbxassetid://10734931596",
		["lucide-radio-receiver"] = "rbxassetid://10734931402",
		["lucide-rectangle-horizontal"] = "rbxassetid://10734931777",
		["lucide-rectangle-vertical"] = "rbxassetid://10734932081",
		["lucide-recycle"] = "rbxassetid://10734932295",
		["lucide-redo"] = "rbxassetid://10734932822",
		["lucide-redo-2"] = "rbxassetid://10734932586",
		["lucide-refresh-ccw"] = "rbxassetid://10734933056",
		["lucide-refresh-cw"] = "rbxassetid://10734933222",
		["lucide-refrigerator"] = "rbxassetid://10734933465",
		["lucide-regex"] = "rbxassetid://10734933655",
		["lucide-repeat"] = "rbxassetid://10734933966",
		["lucide-repeat-1"] = "rbxassetid://10734933826",
		["lucide-reply"] = "rbxassetid://10734934252",
		["lucide-reply-all"] = "rbxassetid://10734934132",
		["lucide-rewind"] = "rbxassetid://10734934347",
		["lucide-rocket"] = "rbxassetid://10734934585",
		["lucide-rocking-chair"] = "rbxassetid://10734939942",
		["lucide-rotate-3d"] = "rbxassetid://10734940107",
		["lucide-rotate-ccw"] = "rbxassetid://10734940376",
		["lucide-rotate-cw"] = "rbxassetid://10734940654",
		["lucide-rss"] = "rbxassetid://10734940825",
		["lucide-ruler"] = "rbxassetid://10734941018",
		["lucide-russian-ruble"] = "rbxassetid://10734941199",
		["lucide-sailboat"] = "rbxassetid://10734941354",
		["lucide-save"] = "rbxassetid://10734941499",
		["lucide-scale"] = "rbxassetid://10734941912",
		["lucide-scale-3d"] = "rbxassetid://10734941739",
		["lucide-scaling"] = "rbxassetid://10734942072",
		["lucide-scan"] = "rbxassetid://10734942565",
		["lucide-scan-face"] = "rbxassetid://10734942198",
		["lucide-scan-line"] = "rbxassetid://10734942351",
		["lucide-scissors"] = "rbxassetid://10734942778",
		["lucide-screen-share"] = "rbxassetid://10734943193",
		["lucide-screen-share-off"] = "rbxassetid://10734942967",
		["lucide-scroll"] = "rbxassetid://10734943448",
		["lucide-search"] = "rbxassetid://10734943674",
		["lucide-send"] = "rbxassetid://10734943902",
		["lucide-separator-horizontal"] = "rbxassetid://10734944115",
		["lucide-separator-vertical"] = "rbxassetid://10734944326",
		["lucide-server"] = "rbxassetid://10734949856",
		["lucide-server-cog"] = "rbxassetid://10734944444",
		["lucide-server-crash"] = "rbxassetid://10734944554",
		["lucide-server-off"] = "rbxassetid://10734944668",
		["lucide-settings"] = "rbxassetid://10734950309",
		["lucide-settings-2"] = "rbxassetid://10734950020",
		["lucide-share"] = "rbxassetid://10734950813",
		["lucide-share-2"] = "rbxassetid://10734950553",
		["lucide-sheet"] = "rbxassetid://10734951038",
		["lucide-shield"] = "rbxassetid://10734951847",
		["lucide-shield-alert"] = "rbxassetid://10734951173",
		["lucide-shield-check"] = "rbxassetid://10734951367",
		["lucide-shield-close"] = "rbxassetid://10734951535",
		["lucide-shield-off"] = "rbxassetid://10734951684",
		["lucide-shirt"] = "rbxassetid://10734952036",
		["lucide-shopping-bag"] = "rbxassetid://10734952273",
		["lucide-shopping-cart"] = "rbxassetid://10734952479",
		["lucide-shovel"] = "rbxassetid://10734952773",
		["lucide-shower-head"] = "rbxassetid://10734952942",
		["lucide-shrink"] = "rbxassetid://10734953073",
		["lucide-shrub"] = "rbxassetid://10734953241",
		["lucide-shuffle"] = "rbxassetid://10734953451",
		["lucide-sidebar"] = "rbxassetid://10734954301",
		["lucide-sidebar-close"] = "rbxassetid://10734953715",
		["lucide-sidebar-open"] = "rbxassetid://10734954000",
		["lucide-sigma"] = "rbxassetid://10734954538",
		["lucide-signal"] = "rbxassetid://10734961133",
		["lucide-signal-high"] = "rbxassetid://10734954807",
		["lucide-signal-low"] = "rbxassetid://10734955080",
		["lucide-signal-medium"] = "rbxassetid://10734955336",
		["lucide-signal-zero"] = "rbxassetid://10734960878",
		["lucide-siren"] = "rbxassetid://10734961284",
		["lucide-skip-back"] = "rbxassetid://10734961526",
		["lucide-skip-forward"] = "rbxassetid://10734961809",
		["lucide-skull"] = "rbxassetid://10734962068",
		["lucide-slack"] = "rbxassetid://10734962339",
		["lucide-slash"] = "rbxassetid://10734962600",
		["lucide-slice"] = "rbxassetid://10734963024",
		["lucide-sliders"] = "rbxassetid://10734963400",
		["lucide-sliders-horizontal"] = "rbxassetid://10734963191",
		["lucide-smartphone"] = "rbxassetid://10734963940",
		["lucide-smartphone-charging"] = "rbxassetid://10734963671",
		["lucide-smile"] = "rbxassetid://10734964441",
		["lucide-smile-plus"] = "rbxassetid://10734964188",
		["lucide-snowflake"] = "rbxassetid://10734964600",
		["lucide-sofa"] = "rbxassetid://10734964852",
		["lucide-sort-asc"] = "rbxassetid://10734965115",
		["lucide-sort-desc"] = "rbxassetid://10734965287",
		["lucide-speaker"] = "rbxassetid://10734965419",
		["lucide-sprout"] = "rbxassetid://10734965572",
		["lucide-square"] = "rbxassetid://10734965702",
		["lucide-star"] = "rbxassetid://10734966248",
		["lucide-star-half"] = "rbxassetid://10734965897",
		["lucide-star-off"] = "rbxassetid://10734966097",
		["lucide-stethoscope"] = "rbxassetid://10734966384",
		["lucide-sticker"] = "rbxassetid://10734972234",
		["lucide-sticky-note"] = "rbxassetid://10734972463",
		["lucide-stop-circle"] = "rbxassetid://10734972621",
		["lucide-stretch-horizontal"] = "rbxassetid://10734972862",
		["lucide-stretch-vertical"] = "rbxassetid://10734973130",
		["lucide-strikethrough"] = "rbxassetid://10734973290",
		["lucide-subscript"] = "rbxassetid://10734973457",
		["lucide-sun"] = "rbxassetid://10734974297",
		["lucide-sun-dim"] = "rbxassetid://10734973645",
		["lucide-sun-medium"] = "rbxassetid://10734973778",
		["lucide-sun-moon"] = "rbxassetid://10734973999",
		["lucide-sun-snow"] = "rbxassetid://10734974130",
		["lucide-sunrise"] = "rbxassetid://10734974522",
		["lucide-sunset"] = "rbxassetid://10734974689",
		["lucide-superscript"] = "rbxassetid://10734974850",
		["lucide-swiss-franc"] = "rbxassetid://10734975024",
		["lucide-switch-camera"] = "rbxassetid://10734975214",
		["lucide-sword"] = "rbxassetid://10734975486",
		["lucide-swords"] = "rbxassetid://10734975692",
		["lucide-syringe"] = "rbxassetid://10734975932",
		["lucide-table"] = "rbxassetid://10734976230",
		["lucide-table-2"] = "rbxassetid://10734976097",
		["lucide-tablet"] = "rbxassetid://10734976394",
		["lucide-tag"] = "rbxassetid://10734976528",
		["lucide-tags"] = "rbxassetid://10734976739",
		["lucide-target"] = "rbxassetid://10734977012",
		["lucide-tent"] = "rbxassetid://10734981750",
		["lucide-terminal"] = "rbxassetid://10734982144",
		["lucide-terminal-square"] = "rbxassetid://10734981995",
		["lucide-text-cursor"] = "rbxassetid://10734982395",
		["lucide-text-cursor-input"] = "rbxassetid://10734982297",
		["lucide-thermometer"] = "rbxassetid://10734983134",
		["lucide-thermometer-snowflake"] = "rbxassetid://10734982571",
		["lucide-thermometer-sun"] = "rbxassetid://10734982771",
		["lucide-thumbs-down"] = "rbxassetid://10734983359",
		["lucide-thumbs-up"] = "rbxassetid://10734983629",
		["lucide-ticket"] = "rbxassetid://10734983868",
		["lucide-timer"] = "rbxassetid://10734984606",
		["lucide-timer-off"] = "rbxassetid://10734984138",
		["lucide-timer-reset"] = "rbxassetid://10734984355",
		["lucide-toggle-left"] = "rbxassetid://10734984834",
		["lucide-toggle-right"] = "rbxassetid://10734985040",
		["lucide-tornado"] = "rbxassetid://10734985247",
		["lucide-toy-brick"] = "rbxassetid://10747361919",
		["lucide-train"] = "rbxassetid://10747362105",
		["lucide-trash"] = "rbxassetid://10747362393",
		["lucide-trash-2"] = "rbxassetid://10747362241",
		["lucide-tree-deciduous"] = "rbxassetid://10747362534",
		["lucide-tree-pine"] = "rbxassetid://10747362748",
		["lucide-trees"] = "rbxassetid://10747363016",
		["lucide-trending-down"] = "rbxassetid://10747363205",
		["lucide-trending-up"] = "rbxassetid://10747363465",
		["lucide-triangle"] = "rbxassetid://10747363621",
		["lucide-trophy"] = "rbxassetid://10747363809",
		["lucide-truck"] = "rbxassetid://10747364031",
		["lucide-tv"] = "rbxassetid://10747364593",
		["lucide-tv-2"] = "rbxassetid://10747364302",
		["lucide-type"] = "rbxassetid://10747364761",
		["lucide-umbrella"] = "rbxassetid://10747364971",
		["lucide-underline"] = "rbxassetid://10747365191",
		["lucide-undo"] = "rbxassetid://10747365484",
		["lucide-undo-2"] = "rbxassetid://10747365359",
		["lucide-unlink"] = "rbxassetid://10747365771",
		["lucide-unlink-2"] = "rbxassetid://10747397871",
		["lucide-unlock"] = "rbxassetid://10747366027",
		["lucide-upload"] = "rbxassetid://10747366434",
		["lucide-upload-cloud"] = "rbxassetid://10747366266",
		["lucide-usb"] = "rbxassetid://10747366606",
		["lucide-user"] = "rbxassetid://10747373176",
		["lucide-user-check"] = "rbxassetid://10747371901",
		["lucide-user-cog"] = "rbxassetid://10747372167",
		["lucide-user-minus"] = "rbxassetid://10747372346",
		["lucide-user-plus"] = "rbxassetid://10747372702",
		["lucide-user-x"] = "rbxassetid://10747372992",
		["lucide-users"] = "rbxassetid://10747373426",
		["lucide-utensils"] = "rbxassetid://10747373821",
		["lucide-utensils-crossed"] = "rbxassetid://10747373629",
		["lucide-venetian-mask"] = "rbxassetid://10747374003",
		["lucide-verified"] = "rbxassetid://10747374131",
		["lucide-vibrate"] = "rbxassetid://10747374489",
		["lucide-vibrate-off"] = "rbxassetid://10747374269",
		["lucide-video"] = "rbxassetid://10747374938",
		["lucide-video-off"] = "rbxassetid://10747374721",
		["lucide-view"] = "rbxassetid://10747375132",
		["lucide-voicemail"] = "rbxassetid://10747375281",
		["lucide-volume"] = "rbxassetid://10747376008",
		["lucide-volume-1"] = "rbxassetid://10747375450",
		["lucide-volume-2"] = "rbxassetid://10747375679",
		["lucide-volume-x"] = "rbxassetid://10747375880",
		["lucide-wallet"] = "rbxassetid://10747376205",
		["lucide-wand"] = "rbxassetid://10747376565",
		["lucide-wand-2"] = "rbxassetid://10747376349",
		["lucide-watch"] = "rbxassetid://10747376722",
		["lucide-waves"] = "rbxassetid://10747376931",
		["lucide-webcam"] = "rbxassetid://10747381992",
		["lucide-wifi"] = "rbxassetid://10747382504",
		["lucide-wifi-off"] = "rbxassetid://10747382268",
		["lucide-wind"] = "rbxassetid://10747382750",
		["lucide-wrap-text"] = "rbxassetid://10747383065",
		["lucide-wrench"] = "rbxassetid://10747383470",
		["lucide-x"] = "rbxassetid://10747384394",
		["lucide-x-circle"] = "rbxassetid://10747383819",
		["lucide-x-octagon"] = "rbxassetid://10747384037",
		["lucide-x-square"] = "rbxassetid://10747384217",
		["lucide-zoom-in"] = "rbxassetid://10747384552",
		["lucide-zoom-out"] = "rbxassetid://10747384679",
	},
}

end
factories[nodes[""]]=function(require,script)
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local LocalPlayer = game:GetService("Players").LocalPlayer
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Camera = game:GetService("Workspace").CurrentCamera
local Mouse = LocalPlayer:GetMouse()

local Root = script
local Creator = require(Root.Creator)
local ElementsTable = require(Root.Elements)
local Acrylic = require(Root.Acrylic)
local Components = Root.Components
local NotificationModule = require(Components.Notification)

local New = Creator.New

local ProtectGui = protectgui or (syn and syn.protect_gui) or function() end
local GUI = New("ScreenGui", {
	Parent = LocalPlayer:WaitForChild("PlayerGui"),
})
ProtectGui(GUI)
NotificationModule:Init(GUI)

local Library = {
	Version = "1.1.0",

	OpenFrames = {},
	Options = {},
	Themes = require(Root.Themes).Names,

	Window = nil,
	WindowFrame = nil,
	Unloaded = false,

	Theme = "Dark",
	DialogOpen = false,
	UseAcrylic = false,
	Acrylic = false,
	Transparency = true,
	MinimizeKeybind = nil,
	MinimizeKey = Enum.KeyCode.LeftControl,

	GUI = GUI,
}

function Library:SafeCallback(Function, ...)
	if not Function then
		return
	end

	local Success, Event = pcall(Function, ...)
	if not Success then
		local _, i = Event:find(":%d+: ")

		if not i then
			return Library:Notify({
				Title = "Interface",
				Content = "Callback error",
				SubContent = Event,
				Duration = 5,
			})
		end

		return Library:Notify({
			Title = "Interface",
			Content = "Callback error",
			SubContent = Event:sub(i + 1),
			Duration = 5,
		})
	end
end

function Library:Round(Number, Factor)
	if Factor == 0 then
		return math.floor(Number)
	end
	Number = tostring(Number)
	return Number:find("%.") and tonumber(Number:sub(1, Number:find("%.") + Factor)) or Number
end

local Icons = require(Root.Icons).assets
function Library:GetIcon(Name)
	if Name ~= nil and Icons["lucide-" .. Name] then
		return Icons["lucide-" .. Name]
	end
	return nil
end

local Elements = {}
Elements.__index = Elements
Elements.__namecall = function(Table, Key, ...)
	return Elements[Key](...)
end

for _, ElementComponent in ipairs(ElementsTable) do
	Elements["Add" .. ElementComponent.__type] = function(self, Idx, Config)
		ElementComponent.Container = self.Container
		ElementComponent.Type = self.Type
		ElementComponent.ScrollFrame = self.ScrollFrame
		ElementComponent.Library = Library

		return ElementComponent:New(Idx, Config)
	end
end

Library.Elements = Elements

function Library:CreateWindow(Config)
	assert(Config.Title, "Window - Missing Title")

	if Library.Window then
		print("You cannot create more than one window.")
		return
	end

	Library.MinimizeKey = Config.MinimizeKey or Enum.KeyCode.LeftControl
	Library.UseAcrylic = Config.Acrylic or false
	Library.Acrylic = Config.Acrylic or false
	Library.Theme = Config.Theme or "Dark"
	if Config.Acrylic then
		Acrylic.init()
	end

	local Window = require(Components.Window)({
		Parent = GUI,
		Size = Config.Size,
		Title = Config.Title,
		SubTitle = Config.SubTitle,
		TabWidth = Config.TabWidth,
	})

	Library.Window = Window
	Library:SetTheme(Config.Theme)

	return Window
end

function Library:SetTheme(Value)
	if Library.Window and table.find(Library.Themes, Value) then
		Library.Theme = Value
		Creator.UpdateTheme()
	end
end

function Library:Destroy()
	if Library.Window then
		Library.Unloaded = true
		if Library.UseAcrylic then
			Library.Window.AcrylicPaint.Model:Destroy()
		end
		Creator.Disconnect()
		table.clear(Creator.Registry)
		Library.GUI:Destroy()
	end
end

function Library:ToggleAcrylic(Value)
	if Library.Window then
		if Library.UseAcrylic then
			Library.Acrylic = Value
			Library.Window.AcrylicPaint.Model.Transparency = Value and 0.98 or 1
			if Value then
				Acrylic.Enable()
			else
				Acrylic.Disable()
			end
		end
	end
end

function Library:ToggleTransparency(Value)
	if Library.Window then
		Library.Window.AcrylicPaint.Frame.Background.BackgroundTransparency = Value and 0.35 or 0
	end
end

function Library:Notify(Config)
	return NotificationModule:New(Config)
end

-- This embedded copy is owned by its URBAN session.

return Library

end
factories[nodes["Packages/Flipper/BaseMotor"]]=function(require,script)
local RunService = game:GetService("RunService")

local Signal = require(script.Parent.Signal)

local noop = function() end

local BaseMotor = {}
BaseMotor.__index = BaseMotor

function BaseMotor.new()
	return setmetatable({
		_onStep = Signal.new(),
		_onStart = Signal.new(),
		_onComplete = Signal.new(),
	}, BaseMotor)
end

function BaseMotor:onStep(handler)
	return self._onStep:connect(handler)
end

function BaseMotor:onStart(handler)
	return self._onStart:connect(handler)
end

function BaseMotor:onComplete(handler)
	return self._onComplete:connect(handler)
end

function BaseMotor:start()
	if not self._connection then
		self._connection = RunService.RenderStepped:Connect(function(deltaTime)
			self:step(deltaTime)
		end)
	end
end

function BaseMotor:stop()
	if self._connection then
		self._connection:Disconnect()
		self._connection = nil
	end
end

BaseMotor.destroy = BaseMotor.stop

BaseMotor.step = noop
BaseMotor.getValue = noop
BaseMotor.setGoal = noop

function BaseMotor:__tostring()
	return "Motor"
end

return BaseMotor

end
factories[nodes["Packages/Flipper/GroupMotor"]]=function(require,script)
local BaseMotor = require(script.Parent.BaseMotor)
local SingleMotor = require(script.Parent.SingleMotor)

local isMotor = require(script.Parent.isMotor)

local GroupMotor = setmetatable({}, BaseMotor)
GroupMotor.__index = GroupMotor

local function toMotor(value)
	if isMotor(value) then
		return value
	end

	local valueType = typeof(value)

	if valueType == "number" then
		return SingleMotor.new(value, false)
	elseif valueType == "table" then
		return GroupMotor.new(value, false)
	end

	error(("Unable to convert %q to motor; type %s is unsupported"):format(value, valueType), 2)
end

function GroupMotor.new(initialValues, useImplicitConnections)
	assert(initialValues, "Missing argument #1: initialValues")
	assert(typeof(initialValues) == "table", "initialValues must be a table!")
	assert(
		not initialValues.step,
		'initialValues contains disallowed property "step". Did you mean to put a table of values here?'
	)

	local self = setmetatable(BaseMotor.new(), GroupMotor)

	if useImplicitConnections ~= nil then
		self._useImplicitConnections = useImplicitConnections
	else
		self._useImplicitConnections = true
	end

	self._complete = true
	self._motors = {}

	for key, value in pairs(initialValues) do
		self._motors[key] = toMotor(value)
	end

	return self
end

function GroupMotor:step(deltaTime)
	if self._complete then
		return true
	end

	local allMotorsComplete = true

	for _, motor in pairs(self._motors) do
		local complete = motor:step(deltaTime)
		if not complete then
			-- If any of the sub-motors are incomplete, the group motor will not be complete either
			allMotorsComplete = false
		end
	end

	self._onStep:fire(self:getValue())

	if allMotorsComplete then
		if self._useImplicitConnections then
			self:stop()
		end

		self._complete = true
		self._onComplete:fire()
	end

	return allMotorsComplete
end

function GroupMotor:setGoal(goals)
	assert(not goals.step, 'goals contains disallowed property "step". Did you mean to put a table of goals here?')

	self._complete = false
	self._onStart:fire()

	for key, goal in pairs(goals) do
		local motor = assert(self._motors[key], ("Unknown motor for key %s"):format(key))
		motor:setGoal(goal)
	end

	if self._useImplicitConnections then
		self:start()
	end
end

function GroupMotor:getValue()
	local values = {}

	for key, motor in pairs(self._motors) do
		values[key] = motor:getValue()
	end

	return values
end

function GroupMotor:__tostring()
	return "Motor(Group)"
end

return GroupMotor

end
factories[nodes["Packages/Flipper"]]=function(require,script)
local Flipper = {
	SingleMotor = require(script.SingleMotor),
	GroupMotor = require(script.GroupMotor),

	Instant = require(script.Instant),
	Linear = require(script.Linear),
	Spring = require(script.Spring),

	isMotor = require(script.isMotor),
}

return Flipper

end
factories[nodes["Packages/Flipper/Instant"]]=function(require,script)
local Instant = {}
Instant.__index = Instant

function Instant.new(targetValue)
	return setmetatable({
		_targetValue = targetValue,
	}, Instant)
end

function Instant:step()
	return {
		complete = true,
		value = self._targetValue,
	}
end

return Instant

end
factories[nodes["Packages/Flipper/isMotor"]]=function(require,script)
local function isMotor(value)
	local motorType = tostring(value):match("^Motor%((.+)%)$")

	if motorType then
		return true, motorType
	else
		return false
	end
end

return isMotor

end
factories[nodes["Packages/Flipper/Linear"]]=function(require,script)
local Linear = {}
Linear.__index = Linear

function Linear.new(targetValue, options)
	assert(targetValue, "Missing argument #1: targetValue")

	options = options or {}

	return setmetatable({
		_targetValue = targetValue,
		_velocity = options.velocity or 1,
	}, Linear)
end

function Linear:step(state, dt)
	local position = state.value
	local velocity = self._velocity -- Linear motion ignores the state's velocity
	local goal = self._targetValue

	local dPos = dt * velocity

	local complete = dPos >= math.abs(goal - position)
	position = position + dPos * (goal > position and 1 or -1)
	if complete then
		position = self._targetValue
		velocity = 0
	end

	return {
		complete = complete,
		value = position,
		velocity = velocity,
	}
end

return Linear

end
factories[nodes["Packages/Flipper/Signal"]]=function(require,script)
local Connection = {}
Connection.__index = Connection

function Connection.new(signal, handler)
	return setmetatable({
		signal = signal,
		connected = true,
		_handler = handler,
	}, Connection)
end

function Connection:disconnect()
	if self.connected then
		self.connected = false

		for index, connection in pairs(self.signal._connections) do
			if connection == self then
				table.remove(self.signal._connections, index)
				return
			end
		end
	end
end

local Signal = {}
Signal.__index = Signal

function Signal.new()
	return setmetatable({
		_connections = {},
		_threads = {},
	}, Signal)
end

function Signal:fire(...)
	for _, connection in pairs(self._connections) do
		connection._handler(...)
	end

	for _, thread in pairs(self._threads) do
		coroutine.resume(thread, ...)
	end

	self._threads = {}
end

function Signal:connect(handler)
	local connection = Connection.new(self, handler)
	table.insert(self._connections, connection)
	return connection
end

function Signal:wait()
	table.insert(self._threads, coroutine.running())
	return coroutine.yield()
end

return Signal

end
factories[nodes["Packages/Flipper/SingleMotor"]]=function(require,script)
local BaseMotor = require(script.Parent.BaseMotor)

local SingleMotor = setmetatable({}, BaseMotor)
SingleMotor.__index = SingleMotor

function SingleMotor.new(initialValue, useImplicitConnections)
	assert(initialValue, "Missing argument #1: initialValue")
	assert(typeof(initialValue) == "number", "initialValue must be a number!")

	local self = setmetatable(BaseMotor.new(), SingleMotor)

	if useImplicitConnections ~= nil then
		self._useImplicitConnections = useImplicitConnections
	else
		self._useImplicitConnections = true
	end

	self._goal = nil
	self._state = {
		complete = true,
		value = initialValue,
	}

	return self
end

function SingleMotor:step(deltaTime)
	if self._state.complete then
		return true
	end

	local newState = self._goal:step(self._state, deltaTime)

	self._state = newState
	self._onStep:fire(newState.value)

	if newState.complete then
		if self._useImplicitConnections then
			self:stop()
		end

		self._onComplete:fire()
	end

	return newState.complete
end

function SingleMotor:getValue()
	return self._state.value
end

function SingleMotor:setGoal(goal)
	self._state.complete = false
	self._goal = goal

	self._onStart:fire()

	if self._useImplicitConnections then
		self:start()
	end
end

function SingleMotor:__tostring()
	return "Motor(Single)"
end

return SingleMotor

end
factories[nodes["Packages/Flipper/Spring"]]=function(require,script)
local VELOCITY_THRESHOLD = 0.001
local POSITION_THRESHOLD = 0.001

local EPS = 0.0001

local Spring = {}
Spring.__index = Spring

function Spring.new(targetValue, options)
	assert(targetValue, "Missing argument #1: targetValue")
	options = options or {}

	return setmetatable({
		_targetValue = targetValue,
		_frequency = options.frequency or 4,
		_dampingRatio = options.dampingRatio or 1,
	}, Spring)
end

function Spring:step(state, dt)
	-- Copyright 2018 Parker Stebbins (parker@fractality.io)
	-- github.com/Fraktality/Spring
	-- Distributed under the MIT license

	local d = self._dampingRatio
	local f = self._frequency * 2 * math.pi
	local g = self._targetValue
	local p0 = state.value
	local v0 = state.velocity or 0

	local offset = p0 - g
	local decay = math.exp(-d * f * dt)

	local p1, v1

	if d == 1 then -- Critically damped
		p1 = (offset * (1 + f * dt) + v0 * dt) * decay + g
		v1 = (v0 * (1 - f * dt) - offset * (f * f * dt)) * decay
	elseif d < 1 then -- Underdamped
		local c = math.sqrt(1 - d * d)

		local i = math.cos(f * c * dt)
		local j = math.sin(f * c * dt)

		-- Damping ratios approaching 1 can cause division by small numbers.
		-- To fix that, group terms around z=j/c and find an approximation for z.
		-- Start with the definition of z:
		--    z = sin(dt*f*c)/c
		-- Substitute a=dt*f:
		--    z = sin(a*c)/c
		-- Take the Maclaurin expansion of z with respect to c:
		--    z = a - (a^3*c^2)/6 + (a^5*c^4)/120 + O(c^6)
		--    z ≈ a - (a^3*c^2)/6 + (a^5*c^4)/120
		-- Rewrite in Horner form:
		--    z ≈ a + ((a*a)*(c*c)*(c*c)/20 - c*c)*(a*a*a)/6

		local z
		if c > EPS then
			z = j / c
		else
			local a = dt * f
			z = a + ((a * a) * (c * c) * (c * c) / 20 - c * c) * (a * a * a) / 6
		end

		-- Frequencies approaching 0 present a similar problem.
		-- We want an approximation for y as f approaches 0, where:
		--    y = sin(dt*f*c)/(f*c)
		-- Substitute b=dt*c:
		--    y = sin(b*c)/b
		-- Now reapply the process from z.

		local y
		if f * c > EPS then
			y = j / (f * c)
		else
			local b = f * c
			y = dt + ((dt * dt) * (b * b) * (b * b) / 20 - b * b) * (dt * dt * dt) / 6
		end

		p1 = (offset * (i + d * z) + v0 * y) * decay + g
		v1 = (v0 * (i - z * d) - offset * (z * f)) * decay
	else -- Overdamped
		local c = math.sqrt(d * d - 1)

		local r1 = -f * (d - c)
		local r2 = -f * (d + c)

		local co2 = (v0 - offset * r1) / (2 * f * c)
		local co1 = offset - co2

		local e1 = co1 * math.exp(r1 * dt)
		local e2 = co2 * math.exp(r2 * dt)

		p1 = e1 + e2 + g
		v1 = e1 * r1 + e2 * r2
	end

	local complete = math.abs(v1) < VELOCITY_THRESHOLD and math.abs(p1 - g) < POSITION_THRESHOLD

	return {
		complete = complete,
		value = complete and g or p1,
		velocity = v1,
	}
end

return Spring

end
factories[nodes["Themes/Amethyst"]]=function(require,script)
return {
	Name = "Amethyst",
	Accent = Color3.fromRGB(97, 62, 167),

	AcrylicMain = Color3.fromRGB(20, 20, 20),
	AcrylicBorder = Color3.fromRGB(110, 90, 130),
	AcrylicGradient = ColorSequence.new(Color3.fromRGB(85, 57, 139), Color3.fromRGB(40, 25, 65)),
	AcrylicNoise = 0.92,

	TitleBarLine = Color3.fromRGB(95, 75, 110),
	Tab = Color3.fromRGB(160, 140, 180),

	Element = Color3.fromRGB(140, 120, 160),
	ElementBorder = Color3.fromRGB(60, 50, 70),
	InElementBorder = Color3.fromRGB(100, 90, 110),
	ElementTransparency = 0.87,

	ToggleSlider = Color3.fromRGB(140, 120, 160),
	ToggleToggled = Color3.fromRGB(0, 0, 0),

	SliderRail = Color3.fromRGB(140, 120, 160),

	DropdownFrame = Color3.fromRGB(170, 160, 200),
	DropdownHolder = Color3.fromRGB(60, 45, 80),
	DropdownBorder = Color3.fromRGB(50, 40, 65),
	DropdownOption = Color3.fromRGB(140, 120, 160),

	Keybind = Color3.fromRGB(140, 120, 160),

	Input = Color3.fromRGB(140, 120, 160),
	InputFocused = Color3.fromRGB(20, 10, 30),
	InputIndicator = Color3.fromRGB(170, 150, 190),

	Dialog = Color3.fromRGB(60, 45, 80),
	DialogHolder = Color3.fromRGB(45, 30, 65),
	DialogHolderLine = Color3.fromRGB(40, 25, 60),
	DialogButton = Color3.fromRGB(60, 45, 80),
	DialogButtonBorder = Color3.fromRGB(95, 80, 110),
	DialogBorder = Color3.fromRGB(85, 70, 100),
	DialogInput = Color3.fromRGB(70, 55, 85),
	DialogInputLine = Color3.fromRGB(175, 160, 190),

	Text = Color3.fromRGB(240, 240, 240),
	SubText = Color3.fromRGB(170, 170, 170),
	Hover = Color3.fromRGB(140, 120, 160),
	HoverChange = 0.04,
}

end
factories[nodes["Themes/Aqua"]]=function(require,script)
return {
	Name = "Aqua",
	Accent = Color3.fromRGB(60, 165, 165),

	AcrylicMain = Color3.fromRGB(20, 20, 20),
	AcrylicBorder = Color3.fromRGB(50, 100, 100),
	AcrylicGradient = ColorSequence.new(Color3.fromRGB(60, 140, 140), Color3.fromRGB(40, 80, 80)),
	AcrylicNoise = 0.92,

	TitleBarLine = Color3.fromRGB(60, 120, 120),
	Tab = Color3.fromRGB(140, 180, 180),

	Element = Color3.fromRGB(110, 160, 160),
	ElementBorder = Color3.fromRGB(40, 70, 70),
	InElementBorder = Color3.fromRGB(80, 110, 110),
	ElementTransparency = 0.84,

	ToggleSlider = Color3.fromRGB(110, 160, 160),
	ToggleToggled = Color3.fromRGB(0, 0, 0),

	SliderRail = Color3.fromRGB(110, 160, 160),

	DropdownFrame = Color3.fromRGB(160, 200, 200),
	DropdownHolder = Color3.fromRGB(40, 80, 80),
	DropdownBorder = Color3.fromRGB(40, 65, 65),
	DropdownOption = Color3.fromRGB(110, 160, 160),

	Keybind = Color3.fromRGB(110, 160, 160),

	Input = Color3.fromRGB(110, 160, 160),
	InputFocused = Color3.fromRGB(20, 10, 30),
	InputIndicator = Color3.fromRGB(130, 170, 170),

	Dialog = Color3.fromRGB(40, 80, 80),
	DialogHolder = Color3.fromRGB(30, 60, 60),
	DialogHolderLine = Color3.fromRGB(25, 50, 50),
	DialogButton = Color3.fromRGB(40, 80, 80),
	DialogButtonBorder = Color3.fromRGB(80, 110, 110),
	DialogBorder = Color3.fromRGB(50, 100, 100),
	DialogInput = Color3.fromRGB(45, 90, 90),
	DialogInputLine = Color3.fromRGB(130, 170, 170),

	Text = Color3.fromRGB(240, 240, 240),
	SubText = Color3.fromRGB(170, 170, 170),
	Hover = Color3.fromRGB(110, 160, 160),
	HoverChange = 0.04,
}

end
factories[nodes["Themes/Dark"]]=function(require,script)
return {
	Name = "Dark",
	Accent = Color3.fromRGB(96, 205, 255),

	AcrylicMain = Color3.fromRGB(60, 60, 60),
	AcrylicBorder = Color3.fromRGB(90, 90, 90),
	AcrylicGradient = ColorSequence.new(Color3.fromRGB(40, 40, 40), Color3.fromRGB(40, 40, 40)),
	AcrylicNoise = 0.9,

	TitleBarLine = Color3.fromRGB(75, 75, 75),
	Tab = Color3.fromRGB(120, 120, 120),

	Element = Color3.fromRGB(120, 120, 120),
	ElementBorder = Color3.fromRGB(35, 35, 35),
	InElementBorder = Color3.fromRGB(90, 90, 90),
	ElementTransparency = 0.87,

	ToggleSlider = Color3.fromRGB(120, 120, 120),
	ToggleToggled = Color3.fromRGB(0, 0, 0),

	SliderRail = Color3.fromRGB(120, 120, 120),

	DropdownFrame = Color3.fromRGB(160, 160, 160),
	DropdownHolder = Color3.fromRGB(45, 45, 45),
	DropdownBorder = Color3.fromRGB(35, 35, 35),
	DropdownOption = Color3.fromRGB(120, 120, 120),

	Keybind = Color3.fromRGB(120, 120, 120),

	Input = Color3.fromRGB(160, 160, 160),
	InputFocused = Color3.fromRGB(10, 10, 10),
	InputIndicator = Color3.fromRGB(150, 150, 150),

	Dialog = Color3.fromRGB(45, 45, 45),
	DialogHolder = Color3.fromRGB(35, 35, 35),
	DialogHolderLine = Color3.fromRGB(30, 30, 30),
	DialogButton = Color3.fromRGB(45, 45, 45),
	DialogButtonBorder = Color3.fromRGB(80, 80, 80),
	DialogBorder = Color3.fromRGB(70, 70, 70),
	DialogInput = Color3.fromRGB(55, 55, 55),
	DialogInputLine = Color3.fromRGB(160, 160, 160),

	Text = Color3.fromRGB(240, 240, 240),
	SubText = Color3.fromRGB(170, 170, 170),
	Hover = Color3.fromRGB(120, 120, 120),
	HoverChange = 0.07,
}

end
factories[nodes["Themes/Darker"]]=function(require,script)
return {
	Name = "Darker",
	Accent = Color3.fromRGB(72, 138, 182),

	AcrylicMain = Color3.fromRGB(30, 30, 30),
	AcrylicBorder = Color3.fromRGB(60, 60, 60),
	AcrylicGradient = ColorSequence.new(Color3.fromRGB(25, 25, 25), Color3.fromRGB(15, 15, 15)),
	AcrylicNoise = 0.94,

	TitleBarLine = Color3.fromRGB(65, 65, 65),
	Tab = Color3.fromRGB(100, 100, 100),

	Element = Color3.fromRGB(70, 70, 70),
	ElementBorder = Color3.fromRGB(25, 25, 25),
	InElementBorder = Color3.fromRGB(55, 55, 55),
	ElementTransparency = 0.82,

	DropdownFrame = Color3.fromRGB(120, 120, 120),
	DropdownHolder = Color3.fromRGB(35, 35, 35),
	DropdownBorder = Color3.fromRGB(25, 25, 25),

	Dialog = Color3.fromRGB(35, 35, 35),
	DialogHolder = Color3.fromRGB(25, 25, 25),
	DialogHolderLine = Color3.fromRGB(20, 20, 20),
	DialogButton = Color3.fromRGB(35, 35, 35),
	DialogButtonBorder = Color3.fromRGB(55, 55, 55),
	DialogBorder = Color3.fromRGB(50, 50, 50),
	DialogInput = Color3.fromRGB(45, 45, 45),
	DialogInputLine = Color3.fromRGB(120, 120, 120),
}

end
factories[nodes["Themes"]]=function(require,script)
local Themes = {
	Names = {
		"Dark",
		"Darker",
		"Light",
		"Aqua",
		"Amethyst",
		"Rose",
	},
}

for _, Theme in next, script:GetChildren() do
	local Required = require(Theme)
	Themes[Required.Name] = Required
end

return Themes

end
factories[nodes["Themes/Light"]]=function(require,script)
return {
	Name = "Light",
	Accent = Color3.fromRGB(0, 103, 192),

	AcrylicMain = Color3.fromRGB(200, 200, 200),
	AcrylicBorder = Color3.fromRGB(120, 120, 120),
	AcrylicGradient = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255)),
	AcrylicNoise = 0.96,

	TitleBarLine = Color3.fromRGB(160, 160, 160),
	Tab = Color3.fromRGB(90, 90, 90),

	Element = Color3.fromRGB(255, 255, 255),
	ElementBorder = Color3.fromRGB(180, 180, 180),
	InElementBorder = Color3.fromRGB(150, 150, 150),
	ElementTransparency = 0.65,

	ToggleSlider = Color3.fromRGB(40, 40, 40),
	ToggleToggled = Color3.fromRGB(255, 255, 255),

	SliderRail = Color3.fromRGB(40, 40, 40),

	DropdownFrame = Color3.fromRGB(200, 200, 200),
	DropdownHolder = Color3.fromRGB(240, 240, 240),
	DropdownBorder = Color3.fromRGB(200, 200, 200),
	DropdownOption = Color3.fromRGB(150, 150, 150),

	Keybind = Color3.fromRGB(120, 120, 120),

	Input = Color3.fromRGB(200, 200, 200),
	InputFocused = Color3.fromRGB(100, 100, 100),
	InputIndicator = Color3.fromRGB(80, 80, 80),

	Dialog = Color3.fromRGB(255, 255, 255),
	DialogHolder = Color3.fromRGB(240, 240, 240),
	DialogHolderLine = Color3.fromRGB(228, 228, 228),
	DialogButton = Color3.fromRGB(255, 255, 255),
	DialogButtonBorder = Color3.fromRGB(190, 190, 190),
	DialogBorder = Color3.fromRGB(140, 140, 140),
	DialogInput = Color3.fromRGB(250, 250, 250),
	DialogInputLine = Color3.fromRGB(160, 160, 160),

	Text = Color3.fromRGB(0, 0, 0),
	SubText = Color3.fromRGB(40, 40, 40),
	Hover = Color3.fromRGB(50, 50, 50),
	HoverChange = 0.16,
}

end
factories[nodes["Themes/Rose"]]=function(require,script)
return {
	Name = "Rose",
	Accent = Color3.fromRGB(180, 55, 90),

	AcrylicMain = Color3.fromRGB(40, 40, 40),
	AcrylicBorder = Color3.fromRGB(130, 90, 110),
	AcrylicGradient = ColorSequence.new(Color3.fromRGB(190, 60, 135), Color3.fromRGB(165, 50, 70)),
	AcrylicNoise = 0.92,

	TitleBarLine = Color3.fromRGB(140, 85, 105),
	Tab = Color3.fromRGB(180, 140, 160),

	Element = Color3.fromRGB(200, 120, 170),
	ElementBorder = Color3.fromRGB(110, 70, 85),
	InElementBorder = Color3.fromRGB(120, 90, 90),
	ElementTransparency = 0.86,

	ToggleSlider = Color3.fromRGB(200, 120, 170),
	ToggleToggled = Color3.fromRGB(0, 0, 0),

	SliderRail = Color3.fromRGB(200, 120, 170),

	DropdownFrame = Color3.fromRGB(200, 160, 180),
	DropdownHolder = Color3.fromRGB(120, 50, 75),
	DropdownBorder = Color3.fromRGB(90, 40, 55),
	DropdownOption = Color3.fromRGB(200, 120, 170),

	Keybind = Color3.fromRGB(200, 120, 170),

	Input = Color3.fromRGB(200, 120, 170),
	InputFocused = Color3.fromRGB(20, 10, 30),
	InputIndicator = Color3.fromRGB(170, 150, 190),

	Dialog = Color3.fromRGB(120, 50, 75),
	DialogHolder = Color3.fromRGB(95, 40, 60),
	DialogHolderLine = Color3.fromRGB(90, 35, 55),
	DialogButton = Color3.fromRGB(120, 50, 75),
	DialogButtonBorder = Color3.fromRGB(155, 90, 115),
	DialogBorder = Color3.fromRGB(100, 70, 90),
	DialogInput = Color3.fromRGB(135, 55, 80),
	DialogInputLine = Color3.fromRGB(190, 160, 180),

	Text = Color3.fromRGB(240, 240, 240),
	SubText = Color3.fromRGB(170, 170, 170),
	Hover = Color3.fromRGB(200, 120, 170),
	HoverChange = 0.04,
}

end
local library = moduleRequire(nodes[""])
local creator=moduleRequire(nodes["Creator"])
library._Creator=creator
local baseMotor=moduleRequire(nodes["Packages/Flipper/BaseMotor"])
local originalStart=baseMotor.start
function baseMotor:start() creator.Motors[self]=true; return originalStart(self) end
return library
end)()

local camera = workspace.CurrentCamera
local viewport = camera and camera.ViewportSize or Vector2.new(844, 390)
local function windowSize(view)
    return UDim2.fromOffset(math.min(680, math.max(280, view.X - 20)), math.min(550, math.max(240, view.Y - 20)))
end
local initialSize = windowSize(viewport)
local Window = Fluent:CreateWindow({
    Title = "URBAN", SubTitle = "美化与人物 · V7.1", TabWidth = viewport.X < 520 and 82 or 118,
    Size = initialSize, Acrylic = false, Theme = "Dark", MinimizeKey = Enum.KeyCode.RightShift,
})
Fluent.GUI.Name, Fluent.GUI.ResetOnSpawn = "UrbanFluent", false
Fluent.GUI.IgnoreGuiInset = true
Fluent.GUI.DisplayOrder = 55
local tabs = {
    packs = Window:AddTab({Title = "套装", Icon = "shirt"}),
    effects = Window:AddTab({Title = "特效", Icon = "sparkles"}),
    fill = Window:AddTab({Title = "人物", Icon = "users"}),
    settings = Window:AddTab({Title = "设置", Icon = "settings"}),
}
UI.window, UI.fluent = Window, Fluent
local Library: any = {Theme = {Accent = Color3.fromRGB(76, 194, 255)}}
function Library:Notification(message)
    if not UI.stopped then Fluent:Notify({Title = "URBAN", Content = tostring(message), Duration = 5}) end
end
local function safe(callback, value)
    local ok, err = pcall(callback, value)
    if not ok then note("error", err); Library:Notification(err) end
end
local function control(raw, callback)
    local wrapper: any = {Value = raw.Value, raw = raw}
    function wrapper:Set(value)
        if wrapper.Value ~= value then raw:SetValue(value) end
    end
    function wrapper:SetVisibility(visible)
        if raw.Frame then raw.Frame.Visible = visible end
        if not visible and raw.Close then raw:Close() end
    end
    function wrapper:SetOpen(visible)
        if visible and raw.Open then raw:Open() elseif raw.Close then raw:Close() end
    end
    raw:OnChanged(function(value)
        wrapper.Value = value
        safe(callback, value)
    end)
    return wrapper
end
local function statusLabel(parent, title, initial)
    local raw = parent:AddParagraph({Title = title, Content = initial or ""})
    local previous = initial or ""
    return {SetText = function(_, text)
        text = tostring(text)
        if text ~= previous then previous = text; raw:SetDesc(text) end
    end}
end
Window:SelectTab(1)
-- Appearance lives in independent client-created models, outside the replicated character.
do
    local Cosmetic: any = {enabled = false, stopped = false, agentColor = "Black", secretBlack = false, trackerEnabled = true, shotEffects = true, shotSounds = true, screenOnKill = false, assetStatus = {}, version = 7.1, profile = "Moon", variant = "Bone", killEffects = true, status = "已关闭", applications = 0, shots = 0}
    UI.cosmetics = Cosmetic
    local Replicated = game:GetService("ReplicatedStorage")
    local Collection = game:GetService("CollectionService")
    local Debris = game:GetService("Debris")
    local catalog, registry, effects, poignee, moonStyle, moonSound
    local folder, bodyModel, gunModel, bodySource, gunSource, shotTool
    local queueAssetLoad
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
    local visualParts = setmetatable({}, {__mode = "k"})
    local function inertPart(part)
        if part.CanCollide then part.CanCollide = false end
        if part.CanTouch then part.CanTouch = false end
        if part.CanQuery then part.CanQuery = false end
        if not part.Anchored then part.Anchored = true end
        part.Massless, part.CastShadow = true, false
        visualParts[part] = true
    end
    local function stopHumanoid(humanoid)
        local ok = pcall(function()
            humanoid.EvaluateStateMachine = false
            assert(not humanoid.EvaluateStateMachine)
            humanoid.AutoRotate, humanoid.AutoJumpEnabled = false, false
            humanoid.BreakJointsOnDeath, humanoid.RequiresNeck = false, false
            humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
            humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
        end)
        if not ok then
            humanoid:Destroy()
            Cosmetic.assetStatus.clothing = "当前运行环境不支持停用副本物理，已移除副本 Humanoid"
        end
    end
    local function makeVisualOnly(object, keepAppearance)
        local nodes = object:GetDescendants()
        table.insert(nodes, 1, object)
        -- Disable controllers before touching joints, positions or parenting.
        for _, node in ipairs(nodes) do
            if node:IsA("Humanoid") then
                if keepAppearance then stopHumanoid(node) else node:Destroy() end
            elseif node:IsA("BasePart") then inertPart(node) end
        end
        for _, node in ipairs(nodes) do
            for _, tag in ipairs(node:GetTags()) do node:RemoveTag(tag) end
            if node:IsA("LuaSourceContainer") or node:IsA("JointInstance") or node:IsA("Constraint")
                or node:IsA("WeldConstraint") or node:IsA("BodyMover") or node:IsA("ObjectValue")
                or node:IsA("Animator") or node:IsA("Sound") or node:IsA("ControllerManager") then
                node:Destroy()
            elseif node:IsA("BasePart") then node.LocalTransparencyModifier = 0 end
        end
    end
    local visualFolderConnection
    local function guardVisualFolder(root)
        if visualFolderConnection then visualFolderConnection:Disconnect() end
        visualFolderConnection = root.DescendantAdded:Connect(function(node)
            if node:IsA("BasePart") then inertPart(node)
            elseif node:IsA("Humanoid") then stopHumanoid(node)
            elseif node:IsA("JointInstance") or node:IsA("WeldConstraint") or node:IsA("Constraint")
                or node:IsA("BodyMover") or node:IsA("ControllerManager") then node:Destroy() end
        end)
    end
    table.insert(extraConnections, RunService.PreSimulation:Connect(function()
        if not Cosmetic.enabled then return end
        for part in pairs(visualParts) do
            if not part.Parent then visualParts[part] = nil
            elseif part.CanCollide or part.CanTouch or part.CanQuery or not part.Anchored then
                inertPart(part)
                Cosmetic.physicsReassertions = (Cosmetic.physicsReassertions or 0) + 1
            end
        end
    end))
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
    local function applySecret(_) end -- Keep every native color and texture unchanged.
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
        Cosmetic.assetStatus.secretFX = "原生颜色，禁用整套染黑"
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
        local equipped = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
        if not equipped or name ~= agentManifest.weapon then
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
        queueAssetLoad(template, "agentGunAssets")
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
    local Content = game:GetService("ContentProvider")
    local assetLoads = setmetatable({}, {__mode = "k"})
    queueAssetLoad = function(template, key)
        if not template then return end
        local previous = assetLoads[template]
        if previous and (previous.busy or previous.success or os.clock() - previous.at < 10) then return end
        local entry = {busy = true, success = false, at = os.clock(), failed = {}}
        assetLoads[template] = entry
        Cosmetic.assetStatus[key] = "正在预载原生资源"
        task.spawn(function()
            local ok, err = pcall(Content.PreloadAsync, Content, {template}, function(id, status)
                if status ~= Enum.AssetFetchStatus.Success then entry.failed[#entry.failed + 1] = tostring(id) .. "=" .. tostring(status) end
            end)
            entry.busy, entry.success = false, ok and #entry.failed == 0
            if not Cosmetic.stopped then
                Cosmetic.assetStatus[key] = entry.success and "原生资源预载完成"
                    or ("资源加载失败：" .. tostring(err or table.concat(entry.failed, "; ")))
            end
        end)
    end
    local function agentWeaponAllowed()
        if Cosmetic.profile ~= "Agent" then return true end
        local character = LocalPlayer.Character
        local tool = character and character:FindFirstChildOfClass("Tool")
        if not tool then return false end
        return weaponId(gunSource) == agentManifest.weapon
    end
    local function nativeTracer(origin, destination)
        local fx = Replicated:FindFirstChild("FX")
        local root = fx and fx:FindFirstChild("Tracers")
        local pack = root and root:FindFirstChild(Cosmetic.profile)
        local template = pack and pack:FindFirstChild("Tracer")
        if not template then Cosmetic.assetStatus.tracer = "套装原生曳光未复制"; return false end
        queueAssetLoad(template, "tracerAssets")
        local copy = template:Clone()
        local beams, nodes = {}, copy:GetDescendants()
        table.insert(nodes, 1, copy)
        local rootPart = copy:IsA("BasePart") and copy or copy:FindFirstChildWhichIsA("BasePart", true)
        local pivot = rootPart and rootPart.CFrame or CFrame.identity
        local offsets = {}
        for _, node in ipairs(nodes) do
            if node:IsA("BasePart") then offsets[node] = pivot:ToObjectSpace(node.CFrame)
            elseif node:IsA("Beam") then beams[#beams + 1] = node end
        end
        if #beams == 0 then copy:Destroy(); Cosmetic.assetStatus.tracer = "原生模板缺少 Beam"; return false end
        makeVisualOnly(copy)
        local holder = Instance.new("Part")
        holder.Name, holder.Size, holder.Transparency, holder.CFrame = "UrbanPackTracer", Vector3.one * 0.05, 1, CFrame.new(origin)
        inertPart(holder)
        local start, finish = Instance.new("Attachment"), Instance.new("Attachment")
        start.Name, finish.Name = "Start", "End"
        start.Parent, finish.Parent, finish.Position = holder, holder, destination - origin
        for part, offset in pairs(offsets) do part.CFrame = holder.CFrame * offset end
        for _, beam in ipairs(beams) do
            local oldStart, oldEnd = beam.Attachment0, beam.Attachment1
            local function endpoint(old, fallback)
                if not old or not old:IsDescendantOf(copy) then return fallback end
                if old.Parent:IsA("BasePart") then old.CFrame = old.Parent.CFrame:ToObjectSpace(CFrame.new(fallback == start and origin or destination)) * old.CFrame.Rotation
                else old.Parent, old.Position = holder, fallback == start and Vector3.zero or destination - origin end
                return old
            end
            beam.Attachment0, beam.Attachment1 = endpoint(oldStart, start), endpoint(oldEnd, finish)
            beam.Enabled = true
            -- Preserve Color, Texture, transparency, curves, segments and both native layers.
        end
        local lifetime = 0.3
        for _, node in ipairs(nodes) do
            if node:IsA("ParticleEmitter") then
                local wasEnabled = node.Enabled
                node.Enabled = false
                local count = tonumber(node:GetAttribute("EmitCount")) or (wasEnabled and 3 or 0)
                local delay = math.clamp(tonumber(node:GetAttribute("EmitDelay")) or 0, 0, 1)
                lifetime = math.max(lifetime, delay + node.Lifetime.Max + 0.1)
                task.delay(delay, function() if node.Parent then node:Emit(math.clamp(math.floor(count), 0, 100)) end end)
            end
        end
        copy.Parent = holder
        holder.Parent = folder
        task.delay(0.22, function() for _, beam in ipairs(beams) do if beam.Parent then beam.Enabled = false end end end)
        Debris:AddItem(holder, math.clamp(lifetime, 0.3, 4))
        Cosmetic.assetStatus.tracer = Cosmetic.profile .. " 完整原生模板 / " .. #beams .. " 层"
        return true
    end
    local agentWear
    local function wearablePart(part)
        -- Worn accessories must stay unanchored; anchoring would freeze their wearer.
        part.Anchored, part.CanCollide, part.CanTouch, part.CanQuery = false, false, false, false
        part.Massless, part.CastShadow = true, false
    end
    local function clearAgentWear()
        local state = agentWear
        if not state then return end
        agentWear = nil
        for _, item in ipairs(state.owned) do if item.Parent then item:Destroy() end end
        if state.character.Parent then
            for _, item in ipairs(state.originals:GetChildren()) do
                item.Parent = state.character
                if item:IsA("Accessory") then pcall(state.humanoid.AddAccessory, state.humanoid, item) end
            end
        end
        state.originals:Destroy()
    end
    local function isAgentOwned(item)
        return agentWear and agentWear.ownedSet[item] == true
    end
    local function stashAgentAppearance(state)
        for _, item in ipairs(state.character:GetChildren()) do
            local accessory = item:IsA("Accessory") and (not item:FindFirstChildWhichIsA("WrapLayer", true) or state.layered > 0)
            local classic = state.classic > 0 and (item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic"))
            if not state.ownedSet[item] and (accessory or classic) then
                item.Parent = state.originals
            end
        end
    end
    local function matchingBodyAttachment(character, accessoryAttachment)
        for _, part in ipairs(character:GetChildren()) do
            if part:IsA("BasePart") then
                local node = part:FindFirstChild(accessoryAttachment.Name)
                if node and node:IsA("Attachment") then return part, node end
            end
        end
    end
    local function equipAgentAccessory(state, source)
        local copy = source:Clone()
        local handle = copy:FindFirstChild("Handle")
        if not handle or not handle:IsA("BasePart") then copy:Destroy(); return false, source.Name .. " 缺少 Handle" end
        local layer = copy:FindFirstChildWhichIsA("WrapLayer", true)
        if layer and not state.character:FindFirstChildWhichIsA("WrapTarget", true) then
            copy:Destroy()
            return false, source.Name .. "：当前身体缺少分层服饰 WrapTarget"
        end
        for _, node in ipairs(copy:GetDescendants()) do
            for _, tag in ipairs(node:GetTags()) do node:RemoveTag(tag) end
            if node:IsA("BasePart") then wearablePart(node)
            elseif node:IsA("LuaSourceContainer") or node:IsA("JointInstance") or node:IsA("Constraint")
                or node:IsA("WeldConstraint") or node:IsA("BodyMover") or node:IsA("Sound") then node:Destroy() end
        end
        if layer then
            layer.Enabled = true
            layer.AutoSkin = Enum.WrapLayerAutoSkin.EnabledOverride
        end
        local attachment = handle:FindFirstChildOfClass("Attachment")
        local part, target
        if attachment then part, target = matchingBodyAttachment(state.character, attachment) end
        if not part and layer then
            local torso = state.character:FindFirstChild("UpperTorso") or state.character:FindFirstChild("Torso")
            local sourceRig = source:FindFirstAncestorOfClass("Model")
            local sourceTorso = sourceRig and torso and sourceRig:FindFirstChild(torso.Name)
            local matching = torso and (torso:FindFirstChild("BodyFrontAttachment") or torso:FindFirstChildOfClass("Attachment"))
            if sourceTorso and matching and matching:IsA("Attachment") then
                attachment = Instance.new("Attachment")
                attachment.Name = matching.Name
                attachment.CFrame = handle.CFrame:ToObjectSpace(sourceTorso.CFrame * matching.CFrame)
                attachment.Parent = handle
                part, target = torso, matching
            end
        end
        if not part then
            copy:Destroy()
            return false, source.Name .. "：没有可绑定的身体附件点"
        end
        handle.CFrame = part.CFrame * target.CFrame * attachment.CFrame:Inverse()
        state.owned[#state.owned + 1], state.ownedSet[copy] = copy, true
        local ok, err = pcall(state.humanoid.AddAccessory, state.humanoid, copy)
        if not ok then
            copy:Destroy(); state.ownedSet[copy] = nil
            return false, source.Name .. "：" .. tostring(err)
        end
        local attached = false
        for _, node in ipairs(handle:GetChildren()) do
            if node:IsA("JointInstance") and (node.Part0 == part or node.Part1 == part) then attached = true; break end
        end
        if not attached then
            local weld = Instance.new("Weld")
            weld.Name, weld.C0, weld.C1 = "UrbanAccessoryWeld", target.CFrame, attachment.CFrame
            weld.Part0, weld.Part1, weld.Parent = part, handle, handle
        end
        copy.Parent = state.character
        for _, node in ipairs(copy:GetDescendants()) do
            if node:IsA("BasePart") then wearablePart(node); state.parts[node] = true end
        end
        state.layered += layer and 1 or 0
        return true
    end
    local function buildAgentBody(character)
        clearAgentWear()
        clearGroup("body")
        if bodyModel then bodyModel:Destroy() end
        local skins = Replicated:FindFirstChild("AgentSkins")
        local template = skins and skins:FindFirstChild(Cosmetic.agentColor)
        assert(template and template:IsA("Model"), "Agent 配色资源缺失")
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        assert(humanoid, "等待角色 Humanoid")
        agentWear = {character = character, humanoid = humanoid, originals = Instance.new("Folder"),
            owned = {}, ownedSet = {}, parts = {}, failures = {}, layered = 0, classic = 0}
        local state = agentWear
        bodySource, bodyParts = character, {}
        for _, part in ipairs(character:GetChildren()) do
            if part:IsA("BasePart") and bodyNames[part.Name] then
                bodyParts[part.Name] = part
                local reference = template:FindFirstChild(part.Name)
                if reference and reference:IsA("BasePart") and reference.Transparency >= 1 and part.Name ~= "HumanoidRootPart" then
                    hide(part, "body")
                end
            end
        end
        -- No mannequin, duplicate body or anchored shell is created.
        bodyModel = Instance.new("Folder")
        bodyModel.Name, bodyModel.Parent = "UrbanAgentWearState", folder
        queueAssetLoad(template, "agentClothing")
        for _, item in ipairs(template:GetChildren()) do
            if item:IsA("Accessory") then
                local ok, reason = equipAgentAccessory(state, item)
                if not ok then state.failures[#state.failures + 1] = reason end
            elseif item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") then
                local copy = item:Clone()
                state.owned[#state.owned + 1], state.ownedSet[copy], copy.Parent = copy, true, character
                state.classic += 1
            end
        end
        stashAgentAppearance(state)
        Cosmetic.assetStatus.body = "原角色穿戴 / 配件与服饰 " .. #state.owned .. " / 分层服饰 " .. state.layered
        Cosmetic.assetStatus.clothing = #state.failures > 0 and table.concat(state.failures, " / ") or "身体原动画与服饰包裹保留"
        Cosmetic.assetStatus.physics = "穿戴部件无碰撞且非锚定；真实角色物理不改动"
        Cosmetic.applications += 1
    end
    local function maintainAgentWear()
        if not agentWear or not Cosmetic.enabled then return end
        for part in pairs(agentWear.parts) do
            if not part.Parent then agentWear.parts[part] = nil
            elseif part.Anchored or part.CanCollide or part.CanTouch or part.CanQuery then wearablePart(part) end
        end
    end
    table.insert(extraConnections, RunService.PreSimulation:Connect(maintainAgentWear))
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
        gunModel.Name = "UrbanPackWeapon"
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
        makeVisualOnly(gunModel)
        gunModel.Parent = folder
        Cosmetic.applications = Cosmetic.applications + 1
    end
    local shotConnections, soundVolumes, watchedSounds = {}, setmetatable({}, {__mode = "k"}), {}
    local lastShotAt, observedVisual = -math.huge, nil
    local primaryShotSource, sourceCalibrationUntil = nil, -math.huge
    local function shotListen(signal, callback)
        local connection = signal:Connect(callback)
        shotConnections[connection] = true
        return connection
    end
    local function restoreShotSounds()
        for sound, volume in pairs(soundVolumes) do
            pcall(function() if sound.Volume == 0 then sound.Volume = volume end end)
            soundVolumes[sound] = nil
        end
    end
    local function muzzleFrame()
        -- A mesh named Muzzle must never hide a nested Attachment of the same name.
        local roots = {}
        if gunModel then roots[#roots + 1] = gunModel end
        if gunSource then roots[#roots + 1] = gunSource end
        if shotTool then
            if poignee and type(poignee.Of) == "function" then
                local ok, handle = pcall(poignee.Of, shotTool)
                if ok and handle then roots[#roots + 1] = handle end
            end
            roots[#roots + 1] = shotTool
        end
        local fallback
        for _, root in ipairs(roots) do
            if root then
                local origin = root:FindFirstChild("Origin")
                local canonical = origin and origin:FindFirstChild("Muzzle", true)
                if canonical and canonical:IsA("Attachment") then return canonical.WorldCFrame end
                for _, node in ipairs(root:GetDescendants()) do
                    if node.Name == "Muzzle" or node.Name == "SilencerMuzzle" then
                        if node:IsA("Attachment") then return node.WorldCFrame
                        elseif node:IsA("BasePart") then fallback = fallback or node.CFrame end
                    end
                end
            end
        end
        return fallback
    end
    local function nativeFlash(frame, holder)
        local fx = Replicated:FindFirstChild("FX")
        local tracers = fx and fx:FindFirstChild("Tracers")
        local pack = tracers and tracers:FindFirstChild(Cosmetic.profile)
        local template = pack and pack:FindFirstChild("MuzzleFlash") or (moonStyle and moonStyle.flash)
        if not template then
            Cosmetic.assetStatus.flash = "原生目录无专属枪口模板，保留游戏枪口"
            return
        end
        queueAssetLoad(template, "flashAssets")
        local copy = template:Clone()
        local root = copy:IsA("BasePart") and copy or (copy:IsA("Model") and copy.PrimaryPart) or copy:FindFirstChildWhichIsA("BasePart", true)
        local old = root and root.CFrame or CFrame.identity
        makeVisualOnly(copy)
        local nodes = copy:GetDescendants()
        table.insert(nodes, 1, copy)
        local offsets = {}
        for _, node in ipairs(nodes) do if node:IsA("BasePart") then offsets[node] = old:ToObjectSpace(node.CFrame) end end
        for part, offset in pairs(offsets) do part.CFrame = frame * offset end
        if copy:IsA("Attachment") then copy.CFrame = CFrame.identity end
        applySecret(copy)
        copy.Parent = holder
        for _, node in ipairs(nodes) do
            if node:IsA("ParticleEmitter") then
                node.Enabled = false
                node:Emit(math.clamp(math.floor(tonumber(node:GetAttribute("EmitCount")) or 3), 1, 100))
            end
        end
    end
    local function localShot(source, preview)
        if not Cosmetic.enabled or not folder then return end
        if not agentWeaponAllowed() then
            restoreShotSounds()
            Cosmetic.assetStatus.weaponGate = "特工枪械效果等待手持 G36"
            return
        end
        if not Cosmetic.shotEffects and not Cosmetic.shotSounds then return end
        if not preview and (not shotTool or shotTool.Parent ~= LocalPlayer.Character) then return end
        local camera = workspace.CurrentCamera
        if not camera then return end
        local now = os.clock()
        if not preview and source and source:sub(1, 10) == "gun-sound:" and now - lastShotAt < 0.035 then return end
        lastShotAt = now
        local frame = muzzleFrame() or camera.CFrame * CFrame.new(0.45, -0.3, -1.8)
        local origin, view = frame.Position, camera.ViewportSize * 0.5
        local ray = camera:ViewportPointToRay(view.X, view.Y)
        local params = RaycastParams.new()
        params.FilterType, params.IgnoreWater = Enum.RaycastFilterType.Exclude, true
        local excluded = {camera, folder}
        if LocalPlayer.Character then excluded[#excluded + 1] = LocalPlayer.Character end
        local fx = workspace:FindFirstChild("FX")
        if fx then excluded[#excluded + 1] = fx end
        params.FilterDescendantsInstances = excluded
        local hit = workspace:Raycast(ray.Origin, ray.Direction * 3000, params)
        local destination = hit and hit.Position or ray.Origin + ray.Direction * 3000
        if Cosmetic.shotEffects then
            local ok, result = pcall(nativeTracer, origin, destination)
            if not ok then Cosmetic.assetStatus.tracer = tostring(result) end
        end
        local holder = Instance.new("Part")
        holder.Name, holder.Size, holder.Transparency, holder.CFrame = "UrbanPackShot", Vector3.one * 0.05, 1, frame
        inertPart(holder)
        holder.Parent = folder
        Debris:AddItem(holder, 5)
        if Cosmetic.shotEffects then
            local ok, err = pcall(nativeFlash, frame, holder)
            if not ok then Cosmetic.assetStatus.flash = tostring(err) end
        end
        if Cosmetic.shotSounds then
            local definition = catalog and catalog.ShotSounds and catalog.ShotSounds[Cosmetic.profile]
            local id = definition and definition.Sound
            if id then
                local sound = Instance.new("Sound")
                sound.Name, sound.SoundId, sound.PlayOnRemove = "UrbanCosmeticShot", "rbxassetid://" .. tostring(id), false
                local variance = tonumber(definition.PitchVar) or 0
                sound.Volume = tonumber(definition.Volume) or 1
                sound.PlaybackSpeed = (tonumber(definition.Speed) or 1) * (1 + (math.random() * 2 - 1) * variance)
                sound.RollOffMinDistance, sound.RollOffMaxDistance, sound.Parent = 10, 160, holder
                sound:Play()
                Cosmetic.assetStatus.shotSound = Cosmetic.profile .. " / " .. tostring(id)
            else Cosmetic.assetStatus.shotSound = "套装枪声目录未找到" end
        end
        Cosmetic.shots += 1
        Cosmetic.lastShotSource, Cosmetic.lastShotTime = source or "unknown", now
    end
    local function attemptShot(source)
        Cosmetic.shotSignals = Cosmetic.shotSignals or {}
        Cosmetic.shotSignals[source] = (Cosmetic.shotSignals[source] or 0) + 1
        if primaryShotSource and primaryShotSource ~= source then
            Cosmetic.suppressedSignals = (Cosmetic.suppressedSignals or 0) + 1
            return
        end
        if not primaryShotSource then primaryShotSource = source end
        Cosmetic.primaryShotSource = primaryShotSource
        local ok, err = pcall(localShot, source, false)
        if not ok then Cosmetic.lastError = tostring(err); Cosmetic.assetStatus.shotObserver = tostring(err) end
    end
    local function isAmmoKey(name)
        local key = name:lower():gsub("[%s_%-]", "")
        return key == "ammo" or key == "clip" or key == "bullets" or key == "rounds"
            or key == "magazine" or key == "currentammo" or key == "loadedammo" or key == "munitions"
    end
    local function isShotSound(sound, nearOnly)
        if not shotTool or shotTool.Parent ~= LocalPlayer.Character or not Cosmetic.enabled then return false end
        if not agentWeaponAllowed() then restoreShotSounds(); return false end
        if folder and sound:IsDescendantOf(folder) then return false end
        local name = sound.Name:lower()
        if name:find("reload", 1, true) or name:find("equip", 1, true) or name:find("impact", 1, true)
            or name:find("dry", 1, true) or name:find("empty", 1, true) or name:find("click", 1, true) then return false end
        local named = name:find("shot", 1, true) or name:find("shoot", 1, true) or name == "fire" or name == "tir"
        if not nearOnly and named then return true end
        if not nearOnly and name ~= "sound" then return false end
        if os.clock() - lastShotAt > 0.2 then return false end
        local parent = sound.Parent
        local part = parent and (parent:IsA("BasePart") and parent or parent:FindFirstAncestorWhichIsA("BasePart"))
        local frame = muzzleFrame()
        return part ~= nil and frame ~= nil and (part.Position - frame.Position).Magnitude <= 5
    end
    local function watchSound(sound, nearOnly)
        if watchedSounds[sound] then return end
        local connections = {}
        watchedSounds[sound] = connections
        local function played()
            if not isShotSound(sound, nearOnly) then return end
            local definition = catalog and catalog.ShotSounds and catalog.ShotSounds[Cosmetic.profile]
            if Cosmetic.shotSounds and definition and definition.Sound and sound.Volume ~= 0 then
                soundVolumes[sound] = sound.Volume
                sound.Volume = 0
            end
            attemptShot("gun-sound:" .. sound.Name)
        end
        connections[1] = shotListen(sound.Played, played)
        connections[2] = shotListen(sound.Destroying, function()
            for _, connection in ipairs(connections) do connection:Disconnect(); shotConnections[connection] = nil end
            watchedSounds[sound], soundVolumes[sound] = nil, nil
        end)
        if sound.IsPlaying then task.defer(played) end
    end
    local function disconnectShot()
        for connection in pairs(shotConnections) do connection:Disconnect() end
        table.clear(shotConnections); table.clear(watchedSounds)
        restoreShotSounds()
        shotTool, observedVisual = nil, nil
        primaryShotSource, sourceCalibrationUntil = nil, -math.huge
        Cosmetic.primaryShotSource = nil
        lastShotAt = -math.huge
    end
    local function bindShots(tool, visual)
        disconnectShot()
        shotTool, observedVisual = tool, visual
        if not tool then return end
        local attributes, watchedValues = tool:GetAttributes(), {}
        local ammoName, valueAmmo, shotName
        local priority = {loadedammo = 1, currentammo = 2, clip = 3, magazine = 4, ammo = 5, bullets = 6, rounds = 7, munitions = 8}
        local best = math.huge
        for name, value in pairs(attributes) do
            local rank = priority[name:lower():gsub("[%s_%-]", "")]
            if rank and type(value) == "number" and rank < best then ammoName, best = name, rank end
        end
        for _, name in ipairs({"ShotId", "ShotCount", "LastShot", "ShotFX"}) do
            if attributes[name] ~= nil then shotName = name; break end
        end
        if ammoName then primaryShotSource = "ammo-attribute:" .. ammoName
        elseif shotName then primaryShotSource = "shot-attribute:" .. shotName end
        local function watchNode(node)
            if node:IsA("Sound") then watchSound(node, false)
            elseif (node:IsA("IntValue") or node:IsA("NumberValue")) and isAmmoKey(node.Name) and not watchedValues[node] then
                watchedValues[node] = true
                if not ammoName and not valueAmmo then
                    valueAmmo = node
                    primaryShotSource = "ammo-value:" .. node.Name
                end
                local previous = node.Value
                shotListen(node.Changed, function(value)
                    if node == valueAmmo and type(value) == "number" and value < previous then attemptShot("ammo-value:" .. node.Name) end
                    previous = value
                end)
            end
        end
        shotListen(tool.AttributeChanged, function(name)
            local value, previous = tool:GetAttribute(name), attributes[name]
            attributes[name] = value
            local key = name:lower()
            if name == ammoName and type(value) == "number" and type(previous) == "number" and value < previous then
                attemptShot("ammo-attribute:" .. name)
            elseif not ammoName and not valueAmmo and (key == "shotfx" or key == "shotid" or key == "shotcount" or key == "lastshot") then
                if not shotName then
                    shotName = name
                    primaryShotSource = "shot-attribute:" .. name
                    if os.clock() - lastShotAt < 0.25 then sourceCalibrationUntil = os.clock() + 0.01 end
                end
                if name == shotName and os.clock() >= sourceCalibrationUntil then attemptShot("shot-attribute:" .. name) end
            end
        end)
        for _, root in pairs({tool, visual}) do
            if root then
                for _, node in ipairs(root:GetDescendants()) do watchNode(node) end
                shotListen(root.DescendantAdded, watchNode)
            end
        end
        local fx = workspace:FindFirstChild("FX")
        if fx then shotListen(fx.DescendantAdded, function(node) if node:IsA("Sound") then watchSound(node, true) end end) end
        Cosmetic.assetStatus.shotObserver = primaryShotSource or "等待真实枪声单一通道（不监听点击）"
    end
    function Cosmetic.previewShot()
        assert(Cosmetic.enabled, "请先开启美化")
        localShot("preview", true)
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
        if not agentWeaponAllowed() then return end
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
        clearAgentWear()
        if visualFolderConnection then visualFolderConnection:Disconnect(); visualFolderConnection = nil end
        table.clear(visualParts)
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
            folder.Name, folder.Parent = "UrbanCosmeticsLocal", workspace
            guardVisualFolder(folder)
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
        if agentWear then stashAgentAppearance(agentWear) end
        local trackerOK, trackerError = pcall(updateAgentTracker)
        if not trackerOK then
            destroyTracker()
            Cosmetic.assetStatus.tracker = "进度显示暂停：" .. tostring(trackerError)
        end
        local tool = character and character:FindFirstChildOfClass("Tool")
        if tool ~= shotTool or visual ~= observedVisual then bindShots(tool, visual) end
        if character then
            for _, item in ipairs(character:GetChildren()) do
                if item:IsA("Accessory") and Cosmetic.profile ~= "Agent" then
                    for _, part in ipairs(item:GetDescendants()) do if part:IsA("BasePart") then hide(part, "body") end end
                end
            end
        end
        if originalState and LocalPlayer.Character == character and Cosmetic.profile ~= "Agent" then
            Cosmetic.sourceUnchanged = protectedState(character) == originalState
            assert(Cosmetic.sourceUnchanged, "原角色或武器状态发生变化，已停止美化")
        end
        Cosmetic.status = character and (profiles[Cosmetic.profile].label .. (Cosmetic.profile == "Skeleton" and (" / " .. Cosmetic.variant) or Cosmetic.profile == "Agent" and (" / " .. Cosmetic.agentColor) or "") .. " 本地显示已应用") or "等待角色生成"
    end
    Cosmetic.assetStatusReport = function() return Cosmetic.assetStatus end
    function Cosmetic.getDiagnostics()
        return {version = Cosmetic.version, profile = Cosmetic.profile, variant = Cosmetic.variant, enabled = Cosmetic.enabled, status = Cosmetic.status,
            sourceUnchanged = Cosmetic.sourceUnchanged, applications = Cosmetic.applications, agentColor = Cosmetic.agentColor, secretBlack = Cosmetic.secretBlack, assets = Cosmetic.assetStatus,
            shots = Cosmetic.shots, lastShotSource = Cosmetic.lastShotSource, physicsReassertions = Cosmetic.physicsReassertions or 0,
            primaryShotSource = Cosmetic.primaryShotSource, shotSignals = Cosmetic.shotSignals, suppressedSignals = Cosmetic.suppressedSignals or 0, error = Cosmetic.lastError}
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
            catalog, registry = load("ModCatalog"), load("VisualRegistry")
            local effectsModule, poigneeModule = weapons:FindFirstChild("Effects"), weapons:FindFirstChild("Poignee")
            if effectsModule then local success, value = pcall(require, effectsModule); effects = success and value or nil end
            if poigneeModule then local success, value = pcall(require, poigneeModule); poignee = success and value or nil end
            local profile = profiles[Cosmetic.profile]
            local styleOK, style = pcall(function() return effects and effects.TracerStyle and effects.TracerStyle(Cosmetic.profile) end)
            moonStyle = styleOK and style or nil
            moonSound = catalog.ShotSounds and catalog.ShotSounds[Cosmetic.profile]
            local nativePack = findPath(Replicated:FindFirstChild("FX"), "Tracers." .. Cosmetic.profile)
            queueAssetLoad(nativePack, "shotAssets")
            if Cosmetic.profile == "Agent" then resolveAgentAssets()
            else
                Cosmetic.assetStatus.shotSound = moonSound and tostring(moonSound.Sound) or "枪声目录未就绪"
                Cosmetic.assetStatus.tracer = "使用 FX.Tracers." .. Cosmetic.profile .. ".Tracer"
            end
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
        RunService:UnbindFromRenderStep("UrbanCosmeticsLocal")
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
    local moonSection = tabs.packs:AddSection("商城套装")
    UI.moonToggle = control(moonSection:AddToggle("urbanPackEnabled", {Title = "开启美化", Default = false}), Cosmetic.setEnabled)
    control(moonSection:AddDropdown("urbanPack", {Title = "套装", Values = {"月亮 MOON", "太阳 SUN", "骷髅 SKELETON", "SECRET AGENT PACK"}, Default = "月亮 MOON", Multi = false}), function(value)
        Cosmetic.select(value == "SECRET AGENT PACK" and "Agent" or value == "太阳 SUN" and "Sun" or value == "骷髅 SKELETON" and "Skeleton" or "Moon")
    end)
    UI.skeletonColor = control(moonSection:AddDropdown("urbanSkeletonColor", {Title = "骷髅颜色", Values = {"Bone", "Moss", "Red", "Black", "Pearl", "Ember", "Gold"}, Default = "Bone", Multi = false}), function(value)
        Cosmetic.select(Cosmetic.profile, value)
    end)
    UI.skeletonColor:SetVisibility(Cosmetic.profile == "Skeleton")
    UI.agentColor = control(moonSection:AddDropdown("urbanAgentColor", {Title = "特工配色", Values = {"Black", "White", "Red", "Brown", "Pinstripe"}, Default = "Black", Multi = false}), function(value)
        Cosmetic.agentColor = value
        if Cosmetic.profile == "Agent" then Cosmetic.select("Agent") end
    end)
    UI.agentTracker = control(moonSection:AddToggle("urbanAgentProgress", {Title = "特工真实击杀进度", Default = true}), function(value)
        Cosmetic.trackerEnabled = value
        if not value then destroyTracker() end
    end)
    UI.agentColor:SetVisibility(Cosmetic.profile == "Agent")
    UI.agentTracker:SetVisibility(Cosmetic.profile == "Agent")
    local audio = tabs.effects:AddSection("开火表现")
    control(audio:AddToggle("urbanShotEffects", {Title = "套装曳光与枪口特效", Default = true}), function(value) Cosmetic.shotEffects = value end)
    control(audio:AddToggle("urbanShotSounds", {Title = "套装枪声与音效", Default = true}), function(value)
        Cosmetic.shotSounds = value
        if not value then restoreShotSounds() end
    end)
    audio:AddButton({Title = "预览曳光与枪声", Callback = function() safe(Cosmetic.previewShot) end})
    local kills = tabs.effects:AddSection("击杀表现")
    control(kills:AddToggle("urbanKillEffects", {Title = "自身击杀特效", Default = true}), function(value) Cosmetic.killEffects = value end)
    control(kills:AddToggle("urbanKillScreen", {Title = "击杀后展示屏幕", Default = false}), function(value) Cosmetic.screenOnKill = value end)
    local function preview(callback)
        local ok, err = pcall(callback)
        if not ok then closePreview(); Cosmetic.lastError = tostring(err); Library:Notification(err) end
    end
    kills:AddButton({Title = "预览击杀特效", Callback = function() preview(Cosmetic.previewKill) end})
    kills:AddButton({Title = "预览击杀屏幕", Callback = function() preview(Cosmetic.previewScreen) end})
    kills:AddButton({Title = "预览击杀播报", Callback = function() preview(Cosmetic.previewFeed) end})
    kills:AddButton({Title = "关闭屏幕预览", Callback = closePreview})
    UI.moonStatus = statusLabel(tabs.packs, "当前状态", "已关闭")
    UI.assetLabel = statusLabel(tabs.settings, "资源状态", "按需加载")
    UI.shotStatus = statusLabel(tabs.effects, "开火状态", "等待开火")
    local elapsed = 0
    table.insert(extraConnections, RunService.Heartbeat:Connect(function(dt)
        elapsed = elapsed + dt
        if elapsed < 0.25 then return end
        elapsed = 0
        if Cosmetic.enabled then
            local ok, err = pcall(Cosmetic.refresh)
            if not ok then handleError(err) end
        end
        if UI.moonToggle and UI.moonToggle.Value ~= Cosmetic.enabled then UI.moonToggle:Set(Cosmetic.enabled) end
        UI.moonStatus:SetText(Cosmetic.status)
        UI.shotStatus:SetText("已处理 " .. tostring(Cosmetic.shots) .. " 次 / " .. tostring(Cosmetic.lastShotSource or "待机") .. (Cosmetic.lastError and (" / " .. Cosmetic.lastError) or ""))
        if UI.assetLabel then
            local items = {}
            for key, value in pairs(Cosmetic.assetStatus) do items[#items + 1] = key .. "=" .. tostring(value) end
            table.sort(items)
            UI.assetLabel:SetText("资源：" .. (#items > 0 and table.concat(items, " / ") or "按需加载"))
        end
    end))
    local moveParts, moveFrames = {}, {}
    RunService:BindToRenderStep("UrbanCosmeticsLocal", Enum.RenderPriority.Last.Value - 1, function(dt)
        if not Cosmetic.enabled or Cosmetic.stopped then return end
        local ok, err = pcall(function()
            local camera = workspace.CurrentCamera
            -- Camera changes do not destroy the appearance folder.
            local head = bodySource and bodySource:FindFirstChild("Head")
            local near = camera and head and (camera.CFrame.Position - head.Position).Magnitude < 1.6
            local bodyHidden = near or (clientState and (clientState.Scoped or clientState.Spectating))
            if agentWear then for part in pairs(agentWear.parts) do if part.Parent then part.LocalTransparencyModifier = bodyHidden and 1 or 0 end end end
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
-- All loaded players; no distance, viewport or target-count filtering.
do
    local Fill = {enabled = false, stopped = false, transparency = 0.55, outline = false,
        teamCheck = false, lastError = nil, errors = 0, tracked = 0}
    UI.fill = Fill
    local entries, active, playerConnections = {}, {}, {}
    local ownedFolder, elapsed, refreshElapsed, statusElapsed, cursor = nil, 0, 0, 0, 1
    local red, green = Color3.fromRGB(255, 55, 65), Color3.fromRGB(45, 225, 120)
    local params = RaycastParams.new()
    params.FilterType, params.IgnoreWater = Enum.RaycastFilterType.Exclude, true
    params.RespectCanCollide = true
    local function folder()
        if not ownedFolder or not ownedFolder.Parent then
            ownedFolder = Instance.new("Folder")
            ownedFolder.Name, ownedFolder.Parent = "UrbanCharacterFill", workspace
        end
        return ownedFolder
    end
    local function removeHighlight(entry)
        if entry.highlight then entry.highlight:Destroy(); entry.highlight = nil end
        if entry.proxy then entry.proxy:Destroy(); entry.proxy = nil end
        entry.proxyParts = nil
        entry.visible = nil
    end
    local function rebuildProxy(entry)
        local proxy = entry.proxy
        if not proxy or not proxy.Parent then
            proxy = Instance.new("Model")
            proxy.Name, proxy.Parent = "Body_" .. tostring(entry.player.UserId), folder()
            local renderController = Instance.new("Humanoid")
            local ok = pcall(function()
                renderController.EvaluateStateMachine = false
                assert(not renderController.EvaluateStateMachine)
                renderController.AutoRotate, renderController.RequiresNeck, renderController.BreakJointsOnDeath = false, false, false
                renderController.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
                renderController.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
            end)
            if not ok then renderController:Destroy(); proxy:Destroy(); error("无法停用填充代理的物理控制器") end
            renderController.Name, renderController.Parent = "FillRenderController", proxy
            entry.proxy, entry.proxyParts = proxy, {}
        end
        local present, count = {}, 0
        for _, source in ipairs(entry.character:GetDescendants()) do
            if source:IsA("BasePart") and source.Name ~= "HumanoidRootPart"
                and not source:FindFirstAncestorWhichIsA("Tool") and not source:FindFirstAncestorWhichIsA("Accessory") then
                present[source], count = true, count + 1
                local copy = entry.proxyParts[source]
                if not copy or not copy.Parent then
                    local ok, cloned = pcall(source.Clone, source)
                    copy = ok and cloned or Instance.new("Part")
                    if not copy then copy = Instance.new("Part") end
                    for _, child in ipairs(copy:GetDescendants()) do
                        if not child:IsA("SpecialMesh") and not child:IsA("Bone") then child:Destroy() end
                    end
                    copy.Name, copy.Anchored, copy.Massless = source.Name, true, true
                    copy.CanCollide, copy.CanTouch, copy.CanQuery, copy.CastShadow = false, false, false, false
                    copy.Transparency, copy.LocalTransparencyModifier = 0.99, 0
                    copy.Size, copy.CFrame, copy.Parent = source.Size, source.CFrame, proxy
                    entry.proxyParts[source] = copy
                end
            end
        end
        -- Streamed rigs sometimes have only the root available; show its loaded bounds.
        if count == 0 and entry.root then
            local source = entry.root
            present[source], count = true, 1
            if not entry.proxyParts[source] then
                local copy = Instance.new("Part")
                copy.Name, copy.Size, copy.CFrame = "RootFallback", source.Size, source.CFrame
                copy.Anchored, copy.CanCollide, copy.CanTouch, copy.CanQuery = true, false, false, false
                copy.Transparency, copy.CastShadow, copy.Parent = 0.99, false, proxy
                entry.proxyParts[source] = copy
            end
        end
        for source, copy in pairs(entry.proxyParts) do
            if not present[source] then copy:Destroy(); entry.proxyParts[source] = nil end
        end
        entry.proxyCount = count
        return proxy
    end
    local function clearCharacter(entry)
        removeHighlight(entry)
        for _, connection in ipairs(entry.connections) do connection:Disconnect() end
        table.clear(entry.connections)
        entry.character, entry.root, entry.head, entry.humanoid = nil, nil, nil, nil
    end
    local function eligible(player, entry)
        if not Fill.enabled or not entry.character or not entry.character:IsDescendantOf(workspace) then entry.reason = "角色未复制"; return false end
        if Fill.teamCheck and not LocalPlayer.Neutral and not player.Neutral
            and LocalPlayer.Team ~= nil and player.Team == LocalPlayer.Team then entry.reason = "队友过滤"; return false end
        entry.reason = entry.root and nil or "身体尚未加载"
        return entry.root ~= nil
    end
    local function reconcile(player, entry)
        local character = entry.character
        if character then
            local root = character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
                or character:FindFirstChildWhichIsA("BasePart", true)
            entry.root = root and root:IsA("BasePart") and root or nil
            entry.head, entry.humanoid = character:FindFirstChild("Head"), character:FindFirstChildOfClass("Humanoid")
        end
        if not eligible(player, entry) then removeHighlight(entry); return end
        local proxy = rebuildProxy(entry)
        local highlight = entry.highlight
        if highlight and (not highlight.Parent or highlight.Adornee ~= proxy) then highlight:Destroy(); entry.highlight = nil; highlight = nil end
        if not highlight then
            highlight = Instance.new("Highlight")
            highlight.Name, highlight.Adornee = "UrbanLocalFill", proxy
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            highlight.FillColor, highlight.OutlineColor = green, green
            highlight.FillTransparency, highlight.OutlineTransparency = Fill.transparency, Fill.outline and 0.2 or 1
            highlight.Enabled, highlight.Parent = true, folder()
            entry.highlight, entry.visible = highlight, nil
        end
        highlight.Enabled = true
        highlight.FillTransparency, highlight.OutlineTransparency = Fill.transparency, Fill.outline and 0.2 or 1
    end
    local function guardedReconcile(player, entry)
        local ok, err = pcall(reconcile, player, entry)
        if not ok then
            Fill.errors += 1
            Fill.lastError = tostring(err)
            removeHighlight(entry)
        end
    end
    local function bindCharacter(player, entry, character)
        clearCharacter(entry)
        entry.character = character
        if not character then return end
        local scheduled = false
        local function changed()
            if scheduled then return end
            scheduled = true
            task.defer(function()
                scheduled = false
                if not Fill.stopped and entry.character == character then guardedReconcile(player, entry) end
            end)
        end
        entry.connections[1] = character.DescendantAdded:Connect(changed)
        entry.connections[2] = character.DescendantRemoving:Connect(changed)
        guardedReconcile(player, entry)
    end
    local function addPlayer(player)
        if player == LocalPlayer or entries[player] then return end
        local entry: any = {connections = {}, player = player}
        entries[player] = entry
        local connections = {}
        connections[1] = player.CharacterAdded:Connect(function(character) bindCharacter(player, entry, character) end)
        connections[2] = player.CharacterRemoving:Connect(function(character)
            if entry.character == character then bindCharacter(player, entry, nil) end
        end)
        connections[3] = player:GetPropertyChangedSignal("Team"):Connect(function() guardedReconcile(player, entry) end)
        playerConnections[player] = connections
        bindCharacter(player, entry, player.Character)
    end
    local function removePlayer(player)
        local entry = entries[player]
        if entry then clearCharacter(entry); entries[player] = nil end
        for _, connection in ipairs(playerConnections[player] or {}) do connection:Disconnect() end
        playerConnections[player] = nil
    end
    for _, player in ipairs(Players:GetPlayers()) do addPlayer(player) end
    local section = tabs.fill:AddSection("全图人物填充")
    local status = statusLabel(tabs.fill, "填充状态", "已关闭")
    UI.fillToggle = control(section:AddToggle("urbanFill", {Title = "人物填充", Default = false}), function(value)
        Fill.enabled, Fill.lastError, refreshElapsed = value, nil, 1
        for player, entry in pairs(entries) do guardedReconcile(player, entry) end
        if not value then
            table.clear(active)
            if ownedFolder then ownedFolder:Destroy(); ownedFolder = nil end
            status:SetText("已关闭")
        end
    end)
    control(section:AddDropdown("urbanFillStrength", {Title = "填充强度", Values = {"轻度", "标准", "明显"}, Default = "标准", Multi = false}), function(value)
        Fill.transparency = ({["轻度"] = 0.75, ["标准"] = 0.55, ["明显"] = 0.3})[value] or 0.55
        refreshElapsed = 1
    end)
    control(section:AddToggle("urbanFillTeam", {Title = "忽略队友", Default = false}), function(value) Fill.teamCheck = value; refreshElapsed = 1 end)
    control(section:AddToggle("urbanFillOutline", {Title = "显示轮廓", Default = false}), function(value) Fill.outline = value; refreshElapsed = 1 end)
    section:AddButton({Title = "重新建立填充", Callback = function()
        for _, entry in pairs(entries) do removeHighlight(entry) end
        refreshElapsed = 1
    end})
    local function rayVisible(camera, point, character)
        local direction = point - camera.CFrame.Position
        if direction.Magnitude < 0.01 then return true end
        local hit = workspace:Raycast(camera.CFrame.Position, direction, params)
        return hit == nil or hit.Instance:IsDescendantOf(character)
    end
    local function updateEntry(camera, entry)
        if not entry.highlight or not entry.highlight.Parent or not entry.root or not entry.root.Parent then return end
        local visible = rayVisible(camera, entry.root.Position, entry.character)
        if not visible and entry.head and entry.head:IsA("BasePart") and entry.head.Parent then
            visible = rayVisible(camera, entry.head.Position, entry.character)
        end
        entry.visible = visible
        local color = visible and red or green
        entry.highlight.FillColor, entry.highlight.OutlineColor = color, color
    end
    local function rebuild()
        table.clear(active)
        for player, entry in pairs(entries) do
            if entry.character ~= player.Character then bindCharacter(player, entry, player.Character) end
            guardedReconcile(player, entry)
            if entry.highlight then active[#active + 1] = entry end
        end
        Fill.tracked = #active
        if cursor > #active then cursor = 1 end
    end
    local function update(dt)
        if Fill.stopped or not Fill.enabled then return end
        elapsed, refreshElapsed, statusElapsed = elapsed + dt, refreshElapsed + dt, statusElapsed + dt
        if refreshElapsed >= 0.4 then refreshElapsed = 0; rebuild() end
        local camera = workspace.CurrentCamera
        if elapsed >= 0.05 and camera then
            elapsed = 0
            local excluded = {camera}
            if LocalPlayer.Character then excluded[#excluded + 1] = LocalPlayer.Character end
            if ownedFolder then excluded[#excluded + 1] = ownedFolder end
            for _, name in ipairs({"FX", "ClientHitboxes"}) do
                local object = workspace:FindFirstChild(name)
                if object then excluded[#excluded + 1] = object end
            end
            params.FilterDescendantsInstances = excluded
            -- Limit work per tick, not the number of displayed players.
            local count, started = math.min(#active, math.max(4, math.ceil(#active / 8))), os.clock()
            for _ = 1, count do
                if cursor > #active then cursor = 1 end
                local entry = active[cursor]
                cursor += 1
                if entry then
                    local ok, err = pcall(updateEntry, camera, entry)
                    if not ok then Fill.lastError = tostring(err); Fill.errors += 1; refreshElapsed = 1 end
                end
                if os.clock() - started > 0.0015 then break end
            end
        end
        if statusElapsed >= 0.3 then
            statusElapsed = 0
            local visible, blocked = 0, 0
            for _, entry in ipairs(active) do
                if entry.visible == true then visible += 1 elseif entry.visible == false then blocked += 1 end
            end
            Fill.visible, Fill.blocked = visible, blocked
            local online, pending = 0, 0
            for _, entry in pairs(entries) do online += 1; if not entry.highlight then pending += 1 end end
            status:SetText(string.format("在线 %d / 已建立 %d / 待加载或过滤 %d / 红 %d / 绿 %d", online, #active, pending, visible, blocked))
        end
    end
    listen(Players.PlayerAdded, addPlayer)
    listen(Players.PlayerRemoving, removePlayer)
    listen(LocalPlayer:GetPropertyChangedSignal("Team"), function() refreshElapsed = 1 end)
    listen(workspace:GetPropertyChangedSignal("CurrentCamera"), function() elapsed = 1; refreshElapsed = 1 end)
    listen(RunService.Heartbeat, function(dt)
        local ok, err = pcall(update, dt)
        if not ok then Fill.lastError = tostring(err); Fill.errors += 1; refreshElapsed = 1 end
    end)
    local moveParts, moveFrames = {}, {}
    listen(RunService.RenderStepped, function()
        if not Fill.enabled or Fill.stopped then return end
        table.clear(moveParts); table.clear(moveFrames)
        for _, entry in ipairs(active) do
            for source, copy in pairs(entry.proxyParts or {}) do
                if source.Parent and copy.Parent then
                    moveParts[#moveParts + 1], moveFrames[#moveFrames + 1] = copy, source.CFrame
                    if copy.Size ~= source.Size then copy.Size = source.Size end
                end
            end
        end
        if #moveParts > 0 then workspace:BulkMoveTo(moveParts, moveFrames, Enum.BulkMoveMode.FireCFrameChanged) end
    end)
    function Fill.getDiagnostics()
        local players = {}
        for player, entry in pairs(entries) do
            players[#players + 1] = {userId = player.UserId, state = entry.reason or "已建立代理", parts = entry.proxyCount or 0,
                character = entry.character and entry.character:GetFullName(), highlight = entry.highlight ~= nil}
        end
        return {enabled = Fill.enabled, tracked = Fill.tracked, visible = Fill.visible, blocked = Fill.blocked,
            errors = Fill.errors, lastError = Fill.lastError, streamingEnabled = workspace.StreamingEnabled, players = players}
    end
    function Fill.stop()
        if Fill.stopped then return end
        Fill.stopped, Fill.enabled = true, false
        local players = {}
        for player in pairs(entries) do players[#players + 1] = player end
        for _, player in ipairs(players) do removePlayer(player) end
        table.clear(active)
        if ownedFolder then ownedFolder:Destroy(); ownedFolder = nil end
    end
end
-- Optional, reversible camera adjustments for the fill edition only.
do
    local CameraTune = {scope = false, recoil = false, stopped = false, scopeFactor = 0.90, recoilFactor = 0.85,
        scopeCalls = 0, recoilCalls = 0, status = {}, lastError = nil}
    UI.cameraTune = CameraTune
    local patches = {}
    local function restore(name)
        local patch = patches[name]
        if not patch then return end
        if rawget(patch.owner, patch.key) == patch.wrapper then rawset(patch.owner, patch.key, patch.original) end
        patches[name] = nil
    end
    local function install(name, owner, key, behavior)
        local patch = patches[name]
        if patch and patch.owner == owner and patch.key == key and rawget(owner, key) == patch.wrapper then return true end
        restore(name)
        local original = owner and key and rawget(owner, key)
        if type(original) ~= "function" then return false end
        local wrapper = function(...) return behavior(original, ...) end
        patches[name] = {owner = owner, key = key, original = original, wrapper = wrapper}
        rawset(owner, key, wrapper)
        return true
    end
    local function stateTable()
        local module = weapons:FindFirstChild("ClientState")
        if not module then return nil end
        local ok, value = pcall(require, module)
        return ok and type(value) == "table" and value or nil, module
    end
    local function refresh()
        if CameraTune.stopped then return end
        if CameraTune.scope then
            local module = weapons:FindFirstChild("BoltAction")
            local ok, value = pcall(function() return module and require(module) end)
            local applied = ok and type(value) == "table" and install("scope", value, "ScopeShake", function(original, ...)
                local results = table.pack(original(...))
                if CameraTune.scope and not CameraTune.stopped then
                    if typeof(results[1]) == "CFrame" then
                        results[1] = CFrame.identity:Lerp(results[1], CameraTune.scopeFactor)
                        CameraTune.scopeCalls += 1
                    elseif typeof(results[1]) == "Vector3" then
                        results[1] *= CameraTune.scopeFactor
                        CameraTune.scopeCalls += 1
                    end
                end
                return table.unpack(results, 1, results.n)
            end)
            CameraTune.status.scope = applied and "开镜抖动保留 90%" or "等待 BoltAction.ScopeShake"
        else restore("scope"); CameraTune.status.scope = "开镜调整关闭" end
        if CameraTune.recoil then
            local state, module = stateTable()
            local key = module and module:GetAttribute("RK")
            if type(key) ~= "string" and state and type(state.RecoilKey) == "function" then
                local ok, value = pcall(state.RecoilKey)
                if ok then key = value end
            end
            local applied = state and type(key) == "string" and install("recoil", state, key, function(original, x, y, ...)
                if CameraTune.recoil and not CameraTune.stopped and type(x) == "number" and type(y) == "number"
                    and x == x and y == y then
                    x, y = x * CameraTune.recoilFactor, y * CameraTune.recoilFactor
                    CameraTune.recoilCalls += 1
                end
                return original(x, y, ...)
            end)
            CameraTune.status.recoil = applied and "相机后座输入保留 85%" or "等待相机后座接口"
        else restore("recoil"); CameraTune.status.recoil = "后座调整关闭" end
    end
    local section = tabs.fill:AddSection("镜头微调")
    control(section:AddToggle("urbanScope90", {Title = "开镜抖动降低 10%", Default = false}), function(value)
        CameraTune.scope = value; refresh()
    end)
    control(section:AddToggle("urbanRecoil85", {Title = "后座降低 15%", Default = false}), function(value)
        CameraTune.recoil = value; refresh()
    end)
    local status = statusLabel(tabs.fill, "镜头状态", "未开启")
    local elapsed = 0
    listen(RunService.Heartbeat, function(dt)
        elapsed += dt
        if elapsed < 0.5 or CameraTune.stopped then return end
        elapsed = 0
        local ok, err = pcall(refresh)
        if not ok then CameraTune.lastError = tostring(err) end
        status:SetText(tostring(CameraTune.status.scope or "") .. " / " .. tostring(CameraTune.status.recoil or "")
            .. (CameraTune.lastError and (" / " .. CameraTune.lastError) or ""))
    end)
    function CameraTune.getDiagnostics()
        return {scope = CameraTune.scope, recoil = CameraTune.recoil, scopeFactor = CameraTune.scopeFactor, recoilFactor = CameraTune.recoilFactor,
            scopeCalls = CameraTune.scopeCalls, recoilCalls = CameraTune.recoilCalls, status = CameraTune.status, error = CameraTune.lastError}
    end
    function CameraTune.stop()
        if CameraTune.stopped then return end
        CameraTune.stopped, CameraTune.scope, CameraTune.recoil = true, false, false
        restore("scope"); restore("recoil")
    end
end

local settings = tabs.settings:AddSection("界面与管理")
control(settings:AddDropdown("urbanTheme", {Title = "主题", Values = {"Dark", "Darker", "Light", "Aqua", "Rose"}, Default = "Dark", Multi = false}), function(value) Fluent:SetTheme(value) end)
settings:AddButton({Title = "导出本次诊断", Callback = function()
    safe(function()
        assert(type(writefile) == "function", "当前执行器不支持文件写入")
        local filename = "urban-fluent-" .. tostring(os.time()) .. ".json"
        local report = {schema = "urban-fluent/7", timestamp = os.time(), placeId = game.PlaceId,
            cosmetic = UI.cosmetics and UI.cosmetics.getDiagnostics(), fill = UI.fill and UI.fill.getDiagnostics(),
            camera = UI.cameraTune and UI.cameraTune.getDiagnostics(), events = UI.events}
        writefile(filename, game:GetService("HttpService"):JSONEncode(report))
        Library:Notification("已保存：" .. filename)
    end)
end})
local originalDestroy = Fluent.Destroy
function UI.stop()
    if UI.stopped then return end
    UI.stopped = true
    if UI.cameraTune then pcall(UI.cameraTune.stop) end
    if UI.fill then pcall(UI.fill.stop) end
    if UI.cosmetics then pcall(UI.cosmetics.stop) end
    for _, connection in ipairs(extraConnections) do connection:Disconnect() end
    table.clear(extraConnections)
    originalDestroy(Fluent)
    if CityEnv.CityUrbanCosmetics == UI then CityEnv.CityUrbanCosmetics = nil end
end
function Fluent:Destroy() UI.stop() end
settings:AddButton({Title = "卸载脚本", Callback = function() task.defer(UI.stop) end})
local toggle = Instance.new("ImageButton")
toggle.Name, toggle.Size, toggle.Position = "UrbanToggle", UDim2.fromOffset(42, 42), UDim2.new(0, 10, 0.5, -21)
toggle.Image = Fluent:GetIcon("panel-left") or "rbxassetid://10734950309"
toggle.BackgroundColor3, toggle.ImageColor3, toggle.AutoButtonColor = Color3.fromRGB(34, 36, 40), Color3.fromRGB(230, 235, 240), true
toggle.Parent = Fluent.GUI
toggle.Visible = Window.Minimized
local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius, toggleCorner.Parent = UDim.new(0, 8), toggle
listen(toggle.Activated, function() Window:Minimize() end)
listen(Window.Root:GetPropertyChangedSignal("Visible"), function() toggle.Visible = not Window.Root.Visible end)
local tooltip = Instance.new("TextLabel")
tooltip.Text, tooltip.TextSize, tooltip.Font = "显示 / 隐藏 URBAN", 12, Enum.Font.Gotham
tooltip.BackgroundColor3, tooltip.TextColor3, tooltip.BorderSizePixel = Color3.fromRGB(34, 36, 40), Color3.new(1, 1, 1), 0
tooltip.Position, tooltip.Size, tooltip.Visible, tooltip.Parent = UDim2.fromOffset(46, 0), UDim2.fromOffset(130, 30), false, toggle
listen(toggle.MouseEnter, function() tooltip.Visible = true end)
listen(toggle.MouseLeave, function() tooltip.Visible = false end)
local cameraConnection
local function fit()
    if UI.stopped then return end
    local current = workspace.CurrentCamera
    local view = current and current.ViewportSize or Vector2.new(844, 390)
    local size = windowSize(view)
    Window:Fit(size, UDim2.fromOffset(math.max(10, (view.X - size.X.Offset) / 2), math.max(10, (view.Y - size.Y.Offset) / 2)))
    Window.TitleBar.MaxButton.Frame.Visible = view.X >= 700 and view.Y >= 500
end
local function watchCamera()
    if cameraConnection then cameraConnection:Disconnect() end
    local current = workspace.CurrentCamera
    if current then cameraConnection = listen(current:GetPropertyChangedSignal("ViewportSize"), fit) end
    fit()
end
listen(workspace:GetPropertyChangedSignal("CurrentCamera"), watchCamera)
listen(Fluent.GUI.Destroying, function() if not UI.stopped then UI.stop() end end)
CityEnv.CityUrbanCosmetics = UI
watchCamera()
