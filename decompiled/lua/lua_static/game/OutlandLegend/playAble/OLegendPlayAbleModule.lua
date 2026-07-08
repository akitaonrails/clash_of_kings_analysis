---- 异界传奇
local OLegendPlayAbleModule = class("OLegendPlayAbleModule")

function OLegendPlayAbleModule:ctor()

    --监听消息
end

--公共的资源 
function OLegendPlayAbleModule:getOLegendPlayAbleSetings() --地图点固定信息
    
    if  self.outland_mini_settings  then 
       return  self.outland_mini_settings  

    end 
    
    
    self.outland_mini_settings = {}
    local subCfg = luaXmlController:getGroupByKey("luaxml_outland_mini_settings") or {}
    for _, v in pairs(subCfg) do 
        self.outland_mini_settings[v.name] = v
    end
  
    return self.outland_mini_settings
end 

function OLegendPlayAbleModule:getOLegendElfMistConfig()
    
    if  self.mistConfig   then 
        return  self.mistConfig 
     end 
    self.mistConfig = {}
    local config = self:getOLegendPlayAbleSetings().outland_mist
    self.mistConfig.gen = config.k1

    local enemys = string.split(config.k2,"|")
    self.mistConfig.enemys = {}
    for _ , v in pairs(enemys) do 
        local data = {} 
        local arr = string.split(v,";")
        data.enemyId = arr[1]
        data.level = tonumber(arr[2])
        self.mistConfig.enemys[#self.mistConfig.enemys + 1] = data 
    end 
    
    table.sort(self.mistConfig.enemys,function(a,b)
            return  a.level > b.level 
    end 
    )

    self.mistConfig.key = config.k3 

    self.mistConfig.pointId = config.k4

    return self.mistConfig
end 

function OLegendPlayAbleModule:getOLegendIceConfig()
    
    if  self.iceConfig   then 
        return  self.iceConfig 
     end 
    self.iceConfig = {}
    local config = self:getOLegendPlayAbleSetings().outland_icefield
    self.iceConfig.viewItems = string.split(config.k8,";")
    self.iceConfig.recommendedItems = string.split(config.k9,";")
    self.iceConfig.iceFieldTemperatureMax = tonumber(config.k1)
    self.iceConfig.temperatureDecay = tonumber(config.k2)
    self.iceConfig.startPoint = config.k6
    self.iceConfig.endPoint = config.k7
    self.iceConfig.returnPoint = config.k12

    
    self.iceConfig.rewardNums = {}
    
    local  arr = string.split(config.k10,"|")
     
    table.insert(self.iceConfig.rewardNums,0)
    
    for index = 1,#arr do 
        local str =  arr[1]
        local  data = string.split(str,";")
        table.insert(self.iceConfig.rewardNums,tonumber(data[2] or 0))
    end 
    return self.iceConfig
end 

function OLegendPlayAbleModule:getOLegendGhostsConfig()
    
    if  self.ghostConfig   then 
        return  self.ghostConfig 
     end 

    self.ghostConfig = {}
    local config = self:getOLegendPlayAbleSetings().outland_ghosts
    self.ghostConfig.buildingMax =  tonumber(config.k1)
    self.ghostConfig.fixItems = {}
    
     local  arr_k2 = string.split(config.k2,"|")
     for _,v in pairs(arr_k2) do 
        local arr = string.split(config.k2,";")
        local constItem = {}
        constItem.itemId = arr[1]
        constItem.count =  tonumber(arr[2]) 
        self.ghostConfig.fixItems[#self.ghostConfig.fixItems + 1] = constItem
     end 
     
    self.ghostConfig.stage = tonumber(config.k12)

    self.ghostConfig.stageView = {}

    local  arr_k11 = string.split(config.k11,"|")
    
    for  index = 1, #arr_k11 do 
        local k11_data = string.split(arr_k11[index],";")
        local data = {}
        data.stageType = tonumber(k11_data[3])
        data.stageNum = tonumber(k11_data[1])
        data.enemyId = k11_data[2]
        if not self.ghostConfig.stageView[tostring(data.stageType)] then 
            self.ghostConfig.stageView[tostring(data.stageType)] = {}
        end 
        table.insert(self.ghostConfig.stageView[tostring(data.stageType)],data)
    end 

    self.ghostConfig.proMax =  tonumber(config.k3)

    self.ghostConfig.viewItems = string.split(config.k6,";")
    
    return self.ghostConfig
end 


-- ["k10"] = "1002;1003;1005;1006",
-- 		["name"] = "outland_hide_seek",
-- 		["k3"] = "30",
-- 		["k2"] = "0;3;3;3;3",
-- 		["k1"] = "100;200;300;500;1000",
-- 		["k7"] = "56051103;56051104;56051105",
-- 		["k6"] = "3",
-- 		["k5"] = "0",
-- 		["k4"] = "1",
-- 		["k9"] = "500",
-- 		["k8"] = "0.005",
-- 		["id"] = "56057303",

function OLegendPlayAbleModule:getOLegendHideSeekConfig()
    
    if  self.hideConfig   then 
        return  self.hideConfig 
     end 

    self.hideConfig = {}
    local config = self:getOLegendPlayAbleSetings().outland_hide_seek
    
     local arr_k1 = string.split(config.k1,";")
     self.hideConfig.scores = {}
     self.hideConfig.scores_max = tonumber(arr_k1[#arr_k1])
     self.hideConfig.scores_sign = {}
     for index =1, #arr_k1 - 1 do 
        self.hideConfig.scores_sign[#self.hideConfig.scores_sign + 1] = tonumber(arr_k1[index])
     end 
     for index = #arr_k1,1,-1 do 
        local data = {}
        data.min = tonumber(arr_k1[index - 1] or  0) 
        data.max = tonumber(arr_k1[index])
        self.hideConfig.scores[#self.hideConfig.scores + 1] = data
     end 
     
    self.hideConfig.pointArr = string.split(config.k10,";")
    
    return self.hideConfig
end 

function OLegendPlayAbleModule:getOLegendElfDomeConfig()
    if  self.elfDomeConfig   then 
        return  self.elfDomeConfig 
    end 

    self.elfDomeConfig = {}
    local config = self:getOLegendPlayAbleSetings().outland_dome

    self.elfDomeConfig.doorKey = config.k1
     
    self.elfDomeConfig.recommends = {}
    local arr = string.split(config.k13,"|")

    for _,v  in pairs(arr) do 
        local arr2 =  string.split(v,",")
        self.elfDomeConfig.recommends[arr2[1]] = arr2[2]
    end 
     
    self.elfDomeConfig.buffList = string.split(config.k12,"|")
   
    return self.elfDomeConfig
end 


function OLegendPlayAbleModule:getOLegendZombiesConfig()
    if  self.zombiesConfig   then 
        return  self.zombiesConfig 
    end 

    self.zombiesConfig = {}
    local config = self:getOLegendPlayAbleSetings().outland_zombies
    
    local arr_k1 = string.split(config.k1,";")
    self.zombiesConfig.redProViewNum = tonumber(arr_k1[1]) 
    
    local arr_k2 = string.split(config.k2,"|")
    self.zombiesConfig.fixItems = {} 

    self.zombiesConfig.fixNum = tonumber(config.k3) 

    for index = 1, #arr_k2 do 
        local item =  string.split(arr_k2[index],";") 
        
        local data = {}
        data.itemId = item[1]
        data.consume = tonumber(item[2])
        self.zombiesConfig.fixItems[#self.zombiesConfig.fixItems + 1] = data
    end 
    
    self.zombiesConfig.recommendItems = config.k9
    
    return self.zombiesConfig
end 

function OLegendPlayAbleModule:getOLegendMoonConfig()
    if  self.moonConfig   then 
        return  self.moonConfig 
    end 

    self.moonConfig = {}
    local config = self:getOLegendPlayAbleSetings().moonlight
    
    self.moonConfig.originalEnergy = tonumber(config.k1) 
    
    self.moonConfig.originalMax = tonumber(config.k2) 

    local arr_k3 = string.split(config.k3,"|")
    self.moonConfig.upgradeItem = {}
    for index = 1, #arr_k3 do 
        local item =  string.split(arr_k3[index],";") 
        local data = {}
        data.itemId = item[1]
        data.consume = tonumber(item[2])
        self.moonConfig.upgradeItem[#self.moonConfig.upgradeItem + 1] = data
    end 

    local arr_4 = string.split(config.k4,"|")
    self.moonConfig.upgradeMax = {}
    for index = 1, #arr_4 do
        local value =  tonumber(arr_4[index])
        self.moonConfig.upgradeMax[#self.moonConfig.upgradeMax + 1] = value
    end
    self.moonConfig.energyLimit = tonumber(config.k9)

    self.moonConfig.upgradeItemid = config.k10

    self.moonConfig.spineLimit = tonumber(config.k11)
    
    return self.moonConfig
end 

function OLegendPlayAbleModule:getOLegendDreamConfig()
    if  self.dreamConfig  then 
        return  self.dreamConfig 
    end 

    self.dreamConfig = {}
    local config = self:getOLegendPlayAbleSetings().dream
    
    local arr_k6 = string.split(config.k6,"|")
    self.dreamConfig.leftMonsterInfo = {}
    self.dreamConfig.rightMonsterInfo = {}

    for index = 1, #arr_k6 do 
        local item =  string.split(arr_k6[index],",") 
        local data = {}
        data.monsterId = item[1]
        data.monsterNum = tonumber(item[2])
        data.monsterType = tonumber(item[3])
        data.monsterSort = tonumber(item[4])
        if data.monsterType == 1 then
            self.dreamConfig.leftMonsterInfo[#self.dreamConfig.leftMonsterInfo + 1] = data
        else
            self.dreamConfig.rightMonsterInfo[#self.dreamConfig.rightMonsterInfo + 1] = data
        end
    end
    table.sort(self.dreamConfig.leftMonsterInfo, function(a,b) 
        return a.monsterSort < b.monsterSort
    end)
    table.sort(self.dreamConfig.rightMonsterInfo, function(a,b) 
        return a.monsterSort < b.monsterSort
    end)
    
    local arr_k8 = string.split(config.k8,"|")
    self.dreamConfig.descArr = arr_k8

    self.dreamConfig.gen = config.k9

    return self.dreamConfig
end 

-- 冰河口岸
function OLegendPlayAbleModule:getGlacierPortConfig()
    if  self.glacierPortConfig   then 
        return  self.glacierPortConfig 
    end 

    self.glacierPortConfig = {}
    local config = self:getOLegendPlayAbleSetings().outland_glacierPort
    
    self.glacierPortConfig.fixCount = tonumber(config.k1) -- 修理次数
    local buildsCost = string.split(config.k2,";") -- 建造消耗
    self.glacierPortConfig.buildsCostId = buildsCost[1]
    self.glacierPortConfig.buildsCostNum = tonumber(buildsCost[2])
    local battleCost = string.split(config.k3,";") -- 战斗消耗
    self.glacierPortConfig.battleCostId = battleCost[1]
    self.glacierPortConfig.battleCostNum = tonumber(battleCost[2])
    self.glacierPortConfig.gen = config.k4 -- 新地图解锁道具

    local enemys = string.split(config.k5,"|") -- 怪物组
    self.glacierPortConfig.enemys = {}
    for _ , v in pairs(enemys) do 
        local data = {} 
        local arr = string.split(v,";")
        data.groupId = arr[1]
        data.count = tonumber(arr[2])
        self.glacierPortConfig.enemys[#self.glacierPortConfig.enemys + 1] = data 
    end 
    
    self.glacierPortConfig.monsterIcon = string.split(config.k6,"|") -- 怪物图标
    self.glacierPortConfig.itemList = string.split(config.k7,";") -- 道具列表
    self.glacierPortConfig.shipFixArr = string.split(config.k8,";") -- 飞船修理阶段
    self.glacierPortConfig.gotoPointId = config.k9 -- 出航前往的地点


    return self.glacierPortConfig
end 

-- 季风群岛 长弓部落
function OLegendPlayAbleModule:getIslandsBowConfig()
    if  self.islandsBowConfig   then 
        return  self.islandsBowConfig 
    end 

    self.islandsBowConfig = {}
    local config = self:getOLegendPlayAbleSetings().outland_islands_bow

    self.islandsBowConfig.gen = config.k1
    local enemys = string.split(config.k2,"|")
    self.islandsBowConfig.enemys = {}
    for _ , v in pairs(enemys) do 
        local data = {} 
        local arr = string.split(v,";")
        data.enemyId = arr[1]
        data.level = tonumber(arr[2])
        self.islandsBowConfig.enemys[#self.islandsBowConfig.enemys + 1] = data 
    end 
    table.sort(self.islandsBowConfig.enemys,function(a,b)
            return  a.level > b.level 
    end 
    )
    self.islandsBowConfig.key = config.k3 
    self.islandsBowConfig.pointId = config.k4
    return self.islandsBowConfig
end 
-- 季风群岛 长矛部落
function OLegendPlayAbleModule:getIslandsSpearConfig()
    if  self.islandsSpearConfig   then 
        return  self.islandsSpearConfig 
    end 

    self.islandsSpearConfig = {}
    local config = self:getOLegendPlayAbleSetings().outland_islands_spear
    
    self.islandsSpearConfig.gen = config.k1
    local enemys = string.split(config.k2,"|")
    self.islandsSpearConfig.enemys = {}
    for _ , v in pairs(enemys) do 
        local data = {} 
        local arr = string.split(v,";")
        data.enemyId = arr[1]
        data.level = tonumber(arr[2])
        self.islandsSpearConfig.enemys[#self.islandsSpearConfig.enemys + 1] = data 
    end 
    table.sort(self.islandsSpearConfig.enemys,function(a,b)
            return  a.level > b.level 
    end 
    )
    self.islandsSpearConfig.key = config.k3 
    self.islandsSpearConfig.pointId = config.k4
    return self.islandsSpearConfig
end 
-- 季风群岛 弯刀部落
function OLegendPlayAbleModule:getIslandsSwordConfig()
    if  self.islandsSwordConfig   then 
        return  self.islandsSwordConfig 
    end 

    self.islandsSwordConfig = {}
    local config = self:getOLegendPlayAbleSetings().outland_islands_sword
    
    self.islandsSwordConfig.gen = config.k1
    local enemys = string.split(config.k2,"|")
    self.islandsSwordConfig.enemys = {}
    for _ , v in pairs(enemys) do 
        local data = {} 
        local arr = string.split(v,";")
        data.enemyId = arr[1]
        data.level = tonumber(arr[2])
        self.islandsSwordConfig.enemys[#self.islandsSwordConfig.enemys + 1] = data 
    end 
    table.sort(self.islandsSwordConfig.enemys,function(a,b)
            return  a.level > b.level 
    end 
    )
    self.islandsSwordConfig.key = config.k3 
    self.islandsSwordConfig.pointId = config.k4
    return self.islandsSwordConfig
end 

return OLegendPlayAbleModule
