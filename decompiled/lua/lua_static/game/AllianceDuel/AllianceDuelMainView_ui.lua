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
local AllianceDuelMainView_ui = class("AllianceDuelMainView_ui")

--#ui propertys


--#function
function AllianceDuelMainView_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(513, true)
	CustomUtility:DoRes(516, true)
	CustomUtility:LoadUi("AllianceDuelMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllianceDuelMainView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "623901")
	LabelSmoker:setText(self.m_lblRuleTitle, "138082")
	LabelSmoker:setText(self.m_lblAllianceInfoTitle, "115385")
	LabelSmoker:setText(self.m_lblSelfReward, "623908")
	LabelSmoker:setText(self.m_lblGiveReward, "623909")
	LabelSmoker:setText(self.m_lblReport, "623936")
	LabelSmoker:setText(self.m_lblAwardDes1, "624045")
	LabelSmoker:setText(self.m_lblAwardDes2, "624046")
	ButtonSmoker:setText(self.m_btnSign, "623902")
	ButtonSmoker:setText(self.m_btnFormation, "624019")
	ButtonSmoker:setText(self.m_btnNotice, "623929")
end

function AllianceDuelMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceDuelMainView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function AllianceDuelMainView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function AllianceDuelMainView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function AllianceDuelMainView_ui:onClickSign(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSign", pSender, event)
end

function AllianceDuelMainView_ui:onClickFormation(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFormation", pSender, event)
end

function AllianceDuelMainView_ui:onClickNotice(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNotice", pSender, event)
end

function AllianceDuelMainView_ui:onClickSelfReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelfReward", pSender, event)
end

function AllianceDuelMainView_ui:onClickGiveReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGiveReward", pSender, event)
end

function AllianceDuelMainView_ui:onClickReport(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReport", pSender, event)
end

function AllianceDuelMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.AllianceDuel.AllianceDuelAllianceInfoCell", 1, 3, "AllianceDuelAllianceInfoCell")
	TableViewSmoker:createView(self, "m_listFinalTableView", "game.AllianceDuel.AllianceDuelDataComparisonCell", 1, 3, "AllianceDuelDataComparisonCell")
end

function AllianceDuelMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllianceDuelMainView_ui

