----------------------------
-- Author: Elex
-- Date: 2019-08-30 Friday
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
local BattlePassTaskRewardCell_ui = class("BattlePassTaskRewardCell_ui")

--#ui propertys


--#function
function BattlePassTaskRewardCell_ui:create(owner, viewType, paramTable)
	local ret = BattlePassTaskRewardCell_ui.new()
	CustomUtility:LoadUi("BattlePassTaskRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattlePassTaskRewardCell_ui:initLang()
end

function BattlePassTaskRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattlePassTaskRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return BattlePassTaskRewardCell_ui

