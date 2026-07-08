----------------------------
-- Author: Elex
-- Date: 2019-02-26 Tuesday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local RechargeEveryDayTaskView_ui = class("RechargeEveryDayTaskView_ui")

--#ui propertys


--#function
function RechargeEveryDayTaskView_ui:create(owner, viewType, paramTable)
	local ret = RechargeEveryDayTaskView_ui.new()
	CustomUtility:LoadUi("integrateCommonTaskView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RechargeEveryDayTaskView_ui:initLang()
end

function RechargeEveryDayTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RechargeEveryDayTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RechargeEveryDayTaskView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.RechargeEveryDay.RechargeEveryDayTaskCell", 1, 6, "RechargeEveryDayTaskCell")
end

function RechargeEveryDayTaskView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RechargeEveryDayTaskView_ui

