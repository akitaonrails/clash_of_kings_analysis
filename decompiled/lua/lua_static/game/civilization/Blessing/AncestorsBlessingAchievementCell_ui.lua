----------------------------
-- Author: Elex
-- Date: 2021-11-19 Friday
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
local AncestorsBlessingAchievementCell_ui = class("AncestorsBlessingAchievementCell_ui")

--#ui propertys


--#function
function AncestorsBlessingAchievementCell_ui:create(owner, viewType, paramTable)
	local ret = AncestorsBlessingAchievementCell_ui.new()
	CustomUtility:LoadUi("AncestorsBlessingAchievementCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestorsBlessingAchievementCell_ui:initLang()
end

function AncestorsBlessingAchievementCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestorsBlessingAchievementCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AncestorsBlessingAchievementCell_ui

