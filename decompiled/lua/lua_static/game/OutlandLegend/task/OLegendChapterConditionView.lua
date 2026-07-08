-- 老国王章节任务-解锁条件
local OLegendChapterConditionView = class("OLegendChapterConditionView", 
	function() 
		return PopupBaseView:create() 
	end
)
OLegendChapterConditionView.__index = OLegendChapterConditionView
local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()

function OLegendChapterConditionView:create(params)
	local view = OLegendChapterConditionView.new()
	Drequire("game.OutlandLegend.task.OLegendChapterConditionView_ui"):create(view,1)
	if view:initView(params) == false then
		return nil
	end
	return view
end

function OLegendChapterConditionView:initView(params)
	if not params then
		return false
	end
	
	self.mapModule = OL_MapController:getMapModule()
	self.ui.m_lbName:setString(getLang("52902697"))
	local listData = self:getListData(params)
	local height = #listData * 106
	if height>500 then
		height = 500
	end
	local bgHeight = height+90
	self.ui.m_itemBg:setContentSize(cc.size(self.ui.m_itemBg:getContentSize().width, bgHeight))
	self.ui.m_closeButton:setPositionY(bgHeight*0.5-10)
	self.ui.m_nameNode:setPositionY(bgHeight*0.5-40)
	local csize = cc.size(460,height)
	self.ui.m_listTableView:setViewSize(csize)
	self.ui.m_listTableView:setPositionY(-height*0.5-25)
	self.ui:setTableViewDataSource("m_listTableView",listData)
	return true
end

function OLegendChapterConditionView:getListData(params)
	local data = {}
	local arr = string.split(params.unlock_condition, ";")
	local cfg = self.mapModule:getMapUnlockConfig()
	for key, v in pairs(arr) do
		if cfg[v] then
			local count = OLegendItemController:getInstance():getItemModle():getItemCountById(cfg[v].key)
			table.insert(data, {cfg=cfg[v],cur=count})
		end
	end
	return data
end

function OLegendChapterConditionView:gotoMapPoint(pointId)
	self:call("closeSelf")
end

function OLegendChapterConditionView:onEnter() 
	gNotifierCenter:listen("outlandLegend_TaskGotoMapPoint", self.gotoMapPoint, self)
end

function OLegendChapterConditionView:onExit()
	gNotifierCenter:ignore("outlandLegend_TaskGotoMapPoint", self.gotoMapPoint, self)
end

function OLegendChapterConditionView:onCloseButtonClick(pSender, event)
	self:call("closeSelf")
end 

return OLegendChapterConditionView
