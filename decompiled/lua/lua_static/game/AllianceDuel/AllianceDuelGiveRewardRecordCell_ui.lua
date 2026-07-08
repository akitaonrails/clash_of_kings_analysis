----------------------------
-- Author: Elex
-- Date: 2019-11-04 Monday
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
local AllianceDuelGiveRewardRecordCell_ui = class("AllianceDuelGiveRewardRecordCell_ui")

--#ui propertys


--#function
function AllianceDuelGiveRewardRecordCell_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelGiveRewardRecordCell_ui.new()
	CustomUtility:LoadUi("AllianceDuelGiveRewardRecordCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceDuelGiveRewardRecordCell_ui:initLang()
end

function AllianceDuelGiveRewardRecordCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelGiveRewardRecordCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AllianceDuelGiveRewardRecordCell_ui

