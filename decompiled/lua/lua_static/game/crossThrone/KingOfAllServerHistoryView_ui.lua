----------------------------
-- Author: Elex
-- Date: 2017-11-09 17:54:11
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
local KingOfAllServerHistoryView_ui = class("KingOfAllServerHistoryView_ui")

--#ui propertys


--#function
function KingOfAllServerHistoryView_ui:create(owner, viewType)
	local ret = KingOfAllServerHistoryView_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(310, true)
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("KingOfAllServerHistoryView.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingOfAllServerHistoryView_ui:initLang()
end

function KingOfAllServerHistoryView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingOfAllServerHistoryView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KingOfAllServerHistoryView_ui

