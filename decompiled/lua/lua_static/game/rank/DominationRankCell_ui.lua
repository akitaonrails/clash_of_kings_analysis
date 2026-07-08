----------------------------
-- Author: Elex
-- Date: 2020-06-24 Wednesday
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
local DominationRankCell_ui = class("DominationRankCell_ui")

--#ui propertys


--#function
function DominationRankCell_ui:create(owner, viewType, paramTable)
	local ret = DominationRankCell_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:LoadUi("DominationRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DominationRankCell_ui:initLang()
end

function DominationRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DominationRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DominationRankCell_ui

