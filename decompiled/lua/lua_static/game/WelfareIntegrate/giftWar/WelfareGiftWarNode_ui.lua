----------------------------
-- Author: Elex
-- Date: 2025-03-12 Wednesday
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
local WelfareGiftWarNode_ui = class("WelfareGiftWarNode_ui")

--#ui propertys


--#function
function WelfareGiftWarNode_ui:create(owner, viewType, paramTable)
	local ret = WelfareGiftWarNode_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WelfareGiftWarNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function WelfareGiftWarNode_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "650340")
	LabelSmoker:setText(self.m_adLabel, "4100050")
	ButtonSmoker:setText(self.m_adBtn, "4100049")
end

function WelfareGiftWarNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WelfareGiftWarNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WelfareGiftWarNode_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

function WelfareGiftWarNode_ui:onClickAd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAd", pSender, event)
end

function WelfareGiftWarNode_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function WelfareGiftWarNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function WelfareGiftWarNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return WelfareGiftWarNode_ui

