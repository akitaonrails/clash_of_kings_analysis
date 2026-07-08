
local BindDefaultData = Drequire("game.SuperBinding.BindDefaultData")

local BindingActonWithNode  = class("BindingActonWithNode")

function BindingActonWithNode:new(ref)
    -- body
    ref = ref or {}

    setmetatable(ref, {__index = self})
    
    return ref
end

function BindingActonWithNode:Instance()
    -- body
    if self.instance == nil then
        -- body
        self.instance = self:new()
        self.instance:initFunc()
    end

    return self.instance
end



 function BindingActonWithNode:spriteAtion(node,data)  --这里需要重构 反射可能更简洁 
    -- body
  
    -- dump(node,"value_node")
    -- dump(data,"value_data")
     if(data.actionType == BindDefaultData.SpriteAction.SETSCALE) then 
        node:setScale(data.value.scale)
     end 
end


function BindingActonWithNode:initFunc()
    self.objectAction = {
      [BindDefaultData.NodeType.CCSPRITE] = self.spriteAtion
    }
   
end 


function BindingActonWithNode:objectActyinWithTable(node,nodetable)
    
    -- node:setScale(2)
     if node then
         local func  = self.objectAction[nodetable.nodeType](self,node,nodetable)
     end

end 






return BindingActonWithNode