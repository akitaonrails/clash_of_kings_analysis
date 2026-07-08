----------------------------
-- Author: Elex
-- Date: 2019-06-13 Thursday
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
local FestivalActivitiesBattlePassRankView_ui = class("FestivalActivitiesBattlePassRankView_ui")

--#ui propertys


--#function
function FestivalActivitiesBattlePassRankView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesBattlePassRankView_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesBattlePassRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesBattlePassRankView_ui:initLang()
end

function FestivalActivitiesBattlePassRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesBattlePassRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesBattlePassRankView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return FestivalActivitiesBattlePassRankView_ui

