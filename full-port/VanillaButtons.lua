
-- Native texture tinting avoids modern gradient/solid-colour shims on 1.12.
function S.Solid(texture, r, g, b, a)
    texture:SetTexture("Interface\\Buttons\\WHITE8X8")
    texture:SetVertexColor(r, g, b, a or 1)
end

local makeButton = S.Button
function S.Button(parent, text, width, height)
    local button = makeButton(parent, text, width, height)
    local label = button:GetFontString()
    if label then
        label:ClearAllPoints()
        label:SetPoint("LEFT", button, "LEFT", 8, 0)
        label:SetPoint("RIGHT", button, "RIGHT", -8, 0)
        label:SetHeight(math.max(8, (height or 22) - 4))
        label:SetJustifyH("CENTER")
        label:SetJustifyV("MIDDLE")
        if label.SetWordWrap then label:SetWordWrap(false) end
        local font, size, flags = label:GetFont()
        function button:FitLabel()
            if not font or not size then return end
            label:SetFont(font, size, flags)
            local measured = label:GetStringWidth() or 0
            local available = math.max(1, self:GetWidth() - 16)
            if measured > available then
                label:SetFont(font, math.max(8, size * available / measured), flags)
            end
        end
        local setText = button.SetText
        function button:SetText(value)
            setText(self, value)
            self:FitLabel()
        end
        button:FitLabel()
    end
    return button
end
