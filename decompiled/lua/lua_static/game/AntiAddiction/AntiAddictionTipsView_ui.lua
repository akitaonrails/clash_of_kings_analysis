----------------------------
-- Author: Elex
-- Date: 2019-11-29 Friday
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
local AntiAddictionTipsView_ui = class("AntiAddictionTipsView_ui")

--#ui propertys


--#function
function AntiAddictionTipsView_ui:create(owner, viewType, paramTable)
	local ret = AntiAddictionTipsView_ui.new()
	CustomUtility:LoadUi("AntiAddictionTipsView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AntiAddictionTipsView_ui:initLang()
	ButtonSmoker:setText(self.m_leftBtn, "113215")
	ButtonSmoker:setText(self.m_rightBtn, "108572")
end

function AntiAddictionTipsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AntiAddictionTipsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AntiAddictionTipsView_ui:onClickLeftBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeftBtn", pSender, event)
end

function AntiAddictionTipsView_ui:onClickRightBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRightBtn", pSender, event)
end

return AntiAddictionTipsView_ui

