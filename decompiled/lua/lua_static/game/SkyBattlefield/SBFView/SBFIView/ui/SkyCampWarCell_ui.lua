----------------------------
-- Author: Elex
-- Date: 2024-05-20 Monday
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
local SkyCampWarCell_ui = class("SkyCampWarCell_ui")

--#ui propertys


--#function
function SkyCampWarCell_ui:create(owner, viewType, paramTable)
	local ret = SkyCampWarCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("SkyCampWarCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCampWarCell_ui:initLang()
	ButtonSmoker:setText(self.m_btnGotoSet, "52228023")
end

function SkyCampWarCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCampWarCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyCampWarCell_ui:onBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGo", pSender, event)
end

function SkyCampWarCell_ui:onControlButton4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton4", pSender, event)
end

function SkyCampWarCell_ui:onClickGotoSet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGotoSet", pSender, event)
end

return SkyCampWarCell_ui

