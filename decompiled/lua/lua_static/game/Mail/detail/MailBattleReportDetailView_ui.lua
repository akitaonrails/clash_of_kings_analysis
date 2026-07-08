----------------------------
-- Author: Elex
-- Date: 2020-05-26 Tuesday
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
local MailBattleReportDetailView_ui = class("MailBattleReportDetailView_ui")

--#ui propertys


--#function
function MailBattleReportDetailView_ui:create(owner, viewType, paramTable)
	local ret = MailBattleReportDetailView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("MailBattleReportDetailView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MailBattleReportDetailView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "114114")
end

function MailBattleReportDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailBattleReportDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MailBattleReportDetailView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function MailBattleReportDetailView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableViewAtk", "game.Mail.detail.MailBattleReportDetailHeadCell", 0, 5, "MailBattleReportDetailHeadCell")
	TableViewSmoker:createView(self, "m_tableViewDef", "game.Mail.detail.MailBattleReportDetailHeadCell", 0, 5, "MailBattleReportDetailHeadCell")
end

function MailBattleReportDetailView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MailBattleReportDetailView_ui

