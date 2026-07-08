----------------------------
-- Author: Elex
-- Date: 2025-09-15 Monday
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
local StrongestLordMandateCell_ui = class("StrongestLordMandateCell_ui")

--#ui propertys


--#function
function StrongestLordMandateCell_ui:create(owner, viewType, paramTable)
	local ret = StrongestLordMandateCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("StrongestLordMandateCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StrongestLordMandateCell_ui:initLang()
	LabelSmoker:setText(self.m_lbFinish, "52792789")
end

function StrongestLordMandateCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StrongestLordMandateCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StrongestLordMandateCell_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

return StrongestLordMandateCell_ui

