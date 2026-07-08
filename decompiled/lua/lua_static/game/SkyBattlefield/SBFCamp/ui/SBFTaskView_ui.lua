----------------------------
-- Author: Elex
-- Date: 2024-01-31 Wednesday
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
local SBFTaskView_ui = class("SBFTaskView_ui")

--#ui propertys


--#function
function SBFTaskView_ui:create(owner, viewType, paramTable)
	local ret = SBFTaskView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SBFTaskView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFTaskView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
end

function SBFTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFTaskView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return SBFTaskView_ui

