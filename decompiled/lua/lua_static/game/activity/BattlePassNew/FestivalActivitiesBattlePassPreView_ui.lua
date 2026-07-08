----------------------------
-- Author: Elex
-- Date: 2019-07-10 Wednesday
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
local FestivalActivitiesBattlePassPreView_ui = class("FestivalActivitiesBattlePassPreView_ui")

--#ui propertys


--#function
function FestivalActivitiesBattlePassPreView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesBattlePassPreView_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesBattlePassPreView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesBattlePassPreView_ui:initLang()
end

function FestivalActivitiesBattlePassPreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesBattlePassPreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FestivalActivitiesBattlePassPreView_ui

