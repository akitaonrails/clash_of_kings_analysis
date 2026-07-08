----------------------------
-- Author: Elex
-- Date: 2019-01-22 Tuesday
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
local TrainingTroopsView_ui = class("TrainingTroopsView_ui")

--#ui propertys


--#function
function TrainingTroopsView_ui:create(owner, viewType, paramTable)
	local ret = TrainingTroopsView_ui.new()
	CustomUtility:LoadUi("TrainingTroopsView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TrainingTroopsView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "182073")
	LabelSmoker:setText(self.m_myEquipTitle, "182074")
	LabelSmoker:setText(self.m_globalRankTitle, "221101")
	LabelSmoker:setText(self.m_localRankTitle, "221102")
end

function TrainingTroopsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TrainingTroopsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TrainingTroopsView_ui:onClickBtnHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnHelp", pSender, event)
end

function TrainingTroopsView_ui:onClickBtnActive(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnActive", pSender, event)
end

function TrainingTroopsView_ui:onClickBtnGlobal(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGlobal", pSender, event)
end

function TrainingTroopsView_ui:onClickBtnLocal(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLocal", pSender, event)
end

return TrainingTroopsView_ui

