-- @Author:fenghaibin 
-- @Date: 2020-02-03
-- @Description: 情人节主题祝福-主页面
local superClass = require("game.activity.ChristmasWishes.ChristmasWishesView")
local ValentinesDayWishesView = class("ValentinesDayWishesView", superClass)
function ValentinesDayWishesView:create()
    local view = ValentinesDayWishesView.new()
	Drequire("game.activity.ChristmasWishes.ChristmasWishesView_ui"):create(view, 0)
	view.ctl = require("game.activity.ValentinesDayWishes.ValentinesDayWishesController").getInstance()

    if view:initView() then 
    	return view 
    end
end

function ValentinesDayWishesView:initView()
	-- self.m_data = data
	local nameStr = "9461239"
    local tabTextTbl = {"9461240", "9461239"}
	local panelInfo = CCCommonUtilsForLua:getPropDictByIdGroup("activity_panel", self.ctl:getActId())
	if not table.isNilOrEmpty(panelInfo) then
		if not string.isNilOrEmpty(panelInfo.name) then
			nameStr = panelInfo.name
		end
		if not string.isNilOrEmpty(panelInfo.page_text) then
			local text_tbl = string.split(panelInfo.page_text, "|")
			for k,v in ipairs(text_tbl) do
				tabTextTbl[k] = v
			end
		end
	end
	self.ui.m_titleTxt:setString(getLang(nameStr))
	self.ui.m_switchLabel1:setString(getLang(tabTextTbl[1]))
	self.ui.m_switchLabel2:setString(getLang(tabTextTbl[2]))
	self:onSwitch1Click()

	self.ctl.m_refreshViewEvent:add(self.onDataBack,self)
	self.ctl:requestInfo()

	--打开界面打点
	local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
	local now = getWorldTime()
	utils.attachBackFrom(self,"57476")
    return true
end

function ValentinesDayWishesView:onDataBack(tbl)
	self.ctl.m_refreshViewEvent:remove(self.onDataBack,self)
	self.m_data = tbl
	if self.m_data then		
		local viewSize = self.ui.m_rootNode:getContentSize()
		local viewHeight = viewSize.height
		self.ui.m_content1:removeAllChildren()
		local taskView = Drequire("game.activity.ValentinesDayWishes.ValentinesDayWishesTaskView"):create(self.m_data.taskDataArray, viewSize)
		local taskViewHeight = taskView:getContentSize().height
		taskView:setPositionY(viewHeight - taskViewHeight - 455)
		self.ui.m_content1:addChild(taskView)

		self.ui.m_content2:removeAllChildren()
		local viewSize = self.ui.m_content2:getContentSize()
		local loterryView = Drequire("game.activity.ValentinesDayWishes.ValentinesDayWishesLoterryView"):create()
		local loterryViewHeight = loterryView:getContentSize().height
		local winsize = getWinSize and getWinSize() or cc.Director:getInstance():getIFWinSize()
		local rate = winsize.width/winsize.height
		if rate > 0.6 then
			local scrollView = cc.ScrollView:create()
			scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
			scrollView:setClippingToBounds(true)
			scrollView:setBounceable(true)
			scrollView:setViewSize(viewSize)
			scrollView:setContentSize(cc.size(viewSize.width,750))
			loterryView:setPositionY(viewHeight - loterryViewHeight - 110)
			scrollView:addChild(loterryView)
			self.ui.m_content2:addChild(scrollView)
		else
			loterryView:setPositionY(viewHeight - loterryViewHeight - 410)
			self.ui.m_content2:addChild(loterryView)
		end
	end
end

function ValentinesDayWishesView:update( dt )
    local nowtime = getTimeStamp()
    if table.isNilOrEmpty(self.m_data) then 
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

return ValentinesDayWishesView