

local  binding =   Drequire("game.SuperBinding.DefaultClass")
local  defaultData = Drequire("game.SuperBinding.BindDefaultData")
local BindingActonWithNode = Drequire("game.SuperBinding.BindingActonWithNode")
local Class_binding  = class("Class_binding")



function Class_binding:create(ref)
    -- body
    local classBind  =  Class_binding.new()
    classBind.mNode = ref  --  需要监听的类
    classBind.bindingTable_Value = {}  --代码生成
    classBind.bingingTable_Node = {}    --代码生成  self.ui.xxxxx

    return classBind
end

function Class_binding:bind()
    -- body

    self.bindingTbale = binding.bindable(self.bindingTable_Value)
    local function func(key,val,old)
        
         --callback 目前没用，可能是个动画？
      --  dump(val,"val")
       -- self.bingingTable_Node[key]:setScale(2)
       BindingActonWithNode:Instance():objectActyinWithTable(self.bingingTable_Node[key],val)
        -- body
    end
    for  k,v in  pairs(self.bindingTable_Value) do
        binding.watch(self.bindingTbale,k,func)
    end
    
    return self.bindingTbale
end

function Class_binding:setBindTableVale(key,value,node)

    self.bindingTable_Value[key] = value
    self.bingingTable_Node[key] = node

end

return Class_binding