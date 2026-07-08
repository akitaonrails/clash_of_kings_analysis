----------------------------
-- Author: Elex
-- Date: 2023-12-11 Monday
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
local KingsJourneyRewardCell_ui = class("KingsJourneyRewardCell_ui")

--#ui propertys


--#function
function KingsJourneyRewardCell_ui:create(owner, viewType, paramTable)
	local ret = KingsJourneyRewardCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingsJourneyRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingsJourneyRewardCell_ui:initLang()
end

function KingsJourneyRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingsJourneyRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingsJourneyRewardCell_ui:onRewardView(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardView", pSender, event)
end

return KingsJourneyRewardCell_ui

