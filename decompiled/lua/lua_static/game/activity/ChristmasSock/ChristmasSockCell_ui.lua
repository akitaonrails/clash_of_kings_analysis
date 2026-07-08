----------------------------
-- Author: Elex
-- Date: 2023-12-20 Wednesday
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
local ChristmasSockCell_ui = class("ChristmasSockCell_ui")

--#ui propertys


--#function
function ChristmasSockCell_ui:create(owner, viewType, paramTable)
	local ret = ChristmasSockCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ChristmasSockCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChristmasSockCell_ui:initLang()
end

function ChristmasSockCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasSockCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ChristmasSockCell_ui

