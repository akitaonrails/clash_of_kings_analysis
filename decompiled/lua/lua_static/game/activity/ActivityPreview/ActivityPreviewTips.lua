-- 预告领奖界面
local ActivityPreviewTips = class("ActivityPreviewTips", function() return PopupBaseView:create() end)
ActivityPreviewTips.__index = ActivityPreviewTips

--------------------------------------------------------------------------
function ActivityPreviewTips.create(params,okCallback)
	local view = ActivityPreviewTips.new()
	if view:initView(params,okCallback) then
        return view
    end
end

function ActivityPreviewTips:initView(params,okCallback)
	if self:init(true, 0) == false then
		print("ActivityPreviewTips init error")
    	return false
	end
    self:setHDPanelFlag(true)
    local proxy = cc.CCBProxy:create()
    local node = CCBReaderLoad("ActivityPreviewTips.ccbi", proxy, self)
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    node:registerScriptHandler(onNodeEvent)
    self:addChild(node)
    local winSize = cc.Director:sharedDirector():getIFWinSize()
    self:setContentSize(winSize)

	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            -- return self:onTouchMoved(x,y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
	-- self:setSwallowsTouches(true)
	self.m_params = params
	self.v_okCallback = okCallback
	self.viewCtrl = require("game.activity.ActivityPreview.ActivityPreviewController").getInstance()
	
	-- 按钮文本
	CCCommonUtilsForLua:setButtonTitle(self.m_btnOK, getLang("101313"))
	-- 标题
	self.m_labelTitle:setString(getLang("53119874"))
	
	-- 内容
	local subSize = self.m_subLayer:getContentSize()
	local subWidth = subSize.width
	local m_contentLabel = cc.LabelTTF:create()
	m_contentLabel:setDimensions(CCSize(subWidth, 0))
	m_contentLabel:setString(getLang("53119875"))
	m_contentLabel:setColor(ccc3(255, 255, 255))
	m_contentLabel:setFontSize(24)
	m_contentLabel:setVerticalAlignment(kCCVerticalTextAlignmentCenter)
	m_contentLabel:setHorizontalAlignment(kCCTextAlignmentLeft)
	if (CCCommonUtilsForLua:call("isFlip")) then
	   m_contentLabel:setHorizontalAlignment(kCCTextAlignmentRight)
	end
	m_contentLabel:setPosition(ccp(0, 0))
	local totalHeight = m_contentLabel:getContentSize().height
	if totalHeight > self.m_subLayer:getContentSize().height + 5 then
		local scroll = cc.ScrollView:create(CCSize(subWidth, subSize.height))
		scroll:setContentSize(CCSize(subWidth, m_contentLabel:getContentSize().height))
		m_contentLabel:setAnchorPoint(ccp(0,0))
		scroll:addChild(m_contentLabel)
		self.m_subLayer:addChild(scroll)
		local gapWidth = subSize.width-m_contentLabel:getContentSize().width
		scroll:setPosition(ccp(gapWidth/2, 5))
		scroll:setDirection(kCCScrollViewDirectionVertical)
		scroll:setAnchorPoint(ccp(0, 0))
		scroll:setContentOffset(ccp(0, subSize.height-m_contentLabel:getContentSize().height))
	else
		m_contentLabel:setAnchorPoint(ccp(0, 0.5))
		if totalHeight < 46 then
			m_contentLabel:setHorizontalAlignment(kCCTextAlignmentCenter)
			m_contentLabel:setAnchorPoint(ccp(0.5, 0.5))
			m_contentLabel:setPositionX(subWidth*0.5)
		end
		self.m_subNode:addChild(m_contentLabel)
	end
	self.m_contentLabel = m_contentLabel

	self.rewardId = params.rewardId
    self:checkRewardId()

	self:refreshView()
	return true
end

function ActivityPreviewTips:refreshView()
	local getNum = 0
	if self.viewCtrl.m_curRewardNum and self.m_params.maxTimes then
		getNum = self.m_params.maxTimes - self.viewCtrl.m_curRewardNum
		self.m_lbRemain:setString(getLang("351344")..getNum.."/"..self.m_params.maxTimes)
	end
	if self.m_params.boxCd then
		local str = getLang(53119873,self.m_params.maxTimes,self.m_params.boxCd)
		self.m_ruleLabel:setString(str)
	end
	self:update()
end

function ActivityPreviewTips:update()
	if not self.m_params then
		return
	end
	local remainNum = atoi(self.m_params.maxTimes) - atoi(self.viewCtrl.m_curRewardNum)
	self.m_btnOK:setEnabled(remainNum>0)
	if remainNum<=0 then
		CCCommonUtilsForLua:setButtonTitle(self.m_btnOK, getLang("101312"))
		return
	end

	if self.viewCtrl.m_nextRewardTime then
		local now = GlobalData:call("getWorldTime")
		-- local _stamp = GlobalData:call("getTimeStamp")
		local offTime = self.viewCtrl.m_nextRewardTime - now
		if offTime < 0 then
			offTime = 0
		end
		local str = offTime <= 0 and getLang("101313") or format_time(offTime)
		CCCommonUtilsForLua:setButtonTitle(self.m_btnOK, str)
		self.m_btnOK:setEnabled(offTime<=0 and remainNum>0)
	end
end

function ActivityPreviewTips:onClickBtnOK()
	self.m_btnOK:setEnabled(false)
	self.viewCtrl:reqPreviewReward(self.m_params.activityId)

end

function ActivityPreviewTips:onClickBtnCancel(  )
	self:closeSelf()
end

function ActivityPreviewTips:onClickTip()
	self.m_desNode:setVisible(true)
	local function callback()
        self.m_desNode:setVisible(false)
	end
	performWithDelay(self, callback, 3)
end

function ActivityPreviewTips:onCloseButtonClick()
    self:closeSelf()
end

function ActivityPreviewTips:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function ActivityPreviewTips:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function ActivityPreviewTips:onTouchEnded(x, y)
	if (not isTouchInside(self.m_nodeBg, self.touchBeganX, self.touchBeganY)) then
		self:onClickBtnCancel()
	end
end

function ActivityPreviewTips:onEnter()
	if self.m_params and self.viewCtrl.m_nextRewardTime then
	    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
	end
	registerScriptObserver(self, self.refreshView, 'MSG_ActivityPreview_REWARD')
end

function ActivityPreviewTips:onExit()
	if self.m_entryId then
	    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	    self.m_entryId = nil
	end
	unregisterScriptObserver(self, 'MSG_ActivityPreview_REWARD')
end

function ActivityPreviewTips:checkRewardId()
    local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData", self.rewardId)

        local function onGetRewardDetailBack(ref)
            local rewardId = ""
            if ref then rewardId = ref:getCString() end
            if self.rewardId and self.rewardId == rewardId then
                CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
                local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
                local rwdData = arrayToLuaTable(reward)
                self:refreshRewardView(rwdData)
            end
        end
    
        local handler = self:registerHandler(onGetRewardDetailBack)
        CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
	else
        local rwdData = arrayToLuaTable(reward)
        self:refreshRewardView(rwdData)
    end
end

function ActivityPreviewTips:refreshRewardView(rwdData)
    self.m_rewards = {}
    for k, v in pairs(rwdData) do
        self.m_rewards[#self.m_rewards + 1] = v
    end	
    self.m_layerReward:removeAllChildren()
    local width = #self.m_rewards * 125
	width = width > 535 and 535 or width

    local tn = utils.getMultiRewardNode(self.m_rewards,{width,"icon_kuang.png",
    94,130,1,{cc.c3b(255, 255, 255),18},8})
    self.m_layerReward:addChild(tn)
	local height = self.m_layerReward:getContentSize().height
	self.m_layerReward:setContentSize(cc.size(width,height))
end

return ActivityPreviewTips