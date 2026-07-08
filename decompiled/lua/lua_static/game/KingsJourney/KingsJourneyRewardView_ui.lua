----------------------------
-- Author: Elex
-- Date: 2023-11-30 Thursday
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
local KingsJourneyRewardView_ui = class("KingsJourneyRewardView_ui")

--#ui propertys


--#function
function KingsJourneyRewardView_ui:create(owner, viewType, paramTable)
	local ret = KingsJourneyRewardView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("KingsJourneyRewardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingsJourneyRewardView_ui:initLang()
	ButtonSmoker:setText(self.m_pControlButton12, "101274")
end

function KingsJourneyRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingsJourneyRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingsJourneyRewardView_ui:onGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetReward", pSender, event)
end

return KingsJourneyRewardView_ui

