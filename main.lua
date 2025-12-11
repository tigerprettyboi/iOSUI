--[[
    iOSLib - iOS Style UI Library for Roblox
    Version: 1.1.0
    
    Usage:
    local iOSLib = loadstring(game:HttpGet("YOUR_RAW_GITHUB_URL"))()
    
    local Window = iOSLib:CreateWindow({
        Title = "My Script",
        Subtitle = "v1.0.0",
        ConfigPath = "MyScript"
    })
    
    local Tab = Window:CreateTab({
        Name = "General",
        Image = "rbxassetid://7743876870",  -- Optional: Roblox asset ID
        Section = "Main"
    })
    
    Tab:CreateToggle({...})
    Tab:CreateSlider({...})
    Tab:CreateButton({...})
]]

local iOSLib = {}
iOSLib.__index = iOSLib

-- Services
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local Mouse = Player:GetMouse()

-- Theme Configuration
local Theme = {
    Background = Color3.fromRGB(28, 28, 30),
    Sidebar = Color3.fromRGB(44, 44, 46),
    SidebarTransparency = 0.15,
    SidebarHover = Color3.fromRGB(58, 58, 60),
    Accent = Color3.fromRGB(10, 132, 255),
    AccentHover = Color3.fromRGB(64, 156, 255),
    Text = Color3.fromRGB(255, 255, 255),
    TextSecondary = Color3.fromRGB(142, 142, 147),
    TextDimmed = Color3.fromRGB(99, 99, 102),
    Card = Color3.fromRGB(44, 44, 46),
    CardHover = Color3.fromRGB(58, 58, 60),
    Border = Color3.fromRGB(58, 58, 60),
    Toggle = Color3.fromRGB(52, 199, 89),
    ToggleOff = Color3.fromRGB(72, 72, 74),
    Input = Color3.fromRGB(58, 58, 60),
    Divider = Color3.fromRGB(58, 58, 60),
    WindowButtons = {
        Close = Color3.fromRGB(255, 95, 86),
        Minimize = Color3.fromRGB(255, 189, 46),
        Maximize = Color3.fromRGB(39, 201, 63)
    }
}

-- Icon Library (Roblox Asset IDs)
local Icons = {
    -- General
    ["home"] = "rbxassetid://7733960981",
    ["settings"] = "rbxassetid://7734053495",
    ["user"] = "rbxassetid://7743876870",
    ["users"] = "rbxassetid://7743877142",
    ["search"] = "rbxassetid://7734068334",
    ["menu"] = "rbxassetid://7734042095",
    
    -- Combat
    ["target"] = "rbxassetid://7734068700",
    ["crosshair"] = "rbxassetid://7733717857",
    ["eye"] = "rbxassetid://7733763015",
    ["shield"] = "rbxassetid://7734053117",
    ["sword"] = "rbxassetid://7734067747",
    
    -- Navigation
    ["chevron-left"] = "rbxassetid://7733715507",
    ["chevron-right"] = "rbxassetid://7733715810",
    ["arrow-left"] = "rbxassetid://7733658946",
    ["arrow-right"] = "rbxassetid://7733659103",
    
    -- Actions
    ["play"] = "rbxassetid://7733978632",
    ["pause"] = "rbxassetid://7743875962",
    ["stop"] = "rbxassetid://7734067409",
    ["refresh"] = "rbxassetid://7743876310",
    ["download"] = "rbxassetid://7733756584",
    ["upload"] = "rbxassetid://7734080971",
    
    -- Items
    ["shopping-cart"] = "rbxassetid://7733679648",
    ["package"] = "rbxassetid://7733973434",
    ["box"] = "rbxassetid://7733679648",
    ["gift"] = "rbxassetid://7733777693",
    ["dollar"] = "rbxassetid://7733755889",
    ["coin"] = "rbxassetid://7733723137",
    
    -- Transport
    ["car"] = "rbxassetid://7733679648",
    ["truck"] = "rbxassetid://7734080593",
    
    -- Status
    ["check"] = "rbxassetid://7733715178",
    ["x"] = "rbxassetid://7734096378",
    ["alert"] = "rbxassetid://7733658504",
    ["info"] = "rbxassetid://7733899419",
    ["star"] = "rbxassetid://7734067103",
    ["heart"] = "rbxassetid://7733855498",
    
    -- Misc
    ["zap"] = "rbxassetid://7734097263",
    ["flame"] = "rbxassetid://7733776985",
    ["gamepad"] = "rbxassetid://7733777245",
    ["tool"] = "rbxassetid://7744282568",
    ["wrench"] = "rbxassetid://7734095995",
    ["folder"] = "rbxassetid://7733776697",
    ["file"] = "rbxassetid://7733776321",
    ["save"] = "rbxassetid://7743876461",
    ["copy"] = "rbxassetid://7733717452",
    ["trash"] = "rbxassetid://7743877007"
}

-- Utility Functions
local function Create(instanceType)
    return function(properties)
        local instance = Instance.new(instanceType)
        for prop, value in pairs(properties) do
            if prop ~= "Children" then
                instance[prop] = value
            end
        end
        if properties.Children then
            for _, child in ipairs(properties.Children) do
                child.Parent = instance
            end
        end
        return instance
    end
end

local function Tween(object, properties, duration, style, direction)
    local tween = TweenService:Create(
        object,
        TweenInfo.new(duration or 0.2, style or Enum.EasingStyle.Quart, direction or Enum.EasingDirection.Out),
        properties
    )
    tween:Play()
    return tween
end

local function AddCorner(parent, radius)
    return Create("UICorner")({
        CornerRadius = UDim.new(0, radius or 8),
        Parent = parent
    })
end

local function AddStroke(parent, color, thickness)
    return Create("UIStroke")({
        Color = color or Theme.Border,
        Thickness = thickness or 1,
        Parent = parent
    })
end

local function AddPadding(parent, padding)
    return Create("UIPadding")({
        PaddingTop = UDim.new(0, padding),
        PaddingBottom = UDim.new(0, padding),
        PaddingLeft = UDim.new(0, padding),
        PaddingRight = UDim.new(0, padding),
        Parent = parent
    })
end

-- Create Main Library
function iOSLib:CreateWindow(config)
    config = config or {}
    local Title = config.Title or "iOSLib"
    local Subtitle = config.Subtitle or "Script"
    local ConfigPath = config.ConfigPath or "iOSLib"
    
    local Window = {}
    Window.Tabs = {}
    Window.Sections = {}
    Window.CurrentTab = nil
    Window.SearchMode = false
    Window.History = {}
    Window.HistoryIndex = 0
    
    -- Main ScreenGui
    local ScreenGui = Create("ScreenGui")({
        Name = "iOSLib",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = (RunService:IsStudio() and Player:WaitForChild("PlayerGui")) or game:GetService("CoreGui")
    })
    
    -- Main Frame
    local MainFrame = Create("Frame")({
        Name = "MainFrame",
        Size = UDim2.new(0, 750, 0, 500),
        Position = UDim2.new(0.5, -375, 0.5, -250),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = ScreenGui
    })
    AddCorner(MainFrame, 12)
    AddStroke(MainFrame, Theme.Border, 1)
    
    -- Make Draggable
    local dragging, dragStart, startPos
    MainFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
        end
    end)
    MainFrame.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            Tween(MainFrame, {Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)}, 0.05)
        end
    end)
    
    -- Sidebar
    local Sidebar = Create("Frame")({
        Name = "Sidebar",
        Size = UDim2.new(0, 200, 1, 0),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = Theme.Sidebar,
        BackgroundTransparency = Theme.SidebarTransparency,
        BorderSizePixel = 0,
        Parent = MainFrame
    })
    
    -- Window Buttons (Traffic Lights)
    local WindowButtons = Create("Frame")({
        Name = "WindowButtons",
        Size = UDim2.new(0, 60, 0, 20),
        Position = UDim2.new(0, 15, 0, 15),
        BackgroundTransparency = 1,
        Parent = Sidebar
    })
    
    local function CreateWindowButton(color, position)
        local btn = Create("Frame")({
            Size = UDim2.new(0, 12, 0, 12),
            Position = UDim2.new(0, position, 0, 0),
            BackgroundColor3 = color,
            Parent = WindowButtons
        })
        AddCorner(btn, 6)
        return btn
    end
    
    local CloseBtn = CreateWindowButton(Theme.WindowButtons.Close, 0)
    local MinBtn = CreateWindowButton(Theme.WindowButtons.Minimize, 20)
    local MaxBtn = CreateWindowButton(Theme.WindowButtons.Maximize, 40)
    
    CloseBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            ScreenGui:Destroy()
        end
    end)
    
    MinBtn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            MainFrame.Visible = false
            -- Could add minimize logic here
        end
    end)
    
    -- Tab Container in Sidebar
    local TabScroll = Create("ScrollingFrame")({
        Name = "TabScroll",
        Size = UDim2.new(1, -20, 1, -50),
        Position = UDim2.new(0, 10, 0, 45),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Theme.TextDimmed,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = Sidebar
    })
    
    local TabList = Create("UIListLayout")({
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 2),
        Parent = TabScroll
    })
    
    -- Content Area
    local ContentArea = Create("Frame")({
        Name = "ContentArea",
        Size = UDim2.new(1, -200, 1, 0),
        Position = UDim2.new(0, 200, 0, 0),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = MainFrame
    })
    
    -- Top Navigation Bar
    local TopBar = Create("Frame")({
        Name = "TopBar",
        Size = UDim2.new(1, 0, 0, 55),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        Parent = ContentArea
    })
    
    -- Left Navigation
    local NavLeft = Create("Frame")({
        Name = "NavLeft",
        Size = UDim2.new(0, 100, 0, 40),
        Position = UDim2.new(0, 15, 0, 8),
        BackgroundTransparency = 1,
        Parent = TopBar
    })
    
    -- Sidebar Toggle Button
    local SidebarToggle = Create("TextButton")({
        Name = "SidebarToggle",
        Size = UDim2.new(0, 30, 0, 30),
        Position = UDim2.new(0, 0, 0, 5),
        BackgroundColor3 = Theme.Card,
        BackgroundTransparency = 0,
        Text = "",
        Parent = NavLeft
    })
    AddCorner(SidebarToggle, 6)
    
    local SidebarToggleIcon = Create("ImageLabel")({
        Name = "Icon",
        Size = UDim2.new(0, 16, 0, 16),
        Position = UDim2.new(0.5, -8, 0.5, -8),
        BackgroundTransparency = 1,
        Image = Icons["menu"],
        ImageColor3 = Theme.Text,
        ScaleType = Enum.ScaleType.Fit,
        Parent = SidebarToggle
    })
    
    -- Navigation Arrows
    local BackBtn = Create("TextButton")({
        Name = "BackBtn",
        Size = UDim2.new(0, 28, 0, 28),
        Position = UDim2.new(0, 36, 0, 6),
        BackgroundTransparency = 1,
        Text = "",
        Parent = NavLeft
    })
    
    local BackBtnIcon = Create("ImageLabel")({
        Name = "Icon",
        Size = UDim2.new(0, 18, 0, 18),
        Position = UDim2.new(0.5, -9, 0.5, -9),
        BackgroundTransparency = 1,
        Image = Icons["chevron-left"],
        ImageColor3 = Theme.TextSecondary,
        ScaleType = Enum.ScaleType.Fit,
        Parent = BackBtn
    })
    
    local ForwardBtn = Create("TextButton")({
        Name = "ForwardBtn",
        Size = UDim2.new(0, 28, 0, 28),
        Position = UDim2.new(0, 64, 0, 6),
        BackgroundTransparency = 1,
        Text = "",
        Parent = NavLeft
    })
    
    local ForwardBtnIcon = Create("ImageLabel")({
        Name = "Icon",
        Size = UDim2.new(0, 18, 0, 18),
        Position = UDim2.new(0.5, -9, 0.5, -9),
        BackgroundTransparency = 1,
        Image = Icons["chevron-right"],
        ImageColor3 = Theme.TextSecondary,
        ScaleType = Enum.ScaleType.Fit,
        Parent = ForwardBtn
    })
    
    -- Title Area
    local TitleArea = Create("Frame")({
        Name = "TitleArea",
        Size = UDim2.new(0, 250, 0, 40),
        Position = UDim2.new(0.5, -125, 0, 8),
        BackgroundTransparency = 1,
        Parent = TopBar
    })
    
    local TitleLabel = Create("TextLabel")({
        Name = "Title",
        Size = UDim2.new(1, 0, 0, 20),
        Position = UDim2.new(0, 0, 0, 2),
        BackgroundTransparency = 1,
        Text = Title,
        TextColor3 = Theme.Text,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        Parent = TitleArea
    })
    
    local SubtitleLabel = Create("TextLabel")({
        Name = "Subtitle",
        Size = UDim2.new(1, 0, 0, 16),
        Position = UDim2.new(0, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = Subtitle,
        TextColor3 = Theme.TextSecondary,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        Parent = TitleArea
    })
    
    -- Search Bar
    local SearchBar = Create("Frame")({
        Name = "SearchBar",
        Size = UDim2.new(0, 120, 0, 30),
        Position = UDim2.new(1, -135, 0, 12),
        BackgroundColor3 = Theme.Input,
        Parent = TopBar
    })
    AddCorner(SearchBar, 8)
    
    local SearchIcon = Create("ImageLabel")({
        Name = "SearchIcon",
        Size = UDim2.new(0, 14, 0, 14),
        Position = UDim2.new(0, 8, 0.5, -7),
        BackgroundTransparency = 1,
        Image = Icons["search"],
        ImageColor3 = Theme.TextSecondary,
        ScaleType = Enum.ScaleType.Fit,
        Parent = SearchBar
    })
    
    local SearchInput = Create("TextBox")({
        Name = "SearchInput",
        Size = UDim2.new(1, -35, 1, 0),
        Position = UDim2.new(0, 30, 0, 0),
        BackgroundTransparency = 1,
        Text = "",
        PlaceholderText = "Search",
        PlaceholderColor3 = Theme.TextSecondary,
        TextColor3 = Theme.Text,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        Parent = SearchBar
    })
    
    -- Divider
    local TopDivider = Create("Frame")({
        Name = "TopDivider",
        Size = UDim2.new(1, -30, 0, 1),
        Position = UDim2.new(0, 15, 0, 54),
        BackgroundColor3 = Theme.Divider,
        BorderSizePixel = 0,
        Parent = TopBar
    })
    
    -- Content Scroll Area
    local ContentScroll = Create("ScrollingFrame")({
        Name = "ContentScroll",
        Size = UDim2.new(1, -30, 1, -70),
        Position = UDim2.new(0, 15, 0, 60),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.TextDimmed,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Parent = ContentArea
    })
    
    local ContentPadding = Create("UIPadding")({
        PaddingTop = UDim.new(0, 5),
        PaddingBottom = UDim.new(0, 15),
        Parent = ContentScroll
    })
    
    local ContentList = Create("UIListLayout")({
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 8),
        Parent = ContentScroll
    })
    
    -- Section Header Function
    local function CreateSectionHeader(text, order)
        local header = Create("TextLabel")({
            Name = "Section_" .. text,
            Size = UDim2.new(1, -21, 0, 20),
            BackgroundTransparency = 1,
            Text = text,
            TextColor3 = Theme.TextSecondary,
            TextSize = 11,
            Font = Enum.Font.GothamMedium,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTransparency = 0.3,
            LayoutOrder = order,
            Parent = TabScroll
        })
        
        local headerPadding = Create("UIPadding")({
            PaddingLeft = UDim.new(0, 5),
            PaddingTop = UDim.new(0, 8),
            Parent = header
        })
        return header
    end
    
    -- Tab Creation
    function Window:CreateTab(config)
        config = config or {}
        local TabName = config.Name or "Tab"
        local TabImage = config.Image  -- User passes full rbxassetid://
        local SectionName = config.Section or "Main"
        
        local Tab = {}
        Tab.Name = TabName
        Tab.Elements = {}
        Tab.Container = nil
        
        -- Check if section exists
        if not Window.Sections[SectionName] then
            Window.Sections[SectionName] = true
            CreateSectionHeader(SectionName, #Window.Tabs * 2)
        end
        
        -- Tab Button
        local TabButton = Create("TextButton")({
            Name = "Tab_" .. TabName,
            Size = UDim2.new(1, -10, 0, 36),
            BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = (#Window.Tabs * 2) + 1,
            Parent = TabScroll
        })
        AddCorner(TabButton, 8)
        
        -- Tab button layout
        local TabButtonLayout = Create("UIListLayout")({
            FillDirection = Enum.FillDirection.Horizontal,
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 9),
            Parent = TabButton
        })
        
        local TabButtonPadding = Create("UIPadding")({
            PaddingLeft = UDim.new(0, 12),
            PaddingRight = UDim.new(0, 12),
            Parent = TabButton
        })
        
        -- Use ImageLabel for icon (only if Image provided)
        local TabIcon_Image
        if TabImage then
            TabIcon_Image = Create("ImageLabel")({
                Name = "Icon",
                Size = UDim2.new(0, 18, 0, 18),
                BackgroundTransparency = 1,
                Image = TabImage,
                ImageColor3 = Theme.Text,
                ImageTransparency = 0.5,
                ScaleType = Enum.ScaleType.Fit,
                LayoutOrder = 0,
                Parent = TabButton
            })
        end
        
        local TabName_Label = Create("TextLabel")({
            Name = "Name",
            Size = UDim2.new(1, TabImage and -30 or 0, 1, 0),
            BackgroundTransparency = 1,
            Text = TabName,
            TextColor3 = Theme.Text,
            TextSize = 14,
            Font = Enum.Font.GothamMedium,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTransparency = 0.5,
            TextTruncate = Enum.TextTruncate.AtEnd,
            LayoutOrder = 1,
            Parent = TabButton
        })
        
        -- Tab Content Container
        local TabContainer = Create("Frame")({
            Name = "Container_" .. TabName,
            Size = UDim2.new(1, 0, 0, 0),
            BackgroundTransparency = 1,
            Visible = false,
            AutomaticSize = Enum.AutomaticSize.Y,
            Parent = ContentScroll
        })
        
        local ContainerList = Create("UIListLayout")({
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 8),
            Parent = TabContainer
        })
        
        Tab.Container = TabContainer
        Tab.Button = TabButton
        
        -- Tab Selection
        local function SelectTab()
            -- Deselect all tabs
            for _, t in pairs(Window.Tabs) do
                t.Button.BackgroundTransparency = 1
                t.Container.Visible = false
                -- Reset text and icon transparency
                local nameLabel = t.Button:FindFirstChild("Name")
                local iconLabel = t.Button:FindFirstChild("Icon")
                if nameLabel then nameLabel.TextTransparency = 0.5 end
                if iconLabel then iconLabel.ImageTransparency = 0.5 end
            end
            
            -- Select this tab
            TabButton.BackgroundTransparency = 0
            TabContainer.Visible = true
            Window.CurrentTab = Tab
            
            -- Update text and icon to be more visible
            TabName_Label.TextTransparency = 0.1
            if TabIcon_Image then TabIcon_Image.ImageTransparency = 0.1 end
            
            -- Update title
            TitleLabel.Text = Title .. " | " .. TabName
            
            -- Add to history
            table.insert(Window.History, Tab)
            Window.HistoryIndex = #Window.History
        end
        
        TabButton.MouseButton1Click:Connect(SelectTab)
        
        TabButton.MouseEnter:Connect(function()
            if Window.CurrentTab ~= Tab then
                Tween(TabButton, {BackgroundTransparency = 0.85}, 0.15)
                Tween(TabName_Label, {TextTransparency = 0.3}, 0.15)
                if TabIcon_Image then Tween(TabIcon_Image, {ImageTransparency = 0.3}, 0.15) end
            end
        end)
        
        TabButton.MouseLeave:Connect(function()
            if Window.CurrentTab ~= Tab then
                Tween(TabButton, {BackgroundTransparency = 1}, 0.15)
                Tween(TabName_Label, {TextTransparency = 0.5}, 0.15)
                if TabIcon_Image then Tween(TabIcon_Image, {ImageTransparency = 0.5}, 0.15) end
            end
        end)
        
        -- Select first tab
        if #Window.Tabs == 0 then
            task.defer(SelectTab)
        end
        
        table.insert(Window.Tabs, Tab)
        
        -- Create Section in Tab
        function Tab:CreateSection(name)
            local SectionFrame = Create("Frame")({
                Name = "Section_" .. name,
                Size = UDim2.new(1, 0, 0, 30),
                BackgroundTransparency = 1,
                LayoutOrder = #Tab.Elements,
                Parent = TabContainer
            })
            
            local SectionLabel = Create("TextLabel")({
                Name = "Label",
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                Text = name,
                TextColor3 = Theme.Text,
                TextSize = 15,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = SectionFrame
            })
            
            table.insert(Tab.Elements, SectionFrame)
            return SectionFrame
        end
        
        -- Create Label
        function Tab:CreateLabel(config)
            config = config or {}
            local Text = config.Text or "Label"
            local Description = config.Description or nil
            
            local LabelFrame = Create("Frame")({
                Name = "Label",
                Size = UDim2.new(1, 0, 0, Description and 50 or 35),
                BackgroundTransparency = 1,
                LayoutOrder = #Tab.Elements,
                Parent = TabContainer
            })
            
            local LabelText = Create("TextLabel")({
                Name = "Text",
                Size = UDim2.new(1, -100, 0, 20),
                Position = UDim2.new(0, 0, 0, 5),
                BackgroundTransparency = 1,
                Text = Text,
                TextColor3 = Theme.Text,
                TextSize = 14,
                Font = Enum.Font.GothamMedium,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = LabelFrame
            })
            
            if Description then
                local DescLabel = Create("TextLabel")({
                    Name = "Description",
                    Size = UDim2.new(1, -100, 0, 16),
                    Position = UDim2.new(0, 0, 0, 25),
                    BackgroundTransparency = 1,
                    Text = Description,
                    TextColor3 = Theme.TextSecondary,
                    TextSize = 11,
                    Font = Enum.Font.Gotham,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = LabelFrame
                })
            end
            
            -- Value Display
            local ValueLabel = Create("TextLabel")({
                Name = "Value",
                Size = UDim2.new(0, 80, 0, 20),
                Position = UDim2.new(1, -80, 0, Description and 15 or 7),
                BackgroundTransparency = 1,
                Text = config.Value or "",
                TextColor3 = Theme.TextSecondary,
                TextSize = 14,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = LabelFrame
            })
            
            table.insert(Tab.Elements, LabelFrame)
            
            local LabelObj = {}
            function LabelObj:SetValue(value)
                ValueLabel.Text = tostring(value)
            end
            function LabelObj:SetText(text)
                LabelText.Text = text
            end
            
            return LabelObj
        end
        
        -- Create Toggle
        function Tab:CreateToggle(config)
            config = config or {}
            local Name = config.Name or "Toggle"
            local Description = config.Description or nil
            local Default = config.Default or false
            local Callback = config.Callback or function() end
            local Flag = config.Flag or nil
            
            local Toggled = Default
            
            local ToggleFrame = Create("Frame")({
                Name = "Toggle_" .. Name,
                Size = UDim2.new(1, 0, 0, Description and 50 or 35),
                BackgroundTransparency = 1,
                LayoutOrder = #Tab.Elements,
                Parent = TabContainer
            })
            
            local ToggleLabel = Create("TextLabel")({
                Name = "Label",
                Size = UDim2.new(1, -70, 0, 20),
                Position = UDim2.new(0, 0, 0, 5),
                BackgroundTransparency = 1,
                Text = Name,
                TextColor3 = Theme.Text,
                TextSize = 14,
                Font = Enum.Font.GothamMedium,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = ToggleFrame
            })
            
            if Description then
                local DescLabel = Create("TextLabel")({
                    Name = "Description",
                    Size = UDim2.new(1, -70, 0, 16),
                    Position = UDim2.new(0, 0, 0, 25),
                    BackgroundTransparency = 1,
                    Text = Description,
                    TextColor3 = Theme.TextSecondary,
                    TextSize = 11,
                    Font = Enum.Font.Gotham,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = ToggleFrame
                })
            end
            
            local ToggleButton = Create("Frame")({
                Name = "ToggleButton",
                Size = UDim2.new(0, 50, 0, 28),
                Position = UDim2.new(1, -55, 0, Description and 11 or 3),
                BackgroundColor3 = Toggled and Theme.Toggle or Theme.ToggleOff,
                Parent = ToggleFrame
            })
            AddCorner(ToggleButton, 14)
            
            local ToggleCircle = Create("Frame")({
                Name = "Circle",
                Size = UDim2.new(0, 24, 0, 24),
                Position = Toggled and UDim2.new(1, -26, 0, 2) or UDim2.new(0, 2, 0, 2),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                Parent = ToggleButton
            })
            AddCorner(ToggleCircle, 12)
            
            local function SetToggle(value, skipCallback)
                Toggled = value
                Tween(ToggleButton, {BackgroundColor3 = Toggled and Theme.Toggle or Theme.ToggleOff}, 0.2)
                Tween(ToggleCircle, {Position = Toggled and UDim2.new(1, -26, 0, 2) or UDim2.new(0, 2, 0, 2)}, 0.2)
                if not skipCallback then
                    Callback(Toggled)
                end
            end
            
            ToggleButton.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    SetToggle(not Toggled)
                end
            end)
            
            table.insert(Tab.Elements, ToggleFrame)
            
            local ToggleObj = {}
            ToggleObj.Value = Toggled
            function ToggleObj:Set(value)
                SetToggle(value)
                ToggleObj.Value = value
            end
            function ToggleObj:Get()
                return Toggled
            end
            
            if Flag then
                iOSLib.Flags = iOSLib.Flags or {}
                iOSLib.Flags[Flag] = ToggleObj
            end
            
            -- Set default
            if Default then
                SetToggle(true, true)
            end
            
            return ToggleObj
        end
        
        -- Create Slider
        function Tab:CreateSlider(config)
            config = config or {}
            local Name = config.Name or "Slider"
            local Description = config.Description or nil
            local Min = config.Min or 0
            local Max = config.Max or 100
            local Default = config.Default or Min
            local Increment = config.Increment or 1
            local Callback = config.Callback or function() end
            local Flag = config.Flag or nil
            local Suffix = config.Suffix or ""
            
            local Value = Default
            
            local SliderFrame = Create("Frame")({
                Name = "Slider_" .. Name,
                Size = UDim2.new(1, 0, 0, Description and 60 or 45),
                BackgroundTransparency = 1,
                LayoutOrder = #Tab.Elements,
                Parent = TabContainer
            })
            
            local SliderLabel = Create("TextLabel")({
                Name = "Label",
                Size = UDim2.new(1, -80, 0, 20),
                Position = UDim2.new(0, 0, 0, 0),
                BackgroundTransparency = 1,
                Text = Name,
                TextColor3 = Theme.Text,
                TextSize = 14,
                Font = Enum.Font.GothamMedium,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = SliderFrame
            })
            
            local ValueLabel = Create("TextLabel")({
                Name = "Value",
                Size = UDim2.new(0, 70, 0, 20),
                Position = UDim2.new(1, -70, 0, 0),
                BackgroundTransparency = 1,
                Text = tostring(Value) .. Suffix,
                TextColor3 = Theme.TextSecondary,
                TextSize = 14,
                Font = Enum.Font.Gotham,
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = SliderFrame
            })
            
            if Description then
                local DescLabel = Create("TextLabel")({
                    Name = "Description",
                    Size = UDim2.new(1, 0, 0, 14),
                    Position = UDim2.new(0, 0, 0, 18),
                    BackgroundTransparency = 1,
                    Text = Description,
                    TextColor3 = Theme.TextSecondary,
                    TextSize = 11,
                    Font = Enum.Font.Gotham,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = SliderFrame
                })
            end
            
            local SliderBG = Create("Frame")({
                Name = "SliderBG",
                Size = UDim2.new(1, 0, 0, 6),
                Position = UDim2.new(0, 0, 1, -12),
                BackgroundColor3 = Theme.Input,
                Parent = SliderFrame
            })
            AddCorner(SliderBG, 3)
            
            local SliderFill = Create("Frame")({
                Name = "Fill",
                Size = UDim2.new((Default - Min) / (Max - Min), 0, 1, 0),
                BackgroundColor3 = Theme.Accent,
                Parent = SliderBG
            })
            AddCorner(SliderFill, 3)
            
            local SliderDot = Create("Frame")({
                Name = "Dot",
                Size = UDim2.new(0, 16, 0, 16),
                Position = UDim2.new((Default - Min) / (Max - Min), -8, 0.5, -8),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                Parent = SliderBG
            })
            AddCorner(SliderDot, 8)
            
            local sliding = false
            
            local function UpdateSlider(input)
                local pos = math.clamp((input.Position.X - SliderBG.AbsolutePosition.X) / SliderBG.AbsoluteSize.X, 0, 1)
                local raw = Min + (Max - Min) * pos
                Value = math.floor(raw / Increment + 0.5) * Increment
                Value = math.clamp(Value, Min, Max)
                
                local displayPos = (Value - Min) / (Max - Min)
                Tween(SliderFill, {Size = UDim2.new(displayPos, 0, 1, 0)}, 0.05)
                Tween(SliderDot, {Position = UDim2.new(displayPos, -8, 0.5, -8)}, 0.05)
                ValueLabel.Text = tostring(Value) .. Suffix
                Callback(Value)
            end
            
            SliderBG.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    sliding = true
                    UpdateSlider(input)
                end
            end)
            
            SliderBG.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    sliding = false
                end
            end)
            
            UserInputService.InputChanged:Connect(function(input)
                if sliding and input.UserInputType == Enum.UserInputType.MouseMovement then
                    UpdateSlider(input)
                end
            end)
            
            UserInputService.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    sliding = false
                end
            end)
            
            table.insert(Tab.Elements, SliderFrame)
            
            local SliderObj = {}
            SliderObj.Value = Value
            function SliderObj:Set(val)
                Value = math.clamp(val, Min, Max)
                local displayPos = (Value - Min) / (Max - Min)
                SliderFill.Size = UDim2.new(displayPos, 0, 1, 0)
                SliderDot.Position = UDim2.new(displayPos, -8, 0.5, -8)
                ValueLabel.Text = tostring(Value) .. Suffix
                SliderObj.Value = Value
                Callback(Value)
            end
            function SliderObj:Get()
                return Value
            end
            
            if Flag then
                iOSLib.Flags = iOSLib.Flags or {}
                iOSLib.Flags[Flag] = SliderObj
            end
            
            return SliderObj
        end
        
        -- Create Input
        function Tab:CreateInput(config)
            config = config or {}
            local Name = config.Name or "Input"
            local Description = config.Description or nil
            local Default = config.Default or ""
            local Placeholder = config.Placeholder or "Enter text..."
            local Callback = config.Callback or function() end
            local Flag = config.Flag or nil
            
            local InputFrame = Create("Frame")({
                Name = "Input_" .. Name,
                Size = UDim2.new(1, 0, 0, Description and 55 or 40),
                BackgroundTransparency = 1,
                LayoutOrder = #Tab.Elements,
                Parent = TabContainer
            })
            
            local InputLabel = Create("TextLabel")({
                Name = "Label",
                Size = UDim2.new(0.5, 0, 0, 20),
                Position = UDim2.new(0, 0, 0, 5),
                BackgroundTransparency = 1,
                Text = Name,
                TextColor3 = Theme.Text,
                TextSize = 14,
                Font = Enum.Font.GothamMedium,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = InputFrame
            })
            
            if Description then
                local DescLabel = Create("TextLabel")({
                    Name = "Description",
                    Size = UDim2.new(0.5, 0, 0, 14),
                    Position = UDim2.new(0, 0, 0, 25),
                    BackgroundTransparency = 1,
                    Text = Description,
                    TextColor3 = Theme.TextSecondary,
                    TextSize = 11,
                    Font = Enum.Font.Gotham,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = InputFrame
                })
            end
            
            local InputBox = Create("TextBox")({
                Name = "Box",
                Size = UDim2.new(0.4, 0, 0, 30),
                Position = UDim2.new(0.6, -5, 0, Description and 12 or 5),
                BackgroundColor3 = Theme.Input,
                Text = Default,
                PlaceholderText = Placeholder,
                PlaceholderColor3 = Theme.TextDimmed,
                TextColor3 = Theme.Text,
                TextSize = 13,
                Font = Enum.Font.Gotham,
                ClearTextOnFocus = false,
                Parent = InputFrame
            })
            AddCorner(InputBox, 6)
            AddPadding(InputBox, 8)
            
            InputBox.FocusLost:Connect(function(enterPressed)
                Callback(InputBox.Text, enterPressed)
            end)
            
            table.insert(Tab.Elements, InputFrame)
            
            local InputObj = {}
            function InputObj:Set(text)
                InputBox.Text = text
            end
            function InputObj:Get()
                return InputBox.Text
            end
            
            if Flag then
                iOSLib.Flags = iOSLib.Flags or {}
                iOSLib.Flags[Flag] = InputObj
            end
            
            return InputObj
        end
        
        -- Create Button
        function Tab:CreateButton(config)
            config = config or {}
            local Name = config.Name or "Button"
            local Description = config.Description or nil
            local Callback = config.Callback or function() end
            
            local ButtonFrame = Create("Frame")({
                Name = "Button_" .. Name,
                Size = UDim2.new(1, 0, 0, Description and 50 or 40),
                BackgroundTransparency = 1,
                LayoutOrder = #Tab.Elements,
                Parent = TabContainer
            })
            
            local ButtonElement = Create("TextButton")({
                Name = "Button",
                Size = UDim2.new(1, 0, 0, 36),
                Position = UDim2.new(0, 0, 0, Description and 7 or 2),
                BackgroundColor3 = Theme.Accent,
                Text = Name,
                TextColor3 = Theme.Text,
                TextSize = 14,
                Font = Enum.Font.GothamMedium,
                Parent = ButtonFrame
            })
            AddCorner(ButtonElement, 8)
            
            if Description then
                local DescLabel = Create("TextLabel")({
                    Name = "Description",
                    Size = UDim2.new(1, 0, 0, 14),
                    Position = UDim2.new(0, 0, 1, -16),
                    BackgroundTransparency = 1,
                    Text = Description,
                    TextColor3 = Theme.TextSecondary,
                    TextSize = 11,
                    Font = Enum.Font.Gotham,
                    Parent = ButtonFrame
                })
            end
            
            ButtonElement.MouseEnter:Connect(function()
                Tween(ButtonElement, {BackgroundColor3 = Theme.AccentHover}, 0.15)
            end)
            
            ButtonElement.MouseLeave:Connect(function()
                Tween(ButtonElement, {BackgroundColor3 = Theme.Accent}, 0.15)
            end)
            
            ButtonElement.MouseButton1Click:Connect(function()
                Callback()
            end)
            
            table.insert(Tab.Elements, ButtonFrame)
            
            return ButtonElement
        end
        
        -- Create Dropdown
        function Tab:CreateDropdown(config)
            config = config or {}
            local Name = config.Name or "Dropdown"
            local Description = config.Description or nil
            local Options = config.Options or {}
            local Default = config.Default or Options[1] or ""
            local Callback = config.Callback or function() end
            local Flag = config.Flag or nil
            
            local Selected = Default
            local Open = false
            
            local DropdownFrame = Create("Frame")({
                Name = "Dropdown_" .. Name,
                Size = UDim2.new(1, 0, 0, Description and 55 or 40),
                BackgroundTransparency = 1,
                ClipsDescendants = false,
                LayoutOrder = #Tab.Elements,
                Parent = TabContainer
            })
            
            local DropdownLabel = Create("TextLabel")({
                Name = "Label",
                Size = UDim2.new(0.5, 0, 0, 20),
                Position = UDim2.new(0, 0, 0, 5),
                BackgroundTransparency = 1,
                Text = Name,
                TextColor3 = Theme.Text,
                TextSize = 14,
                Font = Enum.Font.GothamMedium,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = DropdownFrame
            })
            
            if Description then
                local DescLabel = Create("TextLabel")({
                    Name = "Description",
                    Size = UDim2.new(0.5, 0, 0, 14),
                    Position = UDim2.new(0, 0, 0, 25),
                    BackgroundTransparency = 1,
                    Text = Description,
                    TextColor3 = Theme.TextSecondary,
                    TextSize = 11,
                    Font = Enum.Font.Gotham,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = DropdownFrame
                })
            end
            
            local DropdownButton = Create("TextButton")({
                Name = "Button",
                Size = UDim2.new(0.4, 0, 0, 30),
                Position = UDim2.new(0.6, -5, 0, Description and 12 or 5),
                BackgroundColor3 = Theme.Input,
                Text = Selected .. " ▼",
                TextColor3 = Theme.Text,
                TextSize = 12,
                Font = Enum.Font.Gotham,
                Parent = DropdownFrame
            })
            AddCorner(DropdownButton, 6)
            
            local DropdownList = Create("Frame")({
                Name = "List",
                Size = UDim2.new(0.4, 0, 0, 0),
                Position = UDim2.new(0.6, -5, 0, Description and 45 or 38),
                BackgroundColor3 = Theme.Card,
                Visible = false,
                ClipsDescendants = true,
                ZIndex = 10,
                Parent = DropdownFrame
            })
            AddCorner(DropdownList, 6)
            AddStroke(DropdownList, Theme.Border, 1)
            
            local ListLayout = Create("UIListLayout")({
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = DropdownList
            })
            
            local function UpdateOptions()
                for _, child in pairs(DropdownList:GetChildren()) do
                    if child:IsA("TextButton") then
                        child:Destroy()
                    end
                end
                
                for i, option in ipairs(Options) do
                    local OptionBtn = Create("TextButton")({
                        Name = "Option_" .. option,
                        Size = UDim2.new(1, 0, 0, 28),
                        BackgroundColor3 = Theme.Card,
                        BackgroundTransparency = 0,
                        Text = option,
                        TextColor3 = Theme.Text,
                        TextSize = 12,
                        Font = Enum.Font.Gotham,
                        LayoutOrder = i,
                        ZIndex = 11,
                        Parent = DropdownList
                    })
                    
                    OptionBtn.MouseEnter:Connect(function()
                        Tween(OptionBtn, {BackgroundColor3 = Theme.CardHover}, 0.1)
                    end)
                    
                    OptionBtn.MouseLeave:Connect(function()
                        Tween(OptionBtn, {BackgroundColor3 = Theme.Card}, 0.1)
                    end)
                    
                    OptionBtn.MouseButton1Click:Connect(function()
                        Selected = option
                        DropdownButton.Text = Selected .. " ▼"
                        Open = false
                        Tween(DropdownList, {Size = UDim2.new(0.4, 0, 0, 0)}, 0.2)
                        task.wait(0.2)
                        DropdownList.Visible = false
                        Callback(Selected)
                    end)
                end
            end
            
            UpdateOptions()
            
            DropdownButton.MouseButton1Click:Connect(function()
                Open = not Open
                if Open then
                    DropdownList.Visible = true
                    local height = math.min(#Options * 28, 140)
                    Tween(DropdownList, {Size = UDim2.new(0.4, 0, 0, height)}, 0.2)
                else
                    Tween(DropdownList, {Size = UDim2.new(0.4, 0, 0, 0)}, 0.2)
                    task.wait(0.2)
                    DropdownList.Visible = false
                end
            end)
            
            table.insert(Tab.Elements, DropdownFrame)
            
            local DropdownObj = {}
            DropdownObj.Value = Selected
            function DropdownObj:Set(value)
                Selected = value
                DropdownButton.Text = Selected .. " ▼"
                DropdownObj.Value = value
                Callback(value)
            end
            function DropdownObj:Get()
                return Selected
            end
            function DropdownObj:UpdateOptions(newOptions)
                Options = newOptions
                UpdateOptions()
            end
            
            if Flag then
                iOSLib.Flags = iOSLib.Flags or {}
                iOSLib.Flags[Flag] = DropdownObj
            end
            
            return DropdownObj
        end
        
        -- Create Divider
        function Tab:CreateDivider()
            local Divider = Create("Frame")({
                Name = "Divider",
                Size = UDim2.new(1, 0, 0, 1),
                BackgroundColor3 = Theme.Divider,
                BorderSizePixel = 0,
                LayoutOrder = #Tab.Elements,
                Parent = TabContainer
            })
            
            table.insert(Tab.Elements, Divider)
            return Divider
        end
        
        return Tab
    end
    
    -- Navigation
    BackBtn.MouseButton1Click:Connect(function()
        if Window.HistoryIndex > 1 then
            Window.HistoryIndex = Window.HistoryIndex - 1
            local tab = Window.History[Window.HistoryIndex]
            if tab then
                for _, t in pairs(Window.Tabs) do
                    t.Button.BackgroundTransparency = 1
                    t.Container.Visible = false
                end
                tab.Button.BackgroundTransparency = 0
                tab.Container.Visible = true
                Window.CurrentTab = tab
                TitleLabel.Text = Title .. " | " .. tab.Name
            end
        end
    end)
    
    ForwardBtn.MouseButton1Click:Connect(function()
        if Window.HistoryIndex < #Window.History then
            Window.HistoryIndex = Window.HistoryIndex + 1
            local tab = Window.History[Window.HistoryIndex]
            if tab then
                for _, t in pairs(Window.Tabs) do
                    t.Button.BackgroundTransparency = 1
                    t.Container.Visible = false
                end
                tab.Button.BackgroundTransparency = 0
                tab.Container.Visible = true
                Window.CurrentTab = tab
                TitleLabel.Text = Title .. " | " .. tab.Name
            end
        end
    end)
    
    -- Search Functionality
    SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
        local query = SearchInput.Text:lower()
        
        if query == "" then
            -- Show current tab only
            for _, tab in pairs(Window.Tabs) do
                tab.Container.Visible = (tab == Window.CurrentTab)
                for _, element in pairs(tab.Elements) do
                    element.Visible = true
                end
            end
        else
            -- Search all tabs
            for _, tab in pairs(Window.Tabs) do
                local hasMatch = false
                for _, element in pairs(tab.Elements) do
                    local nameLabel = element:FindFirstChild("Label") or element:FindFirstChild("Text")
                    if nameLabel then
                        local name = nameLabel.Text:lower()
                        if name:find(query) then
                            element.Visible = true
                            hasMatch = true
                        else
                            element.Visible = false
                        end
                    end
                end
                tab.Container.Visible = hasMatch
            end
        end
    end)
    
    -- Toggle Sidebar
    local sidebarVisible = true
    SidebarToggle.MouseButton1Click:Connect(function()
        sidebarVisible = not sidebarVisible
        if sidebarVisible then
            Tween(Sidebar, {Position = UDim2.new(0, 0, 0, 0)}, 0.3)
            Tween(ContentArea, {Size = UDim2.new(1, -200, 1, 0), Position = UDim2.new(0, 200, 0, 0)}, 0.3)
        else
            Tween(Sidebar, {Position = UDim2.new(0, -200, 0, 0)}, 0.3)
            Tween(ContentArea, {Size = UDim2.new(1, 0, 1, 0), Position = UDim2.new(0, 0, 0, 0)}, 0.3)
        end
    end)
    
    -- Keybind to toggle UI
    local uiVisible = true
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if not gameProcessed and input.KeyCode == Enum.KeyCode.RightControl then
            uiVisible = not uiVisible
            ScreenGui.Enabled = uiVisible
        end
    end)
    
    Window.ScreenGui = ScreenGui
    Window.MainFrame = MainFrame
    
    function Window:Destroy()
        ScreenGui:Destroy()
    end
    
    function Window:SetVisible(visible)
        ScreenGui.Enabled = visible
    end
    
    return Window
end

-- Config System
iOSLib.Flags = {}

function iOSLib:SaveConfig(name)
    local config = {}
    for flag, obj in pairs(self.Flags) do
        if obj.Value ~= nil then
            config[flag] = obj.Value
        elseif obj.Get then
            config[flag] = obj:Get()
        end
    end
    
    if writefile then
        writefile(name .. ".json", HttpService:JSONEncode(config))
    end
    return config
end

function iOSLib:LoadConfig(name)
    if readfile and isfile and isfile(name .. ".json") then
        local success, config = pcall(function()
            return HttpService:JSONDecode(readfile(name .. ".json"))
        end)
        
        if success then
            for flag, value in pairs(config) do
                if self.Flags[flag] then
                    if self.Flags[flag].Set then
                        self.Flags[flag]:Set(value)
                    end
                end
            end
        end
        return config
    end
    return nil
end

return iOSLib
