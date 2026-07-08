-- 老国王章节任务-go列表
local OLegendChapterTaskGoView = class("OLegendChapterTaskGoView", 
	function() 
		return PopupBaseView:create() 
	end
)
OLegendChapterTaskGoView.__index = OLegendChapterTaskGoView
local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()

function OLegendChapterTaskGoView:create(param)
	local view = OLegendChapterTaskGoView.new()
	Drequire("game.OutlandLegend.task.OLegendChapterTaskGoView_ui"):create(view,1)
	if view:initView(param) == false then
		return nil
	end
	return view
end

function OLegendChapterTaskGoView:initView(param)
	self.m_level_ids = param
	if self.m_level_ids == nil then
		return false
	end

	self.mapModule = OL_MapController:getMapModule()
	self.ui.m_lbName:setString(getLang("52902696"))
	local listData = self:getListData(self.m_level_ids)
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

function OLegendChapterTaskGoView:getListData(ids)
	local data = {}
	local arr = string.split(ids, ";")
	local cfg = self.mapModule:getMapPointConfig()
	for key, v in pairs(arr) do
		if cfg[v] then
			table.insert(data, cfg[v])
		end
	end
	return data
end

function OLegendChapterTaskGoView:onEnter() 
    gNotifierCenter:listen("outlandLegend_taskgroupGotoMapPoint", self.doGoMapPoint, self)
end

function OLegendChapterTaskGoView:onExit()
    gNotifierCenter:ignore("outlandLegend_taskgroupGotoMapPoint", self.doGoMapPoint, self)
end

function OLegendChapterTaskGoView:doGoMapPoint(pointId)
	self:call("closeSelf")
	gNotifierCenter:trigger("outlandLegend_TaskGotoMapPoint",pointId)
end

function OLegendChapterTaskGoView:onCloseButtonClick(pSender, event)
	self:call("closeSelf")
end

return OLegendChapterTaskGoView
