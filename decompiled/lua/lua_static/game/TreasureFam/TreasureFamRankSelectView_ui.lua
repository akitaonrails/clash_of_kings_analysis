----------------------------
-- Author: Elex
-- Date: 2018-04-18 Wednesday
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
local TreasureFamRankSelectView_ui = class("TreasureFamRankSelectView_ui")

--#ui propertys


--#function
function TreasureFamRankSelectView_ui:create(owner, viewType)
	local ret = TreasureFamRankSelectView_ui.new()
	CustomUtility:LoadUi("TreasureFamRankSelectView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreasureFamRankSelectView_ui:initLang()
	ButtonSmoker:setText(self.m_rank2Button, "4512040")
	ButtonSmoker:setText(self.m_rank1Button, "4512039")
end

function TreasureFamRankSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureFamRankSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreasureFamRankSelectView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function TreasureFamRankSelectView_ui:onRank2ButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRank2ButtonClick", pSender, event)
end

function TreasureFamRankSelectView_ui:onRank1ButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRank1ButtonClick", pSender, event)
end

return TreasureFamRankSelectView_ui

