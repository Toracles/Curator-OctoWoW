
-- Accept explicit callback arguments as well as Vanilla globals. Button bags
-- may call the original script without arguments; keep their wrapper intact.
function M:Click(button)
    self.lastClick = button
    GameTooltip:Hide()
    if button == "RightButton" then
        return ns.OpenBooster()
    elseif button == "LeftButton" then
        return ns.Album:ToggleFromMinimap()
    end
end

function M:BindClick(b)
    if not self.clickHandler then
        self.clickHandler = function(frame, button)
            if type(frame) == "string" and button == nil then button = frame end
            M:Click(button or arg1 or "LeftButton")
        end
    end
    if b.EnableMouse then b:EnableMouse(true) end
    if b.Enable then b:Enable() end
    if type(b.oclick) == "function" then
        b.oclick = self.clickHandler
    else
        b:SetScript("OnClick", self.clickHandler)
    end
end

local buildButton = M.Build
function M:Build()
    local b = buildButton(self)
    if b then self:BindClick(b) end
    return b
end
