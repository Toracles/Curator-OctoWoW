
-- Annual availability of Hallow's End displays; existing stock stays openable.
-- Reuse the quest calendar so Paris daylight saving and the 05:00 reset agree.
function D.HallowSeason(now)
    local Q = ns.Quests
    if not (Q and Q.ParisOffset and Q.CivilFromDays) then return false end
    now = now or CuratorOctoFull.ServerTime()
    local wall = now + Q.ParisOffset(now)
    local civilDay = math.floor(wall / 86400)
    local _, month, day = Q.CivilFromDays(civilDay)
    local seconds = wall - civilDay * 86400
    return month == 10 and day >= 16 and (day < 29 or (day == 29 and seconds < 5 * 3600))
end

local otherEventOn = D.EventOn
function D.EventOn(s)
    if s and s.event == "hallow" then return D.HallowSeason() end
    return otherEventOn(s)
end

-- Natural bonus drops obey the same season; gifts and existing trades retain
-- their own delivery/escrow rules through Add, Take and Put.
local bonusEligible = D.BonusEligible
function D.BonusEligible(s)
    if s and s.event == "hallow" and not D.HallowSeason() then return false end
    return bonusEligible(s)
end
