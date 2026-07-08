----------------------------
-- Author: Elex
-- Date: 2022-11-14 Monday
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
local ThemeGuideMinMap_ui = class("ThemeGuideMinMap_ui")

--#ui propertys


--#function
function ThemeGuideMinMap_ui:create(owner, viewType, paramTable)
	local ret = ThemeGuideMinMap_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ThemeGuideMinMap.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ThemeGuideMinMap_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "684265")
	LabelSmoker:setText(self.m_pLabelTTF19, "684266")
end

function ThemeGuideMinMap_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ThemeGuideMinMap_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ThemeGuideMinMap_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return ThemeGuideMinMap_ui

