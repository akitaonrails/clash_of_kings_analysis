

local ValueOutput = class("ValueOutput")

function ValueOutput:create(key, owner, callback)
    local rel = ValueOutput.new()
    rel.key = key
    rel.callback = callback
    rel.owner = owner
    owner:setValueOutput(rel)
    return rel
end

function ValueOutput:getType()
    return "vs_output"
end

return ValueOutput