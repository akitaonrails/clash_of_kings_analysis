TreasureFamManager = TreasureFamManager or {}
require "game.TreasureFam.TreasureFamCmd"

local GetTreasureFamInfoCmd = class("GetTreasureFamInfoCmd", LuaCommandBase)
function GetTreasureFamInfoCmd.create(name)
    MyPrint("GetTreasureFamInfoCmd.create")
    local ret = GetTreasureFamInfoCmd.new()
    ret:initWithName("get.treasureFam.info")
    return ret
end

function GetTreasureFamInfoCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    MyPrint("GetTreasureFamInfoCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("treasure_fam_main_refresh", params)
    CCSafeNotificationCenter:postNotification("treasure_fam_shopView_refresh", params)
    return true
end
------------------------
local GetTreasureFamShopCmd = class("GetTreasureFamShopCmd", LuaCommandBase)
function GetTreasureFamShopCmd.create(  )
    local ret = GetTreasureFamInfoCmd.new()
    ret:initWithName("open.treasureFam.shop")
    return ret
end


function GetTreasureFamShopCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    MyPrint("GetTreasureFamShopCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("treasure_fam_shop_refresh", params)
    return true
end
------------------------
local BuyTreasureFamItemCmd = class("BuyTreasureFamItemCmd", LuaCommandBase)
function BuyTreasureFamItemCmd.create( itemId )
    local ret = BuyTreasureFamItemCmd.new()
    ret:initWithName("exchange.treasureFam.goods")
    ret:putParam("itemID", CCString:create(itemId))
    return ret
end

function BuyTreasureFamItemCmd:handleReceive( dict )
    local flag, params = self:parseMsg(dict)
    MyPrint("BuyTreasureFamItemCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("treasure_fam_shop_refresh",params)

    return true
end
-------------------------
local ResetTreasureFamCmd = class("ResetTreasureFamCmd", LuaCommandBase)
function ResetTreasureFamCmd.create(  )
    MyPrint("ResetTreasureFamCmd.create")
    local ret = ResetTreasureFamCmd.new()
    ret:initWithName("reset.treasureFam")
    return ret
end

function ResetTreasureFamCmd:handleReceive( dict )
    local flag, params = self:parseMsg(dict)
    MyPrint("ResetTreasureFamCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("reset_treasure_fam_complete", params)
    return true
end
---------------------------
local SearchingTreasureFamCmd = class("SearchingTreasureFamCmd", LuaCommandBase)
function SearchingTreasureFamCmd.create(  )
    local ret = SearchingTreasureFamCmd.new()
    ret:initWithName("searching.treasureFam")
    return ret
end

function SearchingTreasureFamCmd:handleReceive( dict )
    local flag, params = self:parseMsg(dict)
    MyPrint("SearchingTreasureFamCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("goto_next_treasure_fam_view", params)
    return true
end

-------------------------
local GetTreasureMineInfoCmd = class("GetTreasureMineInfoCmd", LuaCommandBase)
function GetTreasureMineInfoCmd.create( mineId )
    MyPrint("GetTreasureMineInfoCmd.create", mineId)
    local ret = GetTreasureMineInfoCmd.new()
    ret:initWithName("get.treasureFam.mine.info")
    ret:putParam("mindID", CCInteger:create(mineId))
    return ret
end

function GetTreasureMineInfoCmd.handleReceive( dict )
    local flag, params = self:parseMsg(dict)
    MyPrint("GetTreasureMineInfoCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("set_treasure_mine_info", params)
    return true
end
------------------------
local BuyTreasureRobTimesCmd = class("BuyTreasureRobTimesCmd", LuaCommandBase)
function BuyTreasureRobTimesCmd.create(  )
     MyPrint("BuyTreasureRobTimesCmd.create")
    local ret = BuyTreasureRobTimesCmd.new()
    ret:initWithName("buy.treasureFam.rob.times")
    return ret
end

function BuyTreasureRobTimesCmd:handleReceive( dict )
    local flag, params = self:parseMsg(dict)
    MyPrint("BuyTreasureRobTimesCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("buy_rob_times_complete", params)
    return true
end
------------------------
local TreasureFamMonsterAttackCmd = class("TreasureFamMonsterAttackCmd", LuaCommandBase)
function TreasureFamMonsterAttackCmd.create(armyList, generalId, dragonId,aormationId,battleBookUuid)
    MyPrint("TreasureFamMonsterAttackCmd.create", generalId, dragonId, aormationId,battleBookUuid)
    local ret = TreasureFamMonsterAttackCmd.new()
    ret:initWithName("attack.treasureFam.defend")
    local soldiersDict = CCDictionary:create()
    for i=1, #armyList do 
        soldiersDict:setObject(CCInteger:create(tonumber(armyList[i].num)),tostring(armyList[i].id))
    end

    ret:putParam("soldiers", soldiersDict)
    ret:putParam("generalId", CCString:create(generalId))
    ret:putParam("petDragonUid",CCString:create(dragonId))
    ret:putParam("aormationId",CCString:create(aormationId))
    if not string.isNilOrEmpty(battleBookUuid) then
        ret:putParam("battleBookUuid",CCString:create(battleBookUuid))
    end
    if isFunOpenByKey('formation_train') then
        local formationTrain = tonumber(aormationId)
        if formationTrain then
            ret:putParam("formationTrain",CCInteger:create(formationTrain))
        end
    end    
    return ret
end

function TreasureFamMonsterAttackCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    MyPrint("TreasureFamMonsterAttackCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("treasure_fam_monster_callback", params)
    return true
end
------------------------
local TreasureFamAttackCmd = class("TreasureFamAttackCmd", LuaCommandBase)
function TreasureFamAttackCmd.create(armyList, heroId, dragonId, mineIndex, mineOwnerUid, aormationId,battleBookUuid)
    MyPrint("TreasureFamAttackCmd.create")
    local ret = TreasureFamAttackCmd.new()
    ret:initWithName("attack.treasureFam.mine")

    ret:putParam("mineID", CCInteger:create(mineIndex))
    ret:putParam("uid", CCString:create(mineOwnerUid))

    local soldiersDict = CCDictionary:create()

    -- soldiersDict:setObject(CCInteger:create(50000),"107009")
    -- soldiersDict:setObject(CCInteger:create(12800),"107109")
    for i = 1, #armyList do
        soldiersDict:setObject(CCInteger:create(tonumber(armyList[i].num)), tostring(armyList[i].id))
    end

    ret:putParam("soldiers", soldiersDict)
    ret:putParam("generalId", CCString:create(heroId))
    ret:putParam("petDragonUid",CCString:create(dragonId))
    ret:putParam("aormationId",CCString:create(aormationId))
    if not string.isNilOrEmpty(battleBookUuid) then
        ret:putParam("battleBookUuid",CCString:create(battleBookUuid))
    end
    if isFunOpenByKey('formation_train') then
        local formationTrain = tonumber(aormationId)
        if formationTrain then
            ret:putParam("formationTrain",CCInteger:create(formationTrain))
        end
    end     
    return ret
end

function TreasureFamAttackCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    MyPrint("TreasureFamAttackCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("treasure_fam_attack_callback", params)
    return true
end
------------------------
function TreasureFamManager:getTreasureFamInfo()
	local cmd = GetTreasureFamInfoCmd.create()
	cmd:send()
end 

function TreasureFamManager:getShopInfo(  )
	local cmd = GetTreasureFamShopCmd.create()
	cmd:send()
end

function TreasureFamManager:buyItems( itemId )
	local cmd = BuyTreasureFamItemCmd.create(itemId)
	cmd:send()
end

function TreasureFamManager:resetTreasureFam(  )
	local cmd = ResetTreasureFamCmd.create()
	cmd:send()
end

function TreasureFamManager:fromMainToNextView(  )
	local cmd = SearchingTreasureFamCmd.create()
	cmd:send()
end

function TreasureFamManager:getTreasureMineInfo( mineId )
	local cmd = GetTreasureMineInfoCmd.create(mineId)
    cmd:send()
end


function TreasureFamManager:initConfigData(dict)
    MyPrint("TreasureFamManager:initConfigData")
	local params = dict:objectForKey("treasure_fam")
	if params then 
		local data = dictToLuaTable(params)
        -- dump(data, "TreasureFamManager:initConfigData1111")
        if data.k3 then
            self.m_freeResetTimes = tonumber(data.k3)
        end
        if data.k4 then
            self.m_buyResetTimesNeedGold = tonumber(data.k4)
        end
		if data.k5 then 
	    	self.m_castleLimit = tonumber(data.k5) -- 进入的主城等级限制
	    end  
        if data.k6 then
            self.m_rankMax = tonumber(data.k6)
        end
        if data.k9 then
            self.openLevel = tonumber(data.k9)
        end

	end
    params = dict:objectForKey("treasure_fam_1")
    if params then
        local data = dictToLuaTable(params)
        -- dump(data, "TreasureFamManager:initConfigData2222")
        if data.k1 then
            self.m_monsterSoldiersStr = data.k1 -- 秘境守卫的士兵配置（兵种ID|兵种数量）
        end
        if data.k2 then 
            self.m_monsterMarchLimit = tonumber(data.k2) -- 攻击秘境守卫的出兵上限
        end
        if data.k3 then 
            self.m_monsterId = data.k3 -- 秘境守卫的id
        end
        if data.k6 then 
            self.m_buyRobTimeNeedStr = data.k6 -- 购买掠夺次数所需金币
        end
        if data.k8 then
            self.m_monsterPic = data.k8 -- 秘境守卫图片
        end
        if data.k9 then
            self.m_monsterName = data.k9 -- 秘境守卫名称
        end
    end
end

function TreasureFamManager:getTreasureOpenLevel()
    return self.openLevel ~= nil and self.openLevel or 0
end


function TreasureFamManager:getMineIdByIndexAndLevel( index, level )
	local ret = ""
	local mineralsIdStr = ""
	local xmlData = CCCommonUtilsForLua:getGroupByKey("fam_diggings")
	for k, v in pairs(xmlData) do
        -- MyPrint("TreasureFamManager:getMineIdByIndexAndLevel000", v.fam_level, level)
		if tonumber(v.fam_level) == tonumber(level) then 
			mineralsIdStr = v.minerals_id
            break
		end
	end
	local mineralsIdVec = string.split(mineralsIdStr, ";")
    -- MyPrint("TreasureFamManager:getMineIdByIndexAndLevel111", mineralsIdStr, index, level, #mineralsIdVec)
	if #mineralsIdVec == 9 then 
		ret = mineralsIdVec[index%9+1]
	end
    -- MyPrint("TreasureFamManager:getMineIdByIndexAndLevel222", ret)
	return ret
end

function TreasureFamManager:getLevelIdByLevel( level ) -- 根据层数获得该层id
    local ret = ""
    local mineralsIdStr = ""
    local xmlData = CCCommonUtilsForLua:getGroupByKey("fam_diggings")
    for k, v in pairs(xmlData) do
        if tonumber(v.fam_level) == tonumber(level) then 
            ret = v.id
        end
    end
    return ret
end

function TreasureFamManager:buyRobTimes()
    local cmd = BuyTreasureRobTimesCmd.create()
    cmd:send()
end

function TreasureFamManager:marchForTreasureMonster(dict)
    local tbl = dictToLuaTable(dict)
    -- dump(tbl, "hxq TreasureFamManager:marchForTreasureMonster111")
    local army = tbl.army
    local armyList = {}
    local armyStrList = string.split(army, "|")
    for i = 1, #armyStrList do
        local tmp = string.split(armyStrList[i], ";")
        if #tmp == 2 then 
            armyList[#armyList+1] = {id = tmp[1], num = tmp[2]}
        end
    end
    local generalId = ""
    local dragonId = ""
    local aormationId = ""
    if tbl.generalId ~= nil and tbl.generalId ~= "" then 
        generalId = tbl.generalId
    end
    if tbl.dragonId ~= nil and tbl.dragonId ~= "" then 
        dragonId = tbl.dragonId
    end
    if tbl.aormationId ~= nil and tbl.aormationId ~= "" then 
        aormationId = tbl.aormationId
    end
    local battleBookUuid = ""
    if tbl.battleBookUuid ~= nil and tbl.battleBookUuid ~= "" then 
        battleBookUuid = tbl.battleBookUuid
    end
    -- dump(armyList, "TreasureFamManager:marchForTreasureMonster222")
    local cmd = TreasureFamMonsterAttackCmd.create(armyList, generalId, dragonId,aormationId,battleBookUuid )
    cmd:send()
end

function TreasureFamManager:setMaxLevel(level)
    if self.m_maxLevel == nil or self.m_maxLevel < tonumber(level) then 
        self.m_maxLevel = tonumber(level)
    end
end

function TreasureFamManager:setCurResetTimes( num )
    if num ~= nil then
        self.m_curResetTimes = tonumber(num)
    else
        self.m_curResetTimes = 0
    end
end

function TreasureFamManager:marchForTreasureMine( dict )
    local tbl = dictToLuaTable(dict)
    -- dump(tbl, "hxq TreasureFamManager:marchForTreasureMine111")
    local army = tbl.army
    local armyList = {}
    local armyStrList = string.split(army, "|")
    for i = 1, #armyStrList do
        local tmp = string.split(armyStrList[i], ";")
        if #tmp == 2 then 
            armyList[#armyList+1] = {id = tmp[1], num = tmp[2]}
        end
    end
    local heroId = ""
    local dragonId = ""
    local mineIndex = -1
    local mineOwnerUid = ""
    local aormationId = ""
    if tbl.generalId ~= nil and tbl.generalId ~= "" then 
        heroId = tbl.generalId
    end
    if tbl.dragonId ~= nil and tbl.dragonId ~= "" then 
        dragonId = tbl.dragonId
    end
    if tbl.mineIndex then
        mineIndex = tbl.mineIndex
    end
    if tbl.mineOwnerUid then 
        mineOwnerUid = tbl.mineOwnerUid
    end
    if tbl.aormationId ~= nil and tbl.aormationId ~= "" then
        aormationId = tbl.aormationId
    end
    local battleBookUuid = ""
    if tbl.battleBookUuid ~= nil and tbl.battleBookUuid ~= "" then
        battleBookUuid = tbl.battleBookUuid
    end
    -- dump(armyList, "TreasureFamManager:marchForTreasureMine222")
    MyPrint("TreasureFamManager:marchForTreasureMine222", heroId, dragonId, mineIndex, mineOwnerUid)
    local cmd = TreasureFamAttackCmd.create(armyList, heroId, dragonId, mineIndex, mineOwnerUid,aormationId,battleBookUuid)
    cmd:send()
end

function TreasureFamManager:getNextLevelStr(level)
    
end

function TreasureFamManager:setCollectionEndTime(collectionEndTime)
    self.m_collectionEndTime = collectionEndTime
end

function TreasureFamManager:getCollectionEndTime()
    return self.m_collectionEndTime ~= nil and self.m_collectionEndTime or 0
end
