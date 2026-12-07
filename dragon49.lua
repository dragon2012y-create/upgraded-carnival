--========================================================
-- AETHRA MOBILE | SPECTRAL CONTROL
-- ภาษาไทย • ออกแบบสำหรับมือถือ • Roblox LocalScript
-- วางใน StarterPlayer > StarterPlayerScripts
-- เป็น UI Demo: ปุ่มและตัวเลือกควบคุมเฉพาะหน้าตา UI
--========================================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("AETHRA_MOBILE")
if old then old:Destroy() end

local Theme = {
    Background = Color3.fromRGB(7, 10, 20),
    Panel = Color3.fromRGB(13, 19, 34),
    Card = Color3.fromRGB(19, 29, 49),
    Row = Color3.fromRGB(13, 23, 40),
    Cyan = Color3.fromRGB(77, 222, 255),
    Purple = Color3.fromRGB(153, 104, 255),
    White = Color3.fromRGB(235, 243, 255),
    Muted = Color3.fromRGB(137, 153, 179),
    Green = Color3.fromRGB(80, 225, 183),
    Off = Color3.fromRGB(65, 79, 104)
}

local function make(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function round(object, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius or 12)}, object)
end

local function outline(object, color, transparency)
    make("UIStroke", {
        Color = color or Theme.Purple,
        Thickness = 1,
        Transparency = transparency or 0.3
    }, object)
end

local function text(parent, value, size, position, dimensions, color, bold)
    return make("TextLabel", {
        BackgroundTransparency = 1,
        Text = value,
        TextSize = size or 14,
        Position = position or UDim2.new(),
        Size = dimensions or UDim2.new(1, 0, 0, 24),
        TextColor3 = color or Theme.White,
        Font = bold and Enum.Font.GothamBold or Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextWrapped = true
    }, parent)
end

local function tween(object, properties, duration)
    TweenService:Create(object, TweenInfo.new(duration or 0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), properties):Play()
end

local gui = make("ScreenGui", {
    Name = "AETHRA_MOBILE",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, playerGui)

-- พื้นหลังเต็มจอ
local backdrop = make("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Theme.Background,
    BorderSizePixel = 0
}, gui)

local bgGradient = make("UIGradient", {
    Rotation = 35,
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(13, 20, 42)),
        ColorSequenceKeypoint.new(0.55, Theme.Background),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(28, 12, 45))
    })
}, backdrop)

-- แถบหัวด้านบน
local header = make("Frame", {
    Size = UDim2.new(1, -24, 0, 66),
    Position = UDim2.fromOffset(12, 12),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0
}, backdrop)
round(header, 16)
outline(header, Theme.Purple, 0.35)

local logo = text(header, "◆", 28, UDim2.fromOffset(14, 10), UDim2.fromOffset(38, 42), Theme.Purple, true)
text(header, "เอธรา", 20, UDim2.fromOffset(55, 8), UDim2.fromOffset(145, 28), Theme.White, true)
text(header, "สเปกตรัม คอนโทรล", 10, UDim2.fromOffset(57, 35), UDim2.fromOffset(170, 18), Theme.Cyan, true)

local status = make("Frame", {
    Size = UDim2.fromOffset(9, 9),
    Position = UDim2.new(1, -25, 0, 28),
    BackgroundColor3 = Theme.Green,
    BorderSizePixel = 0
}, header)
round(status, 10)
text(header, "ออนไลน์", 9, UDim2.new(1, -78, 0, 23), UDim2.fromOffset(48, 18), Theme.Green, true)

-- แถบเลือกหมวดแบบเลื่อนแนวนอน
local tabs = make("ScrollingFrame", {
    Size = UDim2.new(1, -24, 0, 48),
    Position = UDim2.fromOffset(12, 88),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 0,
    ScrollingDirection = Enum.ScrollingDirection.X,
    AutomaticCanvasSize = Enum.AutomaticSize.X,
    CanvasSize = UDim2.new()
}, backdrop)

local tabLayout = make("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder
}, tabs)

-- พื้นที่เนื้อหาเลื่อนขึ้นลง
local content = make("ScrollingFrame", {
    Size = UDim2.new(1, -24, 1, -166),
    Position = UDim2.fromOffset(12, 145),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.Cyan,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new()
}, backdrop)

make("UIListLayout", {
    Padding = UDim.new(0, 12),
    SortOrder = Enum.SortOrder.LayoutOrder
}, content)

local pageTitle = text(content, "หน้าหลัก", 18, UDim2.fromOffset(4, 0), UDim2.new(1, -8, 0, 30), Theme.White, true)
local pageDesc = text(content, "จัดการหน้าตาและตัวเลือกของคุณ", 10, UDim2.fromOffset(4, 29), UDim2.new(1, -8, 0, 20), Theme.Muted, false)

local pages = {}
local activePage = "หน้าหลัก"

local function clearContent()
    for _, child in ipairs(content:GetChildren()) do
        if child ~= pageTitle and child ~= pageDesc and not child:IsA("UIListLayout") then
            child:Destroy()
        end
    end
end

local function makeSection(titleText, height)
    local frame = make("Frame", {
        Size = UDim2.new(1, -2, 0, height),
        BackgroundColor3 = Theme.Card,
        BorderSizePixel = 0
    }, content)
    round(frame, 14)
    outline(frame, Theme.Cyan, 0.82)
    make("Frame", {
        Size = UDim2.fromOffset(4, 18),
        Position = UDim2.fromOffset(13, 13),
        BackgroundColor3 = Theme.Cyan,
        BorderSizePixel = 0
    }, frame)
    text(frame, titleText, 13, UDim2.fromOffset(25, 8), UDim2.new(1, -36, 0, 28), Theme.White, true)
    return frame
end

local function makeToggle(parent, titleText, y, initial)
    local row = make("Frame", {
        Size = UDim2.new(1, -20, 0, 44),
        Position = UDim2.fromOffset(10, y),
        BackgroundColor3 = Theme.Row,
        BorderSizePixel = 0
    }, parent)
    round(row, 10)
    text(row, titleText, 11, UDim2.fromOffset(12, 0), UDim2.new(1, -75, 1, 0), Theme.White, false)

    local enabled = initial == true
    local switch = make("TextButton", {
        Size = UDim2.fromOffset(42, 23),
        Position = UDim2.new(1, -54, 0.5, -11),
        BackgroundColor3 = enabled and Theme.Cyan or Theme.Off,
        Text = "",
        AutoButtonColor = false
    }, row)
    round(switch, 20)

    local knob = make("Frame", {
        Size = UDim2.fromOffset(17, 17),
        Position = UDim2.new(0, enabled and 22 or 3, 0.5, -8),
        BackgroundColor3 = Color3.fromRGB(250, 252, 255),
        BorderSizePixel = 0
    }, switch)
    round(knob, 20)

    switch.Activated:Connect(function()
        enabled = not enabled
        tween(switch, {BackgroundColor3 = enabled and Theme.Cyan or Theme.Off})
        tween(knob, {Position = UDim2.new(0, enabled and 22 or 3, 0.5, -8)})
    end)
    return function() return enabled end
end

local function makeSlider(parent, titleText, y, defaultValue)
    local value = defaultValue or 50
    text(parent, titleText, 11, UDim2.fromOffset(13, y), UDim2.new(0.65, 0, 0, 22), Theme.White)
    local valueText = text(parent, tostring(value) .. "%", 10, UDim2.new(1, -55, 0, y), UDim2.fromOffset(42, 22), Theme.Cyan, true)
    valueText.TextXAlignment = Enum.TextXAlignment.Right

    local bar = make("TextButton", {
        Size = UDim2.new(1, -26, 0, 8),
        Position = UDim2.fromOffset(13, y + 28),
        BackgroundColor3 = Theme.Off,
        Text = "",
        AutoButtonColor = false
    }, parent)
    round(bar, 8)
    local fill = make("Frame", {
        Size = UDim2.new(value / 100, 0, 1, 0),
        BackgroundColor3 = Theme.Cyan,
        BorderSizePixel = 0
    }, bar)
    round(fill, 8)

    local function setFromX(x)
        local percent = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
        value = math.floor(percent * 100 + 0.5)
        fill.Size = UDim2.new(percent, 0, 1, 0)
        valueText.Text = tostring(value) .. "%"
    end
    bar.Activated:Connect(function()
        setFromX(UserInputService:GetMouseLocation().X)
    end)
end

local function makeDropdown(parent, titleText, y, options)
    local selected = 1
    local drop = make("TextButton", {
        Size = UDim2.new(1, -20, 0, 42),
        Position = UDim2.fromOffset(10, y),
        BackgroundColor3 = Theme.Row,
        Text = titleText .. "   •   " .. options[selected] .. "  ▾",
        TextColor3 = Theme.White,
        TextSize = 10,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false
    }, parent)
    round(drop, 10)
    drop.Activated:Connect(function()
        selected = selected % #options + 1
        drop.Text = titleText .. "   •   " .. options[selected] .. "  ▾"
    end)
end

local function buildHome()
    clearContent()
    pageTitle.Text = "หน้าหลัก"
    pageDesc.Text = "ยินดีต้อนรับสู่ AETHRA MOBILE"

    local welcome = makeSection("ศูนย์ควบคุม", 112)
    text(welcome, "ระบบพร้อมใช้งาน", 14, UDim2.fromOffset(14, 39), UDim2.new(1, -28, 0, 25), Theme.Cyan, true)
    text(welcome, "เลือกหมวดหมู่ด้านบนเพื่อปรับแต่งเมนู", 10, UDim2.fromOffset(14, 68), UDim2.new(1, -28, 0, 22), Theme.Muted)

    local quick = makeSection("ตั้งค่าด่วน", 150)
    makeToggle(quick, "เอฟเฟกต์แสงนีออน", 40, true)
    makeToggle(quick, "ภาพเคลื่อนไหว", 91, true)

    local info = makeSection("ข้อมูลระบบ", 100)
    text(info, "เวอร์ชัน 1.0  •  โหมดมือถือ", 10, UDim2.fromOffset(14, 42), UDim2.new(1, -28, 0, 20), Theme.Muted)
    text(info, "ออกแบบด้วยธีมดำ / ม่วง / ฟ้า", 10, UDim2.fromOffset(14, 65), UDim2.new(1, -28, 0, 20), Theme.Muted)
end

local definitions = {
    ["ต่อสู้"] = {
        {"ตัวช่วยฝึกซ้อม", {
            {"แสดงสถานะการฝึก", "toggle", true},
            {"แสดงวงระยะบนหน้าจอ", "toggle", true},
            {"โหมดการฝึก", "drop", {"ฝึกพื้นฐาน", "ฝึกความแม่นยำ", "กำหนดเอง"}}
        }},
        {"การตอบสนอง", {
            {"ความไวของเอฟเฟกต์", "slider", 70},
            {"ความนุ่มนวลของภาพ", "slider", 85}
        }}
    },
    ["ภาพและเอฟเฟกต์"] = {
        {"การแสดงผล", {
            {"แสงนีออน", "toggle", true},
            {"ประกายอนุภาค", "toggle", true},
            {"แสดงป้ายสถานะ", "toggle", true},
            {"ธีมสี", "drop", {"ม่วงนีออน", "ฟ้าไซเบอร์", "ดำแดง"}}
        }},
        {"ความเข้มเอฟเฟกต์", {
            {"ระดับแสง", "slider", 75}
        }}
    },
    ["เครื่องแต่งกาย"] = {
        {"ตัวอย่างรูปลักษณ์", {
            {"เปิดตัวอย่างตัวละคร", "toggle", true},
            {"ใช้ธีมกับหน้าต่าง", "toggle", false},
            {"รูปแบบ", "drop", {"สเปกตรัม", "มิดไนท์", "ไซเบอร์"}}
        }}
    },
    ["เครื่องมือ"] = {
        {"เครื่องมือทั่วไป", {
            {"แสดงการแจ้งเตือน", "toggle", true},
            {"แสดงตัวนับ FPS", "toggle", true},
            {"แสดงนาฬิกา", "toggle", false},
            {"โหมดกะทัดรัด", "toggle", false}
        }}
    },
    ["ตั้งค่า"] = {
        {"การตั้งค่าหน้าจอ", {
            {"บันทึกค่าหน้าตา", "toggle", true},
            {"เสียงตอบสนอง", "toggle", false},
            {"เปิดเอฟเฟกต์ตอนเริ่ม", "toggle", true},
            {"ขนาดส่วนติดต่อ", "slider", 90}
        }},
        {"โปรไฟล์", {
            {"รูปแบบโปรไฟล์", "drop", {"ค่าเริ่มต้น", "ส่วนตัว", "กำหนดเอง"}}
        }}
    }
}

local function buildPage(name)
    clearContent()
    pageTitle.Text = name
    pageDesc.Text = "ปรับแต่ง " .. name .. " ตามต้องการ"

    local groups = definitions[name] or {}
    for _, group in ipairs(groups) do
        local items = group[2]
        local height = 48 + (#items * 49)
        local section = makeSection(group[1], height)
        local y = 40
        for _, item in ipairs(items) do
            if item[2] == "toggle" then
                makeToggle(section, item[1], y, item[3])
                y = y + 49
            elseif item[2] == "slider" then
                makeSlider(section, item[1], y, item[3])
                y = y + 49
            elseif item[2] == "drop" then
                makeDropdown(section, item[1], y, item[3])
                y = y + 49
            end
        end
    end
end

local tabButtons = {}
local function addTab(name, icon)
    local tab = make("TextButton", {
        Size = UDim2.fromOffset(132, 40),
        BackgroundColor3 = Theme.Card,
        Text = icon .. "  " .. name,
        TextColor3 = Theme.Muted,
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false
    }, tabs)
    round(tab, 11)
    tabButtons[name] = tab

    tab.Activated:Connect(function()
        for tabName, other in pairs(tabButtons) do
            tween(other, {
                BackgroundColor3 = tabName == name and Color3.fromRGB(25, 54, 75) or Theme.Card,
                TextColor3 = tabName == name and Theme.Cyan or Theme.Muted
            })
        end
        activePage = name
        if name == "หน้าหลัก" then
            buildHome()
        else
            buildPage(name)
        end
        content.CanvasPosition = Vector2.new(0, 0)
    end)
end

addTab("หน้าหลัก", "⌂")
addTab("ต่อสู้", "⚔")
addTab("ภาพและเอฟเฟกต์", "✧")
addTab("เครื่องแต่งกาย", "◇")
addTab("เครื่องมือ", "⚙")
addTab("ตั้งค่า", "☷")

-- ปุ่มซ่อน/แสดงเมนูขนาดเล็กสำหรับมือถือ
local floating = make("TextButton", {
    Size = UDim2.fromOffset(52, 52),
    Position = UDim2.new(1, -68, 1, -76),
    BackgroundColor3 = Theme.Purple,
    Text = "◆",
    TextColor3 = Theme.White,
    TextSize = 23,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false,
    Visible = false
}, gui)
round(floating, 18)
outline(floating, Theme.Cyan, 0.15)

local minimized = false
local function toggleMenu()
    minimized = not minimized
    backdrop.Visible = not minimized
    floating.Visible = minimized
end
floating.Activated:Connect(toggleMenu)

local minimizeButton = make("TextButton", {
    Size = UDim2.fromOffset(30, 30),
    Position = UDim2.new(1, -64, 0, 18),
    BackgroundColor3 = Theme.Card,
    Text = "—",
    TextColor3 = Theme.White,
    TextSize = 18,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, header)
round(minimizeButton, 9)
minimizeButton.Activated:Connect(toggleMenu)

-- ปุ่มปิด
local closeButton = make("TextButton", {
    Size = UDim2.fromOffset(30, 30),
    Position = UDim2.new(1, -28, 0, 18),
    BackgroundColor3 = Color3.fromRGB(76, 35, 62),
    Text = "×",
    TextColor3 = Theme.White,
    TextSize = 20,
    Font = Enum.Font.GothamBold,
    AutoButtonColor = false
}, header)
round(closeButton, 9)
closeButton.Activated:Connect(function()
    gui:Destroy()
end)

-- เปิดหน้าแรก
tabButtons["หน้าหลัก"].BackgroundColor3 = Color3.fromRGB(25, 54, 75)
tabButtons["หน้าหลัก"].TextColor3 = Theme.Cyan
buildHome()

-- เข้า UI ด้วยแอนิเมชัน
local mainScale = make("UIScale", {Scale = 0.94}, backdrop)
tween(mainScale, {Scale = 1}, 0.35)

print("[AETHRA MOBILE] โหลดส่วนติดต่อภาษาไทยเรียบร้อย")
