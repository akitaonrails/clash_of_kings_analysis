-- 领主领地控制类，包含服务器协议与数据逻辑
local LordsTerritoryController = class("LordsTerritoryController")
local _LordsTerritoryController_ = _LordsTerritoryController_ or nil

---------------------- 1.征税界面信息协议 --------------------------------
local LordsTerritoryTaxInfoCommand = class("LordsTerritoryTaxInfoCommand", LuaCommandBase)
function LordsTerritoryTaxInfoCommand:create()
    local ret = LordsTerritoryTaxInfoCommand.new()
    ret:initWithName("allianceTax.data")
    return ret
end

function LordsTerritoryTaxInfoCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end

    CCSafeNotificationCenter:postNotification("MsgLordsTerritoryTaxInfoCommand", params)

    return true
end
----------------------------------------------------------------

-------------------------- 2.征税 --------------------------------
local LordsTerritoryTakeTaxCommand = class("LordsTerritoryTakeTaxCommand", LuaCommandBase)
function LordsTerritoryTakeTaxCommand:create(type)
    local ret = LordsTerritoryTakeTaxCommand.new()
    ret:initWithName("allianceTax.tax")
    ret:putParam("type", CCInteger:create(type))
    return ret
end

function LordsTerritoryTakeTaxCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end
    CCCommonUtilsForLua:call("flyHint", "", "", getLang("624519", tbl.num))

    CCSafeNotificationCenter:postNotification("MsgLordsTerritoryTakeTaxCommand", params)
    return true
end
----------------------------------------------------------------------

-------------------------- 3.建筑信息 --------------------------------
local LordsTerritoryBuildingInfoCommand = class("LordsTerritoryBuildingInfoCommand", LuaCommandBase)
function LordsTerritoryBuildingInfoCommand:create()
    local ret = LordsTerritoryBuildingInfoCommand.new()
    ret:initWithName("allianceNewBuilding.data")
    return ret
end

function LordsTerritoryBuildingInfoCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end

    CCSafeNotificationCenter:postNotification("MsgLordsTerritoryBuildingInfoCommand", params)
    return true
end
----------------------------------------------------------------------

-------------------------- 4.建筑升级 --------------------------------
local LordsTerritoryBuildingUpCommand = class("LordsTerritoryBuildingUpCommand", LuaCommandBase)
function LordsTerritoryBuildingUpCommand:create(group)
    local ret = LordsTerritoryBuildingUpCommand.new()
    ret:initWithName("allianceNewBuilding.upgrade")
    ret:putParam("group", CCInteger:create(group))
    return ret
end

function LordsTerritoryBuildingUpCommand:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
    if (type(tbl) == "boolean") then
        return tbl
    end

    CCSafeNotificationCenter:postNotification("MsgLordsTerritoryRefreshBuildView")
    return true
end
----------------------------------------------------------------------

-----------------------------------------------------------------
function LordsTerritoryController.getInstance()
    if not _LordsTerritoryController_ then
        _LordsTerritoryController_ = LordsTerritoryController.new()
    end
    return _LordsTerritoryController_
end

function LordsTerritoryController:ctor()
    self.m_buildInfo = {}
end

function LordsTerritoryController:purge()
    self.m_buildInfo = nil
end

-- 征税界面信息
function LordsTerritoryController:requestTaxInfoData()
    local reqCmd = LordsTerritoryTaxInfoCommand:create()
    reqCmd:send()
end

-- 征税
function LordsTerritoryController:requestTakeTax(type)
    local reqCmd = LordsTerritoryTakeTaxCommand:create(type)
    reqCmd:send()
end

-- 建筑信息
function LordsTerritoryController:requestBuildingInfo()
    local reqCmd = LordsTerritoryBuildingInfoCommand:create()
    reqCmd:send()
end

-- 建筑升级
function LordsTerritoryController:requestBuildingUp(group)
    local reqCmd = LordsTerritoryBuildingUpCommand:create(group)
    reqCmd:send()
end

function LordsTerritoryController:setBuildInfo(info)
    self.m_buildInfo = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("alliance_building_new")
    if xmlData and info then
        for i=1, #info do 
            local per_data = info[i]
            for k,v in pairs(xmlData) do
                if atoi(v.position) == atoi(per_data.group)+1 then
                    per_data.id = v.id
                    per_data.name = v.name
                    per_data.des = v.des
                    per_data.des_text = v.des_text
                    per_data.icon = v.icon
                    per_data.bg_pic = v.bg_pic
                    per_data.show = v.show
                    per_data.lvpower = v.lvpower
                    per_data.lvpropadd = v.lvpropadd
                end
            end
        end    
        self.m_buildInfo = info
    end
end

function LordsTerritoryController:getEffectTotalNum(effTbl)
    local totalNum = 0
    if not table.isNilOrEmpty(effTbl) then
        for k, v in pairs(effTbl) do
            totalNum = totalNum + tonumber(v)
        end
    end
    return totalNum
end

function LordsTerritoryController:getEffectNumByLevel(lvpropadd, level)
    local effectNum = 0
    if lvpropadd ~="" then
        level = level + 1
        local proAddTbl = string.split(lvpropadd, "|")
        if level > 0 and level <= #proAddTbl then
            effectNum = tonumber(proAddTbl[level])
        end
    end
    return effectNum
end

function LordsTerritoryController:getPerLevelUpAddPower(powerStr, level)
    local addPower = 0
    if powerStr ~="" then
        local powerTbl = string.split(powerStr, "|")
        if level > 0 and level <= #powerTbl then
            addPower = tonumber(powerTbl[level])
        end
    end
    return addPower
end

function LordsTerritoryController:getMaxLevel(powerStr)
    local maxLevel = 1
    if powerStr ~="" then
        local powerTbl = string.split(powerStr, "|")
        maxLevel = #powerTbl - 1
    end
    return maxLevel
end

function LordsTerritoryController:getConditionData(condition)
    local conditionData = {}
    local buildId = math.floor(tonumber(condition)/100) * 100
    local needLv = tonumber(condition) % 100
    for i=1, #self.m_buildInfo do
        local one_build = self.m_buildInfo[i]
        if tonumber(one_build.id) == buildId then
            conditionData.id = one_build.id
            conditionData.name = one_build.name
            conditionData.needLv = needLv
            conditionData.nowLv = tonumber(one_build.level)
        end
    end
    return conditionData
end

function LordsTerritoryController:getAllianceBuildInfoByType(type)
    local allianceBuildInfo = {
        {pic="territory_building_lv1.png", name="115357"}, -- 0 联盟堡垒
        {pic="territory_warehouse0.png", name="115364"}, -- 1 联盟仓库
        {pic="territory_tower0.png", name="115582"}, -- 2 联盟箭塔
        {pic="", name=""}, -- 3 NONE
        {pic="UN.png", name="115947"}, -- 4 旗帜
        {pic="alliance_cannon.png", name="164147"}, -- 5 联盟大炮
        {pic="territory_resource_food.png", name="115373"}, -- 6 联盟超级矿
        {pic="territory_hospital0.png", name="4501000"}, -- 7 联盟医院
        {pic="1800.png", name="250000"}, -- 8 文明奇迹
        {pic="AT_build_shelter.png", name="624832"}, -- 9 庇护所
        {pic="AT_build_statue.png", name="624856"}, -- 10 联盟神像
    }
    return allianceBuildInfo[type+1]
end

return LordsTerritoryController
