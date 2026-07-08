----------------------------
-- Author: Elex
-- Date: 2025-07-22 Tuesday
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
local SkyCampWarRootCell_ui = class("SkyCampWarRootCell_ui")

--#ui propertys


--#function
function SkyCampWarRootCell_ui:create(owner, viewType, paramTable)
	local ret = SkyCampWarRootCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("SkyCampWarRootCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCampWarRootCell_ui:initLang()
	ButtonSmoker:setText(self.m_btnGotoSet, "52228023")
end

function SkyCampWarRootCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCampWarRootCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCampWarRootCell_ui:onBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGo", pSender, event)
end

function SkyCampWarRootCell_ui:onControlButton4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton4", pSender, event)
end

function SkyCampWarRootCell_ui:onClickGotoSet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGotoSet", pSender, event)
end

return SkyCampWarRootCell_ui

