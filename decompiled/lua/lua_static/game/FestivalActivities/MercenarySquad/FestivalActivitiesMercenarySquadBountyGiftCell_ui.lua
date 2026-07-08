----------------------------
-- Author: Elex
-- Date: 2020-04-02 Thursday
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
local FestivalActivitiesMercenarySquadBountyGiftCell_ui = class("FestivalActivitiesMercenarySquadBountyGiftCell_ui")

--#ui propertys


--#function
function FestivalActivitiesMercenarySquadBountyGiftCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesMercenarySquadBountyGiftCell_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesMercenarySquadBountyGiftCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesMercenarySquadBountyGiftCell_ui:initLang()
end

function FestivalActivitiesMercenarySquadBountyGiftCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesMercenarySquadBountyGiftCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActivitiesMercenarySquadBountyGiftCell_ui

