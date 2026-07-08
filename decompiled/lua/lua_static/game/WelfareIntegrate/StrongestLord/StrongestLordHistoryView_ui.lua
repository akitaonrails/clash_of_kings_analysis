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
local StrongestLordHistoryView_ui = class("StrongestLordHistoryView_ui")

--#ui propertys


--#function
function StrongestLordHistoryView_ui:create(owner, viewType, paramTable)
	local ret = StrongestLordHistoryView_ui.new()
	CustomUtility:LoadUi("StrongestLordHistoryView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StrongestLordHistoryView_ui:initLang()
end

function StrongestLordHistoryView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StrongestLordHistoryView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StrongestLordHistoryView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

return StrongestLordHistoryView_ui

