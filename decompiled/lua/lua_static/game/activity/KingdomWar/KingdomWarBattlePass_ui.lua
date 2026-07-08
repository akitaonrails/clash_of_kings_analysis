----------------------------
-- Author: Elex
-- Date: 2019-03-27 Wednesday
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
local KingdomWarBattlePass_ui = class("KingdomWarBattlePass_ui")

--#ui propertys


--#function
function KingdomWarBattlePass_ui:create(owner, viewType, paramTable)
	local ret = KingdomWarBattlePass_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingdomWarBattlePass.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingdomWarBattlePass_ui:initLang()
end

function KingdomWarBattlePass_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomWarBattlePass_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingdomWarBattlePass_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function KingdomWarBattlePass_ui:onClickGetMore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetMore", pSender, event)
end

function KingdomWarBattlePass_ui:onClickUnlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUnlock", pSender, event)
end

function KingdomWarBattlePass_ui:onClickDonate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonate", pSender, event)
end

function KingdomWarBattlePass_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.FestivalActivities.FestivalActivitiesBattlePassCell", 1, 5, "FestivalActivitiesBattlePassCell")
end

function KingdomWarBattlePass_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingdomWarBattlePass_ui

