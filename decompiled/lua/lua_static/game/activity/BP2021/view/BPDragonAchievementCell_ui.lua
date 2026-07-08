----------------------------
-- Author: Elex
-- Date: 2022-05-31 Tuesday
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
local BPDragonAchievementCell_ui = class("BPDragonAchievementCell_ui")

--#ui propertys


--#function
function BPDragonAchievementCell_ui:create(owner, viewType, paramTable)
	local ret = BPDragonAchievementCell_ui.new()
	CustomUtility:LoadUi("BPDragonAchievementCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BPDragonAchievementCell_ui:initLang()
end

function BPDragonAchievementCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BPDragonAchievementCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return BPDragonAchievementCell_ui

