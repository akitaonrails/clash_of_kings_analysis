--[[
	先祖战场奖励界面
	2018.6.27	Awen	
]]

local AncestralTrialRewardView = class("AncestralTrialRewardView", function()
    return PopupBaseView:create()
end)
AncestralTrialRewardView.__index = AncestralTrialRewardView

function AncestralTrialRewardView.create(type)
	local view = AncestralTrialRewardView.new()
	Drequire("game.Battlefield.AncestralTrialRewardView_ui"):create(view, 0)

	if view:initView(type) == false then
		return nil
	end
  	return view
end

function AncestralTrialRewardView:initView(type)
	Dprint("AncestralTrialRewardView:initView",type)
	self.v_battleType = type
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", true)
    touchNode:call("setSwallowsTouches" , true)

	-- 标题
	self.ui.m_titleLabel:setString(getLang('3200004'))	--3200004=查看奖励
	self.ui.m_desLabel:setString(getLang('3200051')) 	--3200051=奖励列表
    -- 按钮
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_tagButton1, getLang('3200028'))	--3200028=排名奖励
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_tagButton2, getLang('3200029'))	--3200029=消灭奖励

	-- 限制奖励次数
	if CCCommonUtilsForLua:isFunOpenByKey("war_trial_reward_max") then
		local _count = math.min( BattlefieldController.getInstance().v_ancestralEnterCount, BattlefieldController.getInstance().v_ancestralMaxReward) 
		self.ui.m_labelGetCount:setString(getLang('3200122', _count))	--3200122=当前已领取奖励次数：{0}次
		if self.ui.m_labelGetCount:getContentSize().width > 580 then
			self.ui.m_labelGetCount:setScale(580/self.ui.m_labelGetCount:getContentSize().width)
		end

		local _remain = BattlefieldController.getInstance().v_ancestralMaxReward - _count
		if _remain < 0 then
			_remain = 0
		end
		self.ui.m_labelLeave:setString(getLang('3200123', _remain))		--3200123=剩余可领取奖励次数：{0}次
		if self.ui.m_labelLeave:getContentSize().width > 580 then
			self.ui.m_labelLeave:setScale(580/self.ui.m_labelLeave:getContentSize().width)
		end

		local _desParent = self.ui.m_desLabel:getParent()
		local _height = self.ui.m_nodeCount:getContentSize().height
		_desParent:setPositionY(_desParent:getPositionY() - _height)
		self.ui.m_tableView:setViewSize(cc.size(self.ui.m_listNode:getContentSize().width, self.ui.m_listNode:getContentSize().height - _height))
	end

	self:initData()

	-- self:refresh(self.v_battleType or 1)
	return true
end

function AncestralTrialRewardView:initData(  )
	-- 读取数据
	local _xmlData = CCCommonUtilsForLua:getGroupByKey("war_trial_reward")
	if not _xmlData then
		print('AncestralTrialRewardView:initView [war_trial_reward is nil]')
		return false
	end

	local _rankRewardList = {}	-- 排名奖励
	local _killRewardList = {}	-- 击杀奖励
	for k,v in pairs(_xmlData) do
		local _battleType = tonumber(v.battlefield) or 0
		if _battleType==self.v_battleType then
			if v.type=='0' then
				table.insert(_rankRewardList, v)
			elseif v.type=='1' then
				table.insert(_killRewardList, v)
			end
		end
	end
	table.sort(_rankRewardList, function ( a,b )
        return (tonumber(a.id) or 0) < (tonumber(b.id) or 0)
    end)
    table.sort(_killRewardList, function ( a,b )
        return (tonumber(a.id) or 0) < (tonumber(b.id) or 0)
    end)
    dump(_rankRewardList, 'AncestralTrialRewardView:initView v_rankRewardList')
    dump(_killRewardList, 'AncestralTrialRewardView:initView v_killRewardList')

    -- 组合排行奖励数据
    self.v_rankReward = {}
    for i,v in ipairs(_rankRewardList) do
		local rwdList = arrayToLuaTable(GlobalData:call("getCachedRewardData", v.reward))
		if #rwdList > 0 then
			table.insert(self.v_rankReward, {type='title', rank=v.rank})
			for i,v in ipairs(rwdList) do
				table.insert(self.v_rankReward, v)
			end
		end    	
    end

    -- 组合击杀奖励数据
    self.v_killReward = {}
    for i,v in ipairs(_killRewardList) do
		local rwdList = arrayToLuaTable(GlobalData:call("getCachedRewardData", v.reward))
		if #rwdList > 0 then
			table.insert(self.v_killReward, {type='title', rank=v.rank, isKill='1'})
			for i,v in ipairs(rwdList) do
				table.insert(self.v_killReward, v)
			end
		end    	
    end	
    self:refresh(self.v_battleType or 1)
end

function AncestralTrialRewardView:refresh( tabIndex )
	Dprint('AncestralTrialRewardView:refresh',tabIndex)
	self.v_tabIndex = tabIndex
	if tabIndex==1 then
		self.ui.m_tagButton1:setEnabled(false)
		self.ui.m_tagButton2:setEnabled(true)
		self.ui:setTableViewDataSource('m_tableView', self.v_rankReward)
	elseif tabIndex==2 then
		self.ui.m_tagButton1:setEnabled(true)
		self.ui.m_tagButton2:setEnabled(false)
		self.ui:setTableViewDataSource('m_tableView', self.v_killReward)
	end
end

-- 设置单元格尺寸
function AncestralTrialRewardView:cellSizeForTable(tab, idx)
    -- Dprint('AncestralTrialRewardView:refreshCell',idx)
    local _data = nil
    if self.v_tabIndex==1 then
    	_data = self.v_rankReward[idx+1]
    elseif self.v_tabIndex==2 then
    	_data = self.v_killReward[idx+1]
    end

    if _data.type == 'title' then
        return 552,45
    else
        return 552,80
    end
end

-- 点击
function AncestralTrialRewardView:onTagButton1Click(  )
	self:refresh(1)
end

-- 点击
function AncestralTrialRewardView:onTagButton2Click(  )
	self:refresh(2)
end

-- 点击关闭
function AncestralTrialRewardView:onCloseButtonClick(  )
	PopupViewController:call("removePopupView", self)
end

function AncestralTrialRewardView:onEnter(  )
	-- registerScriptObserver(self, self.initData, 'MSG_GET_REWARD_DETAIL_BACK')
end

function AncestralTrialRewardView:onExit(  )
	-- unregisterScriptObserver(self, 'MSG_GET_REWARD_DETAIL_BACK')
end

function AncestralTrialRewardView:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function AncestralTrialRewardView:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_bg, self.touchBeganX, self.touchBeganY)) then
		self:onCloseButtonClick()
	end
end
return AncestralTrialRewardView