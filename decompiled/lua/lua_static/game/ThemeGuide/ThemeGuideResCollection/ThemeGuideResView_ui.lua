----------------------------
-- Author: Elex
-- Date: 2022-11-25 Friday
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
local ThemeGuideResView_ui = class("ThemeGuideResView_ui")

--#ui propertys


--#function
function ThemeGuideResView_ui:create(owner, viewType, paramTable)
	local ret = ThemeGuideResView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ThemeGuideResView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ThemeGuideResView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "105150")
end

function ThemeGuideResView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ThemeGuideResView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ThemeGuideResView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

return ThemeGuideResView_ui

