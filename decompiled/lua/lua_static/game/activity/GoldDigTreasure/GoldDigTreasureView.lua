-- @Author:fenghaibin 
-- @Date: 2019-11-29
-- @Description: 黄金探宝-主页面

local GoldDigTreasureView = class("GoldDigTreasureView", PopupBaseView)
function GoldDigTreasureView:create(data)
    local view = GoldDigTreasureView.new()
	Drequire("game.activity.GoldDigTreasure.GoldDigTreasureView_ui"):create(view, 0)
	view.ctl = require("game.activity.GoldDigTreasure.GoldDigTreasureController").getInstance()
    if view:initView(data) then 
    	return view 
    end
end

function GoldDigTreasureView:initView(data)
	self.m_data = data
	self.ui.m_titleTxt:setString(getLang("9461192"))
	self.ui.m_switchLabel1:setString(getLang("9461192"))
	self.ui.m_switchLabel2:setString(getLang("9461193"))
	self:onSwitch1Click()

	self.ctl.m_refreshViewEvent:add(self.onDataBack,self)
	self.ctl:requestInfo()

	--打开界面打点
	local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
	local now = getWorldTime()
	utils.attachBackFrom(self,self.ctl:getActId())
    return true
end

function GoldDigTreasureView:onDataBack(tbl)
	self.ctl.m_refreshViewEvent:remove(self.onDataBack,self)
	self.m_data = tbl
	if self.m_data then		
		local viewSize = self.ui.m_rootNode:getContentSize()
		local viewHeight = viewSize.height

		self.ui.m_content1:removeAllChildren()
		local viewSize = self.ui.m_content2:getContentSize()
		local loterryView = Drequire("game.activity.GoldDigTreasure.GoldDigTreasureLoterryView"):create(self.m_data)
		local loterryViewHeight = loterryView:getContentSize().height
		local winsize = getWinSize and getWinSize() or cc.Director:getInstance():getIFWinSize()
		local rate = winsize.width/winsize.height
		if rate > 0.6 then
			local scrollView = cc.ScrollView:create()
			scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
			scrollView:setClippingToBounds(true)
			scrollView:setBounceable(true)
			scrollView:setViewSize(viewSize)
			scrollView:setContentSize(cc.size(viewSize.width,1000))
			loterryView:setPositionY(viewHeight - loterryViewHeight + 140)
			scrollView:addChild(loterryView)
			self.ui.m_content1:addChild(scrollView)
		else
			loterryView:setPositionY(viewHeight - loterryViewHeight - 160)
			self.ui.m_content1:addChild(loterryView)
		end

		self.ui.m_content2:removeAllChildren()
		local taskView = Drequire("game.activity.GoldDigTreasure.GoldDigTreasureTaskView"):create(self.m_data.taskDataArray, viewSize)
		local taskViewHeight = taskView:getContentSize().height
		taskView:setPositionY(viewHeight - taskViewHeight - 160)
		self.ui.m_content2:addChild(taskView)
	end
end

function GoldDigTreasureView:onEnter()
	UIComponent:call("showPopupView", 1)
	--self:setTitleName(getLang("9461192"))
end

function GoldDigTreasureView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function GoldDigTreasureView:onExit()

end

function GoldDigTreasureView:onCleanup()
	self.ctl:purge()
end

function GoldDigTreasureView:onClickBtnTip()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9461203")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function GoldDigTreasureView:onSwitch1Click( )
	self.ui.m_switchBtn1:setHighlighted(true)
	self.ui.m_switchBtn2:setHighlighted(false)
	self.ui.m_content1:setVisible(true)
	self.ui.m_content2:setVisible(false)
	CCSafeNotificationCenter:postNotification("GoldDigTreasureLottery_refresh")
end

function GoldDigTreasureView:onSwitch2Click( )
	self.ui.m_switchBtn1:setHighlighted(false)
	self.ui.m_switchBtn2:setHighlighted(true)
	self.ui.m_content1:setVisible(false)
	self.ui.m_content2:setVisible(true)
end

return GoldDigTreasureView