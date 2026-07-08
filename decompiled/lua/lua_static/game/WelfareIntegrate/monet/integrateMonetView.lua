local integrateMonetView = class("integrateMonetView", cc.Layer)

function integrateMonetView:ctor(viewSize)
    Drequire("game.WelfareIntegrate.monet.integrateMonetView_ui"):create(self, 0, viewSize)
    self.mgr = require("game.WelfareIntegrate.monet.integrateMonetMgr").getInstance()
    self:setAllBtnVisible(false)
    self.mgr:reqBaseData()
end

function integrateMonetView:refreshView()
    self:setAllBtnVisible(true)

    self.boss = self.mgr:getBossData(1)
    dump(self.boss)

    self.bossId = self.boss.id
    self.rewardId = self.boss.rewardId
    self.bossType = atoi(self.boss.type)
    self.attacktimes = atoi(self.boss.attacktimes)

    self.hasBoss = (self.boss.hasBoss == "1")
    self.bossEndTime = math.floor(atoi(self.boss.bossEndTime) / 1000)

    local reward = GlobalData:call("getCachedRewardData", self.rewardId)
    self.rewardData = arrayToLuaTable(reward)
    if table.getn(self.rewardData) > 0 then
        self:showReward()
    else
        GlobalData:call("checkAndRequestRewardData", self.rewardId)
    end

    local name = CCCommonUtilsForLua:call("getPropByIdGroup", "worldboss", self.bossId, "name")
    self.ui.m_nameText:setString(getLang(name))

    local bInfo = WorldBossController:call("getBossInfoByType", self.bossType)
    if bInfo then
        local bossInfo = bInfo:getProperty("m_bossInfo")
        local endTime = bossInfo:getProperty("m_BossEndTime")
        local uid = PlayerInfoController:getUid()
        local record = cc.UserDefault:getInstance():getStringForKey("ShadowDragon" .. uid, "")
        local recordTime = atoi(record) 

        if endTime > recordTime then
            cc.UserDefault:getInstance():setStringForKey("monet" .. uid, tostring(endTime))
            cc.UserDefault:getInstance():flush()

            local dict = CCDictionary:create()
            dict:setObject(CCString:create("monet"), "1")
            CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
        end

        self.endTime = bossInfo:getProperty("m_BossEndTime")
    end

    local leftTimes = WorldBossController:call("getBossLeftAttackTimes", self.bossType)
    self.ui.m_teamText:setString(getLang("52045494", leftTimes))
end

function integrateMonetView:getReward(ref)
    local rewardId = ""
    if ref then rewardId = ref:getCString() end
    if self.rewardId and self.rewardId == rewardId then
        local reward = GlobalData:call("getCachedRewardData", self.rewardId)
        self.rewardData = arrayToLuaTable(reward)
        self:showReward()
    end
end

function integrateMonetView:setAllBtnVisible(visible)
    self.ui.m_rankBtn:setVisible(visible)
    self.ui.m_lookBtn:setVisible(visible)
    self.ui.m_teamBtn:setVisible(visible)
    self.ui.m_skillBtn:setVisible(visible)
end

function integrateMonetView:updatePerSec(dt)
    if self.bossEndTime then
        local remain = self.bossEndTime - getTimeStamp()
        if remain > 0 then
            self.ui.m_timeText:setString(getLang("52045491", format_time(remain)))
        else
            self.ui.m_timeText:setString(getLang("105801"))
            self.ui.m_timeText:setColor(cc.c3b(255, 35, 35))
        end
    end
end

function integrateMonetView:onEnter()
    self:updatePerSec(1)
    self.entry = self:getScheduler():scheduleScriptFunc(function(dt) self:updatePerSec(dt) end, 1, false)

    registerScriptObserver(self, self.getReward, "MSG_GET_REWARD_DETAIL_BACK")
    registerScriptObserver(self, self.refreshView, "msg.monet.data")
end

function integrateMonetView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)

    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
    unregisterScriptObserver(self, "msg.monet.data")
end

function integrateMonetView:onClickLook()
    if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
        PopupViewController:call("removeAllPopupView")

        local point = WorldController:call("getPointByIndex", atoi(self.boss.pointId))
        WorldMapView:call("gotoTilePoint", point)
    else
        SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, atoi(self.boss.pointId))
    end
end

function integrateMonetView:onClickTeam()
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("AllianceWarView"), "name")
    LuaController:call("openPopViewInLua", dict)
end

local internal = 88
function integrateMonetView:showReward()
    local rewardItems = {}
    for _, rwd in ipairs(self.rewardData or {}) do
        if rwd.type == "7" then
            rwd.value.type = 0
            table.insert(rewardItems, rwd.value)
        elseif rwd.type == "14" then
            rwd.value.type = 1
            table.insert(rewardItems, rwd.value)
        end
    end

    local num = table.getn(rewardItems)
    local startX = math.floor(num / 2) * -internal
    if num % 2 == 0 then startX = startX + internal / 2 end

    for index, reward in ipairs(rewardItems) do 
        local node = getRewardItemNode(reward, 78, true)
        node:setPositionX(startX)

        local bg = CCLoadSprite:call("createSprite", "BG_zhuangbeiwaikuang.png")
        bg:setPositionX(startX)

        CCCommonUtilsForLua:setSpriteMaxSize(bg, 78, true)
        self.ui.m_itemNode:addChild(bg)
        self.ui.m_itemNode:addChild(node)

        startX = startX + internal
    end
end

function integrateMonetView:onClickRank()
    local name = CCCommonUtilsForLua:call("getPropByIdGroup", "worldboss", self.bossId, "name")
    local view = Drequire("game.WelfareIntegrate.monet.integrateMonetRankView").new(getLang(name))
    PopupViewController:addPopupInView(view)
end

function integrateMonetView:onClickHelp()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52045509"))
	PopupViewController:addPopupView(view)
end

function integrateMonetView:onClickSkill()
    local view = Drequire("game.WelfareIntegrate.shadowDragon.integrateShadowSkillView").new(self.bossId, self.attacktimes)
    PopupViewController:addPopupView(view)
end

return integrateMonetView 