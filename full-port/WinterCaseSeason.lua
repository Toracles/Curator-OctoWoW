
-- Recur the existing Winter Veil 1 acquisition season; saved stock and keys
-- keep their original opening rules. December/January Paris time is UTC+1.
function CS:WinterWindow(now)
    local Q = ns.Quests
    if not (Q and Q.CivilFromDays and Q.DaysFromCivil and Q.ParisOffset) then return nil end
    now = now or self:Moment()
    local year, month = Q.CivilFromDays(math.floor((now + Q.ParisOffset(now)) / 86400))
    if month == 1 then year = year - 1 end
    local first = Q.DaysFromCivil(year, 12, 1) * 86400 + 4 * 3600
    local last = Q.DaysFromCivil(year + 1, 1, 2) * 86400 + 4 * 3600
    if now >= first and now < last then return { first, last } end
end

local originalEra = CS.Era
local outside = {}
function CS:Era(now)
    now = now or self:Moment()
    if self:WinterWindow(now) then return self.ERAS[2] end
    local era = originalEra(self, now)
    if not outside[era] then
        local copy = {}
        for key, value in pairs(era) do copy[key] = value end
        copy.drops = {}
        for _, drop in ipairs(era.drops or {}) do
            if drop.case ~= "veil1" then copy.drops[CuratorOctoFull.Length(copy.drops) + 1] = drop end
        end
        outside[era] = copy
    end
    return outside[era]
end

local limitedOver = CS.LimitedOver
function CS:LimitedOver(case)
    case = case or self.EDITION
    if case == "veil1" then return self:Moment() >= self.SWITCH and self:WinterWindow() == nil end
    return limitedOver(self, case)
end

-- Direct natural awards (weekly quests, stamps, bosses) also obey the season.
local chance = CS.Chance
function CS:Chance(p, how, tries, case, account)
    if (case or self.EDITION) == "veil1" and not self:WinterWindow() then return 0 end
    return chance(self, p, how, tries, case, account)
end
CS:Refresh()

local give = CS.Give
function CS:Give(how, n, case, account)
    if (case or self.EDITION) == "veil1" and not self:WinterWindow() then return false end
    return give(self, how, n, case, account)
end
local roll, gift, claimed = CS.Roll, CS.Gift, CS.Claimed
function CS:Roll(what, how, tries, account)
    self:Refresh()
    return roll(self, what, how, tries, account)
end
function CS:Gift(what, how, times, account)
    self:Refresh()
    return gift(self, what, how, times, account)
end
function CS:Claimed(n, week, how, own)
    self:Refresh()
    return claimed(self, n, week, how, own)
end

local whereFrom = CS.WhereFrom
function CS:WhereFrom(case)
    if (case or self.EDITION) == "veil1" and not self:WinterWindow() then
        if ns.locale == "frFR" then
            return "Disponible chaque année du 1er décembre à 5 h au 2 janvier à 5 h (heure de Paris). Les caisses et clés déjà possédées restent utilisables."
        end
        return "Available each year from December 1 at 05:00 until January 2 at 05:00 (Paris time). Owned cases and keys remain usable."
    end
    return whereFrom(self, case)
end
