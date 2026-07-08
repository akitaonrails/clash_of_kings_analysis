----------------------------
-- Author: Elex
-- Date: 2019-01-10 Thursday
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
local FestivalActivitiesMakexxxNode_ui = class("FestivalActivitiesMakexxxNode_ui")

--#ui propertys


--#function
function FestivalActivitiesMakexxxNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesMakexxxNode_ui.new()
	CustomUtility:LoadUi("MakexxxView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesMakexxxNode_ui:initLang()
end

function FestivalActivitiesMakexxxNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesMakexxxNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesMakexxxNode_ui:onClickMake(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMake", pSender, event)
end

function FestivalActivitiesMakexxxNode_ui:onGetTool3BtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetTool3BtnClick", pSender, event)
end

function FestivalActivitiesMakexxxNode_ui:onGetTool1BtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetTool1BtnClick", pSender, event)
end

function FestivalActivitiesMakexxxNode_ui:onGetTool2BtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetTool2BtnClick", pSender, event)
end

function FestivalActivitiesMakexxxNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.MidAutumnFestival.MoonCakeRewardCell", 0, 10, "MoonCakeRewardCell")
end

function FestivalActivitiesMakexxxNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesMakexxxNode_ui

