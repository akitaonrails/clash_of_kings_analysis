----------------------------
-- Author: Elex
-- Date: 2018-12-26 Wednesday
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
local CampDetailTitleCell_ui = class("CampDetailTitleCell_ui")

--#ui propertys


--#function
function CampDetailTitleCell_ui:create(owner, viewType, paramTable)
	local ret = CampDetailTitleCell_ui.new()
	CustomUtility:LoadUi("CampDetailTitleCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CampDetailTitleCell_ui:initLang()
end

function CampDetailTitleCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CampDetailTitleCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CampDetailTitleCell_ui

