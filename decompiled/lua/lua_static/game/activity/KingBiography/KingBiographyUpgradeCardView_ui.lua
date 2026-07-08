----------------------------
-- Author: Elex
-- Date: 2025-07-02 Wednesday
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
local KingBiographyUpgradeCardView_ui = class("KingBiographyUpgradeCardView_ui")

--#ui propertys


--#function
function KingBiographyUpgradeCardView_ui:create(owner, viewType, paramTable)
	local ret = KingBiographyUpgradeCardView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingBiographyUpgradeCardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingBiographyUpgradeCardView_ui:initLang()
	LabelSmoker:setText(self.m_titleName, "160004")
	LabelSmoker:setText(self.m_pLabelTTF91, "10010061")
	LabelSmoker:setText(self.m_pLabelTTF94, "10010062")
	ButtonSmoker:setText(self.m_upgradeBtn, "10010063")
end

function KingBiographyUpgradeCardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingBiographyUpgradeCardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingBiographyUpgradeCardView_ui:closeSelf(pSender, event)
	ButtonSmoker:forwardFunction(self, "closeSelf", pSender, event)
end

function KingBiographyUpgradeCardView_ui:onGetItemClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetItemClick", pSender, event)
end

function KingBiographyUpgradeCardView_ui:onClickUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgrade", pSender, event)
end

return KingBiographyUpgradeCardView_ui

