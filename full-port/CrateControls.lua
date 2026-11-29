
-- Parallel count stays with Open; accelerated queues have their own row.
function CR:ArrangeControls()
    local f = self.frame
    if not (f and f.batchButtons) then return end
    local bar = f.buttons
    local x = 10
    local function Place(button, width)
        button:ClearAllPoints()
        button:SetWidth(width)
        button:SetPoint("TOPLEFT", bar, "TOPLEFT", x, -6)
        if button.FitLabel then button:FitLabel() end
        x = x + width + 8
    end
    Place(f.less, 22)
    Place(f.open, 220)
    Place(f.more, 22)
    if self.real then Place(f.key, 240) end
    Place(f.quit, 96)
    bar:SetWidth(x + 2)
    bar:SetHeight(self.real and 70 or 42)
    if not bar.plate then
        bar.plate = bar:CreateTexture(nil, "BACKGROUND")
        bar.plate:SetAllPoints()
        S.Solid(bar.plate, 0.025, 0.025, 0.035, 0.94)
        bar.queueLabel = Text(bar, 11)
        bar.queueLabel:SetPoint("TOPLEFT", bar, "TOPLEFT", 14, -42)
        bar.queueLabel:SetWidth(110)
        bar.queueLabel:SetHeight(20)
    end
    bar.queueLabel:SetText(ns.locale == "frFR" and "À la suite :" or "In sequence:")
    CuratorOctoFull.SetShown(bar.queueLabel, self.real ~= nil)
    local previous
    for _, count in ipairs({ 5, 10, 20 }) do
        local button = f.batchButtons[count]
        button:ClearAllPoints()
        button:SetWidth(64)
        button:SetHeight(26)
        if previous then button:SetPoint("LEFT", previous, "RIGHT", 8, 0)
        else button:SetPoint("TOPLEFT", bar, "TOPLEFT", 132, -38) end
        previous = button
    end
end
local paintReal, layout = CR.PaintReal, CR.Layout
function CR:PaintReal(why)
    local result = paintReal(self, why)
    self:ArrangeControls()
    return result
end
function CR:Layout()
    local result = layout(self)
    self:ArrangeControls()
    return result
end
