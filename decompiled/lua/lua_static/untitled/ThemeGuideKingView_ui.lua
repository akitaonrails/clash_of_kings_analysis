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
local ThemeGuideKingView_ui = class("ThemeGuideKingView_ui")

--#ui propertys


--#function
function ThemeGuideKingView_ui:create(owner, viewType, paramTable)
	local ret = ThemeGuideKingView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ThemeGuideKingView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ThemeGuideKingView_ui:initLang()
	ButtonSmoker:setText(self.m_btn2, "684609")
end

function ThemeGuideKingView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ThemeGuideKingView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ThemeGuideKingView_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function ThemeGuideKingView_ui:onClickBtnDesc(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDesc", pSender, event)
end

function ThemeGuideKingView_ui:onClickDonateView(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonateView", pSender, event)
end

return ThemeGuideKingView_ui

