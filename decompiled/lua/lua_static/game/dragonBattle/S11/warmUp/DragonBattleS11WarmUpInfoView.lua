-- 巨龙S11预热活动信息界面
local DragonBattleS11WarmUpInfoView = class("DragonBattleS11WarmUpInfoView",
	function()
		return PopupBaseView:create()
	end
)

function DragonBattleS11WarmUpInfoView:create(param)
	local view = DragonBattleS11WarmUpInfoView.new()
	Drequire("game.dragonBattle.S11.warmUp.DragonBattleS11WarmUpInfoView_ui"):create(view, 1)
	if view:initView(param) then
		return view
	end
end

function DragonBattleS11WarmUpInfoView:initView(param)
    CCLoadSprite:call("loadDynamicResourceByName", "AllianceFlag9_face")
	self.dbs11Ctrl = require("game.dragonBattle.S11.DragonBattleS11Controller").getInstance()
	self:setHDPanelFlag(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then
		self.ui.nodeccb:setScale(2.0)
	end

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
	self.param = param
	self:setView()

	return true
end

function DragonBattleS11WarmUpInfoView:setView()
	self.ui.m_node1:setVisible(self.param.showType == 1)
	self.ui.m_node2:setVisible(self.param.showType == 2)
	self.ui.m_node3:setVisible(self.param.showType == 3)
	if self.param.showType == 1 then
		self.ui.m_lblTitle1:setString(self.param.title)
		self:setViewRule()
	elseif self.param.showType == 2 then
		self.ui.m_lblTitle2:setString(self.param.title)
        self:setViewSchedule()
	elseif self.param.showType == 3 then
		self:setViewReward()
	end
end

function DragonBattleS11WarmUpInfoView:onTouchBegan(x, y)
    local node = self.ui["m_touchNode"..self.param.showType]
	if not isTouchInside(node, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function DragonBattleS11WarmUpInfoView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function DragonBattleS11WarmUpInfoView:onCloseButtonClick()
	self:call("closeSelf")
end

function DragonBattleS11WarmUpInfoView:getNowTime()
    return getTimeStamp()
end

function DragonBattleS11WarmUpInfoView:setViewSchedule()
    if not self.scheduleNode then
        self.ui.m_pScheduleNode:removeAllChildren()
        local scheduleNode = Drequire("game.dragonBattle.S11.DragonBattleS11ScheduleNode"):create({showText=true, showBg = false})
        self.ui.m_pScheduleNode:addChild(scheduleNode)
        self.scheduleNode = scheduleNode
    end
	local index = self.param.scheduleStateIdx
    local nowStateIdx = self.scheduleNode:getNowStateIdx()
    local curIdx = (index >= nowStateIdx) and index or nowStateIdx
    self.scheduleNode:updateScheduleState(curIdx, curIdx, true)
end

function DragonBattleS11WarmUpInfoView:addParticle( originX)
	local prefix = "Feedback_"
	local count = 4
	for i = 2, count do
		local particle = ParticleController:call("createParticle", prefix .. i)
		particle:setPositionType(1)
		particle:setContentSize(cc.size(1000, 1000))
		particle:setPositionX(originX)
		self.ui.m_proNode:addChild(particle)
	end
end

function DragonBattleS11WarmUpInfoView:setViewRule()
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_layerContent:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_layerContent:addChild(scrollView)

    local ruleContent = cc.Label:createWithSystemFont(self.param.des, "Helvetica", 21, cc.size(viewSize.width,0))
    ruleContent:setColor(cc.c3b(204, 240, 236))
    scrollView:addChild(ruleContent)
    scrollView:setContentSize(ruleContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - ruleContent:getContentSize().height))
end

function DragonBattleS11WarmUpInfoView:setViewReward()
    self.ui.m_lblTitle3:setString(self.param.title)
    self.ui.m_lblTitle4:setString(self.param.title2)
    self.ui.m_layerReward:removeAllChildren()
    local tn = utils.getMultiRewardNode(self.param.rewardData,{540,"a_null.png",
    60,108,1,{cc.c3b(255, 255, 255),18} })
    self.ui.m_layerReward:addChild(tn)

    local animationObj = utils.createSpineAnimation("sk_AllianceFlag9_face.atlas", "skinparticle/AllianceFlag9_face.json")
    if animationObj then
        self.ui.m_rewardAni:addChild(animationObj)
        animationObj:setAnimation(0, "animation", true)
    end

    -- para4="52525524;julong_icon_01|52525523;julong_icon_01|52525525;julong_icon_01"
    local actId = tostring(self.dbs11Ctrl:getWarmUpActId())
    local para4 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", actId, "para4") 
    if string.isNilOrEmpty(para4) then return end
    local skinTbl = string.split(para4, "|") or {}
    for i,v in ipairs(skinTbl) do
        local skinCellData = string.split(v, ";") or {}
        self.ui["m_skinNode"..i]:setVisible(true)
        local showAni = not string.isNilOrEmpty(skinCellData[5])
        self.ui["m_skinIcon"..i]:setVisible(not showAni)
        self.ui["m_skinIcon"..i]:setSpriteFrame(CCLoadSprite:call("loadResource", skinCellData[2] .. ".png"))
        local posx = atoi(skinCellData[3]) or 0
        local posy = atoi(skinCellData[4]) or 0
        local iconPos = ccp(posx,posy)
        self.ui["m_skinIcon"..i]:setPosition(iconPos)
        self.ui["m_lblSkinName"..i]:setString(getLang(skinCellData[1]))
    end
end

return DragonBattleS11WarmUpInfoView