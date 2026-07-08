----------------------------
-- Author: Elex
-- Date: 2019-02-25 Monday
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
local VoidBattlefieldMainView_ui = class("VoidBattlefieldMainView_ui")

--#ui propertys


--#function
function VoidBattlefieldMainView_ui:create(owner, viewType, paramTable)
	local ret = VoidBattlefieldMainView_ui.new()
	CustomUtility:DoRes(10, true)
	CustomUtility:LoadUi("VoidBattlefieldMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function VoidBattlefieldMainView_ui:initLang()
end

function VoidBattlefieldMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function VoidBattlefieldMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function VoidBattlefieldMainView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function VoidBattlefieldMainView_ui:onControlButtonSpeech(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButtonSpeech", pSender, event)
end

function VoidBattlefieldMainView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function VoidBattlefieldMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_reportTableView", "game.VoidBattlefield.VoidBattlefieldSituationReportCell", 1, 5, "VoidBattlefieldSituationReportCell")
	TableViewSmoker:createView(self, "m_listTableView", "game.VoidBattlefield.VoidBattlefieldFunctionCell", 1, 4, "VoidBattlefieldFunctionCell")
end

function VoidBattlefieldMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return VoidBattlefieldMainView_ui

