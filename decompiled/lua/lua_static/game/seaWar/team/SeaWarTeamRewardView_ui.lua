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
local SeaWarTeamRewardView_ui = class("SeaWarTeamRewardView_ui")

--#ui propertys


--#function
function SeaWarTeamRewardView_ui:create(owner, viewType, paramTable)
	local ret = SeaWarTeamRewardView_ui.new()
	CustomUtility:LoadUi("SeaWarTeamRewardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SeaWarTeamRewardView_ui:initLang()
	LabelSmoker:setText(self.m_lblDes1, "80000281")
	LabelSmoker:setText(self.m_titleLabel, "80000233")
end

function SeaWarTeamRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaWarTeamRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SeaWarTeamRewardView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return SeaWarTeamRewardView_ui

