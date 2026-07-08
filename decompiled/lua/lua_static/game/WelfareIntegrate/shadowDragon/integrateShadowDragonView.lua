local integrateShadowDragonView = class("integrateShadowDragonView", cc.Layer)

function integrateShadowDragonView:ctor(viewSize)
    Drequire("game.WelfareIntegrate.shadowDragon.integrateShadowDragonView_ui"):create(self, 0, viewSize)
    self.mgr = require("game.WelfareIntegrate.shadowDragon.integrateShadowDragonMgr").getInstance()
    self.idx = 1
    self.mgr:requestData()

    registerTouchHandler(self)
end

function integrateShadowDragonView:refreshView()
    self:refreshTab()

    self.boss = self.mgr:getBossData(self.idx)
    self.ui.m_pointText:setVisible(true)
    self.ui.m_pointText:setString(getLang("52045086"))
    if self.richText then 
        self.richText:removeFromParent() 
        self.richText = nil
    end
    self.moreIcon = nil
    self.ui.m_moreDesc:setVisible(false)

    self.bossId = self.boss.id
    self.rewardId = self.boss.rewardId
    self.bossType = atoi(self.boss.type)
    self.attackTimes = atoi(self.boss.attackTimes)
    self.killTimes = atoi(self.boss.killTimes)

    local lostHp = atoi(self.boss.lostHp)
    local showHp = atoi(self.boss.showHp)

    local percent = lostHp / showHp
    if percent > 1 then percent = 1 end
    if percent < 0 then percent = 0 end
    
    if lostHp >= showHp then
        self.ui.m_fullProSp:setVisible(true)
    else
        self.ui.m_fullProSp:setVisible(false)
    end

    if self.boss.pointId then self:showBossCoord() end

    local size = cc.size(378 * percent, 16)
    local rect = cc.rect(0, 0, size.width, size.height)
    tolua.cast(self.ui.m_proClipNode, "ClippingRectangleNode"):setClippingRegion(rect)

    local reward = GlobalData:call("getCachedRewardData", self.rewardId)
    self.rewardData = arrayToLuaTable(reward)
    if table.getn(self.rewardData) > 0 then
        self:showReward()
    else
        GlobalData:call("checkAndRequestRewardData", self.rewardId)
    end

    local name = CCCommonUtilsForLua:call("getPropByIdGroup", "worldboss", self.bossId, "name")
    self.ui.m_nameText:setString(getLang(name))

    local pic = CCCommonUtilsForLua:call("getPropByIdGroup", "worldboss", self.bossId, "pic")
    local sf = CCLoadSprite:call("getSF", pic .. ".png")
    if sf then self.ui.m_pic:setSpriteFrame(sf) end

    local bInfo = WorldBossController:call("getBossInfoByType", self.bossType)
    if bInfo then
        local bossInfo = bInfo:getProperty("m_bossInfo")
        local endTime = bossInfo:getProperty("m_BossEndTime")
        local uid = PlayerInfoController:getUid()
        local record = cc.UserDefault:getInstance():getStringForKey("ShadowDragon" .. uid, "")
        local recordTime = atoi(record) 

        if endTime > recordTime then
            cc.UserDefault:getInstance():setStringForKey("ShadowDragon" .. uid, tostring(endTime))
            cc.UserDefault:getInstance():flush()

            local dict = CCDictionary:create()
            dict:setObject(CCString:create("shadowDragon"), "1")
            CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_TIP_COUNT, dict)
        end
    end
end

function integrateShadowDragonView:createPageNode(num)
    local offsetX = 30
    local startX = -(num - 1) * 0.5 * offsetX

    self.ui.m_pageNode:removeAllChildren()
    for i = 1, num do
        local sp = CCLoadSprite:call("createSprite", "Gold_02_gold_new.png")
        self.ui.m_pageNode:addChild(sp)
        sp:setPositionX(startX + offsetX * (i - 1))
        sp:setTag(i)
    end

    self.pageIcon = CCLoadSprite:call("createSprite", "Gold_01_gold_new.png")
    self.ui.m_pageNode:addChild(self.pageIcon)
end

function integrateShadowDragonView:refreshTab()
    local cnt = self.mgr:getBossCnt()
    if cnt > 1 then
        self.ui.m_tabNode:setVisible(true)
        self.ui.m_leftBtn:setVisible(self.idx ~= 1)
        self.ui.m_rightBtn:setVisible(self.idx ~= cnt)

        if not self.pageIcon then self:createPageNode(cnt) end

        local dot = self.ui.m_pageNode:getChildByTag(self.idx)
        local x, y = dot:getPosition()
        self.pageIcon:setPosition(x, y)
    else
        self.ui.m_tabNode:setVisible(false)
    end
end

function integrateShadowDragonView:getReward(ref)
    local rewardId = ""
    if ref then rewardId = ref:getCString() end
    if self.rewardId and self.rewardId == rewardId then
        local reward = GlobalData:call("getCachedRewardData", self.rewardId)
        self.rewardData = arrayToLuaTable(reward)
        self:showReward()
    end
end

function integrateShadowDragonView:setAllBtnVisible(visible)
    self.ui.m_helpBtn:setVisible(visible)
    self.ui.m_rankBtn:setVisible(visible)
    self.ui.m_skillBtn:setVisible(visible)
end

function integrateShadowDragonView:onEnter()
    registerScriptObserver(self, self.getReward, "MSG_GET_REWARD_DETAIL_BACK")
    registerScriptObserver(self, self.refreshView, "msg.shadow.data")
end

function integrateShadowDragonView:onExit()
    unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
    unregisterScriptObserver(self, "msg.shadow.data")
end

function integrateShadowDragonView:onClickCoord()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
        PopupViewController:call("removeAllPopupView")

        local point = WorldController:call("getPointByIndex", atoi(self.boss.pointId))
        WorldMapView:call("gotoTilePoint", point)
    else
        SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, atoi(self.boss.pointId))
    end
end

function integrateShadowDragonView:showBossCoord()
    self.ui.m_pointText:setVisible(false)

    local point =  WorldController:call("getPointByIndex", atoi(self.boss.pointId))
    local str = getLang("102169", point.x, point.y)
    local finalStr = string.join("", "<s 18><c 84E9AAFF><h", str, "@1>")

    self.richText = replaceRichText(self.ui.m_pointText, finalStr, 888, true, false)
    local function onRegisterHyper() self:onClickCoord() end
    local handlerSetHyperlink = self:registerHandler(onRegisterHyper)
    self.richText:call("SetHyperlinkTextClickLuaCallback", handlerSetHyperlink)
end

local internal = 108
function integrateShadowDragonView:showReward()
    self.ui.m_itemNode:removeAllChildren()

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
    local showMore = #rewardItems > 5

    if showMore then num = 5 end
    local startX = math.floor(num / 2) * -internal
    if num % 2 == 0 then startX = startX + internal / 2 end

    local function addMoreItem()
        local iconBg = CCLoadSprite:call("createSprite", "tool_5.png")
        iconBg:setPositionX(startX)
        CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 76, true)

        self.moreIcon = CCLoadSprite:call("createSprite", "MonsterAttack_4.png")
        self.moreIcon:setPositionX(startX)
        CCCommonUtilsForLua:setSpriteMaxSize(self.moreIcon, 78, true)

        local bg = CCLoadSprite:call("createSprite", "BG_zhuangbeiwaikuang.png")
        bg:setPositionX(startX)
        CCCommonUtilsForLua:setSpriteMaxSize(bg, 78, true)
        
        self.ui.m_itemNode:addChild(bg)
        self.ui.m_itemNode:addChild(iconBg)
        self.ui.m_itemNode:addChild(self.moreIcon)
    end

    for index, reward in ipairs(rewardItems) do 
        if showMore and index == 5 then
            addMoreItem()
            break
        end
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

function integrateShadowDragonView:onTouchBegan(x, y)
    if isTouchInside(self.moreIcon, x, y) then
        self.touchPoint = ccp(x, y)
        self.ui.m_moreDesc:setVisible(true)
        return true
    end
end

function integrateShadowDragonView:onTouchMoved(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then
        self.ui.m_moreDesc:setVisible(false)
    end
end

function integrateShadowDragonView:onTouchEnded(x, y)
    self.ui.m_moreDesc:setVisible(false)
end

function integrateShadowDragonView:onClickHelp()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local desc = CCCommonUtilsForLua:call("getPropByIdGroup", "worldboss", self.bossId, "desc")
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(desc))
	PopupViewController:addPopupView(view)
end

function integrateShadowDragonView:onClickRank()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.WelfareIntegrate.shadowDragon.integrateShadowRankView").new(self.bossId, self.bossType)
    PopupViewController:addPopupInView(view)
end

function integrateShadowDragonView:onClickSkill()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
     if self.bossId == "930027" then
        local view = Drequire("game.WelfareIntegrate.shadowDragon.integrateShadowSkillView").new(self.bossId, self.killTimes)
        PopupViewController:addPopupView(view)
     else
        local view = Drequire("game.WelfareIntegrate.shadowDragon.integrateShadowSkillViewOld").new(self.bossId, self.killTimes)
        PopupViewController:addPopupView(view)
     end
    
end

function integrateShadowDragonView:onClickLeft()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.idx = self.idx - 1
    self:refreshView()
end

function integrateShadowDragonView:onClickRight()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.idx = self.idx + 1
    self:refreshView()
end

return integrateShadowDragonView