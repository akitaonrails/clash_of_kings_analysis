----------------------------
-- Author: Elex
-- Date: 2024-06-28 Friday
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
local KillBoxRewardCell_ui = class("KillBoxRewardCell_ui")

--#ui propertys


--#function
function KillBoxRewardCell_ui:create(owner, viewType, paramTable)
	local ret = KillBoxRewardCell_ui.new()
	CustomUtility:LoadUi("KillBoxRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KillBoxRewardCell_ui:initLang()
end

function KillBoxRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KillBoxRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KillBoxRewardCell_ui

