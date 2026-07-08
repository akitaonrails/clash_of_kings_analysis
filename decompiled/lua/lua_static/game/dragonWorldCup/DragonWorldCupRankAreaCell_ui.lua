----------------------------
-- Author: Elex
-- Date: 2017-05-16 10:40:19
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
local DragonWorldCupRankAreaCell_ui = class("DragonWorldCupRankAreaCell_ui")

--#ui propertys


--#function
function DragonWorldCupRankAreaCell_ui:create(owner, viewType)
	local ret = DragonWorldCupRankAreaCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("DragonWorldCupRankAreaCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonWorldCupRankAreaCell_ui:initLang()
end

function DragonWorldCupRankAreaCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonWorldCupRankAreaCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonWorldCupRankAreaCell_ui

