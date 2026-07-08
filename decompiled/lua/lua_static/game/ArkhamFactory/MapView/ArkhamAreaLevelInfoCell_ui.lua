----------------------------
-- Author: Elex
-- Date: 2023-12-12 Tuesday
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
local ArkhamAreaLevelInfoCell_ui = class("ArkhamAreaLevelInfoCell_ui")

--#ui propertys


--#function
function ArkhamAreaLevelInfoCell_ui:create(owner, viewType, paramTable)
	local ret = ArkhamAreaLevelInfoCell_ui.new()
	CustomUtility:LoadUi("ArkhamAreaLevelInfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ArkhamAreaLevelInfoCell_ui:initLang()
end

function ArkhamAreaLevelInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArkhamAreaLevelInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ArkhamAreaLevelInfoCell_ui

