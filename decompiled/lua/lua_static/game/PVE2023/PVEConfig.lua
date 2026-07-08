--PVE2023前端表解析
local PVEConfig = class("PVEConfig")

function PVEConfig:ctor()

end

function PVEConfig:create()
	local config = PVEConfig.new()
	return  config
end

--luaxml_pve_setting表
function PVEConfig:getSettingConfig(key)
   if not self.settingConfig then
       self.settingConfig = {}
       local xmlData = luaXmlController:getGroupByKey("luaxml_pve_setting")
       for k,v in pairs(xmlData) do
           local key = v.name
           if key then
              self.settingConfig[key] = v
           end
        end
    end
    return  self.settingConfig[key] or {}
end

 --luaxml_pve_monster表
function PVEConfig:getMonsterConfig(id)
    if not self.monsterConfig then
       self.monsterConfig = luaXmlController:getGroupByKey("luaxml_pve_monster")
    end
    return  self.monsterConfig[id] or {}
end

 --luaxml_pve_monster_base表
function PVEConfig:getBaseMonsterConfig(id)
    if not self.baseMonsterConfig then
       self.baseMonsterConfig = luaXmlController:getGroupByKey("luaxml_pve_monster_base")
    end
    return  self.baseMonsterConfig[id] or {}
end

--luaxml_pve_tag表
function PVEConfig:getTagConfig(id)
    if not self.tagConfig then
       self.tagConfig = luaXmlController:getGroupByKey("luaxml_pve_tag")
    end
    return  self.tagConfig[id] or {}
end

--luaxml_pve_carrier表
function PVEConfig:getCarrierConfig(id)
    if not self.carrierConfig then
       self.carrierConfig = luaXmlController:getGroupByKey("luaxml_pve_carrier")
    end
    return  self.carrierConfig[id] or {}
end
function PVEConfig:getCarrierConfigByType(type,level)
    if not self.carrierConfig then
        self.carrierConfig = luaXmlController:getGroupByKey("luaxml_pve_carrier")
     end
     for k,v in pairs(self.carrierConfig) do
        if v.type == type then
            if v.level and level and  v.level == level then
                return v
            end
         end
     end
end

--luaxml_pve_map_carrier_module
function PVEConfig:getCarrierModuleConfig(id)
    if not self.carrierModuleConfig then
       self.carrierModuleConfig = luaXmlController:getGroupByKey("luaxml_pve_map_carrier_module")
    end
    return  self.carrierModuleConfig[id] or {}
end

return PVEConfig
