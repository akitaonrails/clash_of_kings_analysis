----------------------------
-- Author: Elex
-- Date: 2023-10-18 Wednesday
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
local PVERoleInfoView_ui = class("PVERoleInfoView_ui")

--#ui propertys


--#function
function PVERoleInfoView_ui:create(owner, viewType, paramTable)
	local ret = PVERoleInfoView_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PVERoleInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function PVERoleInfoView_ui:initLang()
	LabelSmoker:setText(self.m_lblTitle1, "52630200")
	LabelSmoker:setText(self.m_lblTitle2, "52527258")
	LabelSmoker:setText(self.m_lblInfo4, "175801")
	LabelSmoker:setText(self.m_lblInfo5, "108636")
	LabelSmoker:setText(self.m_lblInfo6, "102186")
	LabelSmoker:setText(self.m_lblTitle3, "682475")
	LabelSmoker:setText(self.m_lblTitle4, "683017")
	ButtonSmoker:setText(self.m_btnUpgradeTalent, "52630238")
	ButtonSmoker:setText(self.m_btnSignUp, "52630032")
	MarqueeSmoker:setText(self.m_lblInfo1, "52630204")
	MarqueeSmoker:setText(self.m_lblInfo2, "52630205")
	MarqueeSmoker:setText(self.m_lblInfo3, "52630206")
end

function PVERoleInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVERoleInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVERoleInfoView_ui:onControlButton21(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton21", pSender, event)
end

function PVERoleInfoView_ui:onClickBtnChange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnChange", pSender, event)
end

function PVERoleInfoView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function PVERoleInfoView_ui:onClickUpgradeTalent(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgradeTalent", pSender, event)
end

function PVERoleInfoView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function PVERoleInfoView_ui:onClickQuit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuit", pSender, event)
end

function PVERoleInfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView1", "game.PVE2023.PVERole.PVERoleAttributeCell", 1, 6, "PVERoleAttributeCell")
	TableViewSmoker:createView(self, "m_tableView2", "game.PVE2023.PVERole.PVERoleAttributeCell", 1, 6, "PVERoleAttributeCell")
end

function PVERoleInfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return PVERoleInfoView_ui

