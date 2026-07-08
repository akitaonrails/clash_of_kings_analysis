----------------------------
-- Author: Elex
-- Date: 2019-07-08 Monday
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
local RechargeContinuousView_ui = class("RechargeContinuousView_ui")

--#ui propertys


--#function
function RechargeContinuousView_ui:create(owner, viewType, paramTable)
	local ret = RechargeContinuousView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("RechargeContinuousView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RechargeContinuousView_ui:initLang()
end

function RechargeContinuousView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RechargeContinuousView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RechargeContinuousView_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function RechargeContinuousView_ui:onBoxButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBoxButton1Click", pSender, event)
end

function RechargeContinuousView_ui:onBoxButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBoxButton2Click", pSender, event)
end

function RechargeContinuousView_ui:onBoxButton3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBoxButton3Click", pSender, event)
end

function RechargeContinuousView_ui:initTableView()
	local cell_cfg = DataController.ModifyRechargeContinueControllerInst:getCellConfig()
	TableViewSmoker:createView(self, "m_listTableView", cell_cfg[1], 1, 5, cell_cfg[2])
end

function RechargeContinuousView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RechargeContinuousView_ui

