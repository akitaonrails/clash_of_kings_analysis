----------------------------
-- Author: Elex
-- Date: 2019-04-24 Wednesday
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
local FlopCardCell_ui = class("FlopCardCell_ui")

--#ui propertys


--#function
function FlopCardCell_ui:create(owner, viewType, paramTable)
	local ret = FlopCardCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("FlopCardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FlopCardCell_ui:initLang()
end

function FlopCardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FlopCardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FlopCardCell_ui

