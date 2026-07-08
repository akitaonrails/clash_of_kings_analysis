----------------------------
-- Author: Elex
-- Date: 2022-10-24 Monday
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
local ThemeGuideIconState_ui = class("ThemeGuideIconState_ui")

--#ui propertys


--#function
function ThemeGuideIconState_ui:create(owner, viewType, paramTable)
	local ret = ThemeGuideIconState_ui.new()
	CustomUtility:LoadUi("ThemeGuideIocnStateView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ThemeGuideIconState_ui:initLang()
end

function ThemeGuideIconState_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ThemeGuideIconState_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ThemeGuideIconState_ui:onBubbleBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBubbleBtnClick", pSender, event)
end

return ThemeGuideIconState_ui

