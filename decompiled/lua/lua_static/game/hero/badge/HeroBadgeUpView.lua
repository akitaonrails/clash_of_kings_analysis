-- @Author: yanwei
-- @Date: 2021-02-25 18:30:08
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-02-25 18:30:08
-- 英雄信物强化
local HeroBadgeItemBase = Drequire('game.hero.badge.HeroBadgeItemBase')
local HeroBadgeUpView = class('HeroBadgeUpView', PopupBaseView, HeroBadgeItemBase)
local Utils = Drequire('game.formationTrain.utils.Utils')

local UpState = {
    StateLevel = 1,
    StateStar = 2,
    StateMax = 3,
}


local isPlayAction = false 

function HeroBadgeUpView:create(badgeObj)
    local view = HeroBadgeUpView.new()
    Drequire("game.hero.badge.HeroBadgeUpView_ui"):create(view, 1)
    if view:initView(badgeObj) then
        return view
    end
end


function HeroBadgeUpView:initView(badgeObj)
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
        self.ui.m_nodeBottom:setPositionY(self.ui.m_nodeBottom:getPositionY()+Cocos_iPhoneXBottomSpace)
	end
    self.control = HeroBadgeController:getInstance()
    self.badgeModel = self.control:getBadgeModel()
    self.configModel = self.control:getConfigModel()
    self.m_badgeObj = badgeObj -- 选择强化的信物
    --强化道具，主道具，副道具
    if badgeObj.baseConfig.exp_item_1 then
        self.m_itemIds = {badgeObj.baseConfig.exp_item_1,badgeObj.baseConfig.exp_item_2}
    else
        self.m_itemIds = {self.configModel:getServerConfig().k3}
    end
    self:refreshView()
    for i=1,2 do
        local itemId =  self.m_itemIds[i]
        self.ui["m_itemNode"..i]:setVisible(itemId~=nil)
        if itemId then
            self.ui["m_nodeIcon"..i]:removeAllChildren()
            CCCommonUtilsForLua:createGoodsIcon(itemId,  self.ui["m_nodeIcon"..i], cc.size(50, 50))
            self.ui["m_nodeIcon"..i]:removeChildByTag(GOODS_BG_TAG)
            if #self.m_itemIds > 1 then
                local direct = i == 1 and -1 or 1
                self.ui["m_itemNode"..i]:setPositionX(direct * 150)
            end
        end
    end

    self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	self.startTouchPt = cc.p(0, 0)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

    self:initCResponseHandler()
    return true
end

function HeroBadgeUpView:playUpgradeAni()
    -- 升级动画
    if not self.m_spinUp1 then
        self.m_particleUp1 = Utils.createParticle('upgradexx')
        self.ui.m_effectUp1:addChild(self.m_particleUp1)

        self.m_spinUp1 = Utils.createSpine('sk_badge_upgrade', nil,'sk_badge_upgrade')
        if not self.m_spinUp1 then
            return
        end
        self.ui.m_effectUp1:addChild(self.m_spinUp1)
        self.m_spinUp1:registerSpineEventHandler(function(event) 
            self.ui.m_effectUp1:setVisible(false)
        end, spEventType.SP_ANIMATION_COMPLETE)
    end
    if not self.m_spinUp2 then
        self.m_spinUp2 = Utils.createSpine('sk_badge_upgrade', nil,'sk_badge_upgrade')
        if not self.m_spinUp2 then
            return
        end
        self.ui.m_effectUp2:addChild(self.m_spinUp2)
        self.m_spinUp2:registerSpineEventHandler(function(event) 
            self.ui.m_effectUp2:setVisible(false)
        end, spEventType.SP_ANIMATION_COMPLETE)
    end
    self.ui.m_effectUp1:setVisible(true)
    self.ui.m_effectUp2:setVisible(true)
    -- self.m_spinUp1:setToSetupPose()
    -- self.m_spinUp2:setToSetupPose()
    self.m_spinUp1:setAnimation(0, '1jiantou', false)
    self.m_spinUp2:setAnimation(0, '2blue', false)
    self.m_particleUp1:resetSystem()
end

function HeroBadgeUpView:playRisingStarAni()
    -- 升星动画
    if not self.m_spinStar1 then
        self.m_spinStar1 = Utils.createSpine('sk_badge_risingstar', nil,'sk_badge_risingstar')
        if not self.m_spinStar1 then
            return
        end
        self.ui.m_effectStar1:addChild(self.m_spinStar1)
        self.m_spinStar1:registerSpineEventHandler(function(event) 
            self.ui.m_effectStar1:setVisible(false)
        end, spEventType.SP_ANIMATION_COMPLETE)
    end
    if not self.m_spinStar2 then
        self.m_spinStar2 = Utils.createSpine('sk_badge_risingstar', nil,'sk_badge_risingstar')
        if not self.m_spinStar2 then
            return
        end
        self.ui.m_effectStar2:addChild(self.m_spinStar2)
        self.m_spinStar2:registerSpineEventHandler(function(event) 
            self.ui.m_effectStar2:setVisible(false)
        end, spEventType.SP_ANIMATION_COMPLETE)
    end
    self.ui.m_effectStar1:setVisible(true)
    self.ui.m_effectStar2:setVisible(true)
    -- self.m_spinStar1:setToSetupPose()
    -- self.m_spinStar2:setToSetupPose()
    self.m_spinStar1:setAnimation(0, 'animation1', false)
    self.m_spinStar2:setAnimation(0, 'animation2', false)
end

function HeroBadgeUpView:refreshView()
    local nextState = self.badgeModel:getNextState(self.m_badgeObj)

    self:setNormalPros({
        icon = self.ui.m_badgeIcon,
        name = self.ui.m_badgeName,
        star = self.ui.m_badgeStar,
        level = self.ui.m_badgeLevel,
        color = self.ui.m_badgeColor,
        hero = self.ui.m_nodeHero,
        belong = self.ui.m_nodeBelong,
        frameColor = self.ui.m_badgeFrame,
        colorEffect = self.ui.m_colorEffect,
    }, self.m_badgeObj);
    self.ui.m_lblLevelNow:setString('Lv'..self.m_badgeObj.level)
    self.ui.m_badgeLevelNext:setString('Lv'..(tonumber(self.m_badgeObj.level)+1))
    
     if isPlayAction then
        CResponseManager:getInstance():playAvatarAni(AVATAR_TYPE.NumberEffect,self.ui.m_badgeLevelNext,false,false,CResponseManager:getInstance():getCenterPos(self.ui.m_badgeLevelNext))
    end
    -- 属性
    local power = 0
    if PowerCtrl:getInstance():isOpenBadgePower() then
        power = self.control:getSingleHeroBadgeAllPower(self.m_badgeObj.attUpLevel, self.m_badgeObj.baseConfig.color, self.m_badgeObj.star, self.m_badgeObj.level)
        self.ui.m_lblPower:setString(CC_CMDITOA(power))
        self.ui.m_oldPower:setVisible(false)
        self.ui.m_nodePower:setVisible(true)
        self.m_curPower = power
    else
        power = self.ui.m_badgeFight:setString(self.m_badgeObj.power)
        self.ui.m_oldPower:setVisible(true)
        self.ui.m_nodePower:setVisible(false)
    end

    self.ui.m_frameHead:setVisible(self.m_badgeObj.put ~= '0')
    --调整星级位置
    self:adjustStarPos(self.ui.m_badgeStar, self.m_badgeObj)
    local params = {pos = 2, space = 34, next = true, bg = true}
    local prosNode, height, prosData = self:createBadgePros(self.m_badgeObj, params)
    self.ui.m_badgePros:removeAllChildren()
    self.ui.m_badgePros:addChild(prosNode)

    --升级升星
    self.ui.m_nodeNext:setVisible(false)
    self.ui.m_lblMaxDesc:setVisible(false)
    self.ui.m_lblDesc:setVisible(false)
    self.m_nextState = nextState
    if nextState == UpState.StateLevel then
        --可升级
        local color = self.m_badgeObj.baseConfig.color
        local star = self.m_badgeObj.star
        local level = self.m_badgeObj.level
        local upConfig = self.configModel:getLvUpByColorStarLevel(color, star, tonumber(level+1))
        local count = 0
        if upConfig then
            count = tonumber(upConfig.exp)
        end
        for i,itemId in ipairs(self.m_itemIds) do
            local userCount = getToolCount(itemId)
            self.ui["m_itemSum"..i]:setString(CC_ITOA_2K(userCount)..'/')
            self.ui["m_itemNum"..i]:setString(CC_CMDITOA(count))
            local color = count>userCount and  cc.c3b(255,0,0) or cc.c3b(255,255,255)
            self.ui["m_itemNum"..i]:setColor(color)
        end
  
        self.m_upExp = count
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnUp, getLang('5000030'))
        self.ui.m_nodeNext:setVisible(true)

        self.ui.m_lblDesc:setVisible(true)
        local maxLevel = self.badgeModel:getMaxLevelByObj(self.m_badgeObj)
        self.ui.m_lblDesc:setString(getLang('52145722', maxLevel-tonumber(level)))--52145722=距离下次升星还有{0}级
    elseif nextState == UpState.StateStar then
        -- 可升星
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnUp, getLang('169833'))--169833=升星
        self.ui.m_lblMaxDesc:setVisible(true)
        self.ui.m_lblMaxDesc:setString(getLang('671748')) --671748=请开始提升星级
    else
        -- 已满
        self.ui.m_btnUp:setEnabled(false)
        self.ui.m_lblMaxDesc:setVisible(true)
        self.ui.m_lblMaxDesc:setString(getLang('671749')) --671749=已达到最大等级
    end
    self.ui.m_bgStarNor2:setVisible(nextState == UpState.StateLevel)
    self.ui.m_bgStarMax2:setVisible(nextState ~= UpState.StateLevel)
    -- 道具消耗
    self.ui.m_itemNode:setVisible(nextState == UpState.StateLevel)
end

function HeroBadgeUpView:refreshToolNum()
	for i,itemId in ipairs(self.m_itemIds) do
        local userCount = getToolCount(itemId)
        self.ui["m_itemSum"..i]:setString(CC_ITOA_2K(userCount)..'/')
        self.ui["m_itemNum"..i]:setString(CC_CMDITOA(self.m_upExp))
        local color = self.m_upExp>userCount and  cc.c3b(255,0,0) or cc.c3b(255,255,255)
        self.ui["m_itemNum"..i]:setColor(color)
    end
end

function HeroBadgeUpView:onClickUp()
    -- 强化
    local cmdManager = self.control:getCmdManager()
    if self.m_nextState == UpState.StateLevel then
        -- 判断道具
        for i,itemId in ipairs(self.m_itemIds) do
            local userCount = getToolCount(itemId)
            if userCount<tonumber(self.m_upExp) then
                self:goItemGetMethod(itemId)
                return
            end
        end

        self:onCResponseFunction("refreshClickNum")
		self.upgrading = true
        isPlayAction = true
        cmdManager:reqUpgrade(self.m_badgeObj.uuid)

    elseif self.m_nextState == UpState.StateStar then
        cmdManager:reqUpStar(self.m_badgeObj.uuid)
    end
end
function HeroBadgeUpView:goItemGetMethod(itemId)
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId)
	if view then
		PopupViewController:call("addPopupView", view)
    end
end
function HeroBadgeUpView:onClickGet(pSender)
    local tag = pSender:getTag()
    local itemId = self.m_itemIds[tag]
    self:goItemGetMethod(itemId)
end

function HeroBadgeUpView:onClickFAQ()
    self.control:showGuideView()
end

function HeroBadgeUpView:onUpgrade(tbl)
    self:playUpgradeAni()
    if PowerCtrl:getInstance():isOpenBadgePower() then
        local oldPower = self.m_curPower
        self:refreshView()
        local subPower = self.m_curPower - oldPower
        PowerCtrl:getInstance():showPowerAni(self, subPower)
    else
        self:refreshView()
    end
    self.upgrading = false
end

function HeroBadgeUpView:onUpStar(tbl)
    self:playRisingStarAni()
    if PowerCtrl:getInstance():isOpenBadgePower() then
        local oldPower = self.m_curPower
        self:refreshView()
        local subPower = self.m_curPower - oldPower
        PowerCtrl:getInstance():showPowerAni(self, subPower)
    else
        self:refreshView()
    end
end

function HeroBadgeUpView:onEnter()
    gNotifierCenter:listen(PAYMENT_COMMAND_RETURN, self.refreshToolNum, self)
    gNotifierCenter:listen(Events.HeroBadgeOnUpgrade, self.onUpgrade, self)
    gNotifierCenter:listen(Events.HeroBadgeOnUpStar, self.onUpStar, self)
    self:onCResponseFunction("onEnter")
end

function HeroBadgeUpView:onExit()
    gNotifierCenter:ignore(PAYMENT_COMMAND_RETURN, self.refreshToolNum, self)
    gNotifierCenter:ignoreScope(self)
    self:onCResponseFunction("onExit")
end


function HeroBadgeUpView:initCResponseHandler()
     
	if not  CCCommonUtilsForLua:isFunOpenByKey("long_press_operation_2") then 
		return
	end 
	local params = {}
	params.continuou_data = {}
	params.longPress_data = {}
	params.moduleType = 5
	local callBack = function()
        
		if self.upgrading then 
			return 
		end 
        
        if not tolua.isnull(self) then 
             local cmdManager = self.control:getCmdManager()
            if self.m_nextState == UpState.StateLevel then
            -- 判断道具
                for i,itemId in ipairs(self.m_itemIds) do
                    local userCount = getToolCount(itemId)
                    if userCount<tonumber(self.m_upExp) then
                        self:goItemGetMethod(itemId)
                        return
                    end
                end
                self.upgrading = true
                cmdManager:reqUpgrade(self.m_badgeObj.uuid)
                isPlayAction = true
                self.mCResponse:refreshRequestNum()
            else 
                self.mCResponse.m_touchIdx = 0
            end
       

        end 
        
		-- if not tolua.isnull(self) then
		-- 	local state = self:getUIState()
		-- 	local baseConfigs = self.config:getBaseConfigsByArmy(self.curPageIdx,self.aymyType)
		-- 	local baseConfig = baseConfigs[self.curBallIdx]
		-- 	local ballIndex = tonumber(baseConfig.index)
		-- 	if state == UI_STATE.UP_BASE then
		-- 		self.upgrading = true
		-- 		BattleBookCtl:reqUP(self.bookUuid,ballIndex)
		-- 	else 
		-- 		self.mCResponse.m_touchIdx = 0
		-- 	end 
		-- end
	end 


	params.longPress_data.requestCallback = callBack
	params.clickBtn = self.ui.m_btnUp
	params.obj = self
	self.mCResponse = Drequire("game.activity.ContinuousResponse.CResponseHandler"):create(params)
    
end 

function HeroBadgeUpView:onCResponseFunction(name)

	if  self.mCResponse  then
		if self.mCResponse[name] then 
			self.mCResponse[name](self.mCResponse)
		end 
	end 
end 

function HeroBadgeUpView:onTouchBegan( x, y )
	-- self.startTouchPt = cc.p(x, y)
	-- self.startTime = os.time()

	if  self.ui.m_btnUp:isEnabled() and  isTouchInside(self.ui.m_btnUp, x, y) then 
		self:onCResponseFunction("openCResponseHandler")
	-- elseif isTouchInside(self.ui.m_listNode, x, y) then
	-- 	self.touchType = 1
	end
	return true
end

function HeroBadgeUpView:onTouchEnded( x, y )


	self:onCResponseFunction("closeCResponseHandler")
 
	
end

return HeroBadgeUpView