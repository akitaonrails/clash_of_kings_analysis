----------------------------
-- Author: Elex
-- Date: 2019-02-13 Wednesday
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
local FestivalActivitiesDragonGoldCell_v2_ui = class("FestivalActivitiesDragonGoldCell_v2_ui")

--#ui propertys


--#function
function FestivalActivitiesDragonGoldCell_v2_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesDragonGoldCell_v2_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActivitiesDragonGoldCell_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesDragonGoldCell_v2_ui:initLang()
end

function FestivalActivitiesDragonGoldCell_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesDragonGoldCell_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesDragonGoldCell_v2_ui:onWishClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onWishClick", pSender, event)
end

function FestivalActivitiesDragonGoldCell_v2_ui:onJump1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onJump1Click", pSender, event)
end

function FestivalActivitiesDragonGoldCell_v2_ui:onJump2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onJump2Click", pSender, event)
end

return FestivalActivitiesDragonGoldCell_v2_ui

