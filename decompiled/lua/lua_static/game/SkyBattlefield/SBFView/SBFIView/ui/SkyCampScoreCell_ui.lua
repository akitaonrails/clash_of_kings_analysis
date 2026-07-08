----------------------------
-- Author: Elex
-- Date: 2024-06-19 Wednesday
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
local SkyCampScoreCell_ui = class("SkyCampScoreCell_ui")

--#ui propertys


--#function
function SkyCampScoreCell_ui:create(owner, viewType, paramTable)
	local ret = SkyCampScoreCell_ui.new()
	CustomUtility:LoadUi("SkyCampScoreCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCampScoreCell_ui:initLang()
end

function SkyCampScoreCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCampScoreCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SkyCampScoreCell_ui

