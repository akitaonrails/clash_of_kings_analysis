----------------------------
-- Author: Elex
-- Date: 2020-05-25 Monday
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
local TreasureMapActView_ui = class("TreasureMapActView_ui")

--#ui propertys


--#function
function TreasureMapActView_ui:create(owner, viewType, paramTable)
	local ret = TreasureMapActView_ui.new()
	CustomUtility:LoadUi("TreasureMapActView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TreasureMapActView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "350236")
	LabelSmoker:setText(self.m_lb1, "670078")
	LabelSmoker:setText(self.m_titleTxt1, "670057")
	LabelSmoker:setText(self.m_titleTxt2, "670058")
	ButtonSmoker:setText(self.m_btnManager, "670064")
	ButtonSmoker:setText(self.m_btnTrade, "670065")
	ButtonSmoker:setText(self.m_btnRewards, "3200004")
	ButtonSmoker:setText(self.m_btnGo, "670067")
	ButtonSmoker:setText(self.m_btnUse, "670066")
	ButtonSmoker:setText(self.m_tradeBtn, "670018")
end

function TreasureMapActView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureMapActView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreasureMapActView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function TreasureMapActView_ui:onClickManager(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickManager", pSender, event)
end

function TreasureMapActView_ui:onClickTradeHall(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTradeHall", pSender, event)
end

function TreasureMapActView_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

function TreasureMapActView_ui:onClickViewRewards(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickViewRewards", pSender, event)
end

function TreasureMapActView_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

function TreasureMapActView_ui:onClickUseMap(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseMap", pSender, event)
end

function TreasureMapActView_ui:onClickSendTrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSendTrade", pSender, event)
end

function TreasureMapActView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbTreasure", "game.FestivalActivities.TreasureMap.TreasureMapActTreasureCell", 1, 8, "TreasureMapActTreasureCell")
	TableViewSmoker:createView(self, "m_tbTrade", "game.FestivalActivities.moonCakeDay.FestivalActTradeHallCell", 1, 8, "FestivalActTradeHallCell")
end

function TreasureMapActView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TreasureMapActView_ui

