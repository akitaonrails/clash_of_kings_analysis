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
local integrateCommonTaskView_ui = class("integrateCommonTaskView_ui")

--#ui propertys


--#function
function integrateCommonTaskView_ui:create(owner, viewType, paramTable)
	local ret = integrateCommonTaskView_ui.new()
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

function integrateCommonTaskView_ui:initLang()
end

function integrateCommonTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateCommonTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateCommonTaskView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.WelfareIntegrate.integrateCommon.integrateCommonTaskCell", 1, 6, "integrateCommonTaskCell")
end

function integrateCommonTaskView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return integrateCommonTaskView_ui

