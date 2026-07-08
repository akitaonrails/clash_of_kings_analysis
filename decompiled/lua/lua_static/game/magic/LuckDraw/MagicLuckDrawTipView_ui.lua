----------------------------
-- Author: Elex
-- Date: 2024-11-15 Friday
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
local MagicLuckDrawTipView_ui = class("MagicLuckDrawTipView_ui")

--#ui propertys


--#function
function MagicLuckDrawTipView_ui:create(owner, viewType, paramTable)
	local ret = MagicLuckDrawTipView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("MagicLuckDrawTipView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicLuckDrawTipView_ui:initLang()
end

function MagicLuckDrawTipView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicLuckDrawTipView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicLuckDrawTipView_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function MagicLuckDrawTipView_ui:onClickCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel", pSender, event)
end

function MagicLuckDrawTipView_ui:onClickSet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSet", pSender, event)
end

return MagicLuckDrawTipView_ui

