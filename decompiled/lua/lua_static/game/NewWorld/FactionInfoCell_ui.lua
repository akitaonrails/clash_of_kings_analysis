----------------------------
-- Author: Elex
-- Date: 2023-07-26 Wednesday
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
local FactionInfoCell_ui = class("FactionInfoCell_ui")

--#ui propertys


--#function
function FactionInfoCell_ui:create(owner, viewType, paramTable)
	local ret = FactionInfoCell_ui.new()
	CustomUtility:LoadUi("FactionInfoViewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionInfoCell_ui:initLang()
end

function FactionInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FactionInfoCell_ui

