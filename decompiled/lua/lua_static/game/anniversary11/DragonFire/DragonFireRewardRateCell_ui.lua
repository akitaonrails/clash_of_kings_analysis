----------------------------
-- Author: Elex
-- Date: 2026-05-25 Monday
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
local DragonFireRewardRateCell_ui = class("DragonFireRewardRateCell_ui")

--#ui propertys


--#function
function DragonFireRewardRateCell_ui:create(owner, viewType, paramTable)
	local ret = DragonFireRewardRateCell_ui.new()
	CustomUtility:LoadUi("DragonFireRewardRateCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonFireRewardRateCell_ui:initLang()
end

function DragonFireRewardRateCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonFireRewardRateCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonFireRewardRateCell_ui

