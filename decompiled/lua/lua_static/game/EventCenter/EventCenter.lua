--[[
    EventCenter
    赛事中心-城内建筑
]]
local GiantDragonMgrIns = require("game.activity.GiantDragon.GiantDragonMgr").getInstance()
local EventCenter = class("EventCenter", cc.Layer)
local BUBBLE_TAG = 1000

function EventCenter:ctor(raceType)
	self:initView(raceType)
end

function EventCenter:initView(raceType)
	CCLoadSprite:call("loadDynamicResourceByName", "EventCenter_face")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleSeasonEight_face")
    CCLoadSprite:call("loadDynamicResourceByName", "worldCup_face")
    CCLoadSprite:call("loadDynamicResourceByName", "WorldCraft_face")
    CCLoadSprite:call("loadDynamicResourceByName", "ConferenceTournament_face")
    self.ecCtrl = require("game.EventCenter.EventCenterController").getInstance()
	self.raceType = raceType
	self.touchNode = cc.Node:create()
    self.touchNode:setAnchorPoint(0.5, 0.5)
    self.touchNode:setContentSize(200, 200)
    self.touchNode:setPositionY(60)
	self:addChild(self.touchNode)

	self.m_nodeRoot = cc.Node:create()
	self:addChild(self.m_nodeRoot)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
	self:registerScriptHandler(onNodeEvent)

	self.startTouchPt = cc.p(0, 0)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end
	self:registerScriptTouchHandler(touchHandle)
	self:setTouchEnabled(true)
	-- self:setSwallowsTouches(true)
	self:setLocalZOrder(2000)
	self:initSpine()
    self:initName()

    local function callback()
        self:initBubble()
    end
    performWithDelay(self, callback, 5.0)
    
	self:setAnchorPoint(0, 0)
	self:setContentSize(cc.size(0, 0))

	return true
end

function EventCenter:onEnter()
	registerScriptObserver(self, self.onShow, "name_show")
	registerScriptObserver(self, self.onHide, "name_hide")
    registerScriptObserver(self, self.initBubble, "MsgUpdateEventCenterBubble")
end

function EventCenter:onExit()
	unregisterScriptObserver(self, "name_show")
    unregisterScriptObserver(self, "name_hide")
    unregisterScriptObserver(self, "MsgUpdateEventCenterBubble")
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
end

function EventCenter:onShow()
    self.nameNode:setVisible(true)
end

function EventCenter:onHide()
    self.nameNode:setVisible(false)
end

function EventCenter:initName()
	self.nameNode = CCNode:create()
	self.nameNode:setPositionY(200)
    local nameBg = CCLoadSprite:createSprite("frame_02png.png")
	self:addChild(self.nameNode)
	self.nameNode:addChild(nameBg)
    
	local nameLabel = CCLabelIF:call("create", getLang(""))
    nameLabel:call("setHorizontalAlignment",cc.TEXT_ALIGNMENT_CENTER)
    nameLabel:call("setString", getLang("168620")) -- 168620=赛事中心
    nameLabel:call("setFontSize", 20)
    nameLabel:call("setColor",cc.c3b(255, 229, 180))
    nameLabel:setAnchorPoint(ccp(0.5, 0.5))
	self.nameNode:addChild(nameLabel)
	self.nameNode:setVisible(false)
end

function EventCenter:initSpine()
    -- self.raceType 0-龙裔 1-维京 2-大和 3-华夏 4-新月
    local anim = { "long", "weijing", "dahe", "huaxia", "xinyue" }
    local pos  = { cc.p(2350, 1630), cc.p(3000, 1150), cc.p(3050, 1470), cc.p(2700, 1550), cc.p(2650, 1500) }

    local wpath = cc.FileUtils:getInstance():getWritablePath()
    local dpath = wpath .. "dresource/"
    local json = dpath .. "EventCenterSpine_face.json"
    local atlas = dpath .. "sk_EventCenterSpine_face.atlas"

    if cc.FileUtils:getInstance():isFileExist(json) == false
        or cc.FileUtils:getInstance():isFileExist(atlas) == false then
        -- json = "Spine/World/rm.json"
        -- atlas = "World/World_3.atlas"
        return
    end

    self.eventCenterSpine = IFSkeletonAnimation:call("create", json, atlas)
	if self.eventCenterSpine then 
		-- self.eventCenterSpine:setScale(3)
        self.eventCenterSpine:setToSetupPose()
        self.eventCenterSpine:setAnimation(0, anim[self.raceType+1], true)
        self:addChild(self.eventCenterSpine)
        self:setPosition(pos[self.raceType+1])

        local particleName = {"EventCenterStar", "EventCenterWater1", "EventCenterWater2"}
        local particlePos = {cc.p(0, 200), cc.p(-400, 0), cc.p(400, 0)}
        for index, value in ipairs(particleName) do
            local particle = ParticleController:call("createParticle", value)
            -- particle:setPositionType(1)
            particle:setPosition(particlePos[index])
            self:addChild(particle)
        end
    end
end

function EventCenter:initBubble()
    self:removeChildByTag(BUBBLE_TAG)
    self.m_bubbleBg = nil
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end

    --巨龙活跃活动
    if GiantDragonMgrIns:checkOpen() then
        CCLoadSprite:call("loadDynamicResourceByName", "GiantDragon_face")
        local picName = GiantDragonMgrIns:checkHightLetter() and "GiantDragon_LetterIconH" or "GiantDragon_LetterIconL"
        if GiantDragonMgrIns:checkHadAcceptTask() then
            picName = 'GiantDragon_enterIcon'
        end
        local curTime = getTimeStamp()
        local openTime = atoi(GiantDragonMgrIns:getCurDataMem("openTime")) / 1000
        if curTime < openTime then
            local remainingDay = math.ceil((openTime - curTime) / Seconds_Per_Day)
            picName = table.concat({ "GiantDragon_num", remainingDay }) 
        end
        local node, bubbleCheckImg, iconSpr = self:createBubble(picName)
        if node then
            if curTime < openTime then
                iconSpr:setPositionY(195)
            end
            local picFrame = utils.getSafeSpriteFrame( 'GiantDragon_iconBg.png', "but_03.png" )
            if picFrame then
                bubbleCheckImg:setSpriteFrame(picFrame)
            end
            node:setTag(BUBBLE_TAG)
            self:addChild(node)
            local mb1 = cc.MoveBy:create(1, CCPointMake(0, 30))
            local seq = cc.Sequence:create(mb1, mb1:reverse())
            node:runAction(cc.RepeatForever:create(seq))
            self.m_bubbleBg = bubbleCheckImg -- 用于头像响应点击的节点
        end
        return
    end

    local runningAct = nil
    local commingAct = nil
    local icon_show = nil

    if runningAct == nil 
    and self.ecCtrl.canGetDailyRw == 1 then
        icon_show = "ziyuanzhan_baoxiang"
        runningAct = true
    end

    if runningAct == nil then
        local config = CCCommonUtilsForLua:getGroupByKey("contest_center")
        for _, configData in pairs(config) do
            local eventObj = ActivityController:call("getInstance"):call("getActObj", configData.activity_id)
            if eventObj then
                local stageObj = eventObj:call("getCurActivityStageAndLeftTime")
                if stageObj and stageObj.curStage then
                    if stageObj.curStage == ActivityStage.ActivityStage_Running 
                    and not string.isNilOrEmpty(configData.icon_show) then
                        icon_show = configData.icon_show
                        runningAct = stageObj
                        break
                    elseif commingAct == nil and stageObj.curStage == ActivityStage.ActivityStage_Comming then
                        commingAct = stageObj
                    end
                end
            end
        end
    end
    
    if runningAct then -- 正在进行
        local node, bubbleCheckImg = self:createBubble(icon_show)
        if node then
            node:setTag(BUBBLE_TAG)
            self:addChild(node)
            local mb1 = cc.MoveBy:create(1, CCPointMake(0, 30))
            local seq = cc.Sequence:create(mb1, mb1:reverse())
            node:runAction(cc.RepeatForever:create(seq))
            self.m_bubbleBg = bubbleCheckImg -- 用于头像响应点击的节点
        end
    end
end

function EventCenter:createBubble(icon)
    local nodeBtn = cc.Node:create()

    local btn = CCLoadSprite:call("createSprite", "but_03.png")
    btn:setAnchorPoint(cc.p(0.5, 0))
    btn:setPositionY(125)
    nodeBtn:addChild(btn)
    btn:setScale(1.5)

    local iconSpr = getSafeSprite(icon and icon .. ".png", "daily_shortmen.png")
    if iconSpr then
        iconSpr:setPositionY(180)
        iconSpr:setAnchorPoint(0.5,0)
        nodeBtn:addChild(iconSpr)
        iconSpr:setScale(1)
    end

    nodeBtn:setScale(0.7)
    nodeBtn:setPosition(ccp(0, 120))
    return nodeBtn, btn, iconSpr
end

function EventCenter:onTouchBegan(x, y)
    self.m_touchType = 0
	self.startTouchPt = cc.p(x, y)
	if self.m_nodeRoot and self.m_nodeRoot:isVisible() and self.touchNode then
		if isTouchInside(self.touchNode, x ,y) then
			self.m_touchType = 1
			return true
        elseif isTouchInside(self.m_bubbleBg, x ,y) then
			self.m_touchType = 2
			return true
		end
	end

	return false
end

function EventCenter:onTouchMoved(x, y)

end

function EventCenter:onTouchEnded(x, y)
	-- 判断点击或者拖动，如果是拖动，则不打开界面
	if self.m_touchType > 0 and cc.pGetDistance(self.startTouchPt, cc.p(x, y)) <= 10 then
        if self.m_touchType == 2 and GiantDragonMgrIns:checkOpen() then
            local selfPosX,selfPosY = self:getPosition()
            local screenX,screenY = ImperialScene:call("onGetSceenPt", selfPosX, selfPosY + 300)
            GiantDragonMgrIns:showView(ccp(screenX,screenY))
            if GiantDragonMgrIns:isCanOpenView() then
                LogController:sendBiEvent("GiantDragonAct_ClickEnvelope", {type = 1})
            else
                LogController:sendBiEvent("GiantDragonAct_ClickNum")
            end
        else
            SoundController:call("sharedSound"):call("playEffects", Music_Sfx_click_button)
            -- 打开界面
            local view = Drequire("game.EventCenter.EventCenterView"):create()
            PopupViewController:addPopupInView(view)
        end
	end
end

return EventCenter