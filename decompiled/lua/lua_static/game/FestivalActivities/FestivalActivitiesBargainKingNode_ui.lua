----------------------------
-- Author: Elex
-- Date: 2021-10-29 Friday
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
local FestivalActivitiesBargainKingNode_ui = class("FestivalActivitiesBargainKingNode_ui")

--#ui propertys


--#function
function FestivalActivitiesBargainKingNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesBargainKingNode_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesBargainKingNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesBargainKingNode_ui:initLang()
	LabelSmoker:setText(self.m_limitDesc, "52045248")
	LabelSmoker:setText(self.m_originDesc, "52045231")
	LabelSmoker:setText(self.m_minDesc, "52045232")
	LabelSmoker:setText(self.m_curDesc, "52045233")
	ButtonSmoker:setText(self.m_selGoodsBtn, "52045237")
	ButtonSmoker:setText(self.m_myRecordBtn, "52045236")
	ButtonSmoker:setText(self.m_putStallBtn, "52045239")
	ButtonSmoker:setText(self.m_buyBtn, "52045242")
	ButtonSmoker:setText(self.m_myStallBtn, "52045243")
	ButtonSmoker:setText(self.m_changeGoodsBtn, "52045244")
end

function FestivalActivitiesBargainKingNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesBargainKingNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesBargainKingNode_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function FestivalActivitiesBargainKingNode_ui:onClickAddGoods(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddGoods", pSender, event)
end

function FestivalActivitiesBargainKingNode_ui:onClickSelectGoods(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelectGoods", pSender, event)
end

function FestivalActivitiesBargainKingNode_ui:onClickMyRecord(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMyRecord", pSender, event)
end

function FestivalActivitiesBargainKingNode_ui:onClickPutStall(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPutStall", pSender, event)
end

function FestivalActivitiesBargainKingNode_ui:onClickBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuy", pSender, event)
end

function FestivalActivitiesBargainKingNode_ui:onClickMyStall(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMyStall", pSender, event)
end

function FestivalActivitiesBargainKingNode_ui:onClickChangeGoods(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChangeGoods", pSender, event)
end

function FestivalActivitiesBargainKingNode_ui:onClickShare(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShare", pSender, event)
end

function FestivalActivitiesBargainKingNode_ui:onBtnDiamondClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnDiamondClick", pSender, event)
end

function FestivalActivitiesBargainKingNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.FestivalActivities.BargainKing.BargainKingHistoryCell", 1, 6, "BargainKingHistoryCell")
end

function FestivalActivitiesBargainKingNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesBargainKingNode_ui

