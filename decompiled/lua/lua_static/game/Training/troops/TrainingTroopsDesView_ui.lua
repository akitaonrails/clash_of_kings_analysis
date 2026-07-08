----------------------------
-- Author: Elex
-- Date: 2019-01-18 Friday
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
local TrainingTroopsDesView_ui = class("TrainingTroopsDesView_ui")

--#ui propertys


--#function
function TrainingTroopsDesView_ui:create(owner, viewType, paramTable)
	local ret = TrainingTroopsDesView_ui.new()
	CustomUtility:LoadUi("TrainingTroopsDesView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TrainingTroopsDesView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "182107")
end

function TrainingTroopsDesView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TrainingTroopsDesView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TrainingTroopsDesView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

return TrainingTroopsDesView_ui

