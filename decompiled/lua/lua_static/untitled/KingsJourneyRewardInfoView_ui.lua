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
local KingsJourneyRewardInfoView_ui = class("KingsJourneyRewardInfoView_ui")

--#ui propertys


--#function
function KingsJourneyRewardInfoView_ui:create(owner, viewType, paramTable)
	local ret = KingsJourneyRewardInfoView_ui.new()
	CustomUtility:LoadUi("KingsJourneyRewardInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingsJourneyRewardInfoView_ui:initLang()
end

function KingsJourneyRewardInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingsJourneyRewardInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KingsJourneyRewardInfoView_ui

