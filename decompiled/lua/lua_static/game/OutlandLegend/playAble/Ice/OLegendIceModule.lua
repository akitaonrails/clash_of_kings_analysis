---- 异界传奇
local OLegendIceModule = class("OLegendIceModule")

function OLegendIceModule:ctor()

end

function OLegendIceModule:getOLegendIceSection() 
    if  self.oland_iceSection then 
        return  self.oland_iceSection  
     end 

     local subCfg  = luaXmlController:getGroupByKey("luaxml_outland_Icefield") or {}
    --  ["56062901"] = {
	-- 	["bg_icon"] = "yiguilaixi_icon_08",
	-- 	["distance"] = "2;1,100",
	-- 	["id"] = "56062901",
	-- 	["name"] = "52902790",
	-- },
     self.oland_iceSection  = {}
    
     for _, v in pairs(subCfg) do 
        local data = {}
        data.bg_icon = v.bg_icon
        data.name = v.name
        
        local arr = string.split(v.distance,";")
        data.min = tonumber(arr[1])
        data.max = tonumber(arr[2])
        data.banner = v.banner
        data.level_name = v.level_name
        data.district_name = v.district_name
        if not self.oland_iceSection[v.type] then 
            self.oland_iceSection[v.type] = {}
        end 
        self.oland_iceSection[v.type][# self.oland_iceSection[v.type] + 1] = data

     end 
     
     for _,list in pairs(self.oland_iceSection) do 
        table.sort(list,function( data1, data2 )
            return data1.max < data2.max
        end)
     end 
   

     return self.oland_iceSection
end 




return OLegendIceModule
