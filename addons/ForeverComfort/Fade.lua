local _, addon = ...

local Fade = {}
addon.Fade = Fade

local SECONDS_TO_SETTLE = 0.12
local CLOSE_ENOUGH = 0.005

function Fade.Target(isMoving, isHovered, movingPercent, stillPercent)
    if isHovered then return 1 end
    return (isMoving and movingPercent or stillPercent) / 100
end

-- Same speed at any frame rate.
function Fade.Step(current, target, elapsed)
    local nextValue = target + (current - target) * math.exp(-elapsed / SECONDS_TO_SETTLE)
    if math.abs(nextValue - target) < CLOSE_ENOUGH then return target end
    return nextValue
end
