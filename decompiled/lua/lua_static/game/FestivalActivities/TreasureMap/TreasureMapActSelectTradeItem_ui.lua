----------------------------
-- Author: Elex
-- Date: 2019-09-29 Sunday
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
local TreasureMapActSelectTradeItem_ui = class("TreasureMapActSelectTradeItem_ui")

--#ui propertys


--#function
function TreasureMapActSelectTradeItem_ui:create(owner, viewType, paramTable)
	local ret = TreasureMapActSelectTradeItem_ui.new()
	CustomUtility:LoadUi("TreasureMapActSelectTradeItem.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TreasureMapActSelectTradeItem_ui:initLang()
	ButtonSmoker:setText(self.m_btncancel, "108532")
	ButtonSmoker:setText(self.m_btnok, "190055")
end

function TreasureMapActSelectTradeItem_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureMapActSelectTradeItem_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreasureMapActSelectTradeItem_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function TreasureMapActSelectTradeItem_ui:onClickFillter(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFillter", pSender, event)
end

function TreasureMapActSelectTradeItem_ui:onClickCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel", pSender, event)
end

function TreasureMapActSelectTradeItem_ui:onClickok(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickok", pSender, event)
end

function TreasureMapActSelectTradeItem_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbTreasure", "game.FestivalActivities.TreasureMap.TreasureMapActTreasureCell", 1, 8, "TreasureMapActTreasureCell")
end

function TreasureMapActSelectTradeItem_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TreasureMapActSelectTradeItem_ui

