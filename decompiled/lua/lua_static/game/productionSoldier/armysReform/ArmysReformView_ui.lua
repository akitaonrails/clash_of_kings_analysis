----------------------------
-- Author: Elex
-- Date: 2022-08-26 Friday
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
local ArmysReformView_ui = class("ArmysReformView_ui")

--#ui propertys


--#function
function ArmysReformView_ui:create(owner, viewType, paramTable)
	local ret = ArmysReformView_ui.new()
	CustomUtility:LoadUi("ArmysReformView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ArmysReformView_ui:initLang()
	LabelSmoker:setText(self.m_cdBtnTxt, "104903")
	ButtonSmoker:setText(self.m_improveBtn, "9711479")
end

function ArmysReformView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArmysReformView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArmysReformView_ui:onReduceClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReduceClick", pSender, event)
end

function ArmysReformView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function ArmysReformView_ui:onUseAddEftClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseAddEftClick", pSender, event)
end

function ArmysReformView_ui:onClickNeedBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNeedBtn1", pSender, event)
end

function ArmysReformView_ui:onClickNeedBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNeedBtn2", pSender, event)
end

function ArmysReformView_ui:onClearCDClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClearCDClick", pSender, event)
end

function ArmysReformView_ui:onImmediateBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onImmediateBtnClick", pSender, event)
end

function ArmysReformView_ui:onTrainBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTrainBtnClick", pSender, event)
end

function ArmysReformView_ui:onClickImproveBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickImproveBtn", pSender, event)
end

function ArmysReformView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.productionSoldier.armysReform.ArmyReformSelectCell", 0, 7, "ArmyReformSelectCell")
end

function ArmysReformView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ArmysReformView_ui

