----------------------------
-- Author: Elex
-- Date: 2022-06-09 Thursday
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
local ExpeditionDonateBuffCell_ui = class("ExpeditionDonateBuffCell_ui")

--#ui propertys


--#function
function ExpeditionDonateBuffCell_ui:create(owner, viewType, paramTable)
	local ret = ExpeditionDonateBuffCell_ui.new()
	CustomUtility:LoadUi("ExpeditionDonateBuffCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ExpeditionDonateBuffCell_ui:initLang()
end

function ExpeditionDonateBuffCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ExpeditionDonateBuffCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ExpeditionDonateBuffCell_ui

