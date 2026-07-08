----------------------------
-- Author: Elex
-- Date: 2024-04-16 Tuesday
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
local SBFEMainView_ui = class("SBFEMainView_ui")

--#ui propertys


--#function
function SBFEMainView_ui:create(owner, viewType, paramTable)
	local ret = SBFEMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SBFEMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFEMainView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "41576000")
	ButtonSmoker:setText(self.m_mineBtn, "41576003")
	ButtonSmoker:setText(self.m_otherBtn, "41576004")
end

function SBFEMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFEMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFEMainView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function SBFEMainView_ui:onClickMine(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMine", pSender, event)
end

function SBFEMainView_ui:onClickOther(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOther", pSender, event)
end

return SBFEMainView_ui

