----------------------------
-- Author: Elex
-- Date: 2024-10-15 Tuesday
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
local FestivalActGiftWarNode_ui = class("FestivalActGiftWarNode_ui")

--#ui propertys


--#function
function FestivalActGiftWarNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActGiftWarNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActGiftWarNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActGiftWarNode_ui:initLang()
	LabelSmoker:setText(self.m_adLabel, "4100050")
	LabelSmoker:setText(self.m_lb2, "650340")
	LabelSmoker:setText(self.m_lb1, "650340")
	ButtonSmoker:setText(self.m_adBtn, "4100049")
end

function FestivalActGiftWarNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActGiftWarNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActGiftWarNode_ui:onClickAd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAd", pSender, event)
end

function FestivalActGiftWarNode_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

function FestivalActGiftWarNode_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function FestivalActGiftWarNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function FestivalActGiftWarNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActGiftWarNode_ui

