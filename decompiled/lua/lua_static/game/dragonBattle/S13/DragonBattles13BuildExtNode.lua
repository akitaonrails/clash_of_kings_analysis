-- 巨龙s13建筑buff等UI
local DragonBattles13BuildExtNode = class("DragonBattles13BuildExtNode", cc.Node)

function DragonBattles13BuildExtNode:create(param)
    local node = DragonBattles13BuildExtNode.new()
    node:initView(param)  
end

function DragonBattles13BuildExtNode:initView(param)
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS13Buff_face")
    
    self.ctrl = require("game.dragonBattle.S13.DragonBattleS13BuildBuffController").getInstance()
    self.dbs13ctrl = require("game.dragonBattle.S13.DragonBattleS13Controller").getInstance()
    self.obCtl = require("game.dragonBattle.DragonBattleOBController").getInstance()
    self.m_dbCrystalCtrl = require("game.dragonBattle.DragonBattleCrystalController").getInstance()
    self.param = param
    self.cityType = tonumber(param.cityType)
    self.data = self:getBuildData()
    self.unlockEndTime = 0
    self.showBubble = false
    
    if not self:checkaddExt() then
        return false
    end

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    
    if self.param.parent then
        self.param.parent:removeAllChildren()
        self.param.parent:addChild(self)
    end
    self:updateView()
end

function DragonBattles13BuildExtNode:checkaddExt()
    local state = false
    if (self.cityType >= WorldCityType.Crystal and self.cityType <= WorldCityType.TransferPoint) 
        or self.cityType == WorldCityType.DRAGON_BATTLE_ABANDON_SUPPLY
        or self.cityType == WorldCityType.DRAGON_BATTLE_ABANDON_BLESSING_TOWER
        or self.cityType == WorldCityType.DRAGON_BATTLE_ABANDON_RELAY_STATION then
        state = true
    end
    return state
end

function DragonBattles13BuildExtNode:getBuildData()
    local cityIndex = atoi(self.param.index)
    local data = self.dbs13ctrl:getDBFBuildDataByIndex(cityIndex)
    if GlobalData:call("shared"):getProperty("obing") then
		data = self.obCtl:getBuildDataByPointId(cityIndex)
	end
    return data
end

function DragonBattles13BuildExtNode:setBuildAni()
    local buildActionName = ""
    local data = self:getBuildData()
    local state = data.state
    if state == "1" then
        buildActionName = "WordBuild_tower"
    end
    local buildAniTag = 10
    self:removeChildByTag(buildAniTag)
    if buildActionName ~= "" then 
		local build = AAreaBuildCCB:call("create")
		build:call("setCCBName", buildActionName)
		build:setPosition(cc.p(-30, 30))
		build:setScale(1)
		self:addChild(build, buildAniTag)
	end 
end

function DragonBattles13BuildExtNode:setStageLock()
    local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local index = atoi(self.param.index)
    world:call("delBatchItem", BatchTagType.ProtectTag, index)
    local data = self:getBuildData()
    local stageLock = data.stageLock
    if not stageLock then return end
    local playerInfo = GlobalData:call("getPlayerInfo")
    local selfAllianceId = playerInfo:call("getAllianceId")
    if not GlobalData:call("shared"):getProperty("obing") and data.ai == selfAllianceId then return end
    world:call("addBatchItem", BatchTagType.ProtectTag, index)
end

function DragonBattles13BuildExtNode:setAniBubble()
    local bubbleTag = 1003
    local aniNode = self:getChildByTag(bubbleTag)
    if aniNode then
        aniNode:removeAllChildren()
    end
    local buildingId = self.data.buildingId
    local data = self:getBuildData()
    local cfg = self.dbs13ctrl:getConfigModel():getDragonnBuildCfgById(buildingId)
    local icon = cfg and cfg.bubble_icon or ""
    self.showBubble = not string.isNilOrEmpty(icon)
    if string.isNilOrEmpty(icon) then return end
    
    aniNode = cc.Node:create()
    
    local fSpr = CCLoadSprite:call('createSprite', icon..".png")
    CCCommonUtilsForLua:setSpriteMaxSize(fSpr, 96, true)
    aniNode:addChild(fSpr)
    local fSprBg = CCLoadSprite:call('createSprite', "db_icon_jinengkuang.png");
    fSprBg:setPosition(ccp(0, -10))
    aniNode:addChild(fSprBg)
    local pos = self:getPosY(self.cityType, 1)
    aniNode:setPositionY(pos.y+90)
    aniNode:setScale(0.8)
    self:addChild(aniNode, bubbleTag)
    local moveBy = cc.MoveBy:create(1, ccp(0, 15))
    local moveRBy = cc.MoveBy:create(1, ccp(0, -15))
    local forever = cc.RepeatForever:create(cc.Sequence:create(moveBy, moveRBy))
    aniNode:runAction(forever)

    CCCommonUtilsForLua:setSpriteGray(fSpr, data.state ~= "2")
    CCCommonUtilsForLua:setSpriteGray(fSprBg, data.state ~= "2")
    self.bubbleSpr = fSpr
    self.bubbleSprBg = fSprBg
end

function DragonBattles13BuildExtNode:setStageUnlockTime()
    local node = cc.Node:create()
    local data = self:getBuildData()
    local stageLock = data.stageLock
    if not stageLock then return end
    local curStage = self.dbs13ctrl.m_currentStage
    local stages = self.dbs13ctrl.m_stages
    local buildingId = self.data.buildingId
    local cfg = self.dbs13ctrl:getConfigModel():getDragonnBuildCfgById(buildingId)
    local unLockTime = self.dbs13ctrl:getConfigModel():getUnLockTimeAndStage(1,buildingId,curStage,stages)
    self.unLockTime = GlobalDataCtr.changeTime(atoi(unLockTime)/1000)

    local timeBg = CCLoadSprite:call("createSprite", "Common666_xinxiBG_02.png")
    node:addChild(timeBg)
    local lockSpr = CCLoadSprite:call("createSprite", "Common666_ICON_suo01.png")
    lockSpr:setScale(0.8)
    lockSpr:setPosition(ccp(-85, 5))
    node:addChild(lockSpr)
    self.timeLabel = cc.Label:createWithSystemFont("", "Helvetica", 22, cc.size(0.0,0))
    node:addChild(self.timeLabel)
    local pos = self:getPosY(self.cityType, 1)
    node:setPosition(pos)
    node:setVisible(false)
    self.timeNode = node
    self:addChild(node, 1004)
    self:updateEffectTime()
end

function DragonBattles13BuildExtNode:setCrystalRefreshTime()
    local buildingId = self.data.buildingId
    local data = self:getBuildData()
    local time = self.m_dbCrystalCtrl:getRefreshTimeById(buildingId)
    local nextRefreshTime = GlobalDataCtr.changeTime(atoi(time)/1000)
    local leftTime = nextRefreshTime - GlobalData:call("getWorldTime")
    self.nextRefreshTime = nextRefreshTime
    if not self.crystalTimeNode then
        local node = cc.Node:create()
        local timeBg = CCLoadSprite:call("createSprite", "Common666_xinxiBG_02.png")
        node:addChild(timeBg)
        local pic = self.m_dbCrystalCtrl:getCrystalPic()
        local iconSpr = CCLoadSprite:call("createSprite", pic)
        iconSpr:setScale(0.55)
        iconSpr:setPosition(ccp(-70, 0))
        node:addChild(iconSpr)
        self.crystalTimeLabel = cc.Label:createWithSystemFont("", "Helvetica", 22, cc.size(0.0,0))
        node:addChild(self.crystalTimeLabel)
        local pos = self:getPosY(self.cityType, 1)
        node:setPosition(pos)
        node:setTag(1006)
        self.crystalTimeNode = node
        self:addChild(node)
    end
    local isShow = leftTime > 0 and data.state == "2"
    self.crystalTimeNode:setVisible(isShow)
end

-- 建筑上buff
function DragonBattles13BuildExtNode:setEffectBuffs()
    local effectBuffTag = 1005
    local param = {}
	param.cityIndex = self.param.index
    param.showType = 1
    if self.buffsNode then
        self.buffsNode:removeFromParent()
    end
	local pos = self:getPosY(self.cityType, 2)
    local buffsNode = Drequire("game.dragonBattle.S13.throne.DBTileBuffsNode"):create(param)
    buffsNode:setPosition(ccp(pos.x, pos.y))
    self:addChild(buffsNode, effectBuffTag)
    self.buffsNode = buffsNode
end

function DragonBattles13BuildExtNode:getPosY(cityType,_type)
    local pos = cc.p(0, 250)
    if cityType == WorldCityType.Crystal then
        pos = cc.p(0, 380)
    elseif cityType == WorldCityType.TransferPoint or cityType == WorldCityType.Armory or cityType == WorldCityType.TrainingField then
        pos = cc.p(0, 330)
    elseif cityType == WorldCityType.SupplyPoint then
        pos = cc.p(0, 240)
    elseif cityType == WorldCityType.DRAGON_BATTLE_ABANDON_SUPPLY or cityType == WorldCityType.DRAGON_BATTLE_ABANDON_BLESSING_TOWER or cityType == WorldCityType.DRAGON_BATTLE_ABANDON_RELAY_STATION then
        pos = cc.p(0, 220)
    end

    if _type == 2 then 
        pos = cc.p(0, -90)
    end
    return pos
end

function DragonBattles13BuildExtNode:updateView(dict)
    if not self:checkaddExt() then
        return
    end
    self:setBuildAni()
    self:setStageLock()
    self:setStageUnlockTime()
    self:setEffectBuffs()
    self:setCrystalRefreshTime()
    self:setAniBubble()
end

function DragonBattles13BuildExtNode:updateEffectTime()
    if not self.unLockTime or not self.timeLabel then return end
	local leftTime = self.unLockTime - getWorldTime()
	if leftTime > 0 then
		self:updateStamp( )
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
        self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
	end
end

function DragonBattles13BuildExtNode:updateStamp()
    if not self.timeLabel then return end
    local leftTime = self.unLockTime - getWorldTime()
    if self.timeNode then
        self.timeNode:setVisible(leftTime > 0)
    end
    if leftTime >= 0 then
        self.timeLabel:setString(CC_SECTOA(leftTime))
    else
		self.timeLabel:setString("")
        if self.v_scheduleId then
            self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
        end
    end
end

function DragonBattles13BuildExtNode:onRefresh()
    if not self:checkaddExt() then
        return
    end
    CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE")
    -- CCSafeNotificationCenter:call("postNotification", "MSG_MAP_UPDATE_SINGLE", CCInteger:create(atoi(self.param.index)))
end

function DragonBattles13BuildExtNode:onUpdBuffs(dict)
    local tbl = dictToLuaTable(dict)
    local cityIndex = tbl and tbl.cityIndex or ""
    if atoi(cityIndex) == self.param.index then
        self:setEffectBuffs()
    end
end

function DragonBattles13BuildExtNode:onStageChange()
    self:setStageLock()
end

function DragonBattles13BuildExtNode:onFixUpdate(dict)
    local data = dictToLuaTable(dict)
    local pointIndex = self.dbs13ctrl:getBuildingIndex(data.buildingId)
    if GlobalData:call("shared"):getProperty("obing") then
        pointIndex = self.obCtl:getBuildingIndex(data.buildingId)
	end
    if pointIndex == tostring(self.param.index)  then
        if self.bubbleSpr then
            CCCommonUtilsForLua:setSpriteGray(self.bubbleSpr, data.state ~= "2")
            CCCommonUtilsForLua:setSpriteGray(self.bubbleSprBg, data.state ~= "2")
        end
        self:setBuildAni()
    end
end

function DragonBattles13BuildExtNode:onCrystalTimeRefresh()
    self:setCrystalRefreshTime()
end

function DragonBattles13BuildExtNode:update()
    if self.nextRefreshTime then
        local nextCrystalLeftTime = self.nextRefreshTime - GlobalData:call("getWorldTime")
        if nextCrystalLeftTime <= 0 then
            self.crystalTimeNode:setVisible(false)
        else
            self.crystalTimeLabel:setString(CC_SECTOA(nextCrystalLeftTime))
        end
    end
end

function DragonBattles13BuildExtNode:onEnter()
    self:update(0)
    local function update(dt) self:update(dt) end 
	self.entry = scheduleLuaScriptFunc(self, self.update)
    registerScriptObserver(self, self.onUpdBuffs, "msg_EffectBuff_update")
    registerScriptObserver(self, self.onUpdBuffs, "msg_DBBuff_effectEndTime_Small")
    registerScriptObserver(self, self.onStageChange, "db.stage.change")
    registerScriptObserver(self, self.onFixUpdate, "msg.build.fixupdate")
    registerScriptObserver(self, self.onCrystalTimeRefresh, "DB_REFRESH_CRYSTAL_TIME")
end

function DragonBattles13BuildExtNode:onExit()
    if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
    unregisterScriptObserver(self, "msg_EffectBuff_update")
    unregisterScriptObserver(self, "msg_DBBuff_effectEndTime_Small")
    unregisterScriptObserver(self, "db.stage.change")
    unregisterScriptObserver(self, "msg.build.fixupdate")
    unregisterScriptObserver(self, "DB_REFRESH_CRYSTAL_TIME")
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
end

return DragonBattles13BuildExtNode