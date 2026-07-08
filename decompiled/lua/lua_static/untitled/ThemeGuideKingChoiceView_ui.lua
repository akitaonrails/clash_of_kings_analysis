----------------------------
-- Author: Elex
-- Date: 2022-12-19 Monday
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
local ThemeGuideKingChoiceView_ui = class("ThemeGuideKingChoiceView_ui")

--#ui propertys


--#function
function ThemeGuideKingChoiceView_ui:create(owner, viewType, paramTable)
	local ret = ThemeGuideKingChoiceView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ThemeGuideKingDialogueView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ThemeGuideKingChoiceView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF10, "684620")
end

function ThemeGuideKingChoiceView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ThemeGuideKingChoiceView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ThemeGuideKingChoiceView_ui:onButtonFinish(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonFinish", pSender, event)
end

function ThemeGuideKingChoiceView_ui:onButtonExit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonExit", pSender, event)
end

function ThemeGuideKingChoiceView_ui:onButtonNext(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonNext", pSender, event)
end

return ThemeGuideKingChoiceView_ui

