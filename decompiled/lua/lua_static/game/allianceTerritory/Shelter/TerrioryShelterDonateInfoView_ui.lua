----------------------------
-- Author: Elex
-- Date: 2020-09-03 Thursday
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
local TerrioryShelterDonateInfoView_ui = class("TerrioryShelterDonateInfoView_ui")

--#ui propertys


--#function
function TerrioryShelterDonateInfoView_ui:create(owner, viewType, paramTable)
	local ret = TerrioryShelterDonateInfoView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TerrioryShelterDonateInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TerrioryShelterDonateInfoView_ui:initLang()
	LabelSmoker:setText(self.m_lblAddOfficerDes, "624845")
	LabelSmoker:setText(self.m_lblBuildInfo1, "624834")
	LabelSmoker:setText(self.m_lblBuildInfo2, "624835")
	LabelSmoker:setText(self.m_lblBuildInfo3, "624836")
	LabelSmoker:setText(self.m_lblBuildInfo4, "624837")
	LabelSmoker:setText(self.m_lblNowOfficerDes1, "624844")
	LabelSmoker:setText(self.m_lblNowOfficerDes3, "624843")
	LabelSmoker:setText(self.m_lblDonateDes3, "624841")
	LabelSmoker:setText(self.m_lblProcessLvDes, "624840")
	LabelSmoker:setText(self.m_lblDonateDes1, "624839")
	LabelSmoker:setText(self.m_labelTitle, "624832")
	ButtonSmoker:setText(self.m_donateBtn, "624833")
end

function TerrioryShelterDonateInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TerrioryShelterDonateInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TerrioryShelterDonateInfoView_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

function TerrioryShelterDonateInfoView_ui:onClickAddOfficer(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddOfficer", pSender, event)
end

function TerrioryShelterDonateInfoView_ui:onBtnSoldierInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSoldierInfo", pSender, event)
end

function TerrioryShelterDonateInfoView_ui:onClickDonateBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonateBtn", pSender, event)
end

function TerrioryShelterDonateInfoView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function TerrioryShelterDonateInfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.allianceTerritory.Shelter.TerrioryShelterDonateLvBuffCell", 1, 20, "TerrioryShelterDonateLvBuffCell")
end

function TerrioryShelterDonateInfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TerrioryShelterDonateInfoView_ui

