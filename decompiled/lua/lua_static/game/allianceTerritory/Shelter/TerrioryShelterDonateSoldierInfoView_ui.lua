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
local TerrioryShelterDonateSoldierInfoView_ui = class("TerrioryShelterDonateSoldierInfoView_ui")

--#ui propertys


--#function
function TerrioryShelterDonateSoldierInfoView_ui:create(owner, viewType, paramTable)
	local ret = TerrioryShelterDonateSoldierInfoView_ui.new()
	CustomUtility:LoadUi("TerrioryShelterDonateSoldierInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TerrioryShelterDonateSoldierInfoView_ui:initLang()
	ButtonSmoker:setText(self.m_btnLeft, "624954")
	ButtonSmoker:setText(self.m_btnRight, "624955")
end

function TerrioryShelterDonateSoldierInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TerrioryShelterDonateSoldierInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TerrioryShelterDonateSoldierInfoView_ui:onBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLeft", pSender, event)
end

function TerrioryShelterDonateSoldierInfoView_ui:onBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRight", pSender, event)
end

function TerrioryShelterDonateSoldierInfoView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function TerrioryShelterDonateSoldierInfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.AllianceDuel.AllianceDuelSoldierInfoCell", 1, 5, "AllianceDuelSoldierInfoCell")
end

function TerrioryShelterDonateSoldierInfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TerrioryShelterDonateSoldierInfoView_ui

