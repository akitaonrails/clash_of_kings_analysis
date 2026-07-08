----------------------------
-- Author: Elex
-- Date: 2020-05-11 Monday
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
local integrateTeamHuntView_ui = class("integrateTeamHuntView_ui")

--#ui propertys


--#function
function integrateTeamHuntView_ui:create(owner, viewType, paramTable)
	local ret = integrateTeamHuntView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("integrateTeamHuntView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function integrateTeamHuntView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF27, "6912023")
	LabelSmoker:setText(self.m_pLabelTTF34, "6912024")
	LabelSmoker:setText(self.m_pLabelTTF39, "6912025")
	LabelSmoker:setText(self.m_labelDesc, "6912030")
	ButtonSmoker:setText(self.m_btnCall, "6912026")
	ButtonSmoker:setText(self.m_btnTab0, "6912020")
	ButtonSmoker:setText(self.m_btnTab1, "6912021")
	ButtonSmoker:setText(self.m_btnTab2, "6912022")
end

function integrateTeamHuntView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateTeamHuntView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateTeamHuntView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function integrateTeamHuntView_ui:onClickBtnCall(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnCall", pSender, event)
end

function integrateTeamHuntView_ui:onClickBtnTab0(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab0", pSender, event)
end

function integrateTeamHuntView_ui:onClickBtnTab1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab1", pSender, event)
end

function integrateTeamHuntView_ui:onClickBtnTab2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab2", pSender, event)
end

function integrateTeamHuntView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.WelfareIntegrate.teamHunt.integrateTeamHuntCell", 1, 4, "integrateTeamHuntCell")
end

function integrateTeamHuntView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return integrateTeamHuntView_ui

