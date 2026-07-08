----------------------------
-- Author: Elex
-- Date: 2026-04-09 Thursday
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
local NewAllianceBossRankCell_ui = class("NewAllianceBossRankCell_ui")

--#ui propertys


--#function
function NewAllianceBossRankCell_ui:create(owner, viewType, paramTable)
	local ret = NewAllianceBossRankCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("NewAllianceBossRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewAllianceBossRankCell_ui:initLang()
end

function NewAllianceBossRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewAllianceBossRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewAllianceBossRankCell_ui

