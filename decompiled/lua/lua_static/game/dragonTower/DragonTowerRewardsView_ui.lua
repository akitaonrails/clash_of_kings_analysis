----------------------------
-- Author: Elex
-- Date: 2022-10-11 Tuesday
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
local DragonTowerRewardsView_ui = class("DragonTowerRewardsView_ui")

--#ui propertys


--#function
function DragonTowerRewardsView_ui:create(owner, viewType, paramTable)
	local ret = DragonTowerRewardsView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonTowerRewardsView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonTowerRewardsView_ui:initLang()
	LabelSmoker:setText(self.LayerNum, "52512417")
	LabelSmoker:setText(self.m_titleTxt, "301149")
	LabelSmoker:setText(self.CCLabelTTF1665388382, "52512419")
	LabelSmoker:setText(self.CCLabelTTF1665389121, "52512420")
	LabelSmoker:setText(self.CCLabelTTF1665389970, "52512423")
	LabelSmoker:setText(self.CCLabelTTF166538997, "52512422")
	LabelSmoker:setText(self.CCLabelTTF16653899, "52512421")
	LabelSmoker:setText(self.killCCLabelTTF1661, "52512424")
	LabelSmoker:setText(self.mCCLabelTTF166, "52512425")
	LabelSmoker:setText(self.CCLabelTTFK16653, "52512423")
	LabelSmoker:setText(self.killCCLabelTTF1665, "52512422")
	LabelSmoker:setText(self.KillCCLabelTTF16, "52512421")
	LabelSmoker:setText(self.autounity54354, "52512427")
	LabelSmoker:setText(self.autounity54372, "52512428")
	LabelSmoker:setText(self.autounity54444, "52512423")
	LabelSmoker:setText(self.autounity54514, "52512422")
	LabelSmoker:setText(self.autounity54584, "52512421")
	LabelSmoker:setText(self.m_pLabelNoMore, "52512429")
end

function DragonTowerRewardsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonTowerRewardsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonTowerRewardsView_ui:onChoiceLayer(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChoiceLayer", pSender, event)
end

function DragonTowerRewardsView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function DragonTowerRewardsView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableViewLayer", "game.dragonTower.DragonTowerRewardsCell3", 1, 10, "DragonTowerRewardsCell3")
end

function DragonTowerRewardsView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonTowerRewardsView_ui

