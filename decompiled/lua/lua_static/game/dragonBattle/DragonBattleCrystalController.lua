-- 巨龙晶矿
local DragonBattleCrystalController = class("DragonBattleCrystalController")
local _instance = _instance or nil
local DragonBattleS13Controller =  require("game.dragonBattle.S13.DragonBattleS13Controller")

function DragonBattleCrystalController.getInstance()
    if not _instance then
        _instance = DragonBattleCrystalController.new()
    end
    return _instance
end

function DragonBattleCrystalController:ctor()
    self:initData()
end

function DragonBattleCrystalController:initData()
    self.crystalValue = "0"
    self.m_DBFCrystalCenterBuildings = {} -- 晶矿中心建筑
    self.m_DBFCrystalBuildingsRefresh = {} -- 晶矿建筑刷新时间
end

function DragonBattleCrystalController:purge()
    self:initData()
end

function DragonBattleCrystalController:onDBCrystalResourceRefresh(dict, isAdd)
    local data = dictToLuaTable(dict)
    local isHave = isAdd == true
    for key, value in pairs(data.buildings or {}) do
        self.m_DBFCrystalCenterBuildings[value] = isHave
    end
    if data.buildingId then
        self.m_DBFCrystalCenterBuildings[data.buildingId] = isHave
    end

    CCSafeNotificationCenter:postNotification("DB_REFRESH_CRYSTAL")
    CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE")
end

function DragonBattleCrystalController:onDBCrystalResourceTimeRefresh(data)
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    local isInDBTW = (serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR 
		or serverType == ServerType.SERVER_DRAGON_PLAYOFF_TERRITORIAL_WAR) -- 领土战
    for key, value in pairs(data or {}) do
        local buildingId = isInDBTW and value.itemId or value.buildingId
        local time = value.nextRefreshCrystalTime or value.nextRefreshTime
        if buildingId and time then
            self.m_DBFCrystalBuildingsRefresh[buildingId] = time
        end
    end
    CCSafeNotificationCenter:postNotification("DB_REFRESH_CRYSTAL_TIME")
end

function DragonBattleCrystalController:getRefreshTimeById(buildingId)
	local time = self.m_DBFCrystalBuildingsRefresh[buildingId] or "0"
    return time
end

function DragonBattleCrystalController:onDBBuildCrystalUpdate(dict)
    local tbl = dictToLuaTable(dict)
    if tbl.fromType == "3" and atoi(tbl.crystalValue) > 0 then
		-- CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE")
        local mineUid = PlayerInfoController:getUid()
        local addNum = atoi(tbl.crystalValue) - self:getCrystalValue()
        if addNum > 0 and tbl.uid == mineUid then
            local text = getLang("53139805", addNum)
            local iconStr = self:getCrystalPic()
            CCCommonUtilsForLua:call("flyHintWithDefault", iconStr, "", text)
        end
    end
    self:setCrystalValue(tbl)
end

function DragonBattleCrystalController:setCrystalValue(data)
    if data == nil then return end
    self.crystalValue = data.crystalValue
    CCSafeNotificationCenter:postNotification("msg_DBS13UpdateCrystal")
end

function DragonBattleCrystalController:getCrystalValue()
    return atoi(self.crystalValue)
end

----------------------------- func start -----------------------------
function DragonBattleCrystalController:fireCommonEvent(dict, newKey)
    local tbl = dictToLuaTable(dict)
    if newKey == "initWorldDB" then
        self:initWorldDB(tbl)
    end
end

function DragonBattleCrystalController:initWorldDB(tbl)
    local worldData = tbl.world
    if not worldData then
        return
    end
    if worldData.DBFCrystal then
        self:setCrystalValue(worldData.DBFCrystal)
    end
    if worldData.DBFCrystalCenterBuildings then
        self:initDBFCenterBuildings(worldData.DBFCrystalCenterBuildings)
    end
end

function DragonBattleCrystalController:initDBFCenterBuildings(data)
    for key, value in pairs(data or {}) do
        self.m_DBFCrystalCenterBuildings[value] = true
    end
end

function DragonBattleCrystalController:checkBuildIsCrystalCenter(id)
    local have = self.m_DBFCrystalCenterBuildings[id] == true
    return have
end

function DragonBattleCrystalController:checkLandMarkByIndex(data, buildingList)
    local obing = GlobalData:call("shared"):getProperty("obing")
    local configModel = DragonBattleS13Controller.getInstance():getConfigModel()
    if table.isNilOrEmpty(self.m_DBCrystalLandMarkList) then
        local temp = {}
        for k, v in pairs(buildingList or {}) do
            local aId = obing and v.allianceId or v.ai
            local campType = DragonBattleS13Controller.getInstance():getCampTypeByAId(aId)
            if campType~=-1 and not string.isNilOrEmpty(aId) then
                if not temp[campType] then
                    temp[campType] = {}
                end
                table.insert(temp[campType], v.buildingId)
            end
        end
        self.m_DBCrystalLandMarkList = temp
    end

    local have = false
    local index = data.index--0红1蓝
    local _list = self.m_DBCrystalLandMarkList[index] or {}
	for _, _buildingId in pairs(_list) do
        local state = self:checkBuildIsCrystalCenter(_buildingId)
        local cfg = configModel:getDragonnBuildCfgById(_buildingId)
        local _type = cfg and atoi(cfg.type) or -1
        if state 
            and (_type == WorldCityType.DRAGON_BATTLE_ABANDON_SUPPLY 
                or _type == WorldCityType.DRAGON_BATTLE_ABANDON_BLESSING_TOWER 
                or _type == WorldCityType.DRAGON_BATTLE_ABANDON_RELAY_STATION ) then
            have = true
            return have
        end
    end
   
    return have
end

function DragonBattleCrystalController:getCrystalPic()
    return "db_icon_jingkuang.png"
end

----------------------------- cmd start -----------------------------
local DragonBattleCrystalResourceCmd = class('DragonBattleCrystalResourceCmd', LuaCommandBase)
function DragonBattleCrystalResourceCmd.create(index, marchType)
    local ret = DragonBattleCrystalResourceCmd.new()
    ret:initWithName('world.march')
    ret:putParam('point', CCInteger:create(atoi(index)))
    ret:putParam('type', CCInteger:create(atoi(marchType)))

    local key = index .. '1021' .. ((marchType + 1) * 1000) .. 'wNSc5Mm8YwiOhAab'
    local md5Key = c_calculateMd5(key)
    ret:putParam('marchKey', CCString:create(md5Key))
    ret:send()
end

function DragonBattleCrystalResourceCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)   
    if type(tbl) == 'boolean' then
        CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE")
        return tbl
    end

    return true
end

function DragonBattleCrystalController:reqGather(cityIndex)
    local matchType = MarchMethodType.DRAGON_BATTLE_GAIN_CRYSTAL
    local marchInfo = WorldController:call("getInstance"):getProperty("m_marchInfo")  
    for k, v in pairs(marchInfo) do       
        if v:getProperty("ownerType") == PlayerType.PlayerSelf and v:getProperty("marchType") == matchType then    
            -- CCCommonUtilsForLua:call('flyHint', '', '', getLang('670706'))
            -- return 
            if v:getProperty("endPointIndex") == cityIndex then     
                CCCommonUtilsForLua:call('flyHint', '', '', getLang('53139898'))
                return
            end
        end
    end
    DragonBattleCrystalResourceCmd.create(cityIndex, matchType)
end

return DragonBattleCrystalController
