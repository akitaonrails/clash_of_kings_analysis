----------------------------
-- Author: Elex
-- Date: 2019-01-10 Thursday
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
local AllianceBossRewardCell_ui = class("AllianceBossRewardCell_ui")

--#ui propertys


--#function
function AllianceBossRewardCell_ui:create(owner, viewType, paramTable)
	local ret = AllianceBossRewardCell_ui.new()
	CustomUtility:LoadUi("AllianceBossRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceBossRewardCell_ui:initLang()
end

function AllianceBossRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceBossRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AllianceBossRewardCell_ui

