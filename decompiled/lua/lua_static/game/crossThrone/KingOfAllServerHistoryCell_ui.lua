----------------------------
-- Author: Elex
-- Date: 2017-09-04 14:12:32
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
local KingOfAllServerHistoryCell_ui = class("KingOfAllServerHistoryCell_ui")

--#ui propertys


--#function
function KingOfAllServerHistoryCell_ui:create(owner, viewType)
	local ret = KingOfAllServerHistoryCell_ui.new()
	CustomUtility:LoadUi("KingOfAllServerHistoryCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingOfAllServerHistoryCell_ui:initLang()
end

function KingOfAllServerHistoryCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingOfAllServerHistoryCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KingOfAllServerHistoryCell_ui

