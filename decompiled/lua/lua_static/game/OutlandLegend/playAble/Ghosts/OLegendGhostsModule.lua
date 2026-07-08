---- 异界传奇
local OLegendGhostsModule = class("OLegendGhostsModule")

function OLegendGhostsModule:ctor()

end

function OLegendGhostsModule:getOLegendGhostsBuildMap() 
    if  self.oland_ghosts_build_map then 
        return  self.oland_ghosts_build_map  
     end 

     local subCfg  = luaXmlController:getGroupByKey("luaxml_outland_ghosts_build") or {}

     self.oland_ghosts_build_map  = {}

     for _, v in pairs(subCfg) do 
        self.oland_ghosts_build_map[v.id] = v 
     end 

     return self.oland_ghosts_build_map
end 

--公共的资源 
function OLegendGhostsModule:getOLegendGhostsBuild() --地图点固定信息
    
    if  self.oland_ghosts_build then 
       return  self.oland_ghosts_build  

    end 
    
    self.oland_ghosts_build = {}

    local subCfg = self:getOLegendGhostsBuildMap()

    for _, v in pairs(subCfg) do 
       if not self.oland_ghosts_build[v.type] then 
            self.oland_ghosts_build[v.type] = {}
       end 
       table.insert(self.oland_ghosts_build[v.type],v)
    end 
    
    for _, v in pairs(self.oland_ghosts_build) do 
        table.sort(v,function (a, b)
            return tonumber(a.level) < tonumber(b.level)
        end)
    end 

     return  self.oland_ghosts_build  
end 


return OLegendGhostsModule
