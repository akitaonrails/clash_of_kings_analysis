-- @Author:fenghaibin 
-- @Date: 2019-12-6
-- @Description: 圣诞祝福-主页面

local ChristmasWishesView = class("ChristmasWishesView", PopupBaseView)
function ChristmasWishesView:create(data)
    local view = ChristmasWishesView.new()
	Drequire("game.activity.ChristmasWishes.ChristmasWishesView_ui"):create(view, 0)
	view.ctl = require("game.activity.ChristmasWishes.ChristmasWishesController").getInstance()

    if view:initView(data) then 
    	return view 
    end
end

function ChristmasWishesView:initView(data)
	self.m_data = data
	self.ui.m_titleTxt:setString(getLang("9461239"))
	self.ui.m_switchLabel1:setString(getLang("9461240"))
	self.ui.m_switchLabel2:setString(getLang("9461239"))

	local viewSize = self.ui.m_rootNode:getContentSize()
	local viewHeight = viewSize.height
	if self.m_data and self.m_data.taskDataArray then
		self.ui.m_content1:removeAllChildren()
		local taskView = Drequire("game.activity.ChristmasWishes.ChristmasWishesTaskView"):create(self.m_data.taskDataArray, viewSize)
		local taskViewHeight = taskView:getContentSize().height
		taskView:setPositionY(viewHeight - taskViewHeight - 330)
		self.ui.m_content1:addChild(taskView)
	end

	if self.m_data then
		self.ui.m_content2:removeAllChildren()
		local loterryView = Drequire("game.activity.ChristmasWishes.ChristmasWishesLoterryView"):create(self.m_data)
		local loterryViewHeight = loterryView:getContentSize().height

		loterryView:setPositionY(viewHeight - loterryViewHeight - 338)
		self.ui.m_content2:addChild(loterryView)
	end

	self.ui.m_switchBtn1:setHighlighted(true)
	self.ui.m_switchBtn2:setHighlighted(false)
	self.ui.m_content1:setVisible(true)
	self.ui.m_content2:setVisible(false)
	utils.attachBackFrom(self,self.ctl:getActId())
    return true
end

function ChristmasWishesView:onCleanup()
	self.ctl:purge()
end

function ChristmasWishesView:onEnter()
	UIComponent:call("showPopupView", 1)
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function ChristmasWishesView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function ChristmasWishesView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function ChristmasWishesView:update( dt )
    local nowtime = tonumber(getTimeStamp())
    if not self.m_data.endTime and not self.m_data.taskEndTime then 
    	return 
    end

    local lastTime = 0
	local taskEndTime = tonumber(self.m_data.taskEndTime) / 1000
	local endtime = tonumber(self.m_data.endTime) / 1000

    if taskEndTime > nowtime then
    	lastTime = format_time(taskEndTime - nowtime)
    	self.ui.m_timeLabel:setString(getLang("4249502", lastTime))
    else
		lastTime = format_time(endtime - nowtime)
	    self.ui.m_timeLabel:setString(getLang("9461257", lastTime))
	end
end

function ChristmasWishesView:onClickBtnTip()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9461246")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function ChristmasWishesView:onSwitch1Click( )
	self.ui.m_switchBtn1:setHighlighted(true)
	self.ui.m_switchBtn2:setHighlighted(false)
	self.ui.m_content1:setVisible(true)
	self.ui.m_content2:setVisible(false)
end

function ChristmasWishesView:onSwitch2Click( )
	self.ui.m_switchBtn1:setHighlighted(false)
	self.ui.m_switchBtn2:setHighlighted(true)
	self.ui.m_content1:setVisible(false)
	self.ui.m_content2:setVisible(true)
end

return ChristmasWishesView