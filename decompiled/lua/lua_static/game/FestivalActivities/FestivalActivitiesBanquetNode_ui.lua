----------------------------
-- Author: Elex
-- Date: 2019-12-05 Thursday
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
local FestivalActivitiesBanquetNode_ui = class("FestivalActivitiesBanquetNode_ui")

--#ui propertys


--#function
function FestivalActivitiesBanquetNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesBanquetNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActivitiesBanquetNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesBanquetNode_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF34, "650464")
	LabelSmoker:setText(self.m_pLabelTTF35, "650465")
	ButtonSmoker:setText(self.m_gotoBtn, "4249717")
	ButtonSmoker:setText(self.m_inviteBtn, "681050")
	ButtonSmoker:setText(self.m_startBtn, "681052")
end

function FestivalActivitiesBanquetNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesBanquetNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesBanquetNode_ui:onSelBtn1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelBtn1Click", pSender, event)
end

function FestivalActivitiesBanquetNode_ui:onSelBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelBtn2Click", pSender, event)
end

function FestivalActivitiesBanquetNode_ui:onSelBtn3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelBtn3Click", pSender, event)
end

function FestivalActivitiesBanquetNode_ui:onSelBtn4Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelBtn4Click", pSender, event)
end

function FestivalActivitiesBanquetNode_ui:onClickRuleBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRuleBtn", pSender, event)
end

function FestivalActivitiesBanquetNode_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function FestivalActivitiesBanquetNode_ui:onClickInvite(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInvite", pSender, event)
end

function FestivalActivitiesBanquetNode_ui:onClickStartBanquet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStartBanquet", pSender, event)
end

function FestivalActivitiesBanquetNode_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function FestivalActivitiesBanquetNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_userListView", "game.FestivalActivities.FestivalActivitiesUserHeadCell", 0, 6, "FestivalActivitiesUserHeadCell")
end

function FestivalActivitiesBanquetNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesBanquetNode_ui

