-- 老国王报告页
local OLegendReportView = class("OLegendReportView", 
	function() 
		return PopupBaseView:create() 
	end
)
OLegendReportView.__index = OLegendReportView
local OLegendReportController = require("game.OutlandLegend.report.OLegendReportController").getInstance()

function OLegendReportView:create(params)
	local view = OLegendReportView.new()
	Drequire("game.OutlandLegend.report.OLegendReportView_ui"):create(view,1)
	if view:initView(params) == false then
		return nil
	end
  	return view
end

function OLegendReportView:initView(params)
    CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_slow_face")
    CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_face")
    self.m_data = {}
	self.viewSize = self.ui.m_layerCenter:getContentSize()
    self.m_tab = params.tab or OLegendReportController.tabType.Log

    self:setViewByState(self.m_tab, self.ui.m_layerCenter)
	return true
end

function OLegendReportView:onClickBtnTab(pSender, event)
	local tag = pSender:getTag()
	if tag == self.m_tab then
		return
	end
	self:setViewByState(tag, self.ui.m_layerCenter)
end

function OLegendReportView:setViewByState(tag, parent)
	self.m_tab = tag
	for index = 1, 2 do
		local tabnode = self.ui["m_tabBtn"..index]
		if tabnode then
			tabnode:setEnabled(tag~=index)
		end
	end
	self.ui.m_bottom1:setVisible(tag == OLegendReportController.tabType.Log)
	self:refreshTabRedPt()

	parent:removeAllChildren()
	local viewTbl = {
        {file="game.OutlandLegend.report.OLegendReportNode",},
        {file="game.OutlandLegend.report.OLegendReportNode",},
    }
    local view = Drequire(viewTbl[self.m_tab].file):create(parent, self.m_tab, self)
	parent:addChild(view)
end

function OLegendReportView:refreshTabRedPt()
    for index = 1, 2 do
		local isShowTabRpt = false
		if index == 2 then
			local count = OLegendReportController:getTjRedPtCount()
			isShowTabRpt = count > 0
		end
		self.ui['m_tabRedPt'..index]:setVisible(isShowTabRpt)
    end
end

function OLegendReportView:onEnter() 
    gNotifierCenter:listen("outlandLegend_refreshTjRed", self.refreshTabRedPt, self)
end

function OLegendReportView:onExit()
    gNotifierCenter:ignore("outlandLegend_refreshTjRed", self.refreshTabRedPt, self)
end

function OLegendReportView:onClickChangePage(pSender, event)
	local tag = pSender:getTag()
	gNotifierCenter:trigger("outlandLegend_logChangePage", tag)
end

function OLegendReportView:onCloseClick()
	self:call("closeSelf")
end

return OLegendReportView