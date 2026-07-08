----------------------------
-- Author: Elex
-- Date: 2021-01-11 Monday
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
local FTNewMainView_ui = class("FTNewMainView_ui")

--#ui propertys


--#function
function FTNewMainView_ui:create(owner, viewType, paramTable)
	local ret = FTNewMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTNewMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTNewMainView_ui:initLang()
	LabelSmoker:setText(self.m_bottomTitle, "101552")
	LabelSmoker:setText(self.m_lblSuitTitle, "190001")
	MarqueeSmoker:setText(self.m_guardLabel, "9700205")
end

function FTNewMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTNewMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTNewMainView_ui:onClickSetGuard(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSetGuard", pSender, event)
end

return FTNewMainView_ui

