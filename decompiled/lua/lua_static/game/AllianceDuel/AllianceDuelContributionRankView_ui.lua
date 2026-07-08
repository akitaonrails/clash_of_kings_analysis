----------------------------
-- Author: Elex
-- Date: 2019-10-30 Wednesday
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
local AllianceDuelContributionRankView_ui = class("AllianceDuelContributionRankView_ui")

--#ui propertys


--#function
function AllianceDuelContributionRankView_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelContributionRankView_ui.new()
	CustomUtility:LoadUi("AllianceDuelContributionRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllianceDuelContributionRankView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "623949")
end

function AllianceDuelContributionRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelContributionRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceDuelContributionRankView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function AllianceDuelContributionRankView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function AllianceDuelContributionRankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.AllianceDuel.AllianceDuelContributionRankCell", 1, 5, "AllianceDuelContributionRankCell")
end

function AllianceDuelContributionRankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllianceDuelContributionRankView_ui

