----------------------------
-- Author: Elex
-- Date: 2024-04-24 Wednesday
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
local TheHeavensRewardCell_ui = class("TheHeavensRewardCell_ui")

--#ui propertys


--#function
function TheHeavensRewardCell_ui:create(owner, viewType, paramTable)
	local ret = TheHeavensRewardCell_ui.new()
	CustomUtility:LoadUi("TheHeavensRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TheHeavensRewardCell_ui:initLang()
end

function TheHeavensRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TheHeavensRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TheHeavensRewardCell_ui

