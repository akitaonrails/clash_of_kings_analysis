----------------------------
-- Author: Elex
-- Date: 2019-03-05 Tuesday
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
local VoidBattlefieldTaskCell_ui = class("VoidBattlefieldTaskCell_ui")

--#ui propertys


--#function
function VoidBattlefieldTaskCell_ui:create(owner, viewType, paramTable)
	local ret = VoidBattlefieldTaskCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("VoidBattlefieldTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function VoidBattlefieldTaskCell_ui:initLang()
end

function VoidBattlefieldTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function VoidBattlefieldTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function VoidBattlefieldTaskCell_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

return VoidBattlefieldTaskCell_ui

