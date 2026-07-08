----------------------------
-- Author: Elex
-- Date: 2026-03-10 Tuesday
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
local AllianceHelpViewNew_ui = class("AllianceHelpViewNew_ui")

--#ui propertys


--#function
function AllianceHelpViewNew_ui:create(owner, viewType, paramTable)
	local ret = AllianceHelpViewNew_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AllianceHelpViewNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllianceHelpViewNew_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "53142830")
	LabelSmoker:setText(self.m_autoGotoDes, "53142831")
	LabelSmoker:setText(self.m_noAllianceTip, "115096")
	LabelSmoker:setText(self.m_autoDes1, "53142833")
	LabelSmoker:setText(self.m_autoTimeDes, "53142834")
	LabelSmoker:setText(self.m_todayHelpDes, "53142835")
	LabelSmoker:setText(self.m_tipsLabel, "53142836")
	LabelSmoker:setText(self.m_pTitleLabel, "115077")
	ButtonSmoker:setText(self.m_gotoBtn, "53142832")
	ButtonSmoker:setText(self.m_joinBtn, "115068")
	ButtonSmoker:setText(self.m_helpAllBtn, "115079")
end

function AllianceHelpViewNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceHelpViewNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceHelpViewNew_ui:onClickGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoto", pSender, event)
end

function AllianceHelpViewNew_ui:onClickJoin(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickJoin", pSender, event)
end

function AllianceHelpViewNew_ui:onClickHelpAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelpAll", pSender, event)
end

function AllianceHelpViewNew_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function AllianceHelpViewNew_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

function AllianceHelpViewNew_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function AllianceHelpViewNew_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.alliance.AllianceHelp.AllianceHelpCellNew", 1, 4, "AllianceHelpCellNew")
end

function AllianceHelpViewNew_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllianceHelpViewNew_ui

