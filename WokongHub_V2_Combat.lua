--// WOKONG HUB V2 - Blox Fruits | SINGLE FILE
--// Giao dien 2 cot phong cach Banana Cat Hub, logo Wukong nho (khong dung Image ID).
--// Toggle ghi vao getgenv().Config; dropdown ghi lua chon vao Config.
--// Cac nut chuc nang goi callback da dang ky trong getgenv().WK_Buttons.
--// Cac callback game chua co trong file nguon se hien canh bao, khong gia vo da chay.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer

local Config = getgenv().Config or {}
getgenv().Config = Config

-- Callback framework: callbacks can be registered in this script or externally.
-- Missing game-action callbacks are reported clearly rather than silently pretending to run.
local Events = getgenv().WK_Events or {}
getgenv().WK_Events = Events
local function fireEvent(eventName, ...)
    local fn = Events[eventName]
    if type(fn) ~= "function" then return false end
    local ok, err = pcall(fn, ...)
    if not ok then warn("[Wokong Hub callback] " .. eventName .. ": " .. tostring(err)) end
    return ok
end
local Status = getgenv().WK_Status or {}
local Lists = getgenv().WK_Lists or {}
local Buttons = getgenv().WK_Buttons or {}
getgenv().WK_Status, getgenv().WK_Lists, getgenv().WK_Buttons = Status, Lists, Buttons

-- Combat: activate the currently equipped Tool through Roblox's normal Tool API.
local autoAttackRunning = false
local function activateEquippedTool()
    local character = LocalPlayer.Character
    if not character then return false end
    for _, item in ipairs(character:GetChildren()) do
        if item:IsA("Tool") then
            local ok = pcall(function() item:Activate() end)
            return ok
        end
    end
    return false
end

Buttons["Attack Once"] = function()
    if not activateEquippedTool() then
        warn("[Wokong Hub] Hay trang bi vu khi truoc khi tan cong.")
    end
end

Buttons["Auto Attack"] = function(enabled)
    autoAttackRunning = enabled == true
    if autoAttackRunning then
        task.spawn(function()
            while autoAttackRunning do
                activateEquippedTool()
                task.wait(0.35)
            end
        end)
    end
end

-- Tinh nang co san trong file: giam hieu ung do hoa de tang FPS.
local function applyFpsBoost(enabled)
    local lighting = game:GetService("Lighting")
    if enabled then
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
        lighting.GlobalShadows = false
        lighting.FogEnd = 1000000
        for _, effect in ipairs(lighting:GetChildren()) do
            if effect:IsA("BlurEffect") or effect:IsA("SunRaysEffect")
                or effect:IsA("BloomEffect") or effect:IsA("DepthOfFieldEffect") then
                effect.Enabled = false
            end
        end
    end
end
Buttons["Boost Fps"] = function(enabled)
    applyFpsBoost(enabled == true)
end


local oldParent = (gethui and gethui()) or game:GetService("CoreGui")
pcall(function()
    local old = oldParent:FindFirstChild("WokongHub")
    if old then old:Destroy() end
end)

local COLORS = {
    background = Color3.fromRGB(12, 12, 15),
    sidebar = Color3.fromRGB(18, 18, 22),
    panel = Color3.fromRGB(20, 20, 25),
    row = Color3.fromRGB(34, 34, 42),
    rowHover = Color3.fromRGB(48, 45, 52),
    text = Color3.fromRGB(242, 242, 245),
    muted = Color3.fromRGB(155, 155, 165),
    gold = Color3.fromRGB(255, 211, 91),
    goldDark = Color3.fromRGB(125, 91, 28),
    green = Color3.fromRGB(80, 210, 115),
}

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = obj
end

local function stroke(obj, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or COLORS.goldDark
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0.25
    s.Parent = obj
    return s
end

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local Screen = make("ScreenGui", {
    Name = "WokongHub", IgnoreGuiInset = true, ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 1000
}, oldParent)

local Main = make("Frame", {
    Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(0.88, 0, 0.86, 0),
    BackgroundColor3 = COLORS.background, BorderSizePixel = 0, ClipsDescendants = true
}, Screen)
corner(Main, 12)
stroke(Main, COLORS.gold, 1.5, 0.18)

local sizeConstraint = make("UISizeConstraint", {
    MinSize = Vector2.new(310, 300), MaxSize = Vector2.new(1100, 760)
}, Main)

local Header = make("Frame", {
    Name = "Header", Size = UDim2.new(1, 0, 0, 48),
    BackgroundColor3 = Color3.fromRGB(38, 25, 23), BorderSizePixel = 0
}, Main)
local headerLine = make("Frame", {
    Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = COLORS.gold, BorderSizePixel = 0
}, Header)
local Logo = make("TextLabel", {
    Name = "WukongLogo", BackgroundTransparency = 1,
    Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(0, 30, 1, 0),
    Font = Enum.Font.GothamBlack, Text = "悟", TextColor3 = COLORS.gold,
    TextSize = 22, TextXAlignment = Enum.TextXAlignment.Center
}, Header)
local Title = make("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.new(0, 42, 0, 0),
    Size = UDim2.new(1, -132, 1, 0), Font = Enum.Font.GothamBold,
    Text = "Wokong Hub V2 - Blox Fruit", TextColor3 = COLORS.text,
    TextSize = 19, TextXAlignment = Enum.TextXAlignment.Center
}, Header)
local Minimize = make("TextButton", {
    Size = UDim2.new(0, 38, 0, 32), Position = UDim2.new(1, -82, 0, 8),
    BackgroundColor3 = COLORS.row, Text = "—", TextColor3 = COLORS.gold,
    Font = Enum.Font.GothamBold, TextSize = 20, AutoButtonColor = false
}, Header)
corner(Minimize, 7)
local Close = make("TextButton", {
    Size = UDim2.new(0, 32, 0, 32), Position = UDim2.new(1, -40, 0, 8),
    BackgroundColor3 = COLORS.row, Text = "×", TextColor3 = COLORS.text,
    Font = Enum.Font.GothamBold, TextSize = 21, AutoButtonColor = false
}, Header)
corner(Close, 7)

local Body = make("Frame", {
    Name = "Body", Position = UDim2.new(0, 8, 0, 56),
    Size = UDim2.new(1, -16, 1, -64), BackgroundTransparency = 1
}, Main)

local Sidebar = make("Frame", {
    Name = "Sidebar", Size = UDim2.new(0, 205, 1, 0),
    BackgroundColor3 = COLORS.sidebar, BorderSizePixel = 0
}, Body)
corner(Sidebar, 8)
local Search = make("TextBox", {
    Name = "Search", Position = UDim2.new(0, 9, 0, 10),
    Size = UDim2.new(1, -18, 0, 36), BackgroundColor3 = COLORS.row,
    PlaceholderText = "⌕  Search section or Function...",
    PlaceholderColor3 = COLORS.muted, Text = "", TextColor3 = COLORS.text,
    Font = Enum.Font.Gotham, TextSize = 13, ClearTextOnFocus = false
}, Sidebar)
corner(Search, 7)

local TabScroll = make("ScrollingFrame", {
    Name = "TabScroll", Position = UDim2.new(0, 7, 0, 55),
    Size = UDim2.new(1, -14, 1, -62), BackgroundTransparency = 1,
    BorderSizePixel = 0, ScrollBarThickness = 3,
    ScrollBarImageColor3 = COLORS.gold, CanvasSize = UDim2.new()
}, Sidebar)
local TabLayout = make("UIListLayout", {
    Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder
}, TabScroll)
TabLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    TabScroll.CanvasSize = UDim2.new(0, 0, 0, TabLayout.AbsoluteContentSize.Y + 8)
end)

local Content = make("Frame", {
    Name = "Content", Position = UDim2.new(0, 215, 0, 0),
    Size = UDim2.new(1, -215, 1, 0), BackgroundColor3 = COLORS.panel,
    BorderSizePixel = 0
}, Body)
corner(Content, 8)

local ContentTitle = make("TextLabel", {
    Name = "ContentTitle", Position = UDim2.new(0, 16, 0, 7),
    Size = UDim2.new(1, -32, 0, 32), BackgroundTransparency = 1,
    Text = "Farming", TextColor3 = COLORS.text, Font = Enum.Font.GothamBold,
    TextSize = 19, TextXAlignment = Enum.TextXAlignment.Left
}, Content)
local ContentSearch = make("TextButton", {
    Position = UDim2.new(1, -43, 0, 7), Size = UDim2.new(0, 34, 0, 30),
    BackgroundColor3 = COLORS.row, Text = "⌕", TextColor3 = COLORS.text,
    Font = Enum.Font.GothamBold, TextSize = 22, AutoButtonColor = false
}, Content)
corner(ContentSearch, 7)

local PageScroll = make("ScrollingFrame", {
    Name = "PageScroll", Position = UDim2.new(0, 10, 0, 45),
    Size = UDim2.new(1, -20, 1, -55), BackgroundTransparency = 1,
    BorderSizePixel = 0, ScrollBarThickness = 4,
    ScrollBarImageColor3 = COLORS.gold, CanvasSize = UDim2.new()
}, Content)
local PageLayout = make("UIListLayout", {
    Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder
}, PageScroll)
PageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    PageScroll.CanvasSize = UDim2.new(0, 0, 0, PageLayout.AbsoluteContentSize.Y + 12)
end)

local function addSection(text)
    return make("TextLabel", {
        Size = UDim2.new(1, -4, 0, 25), BackgroundTransparency = 1,
        Text = "  " .. text, TextColor3 = COLORS.gold,
        Font = Enum.Font.GothamBold, TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left
    }, PageScroll)
end

local function addRow(name, callback)
    local row = make("TextButton", {
        Name = name, Size = UDim2.new(1, -4, 0, 42),
        BackgroundColor3 = COLORS.row, Text = "",
        AutoButtonColor = false
    }, PageScroll)
    corner(row, 7)
    local label = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.new(0, 13, 0, 0),
        Size = UDim2.new(1, -52, 1, 0), Text = name,
        TextColor3 = COLORS.text, Font = Enum.Font.GothamMedium,
        TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, row)
    local arrow = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.new(1, -34, 0, 0),
        Size = UDim2.new(0, 25, 1, 0), Text = "›",
        TextColor3 = COLORS.gold, Font = Enum.Font.GothamBold, TextSize = 25
    }, row)
    row.MouseEnter:Connect(function() row.BackgroundColor3 = COLORS.rowHover end)
    row.MouseLeave:Connect(function() row.BackgroundColor3 = COLORS.row end)
    row.MouseButton1Click:Connect(function()
        if callback then
            local ok, err = pcall(callback)
            if not ok then warn("[Wokong Hub] " .. tostring(err)) end
        end
    end)
    return row
end

local function addToggle(name, key)
    key = key or name
    if Config[key] == nil then Config[key] = false end
    local row = make("TextButton", {
        Name = name, Size = UDim2.new(1, -4, 0, 42),
        BackgroundColor3 = COLORS.row, Text = "", AutoButtonColor = false
    }, PageScroll)
    corner(row, 7)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.new(0, 13, 0, 0),
        Size = UDim2.new(1, -70, 1, 0), Text = name,
        TextColor3 = COLORS.text, Font = Enum.Font.GothamMedium,
        TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, row)
    local box = make("Frame", {
        AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
        Size = UDim2.new(0, 25, 0, 25), BackgroundColor3 = COLORS.panel,
        BorderSizePixel = 2
    }, row)
    corner(box, 5)
    local boxStroke = stroke(box, COLORS.gold, 2, 0)
    local mark = make("TextLabel", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        Text = "✓", TextColor3 = COLORS.gold, Font = Enum.Font.GothamBold,
        TextSize = 18, Visible = Config[key] == true
    }, box)
    local function refresh()
        mark.Visible = Config[key] == true
        row.BackgroundColor3 = Config[key] and Color3.fromRGB(47, 42, 30) or COLORS.row
    end
    row.MouseButton1Click:Connect(function()
        Config[key] = not Config[key]
        refresh()
        local fn = Buttons[name]
        if type(fn) == "function" then
            local ok, err = pcall(fn, Config[key])
            if not ok then warn("[Wokong Hub] " .. tostring(err)) end
        else
            fireEvent("ToggleChanged", name, Config[key])
            fireEvent("ToggleChanged:" .. tostring(name), Config[key])
        end
    end)
    refresh()
    return row
end

local function addInput(name, key, defaultValue)
    key = key or name
    if Config[key] == nil then Config[key] = defaultValue or 0 end
    local row = make("Frame", {
        Size = UDim2.new(1, -4, 0, 48), BackgroundColor3 = COLORS.row,
        BorderSizePixel = 0
    }, PageScroll)
    corner(row, 7)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.new(0, 13, 0, 0),
        Size = UDim2.new(0.58, -8, 1, 0), Text = name,
        TextColor3 = COLORS.text, Font = Enum.Font.GothamMedium,
        TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left
    }, row)
    local input = make("TextBox", {
        Position = UDim2.new(0.62, 0, 0.17, 0), Size = UDim2.new(0.34, -7, 0.66, 0),
        BackgroundColor3 = COLORS.panel, Text = tostring(Config[key]),
        TextColor3 = COLORS.text, PlaceholderText = "Value",
        Font = Enum.Font.GothamBold, TextSize = 14, ClearTextOnFocus = false
    }, row)
    corner(input, 6)
    input.FocusLost:Connect(function()
        local value = tonumber(input.Text)
        if value then Config[key] = value else input.Text = tostring(Config[key]) end
    end)
    return row
end

local function addDropdown(name, listKey, configKey)
    configKey = configKey or name
    local values = Lists[listKey or name] or {}
    local current = Config[configKey] or (values[1] and tostring(values[1])) or "Select..."
    local expanded = false
    local wrap = make("Frame", {
        Size = UDim2.new(1, -4, 0, 44), BackgroundTransparency = 1,
        ClipsDescendants = false
    }, PageScroll)
    local button = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 44), BackgroundColor3 = COLORS.row,
        Text = "", AutoButtonColor = false
    }, wrap)
    corner(button, 7)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.new(0, 13, 0, 0),
        Size = UDim2.new(0.55, 0, 1, 0), Text = name,
        TextColor3 = COLORS.text, Font = Enum.Font.GothamMedium,
        TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left
    }, button)
    local chosen = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.new(0.53, 0, 0, 0),
        Size = UDim2.new(0.42, -28, 1, 0), Text = tostring(current),
        TextColor3 = COLORS.gold, Font = Enum.Font.Gotham,
        TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right,
        TextTruncate = Enum.TextTruncate.AtEnd
    }, button)
    make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.new(1, -27, 0, 0),
        Size = UDim2.new(0, 20, 1, 0), Text = "⌄",
        TextColor3 = COLORS.gold, Font = Enum.Font.GothamBold, TextSize = 18
    }, button)
    local menu = make("Frame", {
        Position = UDim2.new(0, 0, 0, 47), Size = UDim2.new(1, 0, 0, 0),
        BackgroundColor3 = COLORS.panel, BorderSizePixel = 0,
        Visible = false, ZIndex = 20, ClipsDescendants = true
    }, wrap)
    corner(menu, 7)
    stroke(menu, COLORS.goldDark, 1, 0.15)
    local scroll = make("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1,
        BorderSizePixel = 0, ScrollBarThickness = 3,
        CanvasSize = UDim2.new()
    }, menu)
    local layout = make("UIListLayout", {Padding = UDim.new(0, 2)}, scroll)
    local function rebuild()
        for _, child in ipairs(scroll:GetChildren()) do
            if child:IsA("TextButton") then child:Destroy() end
        end
        values = Lists[listKey or name] or values
        for _, value in ipairs(values) do
            local option = make("TextButton", {
                Size = UDim2.new(1, -5, 0, 34), BackgroundColor3 = COLORS.row,
                Text = tostring(value), TextColor3 = COLORS.text,
                Font = Enum.Font.Gotham, TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left, AutoButtonColor = false,
                ZIndex = 21
            }, scroll)
            option.MouseButton1Click:Connect(function()
                Config[configKey] = value
                chosen.Text = tostring(value)
                fireEvent("DropdownChanged", configKey, value)
                fireEvent("DropdownChanged:" .. tostring(configKey), value)
                expanded = false
                menu.Visible = false
                wrap.Size = UDim2.new(1, -4, 0, 44)
            end)
        end
        task.defer(function()
            scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 4)
        end)
    end
    rebuild()
    button.MouseButton1Click:Connect(function()
        expanded = not expanded
        if expanded then
            local count = math.max(1, math.min(#values, 6))
            local h = count * 36 + 6
            wrap.Size = UDim2.new(1, -4, 0, 51 + h)
            menu.Size = UDim2.new(1, 0, 0, h)
            menu.Visible = true
        else
            menu.Visible = false
            wrap.Size = UDim2.new(1, -4, 0, 44)
        end
    end)
    return wrap
end

local function addAction(name)
    return addRow(name, function()
        local fn = Buttons[name]
        if type(fn) == "function" then
            fn()
        else
            warn("[Wokong Hub] Chua dang ky callback cho: " .. name)
        end
    end)
end

local GROUPS = {
    ["Shop"] = {
        "Đổi mã",
        "Mua khóa đá lửa kép",
        "Mua pháo",
        "Cuộc đua lại",
        "Mua Cyborg đua",
        "Mua ma cà rồng đua",
    },
    ["LocalPlayer"] = {
        "Dùng Tween",
        "Sửa lỗi trò chơi nút UI",
        "Tải cấu hình trong Web",
        "Hiển thị mục",
        "Mở cửa hàng trái ác quỷ",
        "Mở cửa hàng trái ác quỷ Mirage",
        "Select Stats: Thống kê tự động",
        "Select Npc:Dịch chuyển đến Npc",
        "Select Island Dịch chuyển đến đảo",
        "Ảo ảnh dịch chuyển",
        "Dịch chuyển đảo thời tiền sử",
    },
    ["Weapon"] = {
        "Select Weapon",
        "Sử dụng Kỹ năng + M1 (Trái Blox)",
        "Sát thương gấp đôi (Quả Blox)",
        "Tấn công không có hoạt hình",
        "Chỉ giết núi lửa Aura Giết thời gian trễ 3",
        "Nhấp chuột tự động",
        "Tiêu diệt hào quang bằng DragonStorm",
        "Nhanh chóng tiêu diệt Aura Dragon Storm (RỦI RO)",
        "Tự động bật Buso",
        "Tự động bật quan sát",
        "Tự động bật V3",
        "Tự động bật V4",
        "Dịch chuyển Y nếu máu thấp",
        "% sức khỏe người chơi",
        "Dịch chuyển khoảng cách Y",
        "Tween Safe nếu có Vật phẩm",
        "Sử dụng Cổng Dịch chuyển",
        "Sử dụng Dịch chuyển tại nhà",
        "Mang theo đám đông",
        "Mang theo số lượng Mob 6",
        "FastTween (rủi ro)",
        "Tốc độ nhanh 350",
        "Select Skills Melee",
        "Select Skills Sword:",
        "Select Skills Gun",
        "Select Skills Blox Fruit",
        "Sử dụng kỹ năng nhanh không giữ",
    },
    ["Farming"] = {
        "Level Farm",
        "Farm Bones",
        "Farm Katakuri",
        "Farm Tyrant of the Skies",
        "Aura Farm",
        "Nhiệm vụ tự động (Katakuri/Xương/Bạo chúa",
        "Bắt đầu trang trại",
        "Select Method Farm Mastery",
        "Sức khỏe %",
        "Làm chủ trang trại",
        "Select Material",
        "Vật liệu trang trại",
    },
    ["Stack Farming"] = {
        "Ô tô thế giới mới",
        "Ô tô thế giới thứ ba",
        "Dịch chuyển đến trái cây",
        "Thu thập trái cây ngay lập tức (RỦI RO)",
        "Dịch chuyển đến trái cây ( Chỉ sinh sản tự nhiên)",
        "Nhà máy ô tô",
        "Tự động đột kích cướp biển",
        "Thợ săn ưu tú tự động",
        "Thợ săn tinh nhuệ của máy chủ Hop",
        "Bàn phím cảm ứng tự động Haki",
        "Tự động triệu hồi Rip Indra",
        "Tấn công Rip Indra",
        "Tấn công linh hồn Reaper",
        "Triệu hồi linh hồn Reaper",
        "Tấn công vua bột",
        "Triệu hồi vua bột",
        "tấn công râu đen",
        "Triệu hồi râu đen",
    },
    ["Farming Other"] = {
        "Giá trị thu thập rương để nhảy 30",
        "Nhảy ngực tự động",
        "Sử dụng Phương pháp Dịch chuyển tức thời ( Rủi ro )",
        "Rương tự động",
        "Luật mua chip và tấn công tự động",
        "Tự động quan sát UP V2",
        "Quan sát trang trại",
        "Quan sát trang trại (Hop Server)",
        "Độ trễ quan sát trang trại 5",
        "Select Boss Làm mới ông chủ",
        "Giết Boss",
        "nhận nhệm vụ Boss",
        "Giết tất cả ông chủ",
        "Hop Server Tìm Boss",
    },
    ["Fruit and Raid"] = {
        "Trái ác quỷ ngẫu nhiên",
        "Cửa hàng trái cây tự động",
        "Tự động đóng giao diện người dùng Gacha",
        "Select Raid:Nhận trái cây trong kho ở mức thấp Beli",
        "Tự động đột kích",
        "Đảo Instantkill 4-5 Đột kích",
        "Tự động đánh thức trái cây",
    },
    ["Sea Event"] = {
        "Select Zone",
        "Select Sea Events:",
        "Select Boat:",
        "Select Weapons Use Skill:",
        "Sử dụng Dragonstorm cho sự kiện trên biển",
        "Sử dụng Guitar Click M1 Skull cho sự kiện trên biển",
        "Tự động thay đổi Dragonstorm với Skull Guitar",
        "Sử dụng Click M1 Fruit cho sự kiện biển",
        "Đặt lại nhân vật Mua Thuyền",
        "Kỹ năng né tránh khủng bố tự động",
        "Kỹ năng tự động né tránh Seabeast",
        "Thuyền dịch chuyển CFrame khác nếu biển động",
        "Sự kiện Tween Until Have Sea",
        "Sẽ quay lại khi đi được hơn 15km",
        "Select Friend:Refresh Player",
        "Sự Kiện Auto Sea Cùng Bạn Bè",
        "Sửa chữa ô tô tàu Ur",
        "Sự kiện biển tự động",
        "Tự động tìm ảo ảnh",
        "Dịch chuyển đến đảo Kitsune",
        "Đảo Kitsune tự động sinh sản",
        "Tự động triệu hồi Soul Ember",
        "Tự động thu thập Soul Ember",
        "Giá trị Azure Ember 10",
        "Giao dịch tự động Azure Ember",
        "Mua gián điệp",
        "Dịch chuyển thuyền của bạn đến vị trí hiện tại",
        "Gián điệp mua tự động",
        "Auto Mua Thuyền Beast Hunter",
        "tự động ngồi lên thuyền trống của bạn",
        "Select Owner Boat Find Leviathan:Refresh Player",
        "Đa Tìm Leviathan",
        "Tự động tìm Leviathan",
        "Phá hủy đá",
        "Tự động hủy IDK",
        "Tự động khởi động Leviathan",
        "Tấn công đa phân đoạn Leviathan 3000",
        "Tự động tấn công Leviathan",
        "Sử dụng Click M1 Fruit Leviathan",
        "Sử dụng DragonStorm Leviathan",
        "Sử dụng Đàn Guitar Leviathan",
    },
    ["Other"] = {
        "Auto Fire Shoot Heart Leviathan",
        "Noti Profile",
        "Auto Finish Train Draco Quest",
        "Auto Slap Battle",
        "Ignore Craft Volcanic Magnet",
        "Auto Trade Azure Ember",
        "Value Speed Fly Boat",
        "Auto Upgrade Gun Inventory",
        "Fully Event Prehistoric Island",
        "Auto Aimbot Gun",
        "Auto New World",
        "Drive Boat To Hydra",
        "Auto Summon Soul Ember",
        "Summon Dough King",
        "Auto Store Fruit",
        "Use DragonStorm Leviathan",
        "Auto Sell Fishing",
        "Account Pick Slot Raid",
        "Use Click M1 Skull Guitar Leviathan",
        "ESP Island",
        "Multi Find Leviathan",
        "Auto Buy Boat Beast Hunter",
        "Auto Craft Rod",
        "Auto Get Rainbow Haki",
        "Boost Fps",
        "Auto Spawn Kitsune Island",
        "Change JumpPower",
        "Start Craft Haki Skin",
        "Hop Server Elite Hunter",
        "Auto Upgrade Sword Inventory",
        "Random Devil Fruit",
        "Auto Secret Quest",
        "Auto Aimbot",
        "Instant Kill Boss Dungeon (RISK)",
        "Kill All Boss",
        "Use Your Boat Beast Hunter",
        "Min Player Join Dungeon",
        "Hop Find Katakuri",
        "Use Dragonstorm For Sea Event",
        "Auto Touch Pad Haki",
        "Attack Dough King",
        "Auto Yoru Mini",
        "Tween Safe if have Items",
        "Kill Aura Only Raid And Volcano",
        "Auto Get Ghoul",
        "Instant Collect Fruit (RISK)",
        "Auto Finish Train Quest",
        "FastTweenBoat Speed",
        "Auto Chest Hop",
        "Auto Get Cyborg",
        "Auto Turn On V3 Near Door",
        "Auto Factory",
        "White Screen",
        "Auto Dodge Skill Terrorshark",
        "Auto Spooky Gacha",
        "Farm Observation [ Hop Server ]",
        "Kill Mob",
        "Auto TTK",
        "Aim Soru Body",
        "Use Click M1 Fruit Leviathan",
        "Ignore Summon and Attack Tyrant of the sky",
        "Auto Raid",
        "% Health Player",
        "No Fishing Animations",
        "Auto Third World",
        "Protect Height",
        "Auto Quest [Katakuri/Bone/Tyrant]",
        "Attack Soul Reaper",
        "Auto Click",
        "Teleport Boat Other CFrame if Rough Sea",
        "Drop Fruit When Inv Full",
        "Use Skills + M1",
        "Speed Boat Auto Drive",
        "Auto Pirate Raid",
        "Auto Buy Gear Draco",
        "Teleport To Kitsune Island",
        "Time Hop Server",
        "Teleport Acient Clock",
        "Use Portal Teleport",
        "Select Skills Gun",
        "Auto Find Leviathan",
        "Value Collect Chest to Hop",
        "Auto Sea Event",
        "Auto Stats",
        "Hop Server Region",
        "Kill Aura With DragonStorm",
        "Auto Quest Dragon Hunter",
        "Remove Notifications",
        "Use Click M1 Skull Guitar For Sea Event",
        "Auto CDK",
        "Auto Crafting Volcanic Magnet",
        "Hop Sever Raid",
        "Auto Turn On Observation",
        "Auto Join Dungeon",
        "Attack Darkbeard",
        "No Frog",
        "Auto Dodge Skill Mobs",
        "Auto Close Gacha UI",
        "Auto Change Dragonstorm When Kill Boat",
        "Double Damage (Blox Fruit)",
        "Auto Farm Pumpkins",
        "Auto Turn On V3",
        "Tween Boat To Frozen Dimension",
        "Distance Teleport Y",
        "Just Use Skill when Player Active Ken",
        "Use Home Teleport",
        "Auto Start Leviathan",
        "ESP Berry",
        "Auto Multi Raid",
        "Fast Kill Aura Dragon Storm (RISK)",
        "Change WalkSpeed",
        "Auto Pull Lever",
    },
}

-- Danh sach mac dinh; script chinh co the ghi de qua WK_Lists.
Lists["Select Method Farm"] = Lists["Select Method Farm"] or {
    "Level Farm", "Farm Bones", "Farm Katakuri",
    "Farm Tyrant of the Skies", "Aura Farm"
}
Lists["Select Island"] = Lists["Select Island"] or {
    "Port Town", "Mansion", "Great Tree", "Floating Turtle",
    "Room Enma/Yama & Secret Temple", "CakeLoaf", "Castle on the sea",
    "Hydra Island", "Peanut Island", "Ice Cream Island",
    "Tiki", "Haunted Castle", "Prehistoric Island", "Kitsune Island",
    "Hydra Island", "Peanut Island", "Ice Cream Island", "House Hydra Island",
    "Port Town", "Mansion", "Great Tree", "Floating Turtle",
    "Room Enma/Yama & Secret Temple", "CakeLoaf", "Castle on the sea"
}
Lists["Select Npc"] = Lists["Select Npc"] or {
    "Candy Cane Quest Giver", "Tiki Quest Giver 1", "Tiki Quest Giver 2",
    "Tiki Quest Giver 3", "Submerged Quest Giver 1", "Submerged Quest Giver 2",
    "Ice Cream Quest Giver", "Barista", "Cake Quest Giver 2",
    "Chocolate Quest Giver 1", "Chocolate Quest Giver 2",
    "Turtle Adventure Quest Giver", "Haunted Castle Quest Giver 1",
    "Haunted Castle Quest Giver 2", "Peanut Quest Giver",
    "Candy Cane Quest Giver", "Tiki Quest Giver 1", "Tiki Quest Giver 2",
    "Tiki Quest Giver 3", "Submerged Quest Giver 1", "Submerged Quest Giver 2",
    "Ice Cream Quest Giver", "Barista", "Cake Quest Giver 2",
    "Chocolate Quest Giver 1", "Chocolate Quest Giver 2"
}
Lists["Select Team"] = Lists["Select Team"] or {"Pirates", "Marines"}
Lists["Change Team"] = Lists["Change Team"] or {"Pirates", "Marines"}
Lists["Select Skills Melee"] = Lists["Select Skills Melee"] or {"Z", "X", "C"}
Lists["Select Skills Sword"] = Lists["Select Skills Sword"] or {"Z", "X"}
Lists["Select Skills Gun"] = Lists["Select Skills Gun"] or {"Z", "X"}
Lists["Select Skills Blox Fruit"] = Lists["Select Skills Blox Fruit"] or {"Z", "X", "C", "V", "F"}

local tabOrder = {
    "Shop", "Status And Server", "LocalPlayer", "Setting Farm",
    "Hold and Select Skill", "Farming", "Stack Farming", "Farming Other",
    "Fruit and Raid", "Sea Event", "Other", "Settings"
}

local pages, tabButtons = {}, {}
local activeTab = nil

local function clearPage()
    for _, child in ipairs(PageScroll:GetChildren()) do
        if not child:IsA("UIListLayout") then child:Destroy() end
    end
    PageScroll.CanvasPosition = Vector2.new(0, 0)
end

local function openTab(tabName)
    activeTab = tabName
    ContentTitle.Text = tabName
    for name, button in pairs(tabButtons) do
        button.BackgroundColor3 = name == tabName and Color3.fromRGB(53, 43, 27) or COLORS.sidebar
        button.TextColor3 = name == tabName and COLORS.gold or COLORS.text
    end
    clearPage()

    if tabName == "Status And Server" then
        addSection("PLAYER STATUS")
        for _, key in ipairs({"Level", "Beli", "Fragments", "Race", "Fruit", "Weapon", "Server", "Quest Progress"}) do
            local value = Status[key]
            if value == nil then value = "N/A" end
            local r = make("Frame", {Size = UDim2.new(1, -4, 0, 38), BackgroundColor3 = COLORS.row}, PageScroll)
            corner(r, 6)
            make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(0.48, 0, 1, 0), Text = key, TextColor3 = COLORS.muted, Font = Enum.Font.Gotham, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left}, r)
            make("TextLabel", {BackgroundTransparency = 1, Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.new(0.47, -8, 1, 0), Text = tostring(value), TextColor3 = COLORS.text, Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Right}, r)
        end
        addAction("Refresh Status")
        return
    end

    if tabName == "Setting Farm" then
        addSection("SETTING FARM")
        addDropdown("Select Method Farm", "Select Method Farm")
        addInput("Distance Farm Aura", "Distance Farm Aura", 300)
        addInput("Max Missing Tyrant Eyes", "Max Missing Tyrant Eyes", 0)
        addToggle("Ignore Summon and Attack Katakuri")
        addToggle("Ignore Summon and Attack Tyrant of the sky")
        addToggle("Hop Find Katakuri")
        addToggle("Hop Find Less Eyes for Tyrant")
        addInput("Farm Health Percent", "Farm Health Percent", 25)
        addInput("Farm Distance", "Farm Distance", 300)
        return
    end

    if tabName == "Hold and Select Skill" then
        addSection("SKILL SETTINGS")
        addDropdown("Select Skills Melee", "Select Skills Melee")
        addDropdown("Select Skills Sword", "Select Skills Sword")
        addDropdown("Select Skills Gun", "Select Skills Gun")
        addDropdown("Select Skills Blox Fruit", "Select Skills Blox Fruit")
        addToggle("Use Skills + M1")
        addToggle("Use Click M1 Fruit Leviathan")
        return
    end

    if tabName == "Settings" then
        addSection("GENERAL SETTINGS")
        for _, name in ipairs({"Boost Fps", "White Screen", "Remove Notifications", "Auto Click", "Protect Height"}) do
            addToggle(name)
        end
        addInput("UI Scale Percent", "UI Scale Percent", 100)
        addAction("Reset UI Position")
        return
    end

    if tabName == "LocalPlayer" then
        addSection("PLAYER / TELEPORT")
        addDropdown("Select Island", "Select Island")
        addToggle("Dịch chuyển đến đảo")
        addToggle("Ảo ảnh dịch chuyển")
        addDropdown("Select Team", "Select Team")
        addDropdown("Change Team", "Change Team")
        addToggle("Noclip")
        addDropdown("Select Npc", "Select Npc")
    end

    local names = GROUPS[tabName] or {}
    if tabName == "Farming" then
        addSection("FARM METHOD")
        addDropdown("Select Method Farm", "Select Method Farm")
        addToggle("Level Farm")
        addToggle("Farm Bones")
        addToggle("Farm Katakuri")
        addToggle("Farm Tyrant of the Skies")
        addToggle("Aura Farm")
        addToggle("Auto Quest [Katakuri/Bone/Tyrant]")
        addToggle("Bắt đầu trang trại")
        addSection("FARM OPTIONS")
        addInput("Distance Farm Aura", "Distance Farm Aura", 300)
        addInput("Max Missing Tyrant Eyes", "Max Missing Tyrant Eyes", 0)
    end
    if #names > 0 then
        addSection("FUNCTIONS")
        for _, name in ipairs(names) do
            if Config[name] ~= nil and type(Config[name]) == "boolean" then
                addToggle(name)
            else
                addAction(name)
            end
        end
    end
end

for index, tabName in ipairs(tabOrder) do
    local button = make("TextButton", {
        Name = "Tab_" .. tabName, Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = COLORS.sidebar, Text = "   " .. tabName,
        TextColor3 = COLORS.text, Font = Enum.Font.GothamMedium,
        TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false, LayoutOrder = index
    }, TabScroll)
    corner(button, 6)
    local indicator = make("Frame", {
        Size = UDim2.new(0, 4, 0, 20), Position = UDim2.new(0, 0, 0.5, -10),
        BackgroundColor3 = COLORS.gold, Visible = false
    }, button)
    corner(indicator, 3)
    button.MouseButton1Click:Connect(function()
        openTab(tabName)
        for n, b in pairs(tabButtons) do
            local mark = b:FindFirstChildOfClass("Frame")
            if mark then mark.Visible = n == tabName end
        end
    end)
    tabButtons[tabName] = button
end

local function searchFeatures(query)
    query = string.lower(query or "")
    for _, button in pairs(tabButtons) do
        button.Visible = query == "" or string.find(string.lower(button.Name), query, 1, true) ~= nil
    end
    if query ~= "" then
        for tabName, names in pairs(GROUPS) do
            for _, name in ipairs(names) do
                if string.find(string.lower(name), query, 1, true) then
                    for _, b in pairs(tabButtons) do b.Visible = true end
                    openTab(tabName)
                    return
                end
            end
        end
    end
end
Search:GetPropertyChangedSignal("Text"):Connect(function() searchFeatures(Search.Text) end)
ContentSearch.MouseButton1Click:Connect(function()
    Search:CaptureFocus()
end)

-- Keo menu bang thanh tieu de, ho tro ca chuot va cam ung.
local dragging, dragStart, startPos
Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Main.Position
    end
end)
Header.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

local minimized = false
Minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    Body.Visible = not minimized
    Main.Size = minimized and UDim2.new(0, 310, 0, 48) or UDim2.new(0.88, 0, 0.86, 0)
    Minimize.Text = minimized and "+" or "—"
end)
Close.MouseButton1Click:Connect(function() Screen:Destroy() end)

-- Toggle helper: config duoc ghi truoc, callback neu co duoc goi sau do.
-- Cac callback farming/quest/teleport phai duoc script logic dang ky rieng.
openTab("Farming")
print("[Wokong Hub] Menu loaded. Register feature callbacks in getgenv().WK_Buttons.")


-- HUONG DAN NOI LOGIC:
-- getgenv().WK_Buttons["Ten chuc nang"] = function(state)
--     -- Dat logic hop le cua tinh nang tai day.
-- end
-- Vi du toggle:
-- getgenv().WK_Buttons["Level Farm"] = function(state)
--     if state then
--         -- Bat logic Level Farm
--     else
--         -- Dung logic Level Farm
--     end
-- end

-- Callback API for developers/testing in their own Roblox experiences:
-- getgenv().WK_RegisterCallback("ToggleChanged:Example", function(enabled) ... end)
-- getgenv().WK_RegisterCallback("DropdownChanged:ExampleDropdown", function(value) ... end)
getgenv().WK_RegisterCallback = function(eventName, callback)
    assert(type(eventName) == "string" and type(callback) == "function",
        "eventName must be string and callback must be function")
    Events[eventName] = callback
end
getgenv().WK_DispatchCallback = fireEvent
