----------------------------
-- Author: Elex
-- Date: 2023-08-23 Wednesday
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
local QuickEquipmentDetailCrownView_v2023_ui = class("QuickEquipmentDetailCrownView_v2023_ui")

--#ui propertys


--#function
function QuickEquipmentDetailCrownView_v2023_ui:create(owner, viewType, paramTable)
	local ret = QuickEquipmentDetailCrownView_v2023_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("QuickEquipmentDetailCrownView_v2023.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function QuickEquipmentDetailCrownView_v2023_ui:initLang()
	LabelSmoker:setText(self.m_lActive1, "169629")
	LabelSmoker:setText(self.m_lActive2, "169629")
	LabelSmoker:setText(self.m_lActive3, "169629")
	LabelSmoker:setText(self.m_lActive4, "169629")
	LabelSmoker:setText(self.m_lActive5, "169629")
end

function QuickEquipmentDetailCrownView_v2023_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickEquipmentDetailCrownView_v2023_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuickEquipmentDetailCrownView_v2023_ui:onClickResonateBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickResonateBtn", pSender, event)
end

function QuickEquipmentDetailCrownView_v2023_ui:onCrownBtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCrownBtnClicked", pSender, event)
end

function QuickEquipmentDetailCrownView_v2023_ui:onCrownBtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCrownBtnClicked", pSender, event)
end

function QuickEquipmentDetailCrownView_v2023_ui:onCrownBtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCrownBtnClicked", pSender, event)
end

function QuickEquipmentDetailCrownView_v2023_ui:onCrownBtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCrownBtnClicked", pSender, event)
end

function QuickEquipmentDetailCrownView_v2023_ui:onCrownBtnClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCrownBtnClicked", pSender, event)
end

function QuickEquipmentDetailCrownView_v2023_ui:onClickUnlockDomainBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUnlockDomainBtn", pSender, event)
end

function QuickEquipmentDetailCrownView_v2023_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.QuickEquipment_v2020.QuickEquipmentDetailCrownPropCell_v2020", 1, 5, "QuickEquipmentDetailCrownPropCell_v2020")
end

function QuickEquipmentDetailCrownView_v2023_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return QuickEquipmentDetailCrownView_v2023_ui

