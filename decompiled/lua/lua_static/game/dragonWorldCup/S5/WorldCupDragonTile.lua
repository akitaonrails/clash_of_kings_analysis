--[[ 
    世界杯龙功能菜单
    @author: Awen
    @date: 2022-04-11
 ]]
WorldCupDragonTile = class("WorldCupDragonTile", function() return NewBaseTileLuaInfo:call("create") end)

function WorldCupDragonTile:create( index )
    local tile = WorldCupDragonTile.new()
    if tile:initView(index) then
        return tile
    end
end

function WorldCupDragonTile:initView( index )
    self.cityIndex = index
    self:call("setCityIndex", index)
    if self:call("initTile", true) == false then return false  end

    local cityInfo = self:call("getCityInfo")
    if nil == cityInfo then return false end

    self.cityInfo = cityInfo
    self.luaMap = cityInfo:call("getLuaMap")

    self.dataBack = false
    registerNodeEventHandler(self)
    self:call("addToParent")
    self:setVisible(false)

    return true
end

function WorldCupDragonTile:onEnter()
    registerScriptObserver(self, self.refreshView, "GET_WORLD_DETAIL_CMD_BACK")

    local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
    local cmd = WorldDetailCommand:create(self.cityIndex, self.cityInfo:getProperty("tileServerId"))
    cmd:send()
end

function WorldCupDragonTile:onExit()
    unregisterScriptObserver(self, "GET_WORLD_DETAIL_CMD_BACK")
end

function WorldCupDragonTile:refreshView(param)
    if not param then return end

    local bossData = param:objectForKey("data")
    if bossData then
        WorldBossController:call("updateBossInfoOutsideWorld", bossData)
    end
    
    bossData = dictToLuaTable(bossData)
    if bossData == nil then
        return
    end

    self:setVisible(true)
    self.bossType = atoi(bossData.type)
    self.bossId = bossData.id
    self.attackTimes = atoi(bossData.attacktimes)
    self.killTimes = atoi(bossData.killtimes)
    self.joinRewardRemainNum = atoi(bossData.joinRewardRemainNum)
    self.joinRewardTime = atoi(bossData.joinRewardTime) / 1000
    self.nextMarchTime = atoi(bossData.nextMarchTime) / 1000
    self.marchNum = atoi(bossData.marchNum)
    self.isGetJoinReward = (bossData.isGetJoinReward == "1")
    self.lastAttackTimes = atoi(bossData.last_attack_times)
    self.isJoin = (bossData.isJoin == "1")

    local function setCallBack(name, index, func, state)
        local function callback() func(self) end
        self:call("setButtonName", index, name)
        self:call("setButtonState", index, state)
        self:call("setButtonCallback", index, cc.CallFunc:create(callback))
    end

    self:call("setButtonCount", 2)
    setCallBack(getLang("52045088"), 2, self.onClickInfo, TileButtonState.ButtonWorldCupDragonInfo)   --52045088=情报
    setCallBack(getLang("108726"), 3, self.onClickRally, TileButtonState.ButtonRally)  --108726=宣战
end

function WorldCupDragonTile:onClickInfo()
    local tbl = {}
    local bossId = GlobalData:call("shared"):getProperty("s5_nowBossId")
    local nameDialog = CCCommonUtilsForLua:call("getPropByIdGroup","worldboss",bossId,"name")
    tbl["title"] = getLang(nameDialog)

    local buffDialog = GlobalData:call("shared"):getProperty("s5_nowBossBuffDialog")
    tbl["content"] = getLang("52525225") .. '\n\n' .. getLang(buffDialog) --52525225=击杀成功可以获得全队增益：
    local view = Drequire("game.CommonPopup.CommonPopView"):create(tbl)
    PopupViewController:addPopupView(view)

    self:closeTile()
end

function WorldCupDragonTile:onClickRally()
    local playerInfo = GlobalData:call("getPlayerInfo")
    if playerInfo == nil then
        Dprint("WorldCupDragonTile:onClickRally playerInfo is nil")
        return
    end

    if not playerInfo:call("isInAlliance") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("115218"))  --115218=需要加入联盟才能使用集结功能
        self:closeTile()
        return
    end

    self.cityInfo = WorldController:call("getCityInfoByIndex", self.cityIndex)
    if self.cityInfo == nil then return end

    local function rally()
        AllianceManager:call("openAllianceMassView",self.cityIndex)
        self:closeTile()
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        YesNoDialog:call("show", warningTips, cc.CallFunc:create(rally))
    else
        rally()
    end
end

function WorldCupDragonTile:closeTile()
    self = tolua.cast(self, "NewBaseTileLuaInfo")
    self:call("closeThis")
end
