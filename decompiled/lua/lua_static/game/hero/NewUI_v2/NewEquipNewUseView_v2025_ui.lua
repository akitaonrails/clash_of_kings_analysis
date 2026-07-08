----------------------------
-- Author: Elex
-- Date: 2025-07-17 Thursday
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
local NewEquipNewUseView_v2025_ui = class("NewEquipNewUseView_v2025_ui")

--#ui propertys


--#function
function NewEquipNewUseView_v2025_ui:create(owner, viewType, paramTable)
	local ret = NewEquipNewUseView_v2025_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NewEquipNewUseView_v2025.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NewEquipNewUseView_v2025_ui:initLang()
	LabelSmoker:setText(self.m_allSuitLabel, "102145")
	LabelSmoker:setText(self.m_allColorLabel, "102145")
	LabelSmoker:setText(self.m_allOnOffLabel, "102145")
	ButtonSmoker:setText(self.m_takeOffBtn, "119003")
	ButtonSmoker:setText(self.m_retrofitBtn, "52376251")
	ButtonSmoker:setText(self.m_confirmBtn, "101274")
	MarqueeSmoker:setText(self.m_pMarquee10, "10200274")
end

function NewEquipNewUseView_v2025_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewEquipNewUseView_v2025_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewEquipNewUseView_v2025_ui:onClickSuitBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSuitBtn", pSender, event)
end

function NewEquipNewUseView_v2025_ui:onClickGem(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGem", pSender, event)
end

function NewEquipNewUseView_v2025_ui:onClickEquipStrength(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEquipStrength", pSender, event)
end

function NewEquipNewUseView_v2025_ui:onTakeOffClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTakeOffClick", pSender, event)
end

function NewEquipNewUseView_v2025_ui:onClickGem(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGem", pSender, event)
end

function NewEquipNewUseView_v2025_ui:onRightBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightBtnClick", pSender, event)
end

function NewEquipNewUseView_v2025_ui:onLeftBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftBtnClick", pSender, event)
end

function NewEquipNewUseView_v2025_ui:onBoxBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBoxBtnClick", pSender, event)
end

function NewEquipNewUseView_v2025_ui:onShuijingBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShuijingBtnClick", pSender, event)
end

function NewEquipNewUseView_v2025_ui:onSelectBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectBtnClick", pSender, event)
end

function NewEquipNewUseView_v2025_ui:onClickFilterArea(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFilterArea", pSender, event)
end

function NewEquipNewUseView_v2025_ui:onAllSuitBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAllSuitBtnClick", pSender, event)
end

function NewEquipNewUseView_v2025_ui:onConfirmBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onConfirmBtnClick", pSender, event)
end

function NewEquipNewUseView_v2025_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function NewEquipNewUseView_v2025_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function NewEquipNewUseView_v2025_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function NewEquipNewUseView_v2025_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function NewEquipNewUseView_v2025_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function NewEquipNewUseView_v2025_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function NewEquipNewUseView_v2025_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function NewEquipNewUseView_v2025_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function NewEquipNewUseView_v2025_ui:onAllColorClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAllColorClick", pSender, event)
end

function NewEquipNewUseView_v2025_ui:onAllOnOffClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAllOnOffClick", pSender, event)
end

function NewEquipNewUseView_v2025_ui:initTableView()
	TableViewSmoker:createView(self, "m_filterTableView", "game.hero.NewUI_v2.HeroChangeEquipSuitFilterCell", 1, 12, "HeroChangeEquipSuitFilterCell")
end

function NewEquipNewUseView_v2025_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewEquipNewUseView_v2025_ui

