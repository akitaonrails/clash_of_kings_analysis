
--RaidMapTileType BOSS = 3, --boss3
local raidObjectCtl = class("raidObjectCtl")

function raidObjectCtl:ctor(anim)
    self.anim = anim
    self.craftData = {} --技能临时数据 
end 

function raidObjectCtl:rushCraftData(key,range)

    self.craftData[key] = {}
    self.craftData[key].tagters = {}
    self.craftData[key].range = range

end 

-- key --技能id
-- tagter array tagter y,y
-- range x,y 
function raidObjectCtl:setCraftData(key,range)

    if  self.craftData[key] then return end  -- 如果已经初始化 这里就不需要再出实话了
    self.craftData[key] = {}
    self.craftData[key].tagters = {}
    self.craftData[key].range = range
end 

-- function raidObjectCtl:addCraftTiledEffect(key,tagter) --增加地块特效
--     table.insert(self.craftData[key].tiledSpine,tagter)
-- end 


-- function raidObjectCtl:deleteCraftTiledEffect(key,tagter) --在那hi是不需要
    
--     if not  self.craftData[key].tiledSpine then return end 
--     for k,v in pairs(self.craftData[key].tiledSpine)  do
--         v:removeFromParent()
--     end 
--     self.craftData[key].tiledSpine = {}
-- end 

function raidObjectCtl:addCraftTages(key,tagter) --这里存储临时数据 主要应对持续技能牵扯
    table.insert(self.craftData[key].tagters,tagter)
end 


function raidObjectCtl:deleteCraftTages(key,tagter) --这里存储临时数据 主要应对持续技能牵扯

    if self.craftData[key] and self.craftData[key].tagters then 
       for index = 1,#self.craftData[key].tagters do 
        local   v  =   self.craftData[key].tagters[index]
        if v and  v.x == tagter.x and v.y == tagter.y then 
            table.remove(self.craftData[key].tagters,index)
        end 
       end 
    end 
end 
function raidObjectCtl:getCraftData(key)
    return self.craftData[key]
end 

function raidObjectCtl:getCraftDataTagers(key) --同一个技能同一时刻是有一个目标点
    return self.craftData[key].tagters

end 
function raidObjectCtl:getAllCraftData()
     return self.craftData
end 

function raidObjectCtl:cleanCraftData(key)
    
    if not self.craftData[key] then return end 
    self.craftData[key].tagters = nil 
    self.craftData[key] = nil 
end 

function raidObjectCtl:cleanAllCraftData()
    self.craftData = {}
end 

return raidObjectCtl