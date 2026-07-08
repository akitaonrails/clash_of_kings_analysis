----------------------------
-- Author: Elex
-- Date: 2023-10-11 Wednesday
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
local ChristmasSockTaskView_ui = class("ChristmasSockTaskView_ui")

--#ui propertys


--#function
function ChristmasSockTaskView_ui:create(owner, viewType, paramTable)
	local ret = ChristmasSockTaskView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ChristmasSockTaskView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChristmasSockTaskView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
end

function ChristmasSockTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasSockTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChristmasSockTaskView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return ChristmasSockTaskView_ui

