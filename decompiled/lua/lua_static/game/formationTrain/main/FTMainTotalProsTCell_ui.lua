----------------------------
-- Author: Elex
-- Date: 2020-01-20 Monday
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
local FTMainTotalProsTCell_ui = class("FTMainTotalProsTCell_ui")

--#ui propertys


--#function
function FTMainTotalProsTCell_ui:create(owner, viewType, paramTable)
	local ret = FTMainTotalProsTCell_ui.new()
	CustomUtility:LoadUi("FTMainTotalProsTcell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTMainTotalProsTCell_ui:initLang()
end

function FTMainTotalProsTCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTMainTotalProsTCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FTMainTotalProsTCell_ui

