----------------------------
-- Author: Elex
-- Date: 2022-04-25 Monday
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
local SeaWarIslandEliteCell_ui = class("SeaWarIslandEliteCell_ui")

--#ui propertys


--#function
function SeaWarIslandEliteCell_ui:create(owner, viewType, paramTable)
	local ret = SeaWarIslandEliteCell_ui.new()
	CustomUtility:DoRes(307, true)
	CustomUtility:LoadUi("SeaWarIslandEliteCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SeaWarIslandEliteCell_ui:initLang()
end

function SeaWarIslandEliteCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaWarIslandEliteCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SeaWarIslandEliteCell_ui

