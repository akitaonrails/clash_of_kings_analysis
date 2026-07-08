----------------------------
-- Author: Elex
-- Date: 2020-12-16 Wednesday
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
local KingBiographyBookTabCell_ui = class("KingBiographyBookTabCell_ui")

--#ui propertys


--#function
function KingBiographyBookTabCell_ui:create(owner, viewType, paramTable)
	local ret = KingBiographyBookTabCell_ui.new()
	CustomUtility:LoadUi("KingBiographyBookTabCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingBiographyBookTabCell_ui:initLang()
end

function KingBiographyBookTabCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingBiographyBookTabCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KingBiographyBookTabCell_ui

