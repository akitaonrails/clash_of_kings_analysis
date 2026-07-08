----------------------------
-- Author: Elex
-- Date: 2020-03-06 Friday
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
local TreasureMapActRewardView_ui = class("TreasureMapActRewardView_ui")

--#ui propertys


--#function
function TreasureMapActRewardView_ui:create(owner, viewType, paramTable)
	local ret = TreasureMapActRewardView_ui.new()
	CustomUtility:LoadUi("TreasureMapActRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TreasureMapActRewardView_ui:initLang()
end

function TreasureMapActRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureMapActRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreasureMapActRewardView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function TreasureMapActRewardView_ui:onClickFillter(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFillter", pSender, event)
end

function TreasureMapActRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbTreasure", "game.FestivalActivities.TreasureMap.TreasureMapActTreasureCell", 1, 8, "TreasureMapActTreasureCell")
end

function TreasureMapActRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TreasureMapActRewardView_ui

