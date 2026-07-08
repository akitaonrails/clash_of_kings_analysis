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
local TreasureFamMonsterResultView_ui = class("TreasureFamMonsterResultView_ui")

--#ui propertys


--#function
function TreasureFamMonsterResultView_ui:create(owner, viewType)
	local ret = TreasureFamMonsterResultView_ui.new()
	CustomUtility:DoRes(505, true)
	CustomUtility:DoRes(512, true)
	CustomUtility:LoadUi("TreasureFamMonsterResultView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreasureFamMonsterResultView_ui:initLang()
	LabelSmoker:setText(self.m_desLabel, "4512051")
	ButtonSmoker:setText(self.m_okButton, "9400630")
end

function TreasureFamMonsterResultView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureFamMonsterResultView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreasureFamMonsterResultView_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

return TreasureFamMonsterResultView_ui

