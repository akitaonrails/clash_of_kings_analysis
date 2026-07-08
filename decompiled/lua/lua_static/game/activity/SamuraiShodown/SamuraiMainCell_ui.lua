----------------------------
-- Author: Elex
-- Date: 2019-02-22 Friday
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
local SamuraiMainCell_ui = class("SamuraiMainCell_ui")

--#ui propertys


--#function
function SamuraiMainCell_ui:create(owner, viewType, paramTable)
	local ret = SamuraiMainCell_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("SamuraiMainCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SamuraiMainCell_ui:initLang()
end

function SamuraiMainCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SamuraiMainCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SamuraiMainCell_ui

