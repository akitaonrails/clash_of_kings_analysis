--战技书 前端表处理
local BattleBookConfig = class('BattleBookConfig')

function BattleBookConfig:ctor()
end

function BattleBookConfig:getBaseConfigsByArmy(generation,armyType)
    armyType = tonumber(armyType)
    generation = tonumber(generation or 1)
    if not self.baseConfigs then
        self.baseConfigs = {}
    end
    if self.baseConfigs[generation] and  self.baseConfigs[generation][armyType] then
        return self.baseConfigs[generation][armyType]
    end
    local _xmlData = CCCommonUtilsForLua:getGroupByKey("tactics_book_base")
    for k,v in pairs(_xmlData or {}) do
         local generation = tonumber(v.generation)
         if not self.baseConfigs[generation] then
            self.baseConfigs[generation] = {}
         end
         local armyType =  tonumber(v.armyType)
         if not self.baseConfigs[generation][armyType] then
            self.baseConfigs[generation][armyType] = {}
         end
         local index = self:getBallIdx(generation, v.index)
         self.baseConfigs[generation][armyType][index] = v
    end
    return  self.baseConfigs[generation][armyType]
end

function BattleBookConfig:getBallIdx(generation, ballCfgIndex)
    local index = tonumber(ballCfgIndex)
    if tonumber(generation) > 1 then
       index = (index - (tonumber(generation) - 1) * 6) -- 6个球
    end
    return index
end

function BattleBookConfig:getUpConfigsByBaseId(baseId)
    if not self.upLvConfigs then
        self.upLvConfigs = {}
    end
    if  self.upLvConfigs[baseId] then
        return self.upLvConfigs[baseId]
    end
    local _xmlData = CCCommonUtilsForLua:getGroupByKey("tactics_book_up")
    for k,v in pairs(_xmlData or {}) do
       if not self.upLvConfigs[v.tacics_id] then
          self.upLvConfigs[v.tacics_id] = {}
       end
       self.upLvConfigs[v.tacics_id][tonumber(v.level)] = v
   end
   return self.upLvConfigs[baseId]
end
function BattleBookConfig:getUpConfigByLv(baseId,lv)
  
   local upGroup = self:getUpConfigsByBaseId(baseId)
   return upGroup[lv]
end

function BattleBookConfig:getEffectConfig(upConfig,wearType)
    if not upConfig then
        return
    end
    local BattleBookConst = require("game.BattleBook.BattleBookConst")
   
    local dialog =  wearType == BattleBookConst.WEARTYPE.ZHENFA and upConfig.a_dialog or upConfig.g_dialog
    dialog = dialog or upConfig.g_dialog
    local value = wearType == BattleBookConst.WEARTYPE.ZHENFA and upConfig.a_value1 or upConfig.g_value1
    value = value or  upConfig.g_value1

    local valueCfgNum = tonumber(value)
    local dialogId = dialog
    dialog = wearType and getLang(dialog,unpack(string.split(value,","))) or getLang(dialog)
    local data = {}
    --进阶技能不读作用号加减号百分比，这些写在了dialog中
    if wearType then
        value = ""
        data = {dialog = dialog ,value = value}
    else
        local effectId = wearType == 1 and upConfig.g_effect or upConfig.a_effect
        effectId = effectId or upConfig.g_effect
        local effect = string.split(effectId,";")
        value = DataController.LuaEffectController:getEffectFormatStr(effect[1],value)

        data = {dialog = dialog ,value = value, dialogId = dialogId, valueCfgNum = valueCfgNum, effect=effect[1]}
    end
    return data
end

--<!-- k1=最大战技书数量 k2=激活需要itemId k3=激活需要数量 k4=激活后默认等级 k5=最后一个技能所在index  k6=英雄id k7=给的英雄碎片数量 k8=城堡等级限制 k9=扩充技能的代数 k10=战技书消耗itemId k11=战技书消耗的数量 k12=当开关用表示当前开启了第几代战技书扩充技能的版本控制-->
function BattleBookConfig:getMaxBooksNum()
    return tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config","tactics_book_config", "k1"))
end
function BattleBookConfig:getCreateBookItem()
    return tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config","tactics_book_config", "k2"))
end
function BattleBookConfig:getCreateBookUse()
    return tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config","tactics_book_config", "k3"))
end

function BattleBookConfig:getAdvanceIndex()
    return tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config","tactics_book_config", "k5"))
end
function BattleBookConfig:getGuideHeroConfig()
    local heroIds =  CCCommonUtilsForLua:call("getPropByIdGroup", "data_config","tactics_book_config", "k6")
    local num =  tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "data_config","tactics_book_config", "k7"))
    return string.split(heroIds,"|"),num
end
function BattleBookConfig:getOpenLevel()
    local k8 = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config","tactics_book_config", "k8")
    k8 = k8 == "" and 23 or tonumber(k8)
    return tonumber(k8)
end
-- 获取激活消耗通过战技代数
function BattleBookConfig:getActivateCfgByGeneration(generation)
    if not self.activateBookItemCfg then
        self.activateBookItemCfg = {}
    end
    if  self.activateBookItemCfg[generation] then
        return self.activateBookItemCfg[generation]
    end
    local activateStr = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config","tactics_book_config", "k9")
    local activateArr = string.split(activateStr,"|")
    local itemStr = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config","tactics_book_config", "k10")
    local itemArr = string.split(itemStr,"|")
    local useStr = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config","tactics_book_config", "k11")
    local useArr = string.split(useStr,"|")
    for index = 1, #activateArr do
        local generationIdx = tonumber(activateArr[index])
        if not self.activateBookItemCfg[generationIdx] then
            self.activateBookItemCfg[generationIdx] = {}
        end
        local itemData = {itemId = itemArr[index], use = tonumber(useArr[index]) }
        self.activateBookItemCfg[generationIdx] = itemData
    end
    return self.activateBookItemCfg[generation]
end
--战技书技能页书(最多几代)
function BattleBookConfig:getMaxGeneration()
    local max_generation = 1
    if self.bookGeneralArr then
        max_generation = tonumber(self.bookGeneralArr[#self.bookGeneralArr]) 
        return max_generation    
    end

    local activateStr = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config","tactics_book_config", "k9")
    if string.isNilOrEmpty(activateStr) == false then
        local activateArr = string.split(activateStr,"|")
        if not table.isNilOrEmpty(activateArr) then
            max_generation = tonumber(activateArr[#activateArr]) 
            self.bookGeneralArr = activateArr
        end
    end
    return max_generation
end
function BattleBookConfig:getBookTitleDesc(generation)
    local nameId = "362020"
    if generation > 1 then
        if self.bookTitleArr then
            nameId = tonumber(self.bookTitleArr[generation-1]) 
        else
            local titleStr = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config","tactics_book_config", "k13")
            if string.isNilOrEmpty(titleStr) == false then
                local titleArr = string.split(titleStr,"|")
                if not table.isNilOrEmpty(titleArr) then
                    nameId = tonumber(titleArr[generation-1]) 
                    self.bookTitleArr = titleArr
                end
            end
        end
    end
    return getLang(nameId)
end

return BattleBookConfig
