----------------------------
-- Author: Elex
-- Date: 2023-11-03 Friday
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
local CommonSetTipView_ui = class("CommonSetTipView_ui")

--#ui propertys


--#function
function CommonSetTipView_ui:create(owner, viewType, paramTable)
	local ret = CommonSetTipView_ui.new()
	CustomUtility:LoadUi("CommonSetTipView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CommonSetTipView_ui:initLang()
end

function CommonSetTipView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CommonSetTipView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CommonSetTipView_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function CommonSetTipView_ui:onClickSet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSet", pSender, event)
end

function CommonSetTipView_ui:onClickSet1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSet1", pSender, event)
end

return CommonSetTipView_ui

