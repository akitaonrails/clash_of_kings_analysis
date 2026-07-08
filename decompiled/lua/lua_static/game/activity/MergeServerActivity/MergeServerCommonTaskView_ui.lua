----------------------------
-- Author: Elex
-- Date: 2019-07-30 Tuesday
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
local MergeServerCommonTaskView_ui = class("MergeServerCommonTaskView_ui")

--#ui propertys


--#function
function MergeServerCommonTaskView_ui:create(owner, viewType, paramTable)
	local ret = MergeServerCommonTaskView_ui.new()
	CustomUtility:LoadUi("MergeServerCommonTaskView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MergeServerCommonTaskView_ui:initLang()
end

function MergeServerCommonTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MergeServerCommonTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MergeServerCommonTaskView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.MergeServerActivity.MergeServerCommonTaskCell", 1, 6, "MergeServerCommonTaskCell")
end

function MergeServerCommonTaskView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MergeServerCommonTaskView_ui

