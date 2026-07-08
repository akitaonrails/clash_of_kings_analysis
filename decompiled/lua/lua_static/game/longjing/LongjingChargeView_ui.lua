----------------------------
-- Author: Elex
-- Date: 2025-09-10 Wednesday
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
local LongjingChargeView_ui = class("LongjingChargeView_ui")

--#ui propertys


--#function
function LongjingChargeView_ui:create(owner, viewType, paramTable)
	local ret = LongjingChargeView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("LongjingChargeView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function LongjingChargeView_ui:initLang()
	LabelSmoker:setText(self.m_nameLabel, "119051")
	LabelSmoker:setText(self.m_pLabelTTF211, "260005")
	LabelSmoker:setText(self.m_pLabelL, "162012")
	LabelSmoker:setText(self.m_leftActiveLabel, "260014")
	LabelSmoker:setText(self.m_propLabel2, "260006")
	LabelSmoker:setText(self.m_pLabelR, "162012")
	LabelSmoker:setText(self.m_rightActiveLabel, "260014")
	LabelSmoker:setText(self.m_pLabelTTF61, "260029")
end

function LongjingChargeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LongjingChargeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LongjingChargeView_ui:onClickLeftChargeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeftChargeBtn", pSender, event)
end

function LongjingChargeView_ui:onAddLResBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddLResBtnClick", pSender, event)
end

function LongjingChargeView_ui:onAddRResBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddRResBtnClick", pSender, event)
end

function LongjingChargeView_ui:onClickRightChargeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRightChargeBtn", pSender, event)
end

function LongjingChargeView_ui:onClickInitateBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInitateBtn", pSender, event)
end

function LongjingChargeView_ui:onClickTipBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTipBtn", pSender, event)
end

function LongjingChargeView_ui:initTableView()
	TableViewSmoker:createView(self, "m_propList1", "game.longjing.LongjingChargeCell", 1, 4, "LongjingChargeCell")
	TableViewSmoker:createView(self, "m_propList2", "game.longjing.LongjingChargeCell", 1, 4, "LongjingChargeCell")
end

function LongjingChargeView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return LongjingChargeView_ui

