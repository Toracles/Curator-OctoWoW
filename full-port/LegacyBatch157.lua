
-- Preserve the OctoWoW 5/10/20 accelerated queue alongside official parallel opening.
function ns.Cases:Openable(case)
    case = case or self.EDITION
    if not self:CanOpen(case) then return 0 end
    local free = ns.Talents and ns.Talents.Ready and ns.Talents:Ready("masterkey") and 1 or 0
    return math.min(self:Count(case), self:Keys(case) + free)
end
local parallelCount = CR.AtOnce
function CR:AtOnce()
    if self.batch then return 1 end
    return parallelCount(self)
end
local openOne = CR.Open
function CR:Open()
    local batch, edition = self.batch, self.real
    local before = edition and ns.Cases:Opened(edition)
    local result = openOne(self)
    if batch and self.batch == batch and before and ns.Cases:Opened(edition) > before then
        batch.opened = batch.opened + ns.Cases:Opened(edition) - before
        self:PaintBatch()
    end
    return result
end
local words = CR.Words
function CR:Words(lead)
    local result = words(self, lead)
    if self.batch then
        ns.Delay((lead or 0) + 0.4, function()
            if self.batch then self:AdvanceBatch() end
        end, self)
    end
    return result
end
local paintReal = CR.PaintReal
function CR:PaintReal(why)
    local result = paintReal(self, why)
    if self.frame and self.frame.batchButtons then
        local available = self.real and ns.Cases:Openable(self.real) or 0
        for n, button in pairs(self.frame.batchButtons) do
            CuratorOctoFull.SetShown(button, self.real ~= nil)
            CuratorOctoFull.SetEnabled(button, not self.batch and available >= n)
        end
    end
    return result
end

local back = CR.Back
function CR:Back()
    if self.batch and not self.batch.advance then self:ClearBatch() end
    return back(self)
end
