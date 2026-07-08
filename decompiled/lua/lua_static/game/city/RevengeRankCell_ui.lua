----------------------------
-- Author: Elex
-- Date: 2018-03-26 Monday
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
local RevengeRankCell_ui = class("RevengeRankCell_ui")

--#ui propertys


--#function
function RevengeRankCell_ui:create(owner, viewType, paramTable)
	local ret = RevengeRankCell_ui.new()
	CustomUtility:LoadUi("RevengeRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RevengeRankCell_ui:initLang()
end

function RevengeRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RevengeRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return RevengeRankCell_ui

