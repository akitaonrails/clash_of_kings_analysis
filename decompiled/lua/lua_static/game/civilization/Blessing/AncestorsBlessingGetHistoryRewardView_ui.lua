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
local AncestorsBlessingGetHistoryRewardView_ui = class("AncestorsBlessingGetHistoryRewardView_ui")

--#ui propertys


--#function
function AncestorsBlessingGetHistoryRewardView_ui:create(owner, viewType, paramTable)
	local ret = AncestorsBlessingGetHistoryRewardView_ui.new()
	CustomUtility:LoadUi("AncestorsBlessingGetHistoryRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AncestorsBlessingGetHistoryRewardView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "624940")
	LabelSmoker:setText(self.m_desLabel, "623911")
	LabelSmoker:setText(self.m_lblCost, "624946")
end

function AncestorsBlessingGetHistoryRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestorsBlessingGetHistoryRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestorsBlessingGetHistoryRewardView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function AncestorsBlessingGetHistoryRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.civilization.Blessing.AncestorsBlessingGetHistoryRewardCell", 1, 5, "AncestorsBlessingGetHistoryRewardCell")
end

function AncestorsBlessingGetHistoryRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AncestorsBlessingGetHistoryRewardView_ui

