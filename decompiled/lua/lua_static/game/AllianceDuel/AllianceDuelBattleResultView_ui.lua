----------------------------
-- Author: Elex
-- Date: 2020-02-24 Monday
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
local AllianceDuelBattleResultView_ui = class("AllianceDuelBattleResultView_ui")

--#ui propertys


--#function
function AllianceDuelBattleResultView_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelBattleResultView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AllianceDuelBattleResultView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllianceDuelBattleResultView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "114114")
	LabelSmoker:setText(self.m_lblResultDes, "623938")
	LabelSmoker:setText(self.m_lblReport, "623936")
	LabelSmoker:setText(self.m_lblPlayBack, "623937")
	LabelSmoker:setText(self.m_lblGiveReward, "623909")
	LabelSmoker:setText(self.m_lblRewardTitle, "500059")
	LabelSmoker:setText(self.m_lblSelfPoints, "623946")
	LabelSmoker:setText(self.m_lblAwardDes1, "624045")
	LabelSmoker:setText(self.m_lblAwardDes2, "624046")
end

function AllianceDuelBattleResultView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelBattleResultView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceDuelBattleResultView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function AllianceDuelBattleResultView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function AllianceDuelBattleResultView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function AllianceDuelBattleResultView_ui:onClickReport(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReport", pSender, event)
end

function AllianceDuelBattleResultView_ui:onClickPlayBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPlayBack", pSender, event)
end

function AllianceDuelBattleResultView_ui:onClickGiveReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGiveReward", pSender, event)
end

function AllianceDuelBattleResultView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.AllianceDuel.AllianceDuelResultInfoCell", 1, 5, "AllianceDuelResultInfoCell")
	TableViewSmoker:createView(self, "m_listFinalTableView", "game.AllianceDuel.AllianceDuelDataComparisonCell", 1, 3, "AllianceDuelDataComparisonCell")
end

function AllianceDuelBattleResultView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllianceDuelBattleResultView_ui

