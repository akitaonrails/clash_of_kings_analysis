----------------------------
-- Author: Elex
-- Date: 2025-12-31 Wednesday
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
local HeroAwakeShowView_ui = class("HeroAwakeShowView_ui")

--#ui propertys


--#function
function HeroAwakeShowView_ui:create(owner, viewType, paramTable)
	local ret = HeroAwakeShowView_ui.new()
	CustomUtility:DoRes(101, true)
	CustomUtility:LoadUi("HeroAwakeShowView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroAwakeShowView_ui:initLang()
	LabelSmoker:setText(self.m_successLabel, "683473")
	LabelSmoker:setText(self.m_lblTips, "683614")
	ButtonSmoker:setText(self.m_okBtn, "101274")
end

function HeroAwakeShowView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroAwakeShowView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroAwakeShowView_ui:onClickOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOK", pSender, event)
end

function HeroAwakeShowView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

return HeroAwakeShowView_ui

