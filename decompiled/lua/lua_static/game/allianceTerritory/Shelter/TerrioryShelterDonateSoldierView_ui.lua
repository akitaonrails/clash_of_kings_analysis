----------------------------
-- Author: Elex
-- Date: 2020-06-03 Wednesday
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
local TerrioryShelterDonateSoldierView_ui = class("TerrioryShelterDonateSoldierView_ui")

--#ui propertys


--#function
function TerrioryShelterDonateSoldierView_ui:create(owner, viewType, paramTable)
	local ret = TerrioryShelterDonateSoldierView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TerrioryShelterDonateSoldierView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TerrioryShelterDonateSoldierView_ui:initLang()
	LabelSmoker:setText(self.m_lblTitle1, "624838")
	LabelSmoker:setText(self.m_lblDonateDes2, "624839")
	LabelSmoker:setText(self.m_labelTitle, "105150")
	ButtonSmoker:setText(self.m_btn1, "108634")
	ButtonSmoker:setText(self.m_btn2, "108635")
	ButtonSmoker:setText(self.m_btn3, "108636")
	ButtonSmoker:setText(self.m_quickChooseBtn, "105146")
	ButtonSmoker:setText(self.m_donateBtn, "624833")
end

function TerrioryShelterDonateSoldierView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TerrioryShelterDonateSoldierView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TerrioryShelterDonateSoldierView_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

function TerrioryShelterDonateSoldierView_ui:onClickLvOrder(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLvOrder", pSender, event)
end

function TerrioryShelterDonateSoldierView_ui:onClickTypeOrder(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTypeOrder", pSender, event)
end

function TerrioryShelterDonateSoldierView_ui:onClickNumOrder(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNumOrder", pSender, event)
end

function TerrioryShelterDonateSoldierView_ui:onClickQuickChooseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuickChooseBtn", pSender, event)
end

function TerrioryShelterDonateSoldierView_ui:onClickDonateBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonateBtn", pSender, event)
end

function TerrioryShelterDonateSoldierView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function TerrioryShelterDonateSoldierView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listRewardTableView", "game.AllianceActive.AllianceActiveRankRewardCell", 0, 6, "AllianceActiveRankRewardCell")
end

function TerrioryShelterDonateSoldierView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TerrioryShelterDonateSoldierView_ui

