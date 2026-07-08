----------------------------
-- Author: Elex
-- Date: 2021-09-14 Tuesday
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
local CulturalCarnivalActCell_ui = class("CulturalCarnivalActCell_ui")

--#ui propertys


--#function
function CulturalCarnivalActCell_ui:create(owner, viewType, paramTable)
	local ret = CulturalCarnivalActCell_ui.new()
	CustomUtility:LoadUi("CulturalCarnivalActCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CulturalCarnivalActCell_ui:initLang()
end

function CulturalCarnivalActCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CulturalCarnivalActCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CulturalCarnivalActCell_ui

