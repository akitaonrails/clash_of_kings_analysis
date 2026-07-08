----------------------------
-- Author: Elex
-- Date: 2019-08-14 Wednesday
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
local FestivalActivitiesBattlePassBoxPreView_ui = class("FestivalActivitiesBattlePassBoxPreView_ui")

--#ui propertys


--#function
function FestivalActivitiesBattlePassBoxPreView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesBattlePassBoxPreView_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesBattlePassBoxPreView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesBattlePassBoxPreView_ui:initLang()
end

function FestivalActivitiesBattlePassBoxPreView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesBattlePassBoxPreView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesBattlePassBoxPreView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return FestivalActivitiesBattlePassBoxPreView_ui

