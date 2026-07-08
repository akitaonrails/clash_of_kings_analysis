

local ControlOutput = class("ControlOutput")

function ControlOutput:create(key, owner)
    local rel = ControlOutput.new()
    rel.key = key
    owner:setControllerOutput(rel)
    return rel
end

return ControlOutput