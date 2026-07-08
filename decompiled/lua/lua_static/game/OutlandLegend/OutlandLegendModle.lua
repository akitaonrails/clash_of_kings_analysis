---- 异界传奇
local OutlandLegendModle = class("OutlandLegendModle")


function OutlandLegendModle:ctor()
   
end

function OutlandLegendModle:getOutlandLegendSetings() --地图点固定信息
    
    if  self.outland_settings  then 
       return  self.outland_settings  

    end 
    
    
    self.outland_settings = {}
    local subCfg = luaXmlController:getGroupByKey("luaxml_outland_settings") or {}
    for _, v in pairs(subCfg) do 
        self.outland_settings[v.name] = v
    end
  
    return self.outland_settings
end  

--默认地图缩放
function OutlandLegendModle:getSetings_mapScale()
    local data =  self:getOutlandLegendSetings().map_zoom
    local config = {}
    config.scale_max = tonumber(data.k2)
    config.scale_min = tonumber(data.k3)
    config.scale_curr = tonumber(data.k1)

    return config
end 


function OutlandLegendModle:getSetings_monsterEffectivenessLevel()
   
    
    if self.monsterEffectivenessLevel then 
        return  self.monsterEffectivenessLevel
    end 

    self.monsterEffectivenessLevel = {}

    local str =  self:getOutlandLegendSetings().monster_effectiveness_level.k1
    local colorStr =  self:getOutlandLegendSetings().monster_effectiveness_level.k2
    local colorArr = string.split(colorStr,"|")
    local arr = string.split(str,"|")
    
    for index = 1,#arr do 
      local data = {}
      local arr1 = string.split(arr[index],";")
      data.name = arr1[2]
      data.max =  tonumber(arr1[1]) 
      data.level = tonumber(arr1[3]) or 3
      local arr2 = string.split(colorArr[index],",")
      data.color = cc.c3b(tonumber(arr2[1]),tonumber(arr2[2]),tonumber(arr2[3]))
      table.insert(self.monsterEffectivenessLevel,data)
    end 
  
    for index = 1,#self.monsterEffectivenessLevel do 
      
      local  tmp = self.monsterEffectivenessLevel[index]
      if index == 1 then 
          tmp.min = 0
      else 
          tmp.min = self.monsterEffectivenessLevel[index -1].max
      end 
  
    end 
     
    return self.monsterEffectivenessLevel
end 


function OutlandLegendModle:getSetings_totalEffectivenessLevel()
    

    if self.totalEffectivenessLevel then 
        return  self.totalEffectivenessLevel
    end 
    self.totalEffectivenessLevel = {}

    local str =  self:getOutlandLegendSetings().total_effectiveness_level.k1
    local colorStr =  self:getOutlandLegendSetings().total_effectiveness_level.k2
    local bgStr =  self:getOutlandLegendSetings().total_effectiveness_level.k3
    local confirmationStr =  self:getOutlandLegendSetings().total_effectiveness_level.k4

    local arr = string.split(str,"|")
    local colorArr = string.split(colorStr,"|")
    local bgArr = string.split(bgStr,"|")
    local confirmationArr = string.split(confirmationStr,"|")


    for index = 1,#arr do 
      local data = {}
      local arr1 = string.split(arr[index],";")
      data.name = arr1[2]
      data.max =  tonumber(arr1[1]) 
      data.bg = bgArr[index]
      data.confirmation = tonumber(confirmationArr[index]) 
      local arr2 = string.split(colorArr[index],",")
      data.color = cc.c3b(tonumber(arr2[1]),tonumber(arr2[2]),tonumber(arr2[3]))
      table.insert(self.totalEffectivenessLevel,data)
    end 
  
    for index = 1,#self.totalEffectivenessLevel do 
      
      local  tmp = self.totalEffectivenessLevel[index]
      if index == 1 then 
          tmp.min = 0
      else 
          tmp.min = self.totalEffectivenessLevel[index -1].max
      end 
  
    end 
     

    return self.totalEffectivenessLevel
end 

function OutlandLegendModle:getSetings_action()

    if  self.action_config then 
        return self.action_config 
    end 

    self.action_config  = {}

    local data =  self:getOutlandLegendSetings().energy
    self.action_config.max = tonumber(data.k5) --行动最大值

    return  self.action_config
end 

function OutlandLegendModle:getSetings_default()

    if  self.default_config then 
        return self.default_config 
    end 

    self.default_config  = {}

    local data =  self:getOutlandLegendSetings().default
    self.default_config.initPoint = data.k2

    return  self.default_config
end 
--能量

function OutlandLegendModle:getSetings_effect_type()
    if  self.effect_type_config then 
        return self.effect_type_config 
    end 
     
    self.effect_type_config = {}
    local str =  self:getOutlandLegendSetings().effect_type.k1
    local arr = string.split(str,";")
    
    for  index = 1, #arr  do 
        self.effect_type_config[tostring(index)] = arr[index]
    end 
    
    return self.effect_type_config

end 

function OutlandLegendModle:getSetings_energy()
    if  self.energy_config then 
        return self.energy_config 
    end 
    local data =  self:getOutlandLegendSetings().energy
    self.energy_config  = {}
    self.energy_config.initial = tonumber(data.k1) --初始体力
    self.energy_config.consume = tonumber(data.k2) --基础消耗
    self.energy_config.max = tonumber(data.k3) --上限
    self.energy_config.recovery_time = tonumber(data.k4) --恢复时间 S

    return self.energy_config
end 

function OutlandLegendModle:getSetings_log()
    if self.log_config then 
        return self.log_config 
    end 
    local data =  self:getOutlandLegendSetings().log
    self.log_config  = {}
    self.log_config.maxTotal = tonumber(data.k2)
    self.log_config.pageSize = tonumber(data.k3)
    self.log_config.maxPage = tonumber(data.k4)

    return self.log_config
end


function OutlandLegendModle:getOutlandLegendTypeConfig() --地图点固定信息
    
    if  self.outland_type_config  then 
       return  self.outland_type_config  

    end 
    
    self.outland_type_config = {}
    local subCfg = luaXmlController:getGroupByKey("luaxml_outland_type") or {}
    for _, v in pairs(subCfg) do 
        self.outland_type_config[v.type] = v
    end
  
    return self.outland_type_config
end  


function OutlandLegendModle:getOutlandLegendMainConfig() --公共数据 开关
    
    if  self.outland_main_config  then 
       return  self.outland_main_config  

    end 
    
    self.outland_main_config = {}
    local config =  self:getOutlandLegendSetings().castle_level
    
    self.outland_main_config.open_main_city_level = tonumber(config.k1) or 4
    return self.outland_main_config
end  

function OutlandLegendModle:getOutlandLegendEndtime()
     
     if self.timeInfo then 
        return self.timeInfo
     end 
     
     local function getTime(strDate)
		--时间格式 2022-01-17-00-00
		-- os.time(table)得到格林尼治时间为1970.01.01-00：00：00时本时区的时间(北京为8点)到本时区table时刻，经过的秒数
	    local date = string.split(strDate,"-")
		local time = os.time({ year = tonumber(date[1]),  month =  tonumber(date[2]),  day = tonumber(date[3]), 
		hour =  tonumber(date[4] or 0), min =  tonumber(date[5] or 0), sec =  tonumber(date[6] or 0) })
		local zone = os.difftime(os.time(), os.time(os.date("!*t", os.time())))--时差
		return time + zone
	end

     local config =  self:getOutlandLegendSetings().endTime 
     if config and config.k1 and config.k1~="" then 
         self.timeInfo = {}
         self.timeInfo.endTime = getTime(config.k1)
         self.timeInfo.dialogId = config.k2
     end 
    
     return self.timeInfo
end 
-- 地图导航界面数据
function OutlandLegendModle:getOutlandNavigationConfig()
    
    if self.outland_navigation then 
       return self.outland_navigation   
    end 
    
    self.outland_navigation = {}
    local subCfg = luaXmlController:getGroupByKey("luaxml_outland_voyage") or {}
    local index = 1
    for key, value in pairs(subCfg) do 
        self.outland_navigation[index] = value
        index = index + 1
    end
    return self.outland_navigation
end  
return OutlandLegendModle
