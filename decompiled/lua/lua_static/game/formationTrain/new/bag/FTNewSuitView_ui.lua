----------------------------
-- Author: Elex
-- Date: 2021-01-04 Monday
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
local FTNewSuitView_ui = class("FTNewSuitView_ui")

--#ui propertys


--#function
function FTNewSuitView_ui:create(owner, viewType, paramTable)
	local ret = FTNewSuitView_ui.new()
	CustomUtility:LoadUi("FTNewSuitView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTNewSuitView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9711881")
end

function FTNewSuitView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTNewSuitView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTNewSuitView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return FTNewSuitView_ui

