         ---- 异界传奇
local OLegendMapModule = class("OLegendMapModule")

function OLegendMapModule:ctor()
        
    --监听消息
    self.mapData = {} --地图点描述信息
    self.mapUnlockData = {} --地图解锁信息

    self:init()
end

function OLegendMapModule:init()

end

function OLegendMapModule:getMapConfig() --地图点固定信息
    
    if  self.mapConfig  then 
       return  self.mapConfig  
    end 
    
    self.mapConfig  =  {} 
    local subCfg = luaXmlController:getGroupByKey("luaxml_outland_map") or {}
   

    for _, v in pairs(subCfg) do
         
        if not self.mapConfig[v.map_id] then 
            self.mapConfig[v.map_id] = {}
        end 
        self.mapConfig[v.map_id][v.point_Id] = v
    end
    return self.mapConfig
end  

function OLegendMapModule:getMapPointConfig() 
    if self.mapPointConfig  then 
       return self.mapPointConfig  
    end 
    self.mapPointConfig  =  {} 
    local cfg = luaXmlController:getGroupByKey("luaxml_outland_map") or {}
    for _, v in pairs(cfg) do
        if not self.mapPointConfig[v.point_Id] then 
            self.mapPointConfig[v.point_Id] = {}
        end 
        self.mapPointConfig[v.point_Id] = v
    end
    return self.mapPointConfig
end  

function OLegendMapModule:getMapPointConfigById(id)
    self:getMapPointConfig()
    return self.mapPointConfig[id]
end 

function OLegendMapModule:setMapData(tbl) --地图点固定信息
   
    if tbl then --有数据  
      
       for _, v in pairs(tbl) do
            self.mapData[v.id] = v
       end
    end 
    
end  

function OLegendMapModule:getMPointData(id) 
    if not self.mapData[id] then 
        return {}
     end 

     return self.mapData[id]
end 
function OLegendMapModule:getMPointUnlockCondition(id)
    if not self.mapData[id] then 
        return {}
     end 

     return self.mapData[id].unlockCondition or {}
end 
function OLegendMapModule:getMPointStatus(id) --地图点固定信息
     if not self.mapData[id] then 
        return 2
     end 
    return  tonumber(self.mapData[id].status) 
end  

function OLegendMapModule:setMapUnlockData(tbl) --这个目前先扫没有 
    
end 

function OLegendMapModule:getMapUnlockConfig() --地图点解锁条件信息
    if self.mapUnlockConfig then 
        return self.mapUnlockConfig  
    end 
    self.mapUnlockConfig  =  {} 
    local subCfg = luaXmlController:getGroupByKey("luaxml_outland_map_unlock") or {}
    for _, v in pairs(subCfg) do
        self.mapUnlockConfig[v.id] = v
    end
    return self.mapUnlockConfig
end 

function OLegendMapModule:getMapUnlockConfigById(id)
    self:getMapUnlockConfig()
    return self.mapUnlockConfig[id]
end 

return OLegendMapModule
