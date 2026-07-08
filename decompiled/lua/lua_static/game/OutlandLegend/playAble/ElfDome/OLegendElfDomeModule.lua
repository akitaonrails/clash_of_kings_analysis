---- 异界传奇
local OLegendElfDomeModule = class("OLegendElfDomeModule")

function OLegendElfDomeModule:ctor()

end


function OLegendElfDomeModule:getElfDomeBuffMap() 
    if  self.oland_elfDome_buff_map then 
        return  self.oland_elfDome_buff_map  
     end 

     local subCfg  = luaXmlController:getGroupByKey("luaxml_outland_buff") or {}

     self.oland_elfDome_buff_map  = {}

     for _, v in pairs(subCfg) do 
        self.oland_elfDome_buff_map[v.id] = v 
     end 

     return self.oland_elfDome_buff_map
end 

return OLegendElfDomeModule
