--@Description: 建筑扩建数据控制类,初始化不要做太多事情，每打开一个扩建界面再去请求和解析数据，暂不缓存任何数据
--@Author: HanXiaoQiang
--@Date: 2019-07-15 17:01:22

local ExtensionDataController = class("ExtensionDataController")
local _ExtensionDataController = _ExtensionDataController or nil

local EFFECT_NUM_FOOD_OUTPUT = 3104  --城内粮食产量定值
local EFFECT_NUM_WOOD_OUTPUT = 3105  --城内木材产量定值
local EFFECT_NUM_IRON_OUTPUT = 3106  --城内铁矿产量定值
local EFFECT_NUM_STONE_OUTPUT = 3107  --城内秘银产量定值

local EFFECT_NUM_FOOD_STRRAGE = 4810  --粮食容量
local EFFECT_NUM_WOOD_STRRAGE = 4811 --木材容量
local EFFECT_NUM_IRON_STRRAGE = 4812 --铁矿容量
local EFFECT_NUM_STONE_STRRAGE = 4813 --秘银容量

local FUN_BUILD_STONE =  412000
local FUN_BUILD_WOOD = 413000
local FUN_BUILD_IRON = 414000
local FUN_BUILD_FOOD = 415000
local FUN_BUILD_SCIENCESTONE  = 437000 -- 科研石产出建筑

local BuildType2EffectNumTbl = {
    [FUN_BUILD_STONE] = {{EFFECT_NUM_STONE_OUTPUT}, {EFFECT_NUM_STONE_STRRAGE}},
    [FUN_BUILD_WOOD] = {{EFFECT_NUM_WOOD_OUTPUT}, {EFFECT_NUM_WOOD_STRRAGE}},
    [FUN_BUILD_IRON] = {{EFFECT_NUM_IRON_OUTPUT}, {EFFECT_NUM_IRON_STRRAGE}},
    [FUN_BUILD_FOOD] = {{EFFECT_NUM_FOOD_OUTPUT}, {EFFECT_NUM_FOOD_STRRAGE}},
}

--扩建数据Model
local ExtensionInfo = Drequire("game.buildExtension.ExtensionInfo")
local ExtensionCommandManager = Drequire("game.buildExtension.ExtensionCommandManager")
--隐藏属性
local ExtraPropData = CCCommonUtilsForLua:getGroupByKey("xcj_building_extra_effect")

function ExtensionDataController.getInstance()
    if not _ExtensionDataController then
        _ExtensionDataController = ExtensionDataController.new()
    end
    return _ExtensionDataController
end

function ExtensionDataController:ctor()
    --最近一次请求的建筑信息，考虑到建筑数量大，暂时不缓存所有建筑
    self.currentBuildInfo = {}
    self.currentBuildingType = {}
    self.ResourceFiledBuff = {}--四大资源田提供的产量/容量数值(非作用号)
end

function ExtensionDataController:fireEventRefByKey(key,dict)
    if not key or (not dict) then
        return
    end
    if key == "resource" then
        self:getResourceFieldValues(dict)		
    end
end

--请求建筑数据
function ExtensionDataController:reqBuildInfoByUuid(buildUuid)    
    if buildUuid ~= "" then
        ExtensionCommandManager:getBuildExtensionInfo(buildUuid)
    end
end
--解析建筑所有部件数据(如果一个建筑有多个部件，不要在这里更新单个部件，否则其他部件信息会被刷没)
function ExtensionDataController:responseBuildTotalInfo(tbl)
    self.currentBuildInfo = {}
    self.currentBuildingType = {}
    -- dump(tbl,"hxq ExtensionDataController:responseBuildTotalInfo tbl is ")
    local uuid = tbl.infoDic.uuid
    local buildInfo = FunBuildController:call("getFunBuildInfoByUuid", uuid)
    local buildKey
    if buildInfo then
        buildKey = tostring(buildInfo:getProperty("itemId"))
    end
    --扩建信息
    for k,v in pairs(tbl.extensions or {}) do
        local type = v.type
        local itemId
        if v.id then --1级到最大等级
            itemId = v.id          
        elseif v.next_id then --0级
            itemId = v.next_id
        end
        local completeTime = tonumber(v.completeTime)/1000 or 0
        if itemId then
            local info = ExtensionInfo.new({itemId=itemId,buildKey=buildKey,type=type})
            info:setServerData(v)
            if nil == self.currentBuildInfo[buildKey] then
                self.currentBuildInfo[buildKey] = {}
            end
            self.currentBuildInfo[buildKey][type] = info
            if completeTime > getTimeStamp() then
                self.currentBuildingType[buildKey] = type
            end
        end
    end
    CCSafeNotificationCenter:postNotification("msg.ExtensionMainView.refreshView")
end

--获取建筑所有部件信息
function ExtensionDataController:getBuildExtensionInfo(buildId)
    return self.currentBuildInfo[buildId]
end

--获取某一部位的信息
function ExtensionDataController:getExtensionInfoByIdType(buildId,type)
    if self.currentBuildInfo[buildId] then   
        return self.currentBuildInfo[buildId][type]
    end
end

--请求升级扩建
function ExtensionDataController:reqLevelUpByUuidAndType(buildUuid,type,buildType)
    if buildType == 1 then
        ExtensionCommandManager:doNormalBuildAction(buildUuid,type)
    elseif buildType == 2 then
        ExtensionCommandManager:doFinishBuildActionByGold(buildUuid,type)
    --一键加速建造TODO
    end
end

--升级扩建返回
function ExtensionDataController:responseLevelUpData(tbl)
    --同步部件信息
    local uuid = tbl.infoDic.uuid
    local buildInfo = FunBuildController:call("getFunBuildInfoByUuid", uuid)
    local buildKey
    if buildInfo then
        buildKey = tostring(buildInfo:getProperty("itemId"))
    end
    for k,v in pairs(tbl.extensions or {}) do
        local type = v.type
        local itemId
        if v.id then --1级到最大等级
            itemId = v.id          
        elseif v.next_id then --0级
            itemId = v.next_id
        end
        local completeTime = tonumber(v.completeTime)/1000 or 0
        if itemId then
            local info = ExtensionInfo.new({itemId=itemId,buildKey=buildKey,type=type})
            info:setServerData(v)
            if nil == self.currentBuildInfo[buildKey] then
                self.currentBuildInfo[buildKey] = {}
            end
            self.currentBuildInfo[buildKey][type] = info
            if completeTime > getTimeStamp() then
                self.currentBuildingType[buildKey] = type
            end
        end
    end
    CCSafeNotificationCenter:postNotification("msg.ExtensionMainView.refreshView")
    --判断使用加速
    local build_type = tbl.build_type
    if build_type == 1 then --普通类型
        self:checkSpeedUp(buildKey)
    end
end
--buildKey建筑itemId
function ExtensionDataController:checkSpeedUp(buildKey)
    --弹加速道具
    local type = self.currentBuildingType[buildKey]
    local buildInfo = self.currentBuildInfo[buildKey][type]
    if not buildInfo then
        return
    end
    local multySpeedType = 11
    local time = tonumber(buildInfo.data.completeTime)/1000-getTimeStamp()
    time = math.ceil(time)
    if isUseMultySpeedOpen(multySpeedType, time) then
        local view = Drequire("game.CommonPopup.UseMultySpeedView"):create(tostring(multySpeedType), tostring(time))
        if view then
            PopupViewController:addPopupView(view)
        end
    end
end

--扩建中加速
function ExtensionDataController:goodsSpeedUpExtension(buildUuid,type,goodsStr)
    ExtensionCommandManager:goodsSpeedUpExtension(buildUuid,type,goodsStr)
end

function ExtensionDataController:goldSpeedUpExtension(buildUuid,type)
    ExtensionCommandManager:goldSpeedUpExtension(buildUuid,type)
end

--同步加速后数据
function ExtensionDataController:syncExtensionData(params)
    CCSafeNotificationCenter:postNotification("msg.extension.time.update")
end

--判断当前建筑是否有部件正在扩建
function ExtensionDataController:checkBuildingType(buildKey)
    return self.currentBuildingType[buildKey]
end

--请求改造协议
function ExtensionDataController:reqExtensionRenovation(buildUuid,type,res_type)
    ExtensionCommandManager:renovationExtensionPart(buildUuid,type,res_type)
end

--解析改造返回信息
function ExtensionDataController:parseExtensionRenovation(tbl)
    -- dump(tbl,"hxq ExtensionDataController:parseExtensionRenovation tbl is ")
    --同步部件信息
    local uuid = tbl.infoDic.uuid
    local buildInfo = FunBuildController:call("getFunBuildInfoByUuid", uuid)
    local buildKey
    if buildInfo then
        buildKey = tostring(buildInfo:getProperty("itemId"))
    end
    local type = tostring(tbl.infoDic.type)
    local multiple = ""
    if buildKey then
        local info = self:getExtensionInfoByIdType(buildKey,type)
        local old_process = tonumber(info:getRenovationProp("process")) or 0
        local old_stage = info:getRenovationProp("stage")
        multiple = info:getRenovationProp("crit_value") or ""
        info:parseRenovation(tbl.reconstruction)
        local new_process = tonumber(info:getRenovationProp("process")) or 0
        local new_stage = info:getRenovationProp("stage")
        if old_stage == new_stage and old_process ~= new_process then
            CCSafeNotificationCenter:postNotification("msg.ExtensionMainView.flyHint",CCInteger:create(new_process - old_process))
        end
    end
    --暴击的通知，策划取消暴击效果
    -- if tbl.is_crit == "1" and multiple ~= "" then
        -- CCSafeNotificationCenter:postNotification("msg.ExtensionMainView.crit",CCString:create(multiple))        
    -- end

    CCSafeNotificationCenter:postNotification("msg.ExtensionMainView.refreshView")
end

--隐藏属性 1是否已激活/2是否显示
function ExtensionDataController:isBuildExtraPropActivity(buildKey,type)
    if not type then
        type = 1
    end
    local extensionInfo = self:getBuildExtensionInfo(buildKey)
    if not extensionInfo then
        return false
    end
    for k,v in pairs(extensionInfo) do
        if type == 1 then
            if not v:checkExtraStageOK(type) then --有一个不达标就不通过
                return false
            end            
        else
            if v:checkExtraStageOK(type) then --有一个达标就通过
                return true                
            end
        end
    end
    return type == 1
end

function ExtensionDataController:getExtraBuffStrByKey(buildKey)
    if not buildKey then
        return ""
    end
    local buildInfo = FunBuildController:call("getFunbuildForLua", tonumber(buildKey))
    if not buildInfo then
        return ""
    end
    local buildType = tostring(buildInfo:getProperty("type"))
    for k,v in pairs(ExtraPropData) do
        if v.buildingId == buildType then
            local dialog = v.Dialog            
            local valueType = v.values_type
            local value = valueType == "1" and string.format("%.2f%%",v.values) or v.values
            return getLang(dialog,value),tonumber(v.need_stage)            
        end
    end
end

--获取隐藏属性相关信息
function ExtensionDataController:getExtraPropByIdAndKey(buildKey,para)
    if not buildKey then
        return ""
    end
    local buildInfo = FunBuildController:call("getFunbuildForLua", tonumber(buildKey))
    if not buildInfo then
        return ""
    end
    local buildType = tostring(buildInfo:getProperty("type"))
    for k,v in pairs(ExtraPropData) do
        if v.buildingId == buildType then
            return v[para]
        end
    end
end

--检查该建筑的扩建功能是否开启
function ExtensionDataController:checkBuildExtensionIsOpen(buildKey)
    local mainCityLv = FunBuildController:call("getMainCityLv")
    if mainCityLv < 15 then
        return false
    end
    --总开关
    if not buildKey or (not CCCommonUtilsForLua:isFunOpenByKey("building_new"))then
        return false
    end
    local buildInfo = FunBuildController:call("getFunbuildForLua", tonumber(buildKey))
    if not buildInfo then
        return false
    end
    --建筑等级15解锁
    local build_level = buildInfo:getProperty("level")
    if build_level < 15 then
        return false
    end
    local buildType = tostring(buildInfo:getProperty("type"))
    local extensionFunData = CCCommonUtilsForLua:getGroupByKey("xcj_building_open")
    for _,v in pairs(extensionFunData) do
        if v.building_ID == buildType then
            return v.open == "1"
        end
    end
    return false
end

--请求资源田作用数值
function ExtensionDataController:reqResourceEffectInfo()
    ExtensionCommandManager:reqExtensionResourceEffInfo()
end

--改造重置
function ExtensionDataController:doRenovationReset(buildUuid, type)
    ExtensionCommandManager:doRenovationReset(buildUuid, type)
end

--push资源田扩建作用数值
function ExtensionDataController:onPushResourceValues(tbl)
    -- dump(tbl,"hxq ExtensionDataController:onPushResourceValues")
    if tbl then
        for buildUuid,values in pairs(tbl) do
            if not self.ResourceFiledBuff[buildUuid] then
                self.ResourceFiledBuff[buildUuid] = values
            else
                for k,v in pairs(values) do
                    self.ResourceFiledBuff[buildUuid][k] = v
                end
            end
        end
    end
    -- dump(self.ResourceFiledBuff,"hxq self.ResourceFiledBuff is ")
end

--计算资源田增加的定值
function ExtensionDataController:getResourceFieldValues(dict)
    if not dict:objectForKey("uuid") then
        return
    end
    local buildUuid = dict:valueForKey("uuid"):getCString()
    local buildType = dict:valueForKey("buildType"):getCString()
    if self.ResourceFiledBuff[buildUuid] then
        local valueInfo = self.ResourceFiledBuff[buildUuid]
        local effTbl = BuildType2EffectNumTbl[tonumber(buildType)]
        local addOutPut = 0
        local addStorage = 0        
        if effTbl then
            local effOutPut = effTbl[1] --产量作用号
            local effStorage = effTbl[2] --存量作用号
            for k,v in pairs(effOutPut or {}) do
                addOutPut = addOutPut + (tonumber(valueInfo[tostring(v)]) or 0)
            end

            for k,v in pairs(effStorage or {}) do
                addStorage = addStorage + (tonumber(valueInfo[tostring(v)]) or 0)
            end
        end
        -- dump(addOutPut,"hxq addOutPut is ")
        -- dump(addStorage,"hxq addStorage is ")
        dict:setObject(CCString:create(addOutPut),"addOutPut")
        dict:setObject(CCString:create(addStorage),"addStorage")
    end
end

--计算资源田增加的定值
function ExtensionDataController:getResourceFieldValuesForLua(uuid,buildType)
    if not uuid then
        return
    end
    local buildUuid = uuid
    local buildType = buildType
    if self.ResourceFiledBuff[buildUuid] then
        local valueInfo = self.ResourceFiledBuff[buildUuid]
        local effTbl = BuildType2EffectNumTbl[tonumber(buildType)]
        local addOutPut = 0
        local addStorage = 0        
        if effTbl then
            local effOutPut = effTbl[1] --产量作用号
            local effStorage = effTbl[2] --存量作用号
            for k,v in pairs(effOutPut or {}) do
                addOutPut = addOutPut + (tonumber(valueInfo[tostring(v)]) or 0)
            end

            for k,v in pairs(effStorage or {}) do
                addStorage = addStorage + (tonumber(valueInfo[tostring(v)]) or 0)
            end
        end
        return addOutPut,addStorage
    end
    return 0,0
end

--@desc:打开扩建主界面
function ExtensionDataController:openMainView(buildKey)
    if isCrossServerNow() then
        LuaController:flyHint("","",getLang("137705"))
        return
    end
    local view = Drequire("game.buildExtension.ExtensionMainView"):create(buildKey)
    if view then
        PopupViewController:addPopupInView(view)
    end
end

function ExtensionDataController:purge()
    --最近一次请求的建筑信息，考虑到建筑数量大，暂时不缓存所有建筑
    self.currentBuildInfo = {}
    self.currentBuildingType = {}    
    self.ResourceFiledBuff = {}--四大资源田提供的产量/容量数值(非作用号)
end

return ExtensionDataController