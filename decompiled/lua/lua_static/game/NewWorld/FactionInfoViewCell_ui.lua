----------------------------
-- Author: Elex
-- Date: 2023-08-29 Tuesday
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
local FactionInfoViewCell_ui = class("FactionInfoViewCell_ui")

--#ui propertys


--#function
function FactionInfoViewCell_ui:create(owner, viewType, paramTable)
	local ret = FactionInfoViewCell_ui.new()
	CustomUtility:LoadUi("FactionInfoViewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionInfoViewCell_ui:initLang()
end

function FactionInfoViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionInfoViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FactionInfoViewCell_ui

