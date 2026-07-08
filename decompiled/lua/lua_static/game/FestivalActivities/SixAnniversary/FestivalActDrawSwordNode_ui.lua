----------------------------
-- Author: Elex
-- Date: 2020-08-31 Monday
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
local FestivalActDrawSwordNode_ui = class("FestivalActDrawSwordNode_ui")

--#ui propertys


--#function
function FestivalActDrawSwordNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActDrawSwordNode_ui.new()
	CustomUtility:LoadUi("FestivalActDrawSwordNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActDrawSwordNode_ui:initLang()
	LabelSmoker:setText(self.m_lbSucess, "671082")
end

function FestivalActDrawSwordNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActDrawSwordNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActDrawSwordNode_ui:onClickDrawSword(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDrawSword", pSender, event)
end

function FestivalActDrawSwordNode_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function FestivalActDrawSwordNode_ui:onClickBuyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyBtn", pSender, event)
end

function FestivalActDrawSwordNode_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function FestivalActDrawSwordNode_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function FestivalActDrawSwordNode_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function FestivalActDrawSwordNode_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function FestivalActDrawSwordNode_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function FestivalActDrawSwordNode_ui:onClickRankBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRankBtn", pSender, event)
end

function FestivalActDrawSwordNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function FestivalActDrawSwordNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActDrawSwordNode_ui

