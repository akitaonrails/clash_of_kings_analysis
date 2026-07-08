----------------------------
-- Author: Elex
-- Date: 2020-07-21 Tuesday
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
local AncestorsBlessingGetHistoryRewardCell_ui = class("AncestorsBlessingGetHistoryRewardCell_ui")

--#ui propertys


--#function
function AncestorsBlessingGetHistoryRewardCell_ui:create(owner, viewType, paramTable)
	local ret = AncestorsBlessingGetHistoryRewardCell_ui.new()
	CustomUtility:LoadUi("AncestorsBlessingGetHistoryRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AncestorsBlessingGetHistoryRewardCell_ui:initLang()
end

function AncestorsBlessingGetHistoryRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestorsBlessingGetHistoryRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestorsBlessingGetHistoryRewardCell_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function AncestorsBlessingGetHistoryRewardCell_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

function AncestorsBlessingGetHistoryRewardCell_ui:onClickBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn3", pSender, event)
end

function AncestorsBlessingGetHistoryRewardCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView1", "game.civilization.Blessing.AncestorsBlessingRewardCell", 0, 10, "AncestorsBlessingRewardCell")
	TableViewSmoker:createView(self, "m_listTableView2", "game.civilization.Blessing.AncestorsBlessingRewardCell", 0, 10, "AncestorsBlessingRewardCell")
	TableViewSmoker:createView(self, "m_listTableView3", "game.civilization.Blessing.AncestorsBlessingRewardCell", 0, 10, "AncestorsBlessingRewardCell")
end

function AncestorsBlessingGetHistoryRewardCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AncestorsBlessingGetHistoryRewardCell_ui

