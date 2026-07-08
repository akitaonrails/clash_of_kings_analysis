

local ValueInput = class("ValueInput")

function ValueInput:create(key, owner, defaultValue)
    local rel = ValueInput.new()
    rel.key = key
    rel.value = defaultValue
    rel.owner = owner
    owner:setValueInput(rel)
    return rel
end

function ValueInput:getType()
    return "vs_input"
end

function ValueInput:setValue(value)
    self.value = value
end

function ValueInput:getValue()
    return self.value
end

return ValueInput