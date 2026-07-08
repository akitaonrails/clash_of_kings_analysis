----------------------------
-- Author: Elex
-- Date: 2020-09-04 Friday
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
local TheHeavensChooseRewardCell_ui = class("TheHeavensChooseRewardCell_ui")

--#ui propertys


--#function
function TheHeavensChooseRewardCell_ui:create(owner, viewType, paramTable)
	local ret = TheHeavensChooseRewardCell_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("TheHeavensChooseRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TheHeavensChooseRewardCell_ui:initLang()
end

function TheHeavensChooseRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TheHeavensChooseRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TheHeavensChooseRewardCell_ui

