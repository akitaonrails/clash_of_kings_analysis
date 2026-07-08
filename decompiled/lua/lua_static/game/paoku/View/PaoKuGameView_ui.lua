----------------------------
-- Author: Elex
-- Date: 2026-06-23 Tuesday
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
local PaoKuGameView_ui = class("PaoKuGameView_ui")

--#ui propertys


--#function
function PaoKuGameView_ui:create(owner, viewType, paramTable)
	local ret = PaoKuGameView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PaoKuGameView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PaoKuGameView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "53110160")
end

function PaoKuGameView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PaoKuGameView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PaoKuGameView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

function PaoKuGameView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function PaoKuGameView_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

function PaoKuGameView_ui:onClickBtnOK2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK2", pSender, event)
end

function PaoKuGameView_ui:onClikFPS(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClikFPS", pSender, event)
end

return PaoKuGameView_ui

