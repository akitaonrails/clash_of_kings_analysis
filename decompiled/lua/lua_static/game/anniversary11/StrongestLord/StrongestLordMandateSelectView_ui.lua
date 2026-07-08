----------------------------
-- Author: Elex
-- Date: 2025-09-23 Tuesday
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
local StrongestLordMandateSelectView_ui = class("StrongestLordMandateSelectView_ui")

--#ui propertys


--#function
function StrongestLordMandateSelectView_ui:create(owner, viewType, paramTable)
	local ret = StrongestLordMandateSelectView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("StrongestLordMandateSelectView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StrongestLordMandateSelectView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52792783")
end

function StrongestLordMandateSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StrongestLordMandateSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StrongestLordMandateSelectView_ui:onSetClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSetClick", pSender, event)
end

function StrongestLordMandateSelectView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function StrongestLordMandateSelectView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

return StrongestLordMandateSelectView_ui

