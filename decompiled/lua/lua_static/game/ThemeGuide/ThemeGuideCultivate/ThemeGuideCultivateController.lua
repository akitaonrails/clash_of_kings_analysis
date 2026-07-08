-- @Author: yanwei
-- @Date: 2022-02-21 11:17:50
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-02-21 11:17:50
-- PVE 控制类
local ThemeGuideCultivateController = class('ThemeGuideCultivateController')

local instance = nil

function ThemeGuideCultivateController:getInstance()
    if not instance then
        instance = ThemeGuideCultivateController.new()
        guiCommonGlobal.controllerAutoPurge(instance)
        instance:init()
    end
    return instance
end

function ThemeGuideCultivateController:purge()
    instance = nil
end

function ThemeGuideCultivateController:ctor()
    
    self:initLuaXmlData()
end


function ThemeGuideCultivateController:init()
     
  

end


function ThemeGuideCultivateController:initLuaXmlData()
    self.cultivateTbl = {}
    self.xml_theme_pve_level = luaXmlController:getGroupByKey("luaxml_activity_theme_pve_level")

    for k,v in pairs(self.xml_theme_pve_level) do
       
        if  not self.cultivateTbl[v.type] then
            -- body
            self.cultivateTbl[v.type] = {}
            self.cultivateTbl[v.type].maxLevel = 0
        end
        
        
        self.cultivateTbl[v.type][v.level] = v
        if self.cultivateTbl[v.type].maxLevel  < tonumber(v.level) then
            -- body
            self.cultivateTbl[v.type].maxLevel = tonumber(v.level)
        end
    end 
    
  --  dump(self.cultivateTbl," self.cultivateTbl")
    -- body
end
function ThemeGuideCultivateController:updateCultivate(tbl)
    -- body
end

function ThemeGuideCultivateController:getPropertyMaxLevel(type)
    -- body
   
    return self.cultivateTbl[type].maxLevel
end
function ThemeGuideCultivateController:getProperty(type,level)
    -- body
    local  _type = tostring(type)
    local  _level = tostring(level)
    return self.cultivateTbl[_type][_level] , self.cultivateTbl[_type].maxLevel
end


function ThemeGuideCultivateController:getPropertyTbl()
    -- body
    return self.cultivateTbl
end

function ThemeGuideCultivateController:getPropertyMaxLevel(type)
    -- body
    return self.cultivateTbl[type].maxLevel

end


function ThemeGuideCultivateController:isOpen()
     return true
end


function ThemeGuideCultivateController:updateCultivatedata(tbl)
    -- body
    self.config = tbl
end

function ThemeGuideCultivateController:isVisibleRed()
   
    if not self.config then  return false end
   
    local isVisible = false
    for  k,v in pairs(self.config) do

        local maxLevel  = self:getPropertyMaxLevel(v.type)
        if tonumber(maxLevel) ~= tonumber(v.level) then
            local nextConfig  = self:getProperty(v.type,tonumber(v.level) + 1)

            if nextConfig then
                
                local  isVisbile1 = true 
                local  consumeTbl = string.split(nextConfig.consume,"|") 
                for  key,vale  in pairs(consumeTbl) do
                    local consume = string.split(vale,";")
                    local toolInfo = ToolController:call("getToolInfoForLua", tonumber(consume[1]))
                    local count = 0
                    if toolInfo then
                        count = toolInfo:call("getCNT")
                    end 
                
                    if tonumber(count) <  tonumber(consume[2]) then
                        
                        isVisbile1 = false 
                        break
                    end
                end

                if isVisbile1 then
                    -- body
                    isVisible = true 
                end
            end 
           
            
        end 

    end

    return isVisible
end

function ThemeGuideCultivateController:getCultivateData()
    -- body
     return self.config
end

function ThemeGuideCultivateController:requestCultivatedata()
    -- body
   
    utils.requestServer('theme_pve.cultivate_data', 
    {}, nil, function ( tbl )
      self:updateCultivatedata(tbl.data)
      gNotifierCenter:trigger("MSG_CULTIVATE_UPDATE")
    end ,nil)
end


function ThemeGuideCultivateController:requestCultivateUp(type)
    -- body
    utils.requestServer('theme_pve.cultivate_up', 
    {{"type",CCInteger:create(type)}}, nil, function ( tbl )
        self:updateCultivatedata(tbl.data)
        local ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
        ThemeGuideCtl:requestThemenPower()
        gNotifierCenter:trigger("MSG_CULTIVATE_UP_LEVEL")
    end ,nil)
end


function ThemeGuideCultivateController:openView(id) 
    -- body
    local view = Drequire("game.ThemeGuide.ThemeGuideCultivate.ThemeGuideCultivateView"):create(id)
    PopupViewController:addPopupInView(view)
    self:requestCultivatedata()
end

return ThemeGuideCultivateController