-- LinusWare version of the UI library.

assert(lw and lw.ui, "lw.ui not found: this file only runs inside LinusWare")

local UserInputService = game:GetService("UserInputService")

local lib = {RainbowColorValue = 0, HueSelectionPosition = 0}
local PresetColor = Color3.fromRGB(44, 120, 224)

local function Clean(text)
    text = tostring(text or ""):gsub("[\r\n|]", " ")
    if #text == 0 then
        text = "-"
    end
    return text:sub(1, 64)
end

local function Call(callback, ...)
    if callback then
        local ok, err = pcall(callback, ...)
        if not ok then
            warn("[ui] callback error: " .. tostring(err))
        end
    end
end

task.spawn(function()
    while true do
        local dt = task.wait()
        lib.RainbowColorValue = (lib.RainbowColorValue + dt / 8.5) % 1
        lib.HueSelectionPosition = (1 - lib.RainbowColorValue) * 80
    end
end)

function lib:ChangePresetColor(color)
    PresetColor = color
end

function lib:Notification(texttitle, textdesc, textbtn)
    lw.log(tostring(textdesc or ""), {kind = "info", title = tostring(texttitle or "")})
end

function lib:Window(text, preset, closebind)
    PresetColor = preset or PresetColor
    local window = lw.ui.window(Clean(text), {accent = PresetColor})

    local CloseBind = closebind or Enum.KeyCode.RightControl
    UserInputService.InputBegan:Connect(function(input)
        if input.KeyCode == CloseBind then
            window:toggle()
        end
    end)

    local tabhold = {}

    function tabhold:Tab(tabName)
        local tab = window:tab(Clean(tabName))
        local section = tab:section(Clean(tabName), "left")

        local tabcontent = {}

        function tabcontent:Section(name, side)
            section = tab:section(Clean(name), side == "right" and "right" or "left")
        end

        function tabcontent:Button(text, callback)
            section:button(Clean(text), function()
                Call(callback)
            end)
        end

        function tabcontent:Toggle(text, default, callback)
            local element = section:toggle(Clean(text), default == true, function(state)
                Call(callback, state)
            end)
            if element:get() then
                Call(callback, true)
            end
        end

        function tabcontent:Slider(text, min, max, start, callback)
            min = min or 0
            max = max or 100
            if max < min then
                min, max = max, min
            end
            start = math.clamp(start or min, min, max)
            section:slider(Clean(text), min, max, start, nil, function(value)
                Call(callback, value)
            end)
        end

        function tabcontent:Dropdown(text, list, callback)
            list = list or {}
            local options = {}
            for i, v in ipairs(list) do
                if i > 64 then
                    warn("[ui] dropdown '" .. tostring(text) .. "' has more than 64 options; extra ones were left out")
                    break
                end
                options[i] = Clean(v)
            end
            section:dropdown(Clean(text), options, nil, function(option, index)
                Call(callback, list[index] ~= nil and list[index] or option)
            end)
        end

        function tabcontent:Colorpicker(text, preset, callback)
            preset = preset or Color3.fromRGB(255, 0, 4)
            local element = section:color(Clean(text), preset, function(color)
                Call(callback, color)
            end)
            Call(callback, (element:get()))
        end

        function tabcontent:Label(text)
            local element = section:label(Clean(text))
            local label = {}
            function label:Set(newText)
                element.Value = Clean(newText)
            end
            return label
        end

        function tabcontent:Textbox(text, disapper, callback)
            local element
            element = section:textbox(Clean(text), nil, function(value)
                value = tostring(value or "")
                if #value > 0 then
                    Call(callback, value)
                    if disapper then
                        element:set("")
                    end
                end
            end)
        end

        function tabcontent:Bind(text, keypreset, callback)
            section:keybind(Clean(text), keypreset, function()
                Call(callback)
            end)
        end

        return tabcontent
    end

    return tabhold
end

return lib
