----------------------------
-- Author: Elex
-- Date: 2021-06-21 Monday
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
local RacingPersonInfoCell_ui = class("RacingPersonInfoCell_ui")

--#ui propertys


--#function
function RacingPersonInfoCell_ui:create(owner, viewType, paramTable)
	local ret = RacingPersonInfoCell_ui.new()
	CustomUtility:LoadUi("RacingPersonInfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RacingPersonInfoCell_ui:initLang()
end

function RacingPersonInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RacingPersonInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return RacingPersonInfoCell_ui

