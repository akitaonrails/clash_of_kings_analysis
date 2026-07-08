
-- @Author:fenghaibin 
-- @Date: 2020-07-31
-- @Description: 地心探宝-主页面
local GeocentricTreasureView = class("GeocentricTreasureView", PopupBaseView)

function GeocentricTreasureView:create(data)
    local view = GeocentricTreasureView.new()
	Drequire("game.activity.GoldDigTreasure.GoldDigTreasureView_ui"):create(view, 0)
	view.ctl = require("game.activity.GeocentricTreasure.GeocentricTreasureMgr").getInstance()
    if view:initView(data) then 
    	return view 
    end
end

function GeocentricTreasureView:initView(data)
	self.m_data = data
	self.ui.m_titleTxt:setString(getLang("9461449"))
	self.ui.m_switchLabel1:setString(getLang("9461449"))
	self.ui.m_switchLabel2:setString(getLang("9461451"))
	self:onSwitch1Click()
	self.ctl.m_refreshViewEvent:add(self.onDataBack,self)
	self.ctl:requestInfo()
	utils.attachBackFrom(self,self.ctl:getActId())
    return true
end

function GeocentricTreasureView:onDataBack(tbl)
	self.ctl.m_refreshViewEvent:remove(self.onDataBack,self)
	self.m_data = tbl
	if self.m_data then		
		local viewSize = self.ui.m_rootNode:getContentSize()
		local viewHeight = viewSize.height

		self.ui.m_content1:removeAllChildren()
		local viewSize = self.ui.m_content2:getContentSize()
		local loterryView = Drequire("game.activity.GeocentricTreasure.GeocentricTreasureLoterryView"):create(self.m_data)
		local loterryViewHeight = loterryView:getContentSize().height
		loterryView:setPositionY(viewHeight - loterryViewHeight - 160)
		self.ui.m_content1:addChild(loterryView)

		self.ui.m_content2:removeAllChildren()
		local taskView = Drequire("game.activity.GeocentricTreasure.GeocentricTreasureTaskView"):create(self.m_data.taskDataArray, viewSize)
		local taskViewHeight = taskView:getContentSize().height
		taskView:setPositionY(viewHeight - taskViewHeight - 160)
		self.ui.m_content2:addChild(taskView)
	end
end

function GeocentricTreasureView:onEnter()
	UIComponent:call("showPopupView", 1)
end

function GeocentricTreasureView:onExit()

end

function GeocentricTreasureView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function GeocentricTreasureView:onClickBtnTip()
	local params = {}
    params.title = getLang("102271") --102271=详情
    params.info = getLang("9461455")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function GeocentricTreasureView:onSwitch1Click( )
	self.ui.m_switchBtn1:setHighlighted(true)
	self.ui.m_switchBtn2:setHighlighted(false)
	self.ui.m_content1:setVisible(true)
	self.ui.m_content2:setVisible(false)
end

function GeocentricTreasureView:onSwitch2Click( )
	self.ui.m_switchBtn1:setHighlighted(false)
	self.ui.m_switchBtn2:setHighlighted(true)
	self.ui.m_content1:setVisible(false)
	self.ui.m_content2:setVisible(true)
end

return GeocentricTreasureView