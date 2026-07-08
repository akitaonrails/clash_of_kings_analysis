----------------------------
-- Author: Elex
-- Date: 2019-02-23 Saturday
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
local VoidBattlefieldTaskRewardCell_ui = class("VoidBattlefieldTaskRewardCell_ui")

--#ui propertys


--#function
function VoidBattlefieldTaskRewardCell_ui:create(owner, viewType, paramTable)
	local ret = VoidBattlefieldTaskRewardCell_ui.new()
	CustomUtility:LoadUi("VoidBattlefieldTaskRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function VoidBattlefieldTaskRewardCell_ui:initLang()
end

function VoidBattlefieldTaskRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function VoidBattlefieldTaskRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return VoidBattlefieldTaskRewardCell_ui

