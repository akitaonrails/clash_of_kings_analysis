----------------------------
-- Author: Elex
-- Date: 2019-12-11 Wednesday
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
local FestivalActTradeHallView_ui = class("FestivalActTradeHallView_ui")

--#ui propertys


--#function
function FestivalActTradeHallView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActTradeHallView_ui.new()
	CustomUtility:LoadUi("FestivalActTradeHallView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActTradeHallView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "670016")
	LabelSmoker:setText(self.m_titleTxt1, "670057")
	LabelSmoker:setText(self.m_titleTxt2, "670058")
	LabelSmoker:setText(self.txt_check, "670660")
	ButtonSmoker:setText(self.m_tradeBtn, "670018")
end

function FestivalActTradeHallView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActTradeHallView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActTradeHallView_ui:onClickSendTrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSendTrade", pSender, event)
end

function FestivalActTradeHallView_ui:onCheckButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCheckButtonClick", pSender, event)
end

function FestivalActTradeHallView_ui:initTableView()
	TableViewSmoker:createView(self, "m_TableView", "game.FestivalActivities.moonCakeDay.FestivalActTradeHallCell", 1, 8, "FestivalActTradeHallCell")
end

function FestivalActTradeHallView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActTradeHallView_ui

