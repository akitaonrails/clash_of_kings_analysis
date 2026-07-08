

local BaseNode = class("BaseNode")

function BaseNode:setControllerInput(input)
    if self.controllerInputs == nil then self.controllerInputs = {} end
    self.controllerInputs[input.key] = input
end

function BaseNode:setControllerOutput(output)
    if self.controllerOnputs == nil then self.controllerOnputs = {} end
    self.controllerOnputs[output.key] = output
end

function BaseNode:setValueInput(input)
    if self.valueInputs == nil then self.valueInputs = {} end
    self.valueInputs[input.key] = input
end

function BaseNode:setValueOutput(output)
    if self.valueOutput == nil then self.valueOutput = {} end 
    self.valueOutput[output.key] = output
end

function BaseNode:setValueWithKey(key, value)
    if self.valueInputs == nil then return end
    self.valueInputs[key]:setValue(value)
end

function BaseNode:getOriginValueWithKey(key)
    if self.valueInputs ~= nil and self.valueInputs[key] ~= nil then 
        return self.valueInputs[key]
    end
    if self.valueOutput ~= nil and self.valueOutput[key] ~= nil then 
        return self.valueOutput[key]
    end
    return nil
end

function BaseNode:runWithKey( key, flow )
    if self.controllerInputs == nil then return nil end
    for k, v in pairs(self.controllerInputs) do
        if k == key then 
            output = v.callback(self, flow)
            -- dump(output)
            return output.key
        end
    end
end

return BaseNode