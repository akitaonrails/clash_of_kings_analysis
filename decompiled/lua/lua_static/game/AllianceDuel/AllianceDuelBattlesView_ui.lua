----------------------------
-- Author: Elex
-- Date: 2019-12-17 Tuesday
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
local AllianceDuelBattlesView_ui = class("AllianceDuelBattlesView_ui")

--#ui propertys


--#function
function AllianceDuelBattlesView_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelBattlesView_ui.new()
	CustomUtility:LoadUi("AllianceDuelBattlesView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllianceDuelBattlesView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "623936")
end

function AllianceDuelBattlesView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelBattlesView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceDuelBattlesView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function AllianceDuelBattlesView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function AllianceDuelBattlesView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.AllianceDuel.AllianceDuelBattlesCell", 1, 5, "AllianceDuelBattlesCell")
end

function AllianceDuelBattlesView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllianceDuelBattlesView_ui

