----------------------------
-- Author: Elex
-- Date: 2026-06-29 Monday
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
local NewMailBattleReportDetailView_ui = class("NewMailBattleReportDetailView_ui")

--#ui propertys


--#function
function NewMailBattleReportDetailView_ui:create(owner, viewType, paramTable)
	local ret = NewMailBattleReportDetailView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("NewMailBattleReportDetailView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NewMailBattleReportDetailView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "114114")
	LabelSmoker:setText(self.m_lbLeft, "102271")
	LabelSmoker:setText(self.m_lbRight, "361110")
	LabelSmoker:setText(self.m_lbSceond1, "360700")
	LabelSmoker:setText(self.m_lbSceond2, "361112")
	LabelSmoker:setText(self.m_lbSceond3, "361113")
	LabelSmoker:setText(self.m_lbNoGraphic, "361206")
end

function NewMailBattleReportDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewMailBattleReportDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewMailBattleReportDetailView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function NewMailBattleReportDetailView_ui:onLeftClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftClick", pSender, event)
end

function NewMailBattleReportDetailView_ui:onRightClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightClick", pSender, event)
end

function NewMailBattleReportDetailView_ui:onSwitch1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch1Click", pSender, event)
end

function NewMailBattleReportDetailView_ui:onSwitch2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch2Click", pSender, event)
end

function NewMailBattleReportDetailView_ui:onSwitch3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch3Click", pSender, event)
end

function NewMailBattleReportDetailView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableViewAtk", "game.Mail.detail.MailBattleReportDetailHeadCell", 0, 5, "MailBattleReportDetailHeadCell")
	TableViewSmoker:createView(self, "m_tableViewDef", "game.Mail.detail.MailBattleReportDetailHeadCell", 0, 5, "MailBattleReportDetailHeadCell")
end

function NewMailBattleReportDetailView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewMailBattleReportDetailView_ui

