----------------------------
-- Author: Elex
-- Date: 2024-05-08 Wednesday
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
local SBFCampRankReward_ui = class("SBFCampRankReward_ui")

--#ui propertys


--#function
function SBFCampRankReward_ui:create(owner, viewType, paramTable)
	local ret = SBFCampRankReward_ui.new()
	CustomUtility:LoadUi("SBFCampRankReward.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFCampRankReward_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
end

function SBFCampRankReward_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFCampRankReward_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFCampRankReward_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return SBFCampRankReward_ui

