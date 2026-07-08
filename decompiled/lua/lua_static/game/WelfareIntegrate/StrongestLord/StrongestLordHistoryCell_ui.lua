----------------------------
-- Author: Elex
-- Date: 2020-04-17 Friday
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
local StrongestLordHistoryCell_ui = class("StrongestLordHistoryCell_ui")

--#ui propertys


--#function
function StrongestLordHistoryCell_ui:create(owner, viewType, paramTable)
	local ret = StrongestLordHistoryCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("StrongestLordHistoryCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StrongestLordHistoryCell_ui:initLang()
end

function StrongestLordHistoryCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StrongestLordHistoryCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StrongestLordHistoryCell_ui:onClickHistory(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHistory", pSender, event)
end

return StrongestLordHistoryCell_ui

