----------------------------
-- Author: Elex
-- Date: 2018-05-23 Wednesday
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
local TreasureFamReturnResultView_ui = class("TreasureFamReturnResultView_ui")

--#ui propertys


--#function
function TreasureFamReturnResultView_ui:create(owner, viewType)
	local ret = TreasureFamReturnResultView_ui.new()
	CustomUtility:LoadUi("TreasureFamReturnResultView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function TreasureFamReturnResultView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF9, "4512141")
	LabelSmoker:setText(self.m_titleLabel, "4512140")
	ButtonSmoker:setText(self.m_mailButton, "4512142")
end

function TreasureFamReturnResultView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureFamReturnResultView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreasureFamReturnResultView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function TreasureFamReturnResultView_ui:onMailButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMailButtonClick", pSender, event)
end

function TreasureFamReturnResultView_ui:initTableView()
	TableViewSmoker:createView(self, "m_robTableView", "game.TreasureFam.TreasureFamBattleResultCell", 0, 5, "TreasureFamBattleResultCell")
end

function TreasureFamReturnResultView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TreasureFamReturnResultView_ui

