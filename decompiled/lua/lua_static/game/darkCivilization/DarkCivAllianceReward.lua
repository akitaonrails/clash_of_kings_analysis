-- @Author: yanwei
-- @Date:   2019-12-17 12:06:51
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-01-16 16:14:41
--联盟中古迹奖励
local DarkCivilizationCtr = require('game.darkCivilization.DarkCivilizationCtr')
local DarkCivRewardCell = Drequire('game.darkCivilization.DarkCivRewardCell')
local DarkCivAllianceReward = class('DarkCivAllianceReward', cc.Node)

function DarkCivAllianceReward:create(  )
	local view = DarkCivAllianceReward.new()
	Drequire("game.darkCivilization.DarkCivAllianceReward_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function DarkCivAllianceReward:initView(  )
	self.control = DarkCivilizationCtr:getInstance()

	return true
end

function DarkCivAllianceReward:createScrollView(  )
	-- 整体是可滑动的
	if self.scrollView then
		return
	end
	local parent = self.ui.m_nodeContent:getParent()
	local viewSize = parent:getContentSize()
	self.scrollView = CCScrollView:create(viewSize)
    self.scrollView:setDirection(kCCScrollViewDirectionVertical)
    parent:addChild(self.scrollView)
    self.ui.m_nodeContent:retain()
    self.ui.m_nodeContent:removeFromParent()
    self.scrollView:addChild(self.ui.m_nodeContent)
    self.ui.m_nodeContent:release()
    local contentSize = self.ui.m_nodeContent:getContentSize()
    self.scrollView:setContentSize(contentSize);
    self.scrollView:setContentOffset(ccp(0, viewSize.height - contentSize.height));
end

function DarkCivAllianceReward:updateUI(  )
	local errorCode = self._data.errorCode

	self.ui.m_lblError:setVisible(errorCode ~= nil)
	self.ui.m_nodeContent:setVisible(errorCode == nil)
	if errorCode then
		self.ui.m_lblError:setString(getLang(errorCode))
	else
		self:createScrollView()
		self:updateTop()
		self:updateCenter()
		self:updateBottom()

		self:updateCutDown()
		if self.m_entryId then
		    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
		end
		self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateCutDown(dt) end, 1, false)
	end
end

function DarkCivAllianceReward:updateTop(  )
	local cityIdx = self._data.pointId
	local name = getLang(DarkCivilizationCtr.getInstance():getCityProByIndex('k4', cityIdx))
	local pos = WorldController:call('getPointByIndex', tonumber(cityIdx))
	local nameTab = {name,' (',pos.x,',',pos.y,')'}
	self.ui.m_cityName:setString(table.concat(nameTab))
	local strPic = self.control:getDarkCivIcon(cityIdx)
	self.ui.m_sprCity:setSpriteFrame(CCLoadSprite:call("loadResource", strPic, CCLoadSpriteType.CCLoadSpriteType_AVATARICON))
	self.ui.m_sprCity:setScale(1.5)
end

function DarkCivAllianceReward:updateCenter(  )
	local buildingId = self._data.buildingId
	local status_dialog = CCCommonUtilsForLua:getPropByIdGroup('dark_civilization', buildingId, 'status_dialog')
    local status_value = CCCommonUtilsForLua:getPropByIdGroup('dark_civilization', buildingId, 'status_value')
    status_dialog = string.split(status_dialog, '|')
    status_value = string.split(status_value, '|')
	local data = {}
    for i = 1, #status_dialog do
        data[i] = {}
        data[i].dialog = status_dialog[i]
        data[i].value = status_value[i]
    end
	self.ui:setTableViewDataSource('m_tableReward', data)
	self.ui.m_tableReward:setTouchEnabled(false)
end

function DarkCivAllianceReward:updateBottom(  )
	self.control:parseReward(self._data)
end

function DarkCivAllianceReward:cellSizeForTable(tab, idx)
	--动态决定cell宽度
	if tab == self.ui.m_rewardsTableView then
		local width, height = 580, 200
		if idx == 0 then
			width, height = 580, 280
		end
		return width, height
	else
		return 520, 40
	end
end

function DarkCivAllianceReward:refreshRewards(  )
	local data = self.control.rewardData
	self.ui:setTableViewDataSource("m_rewardsTableView", data)
	self.ui.m_rewardsTableView:setTouchEnabled(false)
end

function DarkCivAllianceReward:refreshData(  )
	self._data = self.control.occupyInfo
	self:updateUI()

end

function DarkCivAllianceReward:updateCutDown( dt )
	local nowTime = getTimeStamp()
	local endTime = self._data.endTime
	local leftTime = atoi(endTime)/1000-nowTime
	leftTime = math.max(0, leftTime)
	local _stamp = format_time(leftTime)
	local contentTab = {getLang('9711811'),'(',_stamp,')'}
	self.ui.m_topTime:setString(table.concat(contentTab, ''))
	contentTab = {'(',getLang('9711812'),_stamp,')'}
	self.ui.m_centerTime:setString(table.concat(contentTab, ''))
end

function DarkCivAllianceReward:onEnter(  )
    registerScriptObserver(self, self.refreshData, MSG_DARKCIV_GET_OCCUPYINFO)
    registerScriptObserver(self, self.refreshRewards, MSG_DARKCIV_GET_REWARD)

    if not self._data then
		self.control:reqOccupyInfo()
	end
end

function DarkCivAllianceReward:onExit(  )
	if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
    unregisterScriptObserver(self, MSG_DARKCIV_GET_OCCUPYINFO)
    unregisterScriptObserver(self, MSG_DARKCIV_GET_REWARD)
end

return DarkCivAllianceReward