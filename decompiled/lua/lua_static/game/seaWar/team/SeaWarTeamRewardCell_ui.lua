----------------------------
-- Author: Elex
-- Date: 2022-07-13 Wednesday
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
local SeaWarTeamRewardCell_ui = class("SeaWarTeamRewardCell_ui")

--#ui propertys


--#function
function SeaWarTeamRewardCell_ui:create(owner, viewType, paramTable)
	local ret = SeaWarTeamRewardCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SeaWarTeamRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SeaWarTeamRewardCell_ui:initLang()
	LabelSmoker:setText(self.m_nameLabel2, "80000236")
	LabelSmoker:setText(self.m_nameLabel3, "80000237")
end

function SeaWarTeamRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaWarTeamRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SeaWarTeamRewardCell_ui

