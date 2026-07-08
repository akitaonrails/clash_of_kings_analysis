----------------------------
-- Author: Elex
-- Date: 2022-04-12 Tuesday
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
local MailWorldCupBossView_ui = class("MailWorldCupBossView_ui")

--#ui propertys


--#function
function MailWorldCupBossView_ui:create(owner, viewType, paramTable)
	local ret = MailWorldCupBossView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(9, true)
	CustomUtility:LoadUi("MailWorldCupBossView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MailWorldCupBossView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "103715")
	LabelSmoker:setText(self.m_labelTitle2, "103845")
	LabelSmoker:setText(self.m_labelSubTitle, "103845")
	LabelSmoker:setText(self.m_labelTitle3, "115266")
	LabelSmoker:setText(self.m_labelInfoTitle1, "623434")
	LabelSmoker:setText(self.m_labelInfoTitle2, "9711596")
	LabelSmoker:setText(self.m_labelInfoTitle3, "9461785")
	LabelSmoker:setText(self.m_labelInfo1, "623434")
	LabelSmoker:setText(self.m_labelInfo2, "623434")
	LabelSmoker:setText(self.m_labelInfo3, "623434")
end

function MailWorldCupBossView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MailWorldCupBossView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MailWorldCupBossView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function MailWorldCupBossView_ui:onDeleteClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDeleteClick", pSender, event)
end

function MailWorldCupBossView_ui:onClickBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLeft", pSender, event)
end

function MailWorldCupBossView_ui:onClickBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRight", pSender, event)
end

function MailWorldCupBossView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.Mail.MailWorldCupBossCell", 0, 5, "MailWorldCupBossCell")
end

function MailWorldCupBossView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MailWorldCupBossView_ui

