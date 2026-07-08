----------------------------
-- Author: Elex
-- Date: 2020-08-05 Wednesday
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
local FTAutoBreakView_ui = class("FTAutoBreakView_ui")

--#ui propertys


--#function
function FTAutoBreakView_ui:create(owner, viewType, paramTable)
	local ret = FTAutoBreakView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTAutoBreakView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTAutoBreakView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9712327")
	LabelSmoker:setText(self.m_pLabelTTF2, "9712328")
	ButtonSmoker:setText(self.m_btnOk, "101274")
end

function FTAutoBreakView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTAutoBreakView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTAutoBreakView_ui:onClickOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOK", pSender, event)
end

return FTAutoBreakView_ui

