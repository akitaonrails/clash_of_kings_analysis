----------------------------
-- Author: Elex
-- Date: 2019-12-11 Wednesday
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
local SexAreaAreaCell_ui = class("SexAreaAreaCell_ui")

--#ui propertys


--#function
function SexAreaAreaCell_ui:create(owner, viewType, paramTable)
	local ret = SexAreaAreaCell_ui.new()
	CustomUtility:LoadUi("SexArea_AreaCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SexAreaAreaCell_ui:initLang()
end

function SexAreaAreaCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SexAreaAreaCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SexAreaAreaCell_ui

