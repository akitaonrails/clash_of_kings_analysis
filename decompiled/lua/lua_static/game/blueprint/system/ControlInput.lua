


local ControlInput = class("ControlInput")

function ControlInput:create(key, owner, callback)
    local rel = ControlInput.new()
    rel.key = key
    rel.callback = callback
    owner:setControllerInput(rel)
    return rel
end

return ControlInput