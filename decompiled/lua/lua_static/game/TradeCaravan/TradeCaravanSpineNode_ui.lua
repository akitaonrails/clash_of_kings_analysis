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
local TradeCaravanSpineNode_ui = class("TradeCaravanSpineNode_ui")

--#ui propertys


--#function
function TradeCaravanSpineNode_ui:create(owner, viewType, paramTable)
	local ret = TradeCaravanSpineNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TradeCaravanSpineNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TradeCaravanSpineNode_ui:initLang()
end

function TradeCaravanSpineNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TradeCaravanSpineNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TradeCaravanSpineNode_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return TradeCaravanSpineNode_ui

