----------------------------
-- Author: Elex
-- Date: 2026-02-27 Friday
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
local ChangeServer2025InfoView_ui = class("ChangeServer2025InfoView_ui")

--#ui propertys


--#function
function ChangeServer2025InfoView_ui:create(owner, viewType, paramTable)
	local ret = ChangeServer2025InfoView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("ChangeServer2025InfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChangeServer2025InfoView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "383012")
	ButtonSmoker:setText(self.m_confirmBtn2, "153560")
	ButtonSmoker:setText(self.m_confirmBtn1, "383046")
end

function ChangeServer2025InfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChangeServer2025InfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChangeServer2025InfoView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function ChangeServer2025InfoView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function ChangeServer2025InfoView_ui:onCostClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCostClick", pSender, event)
end

function ChangeServer2025InfoView_ui:onAddItemBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddItemBtnClick", pSender, event)
end

function ChangeServer2025InfoView_ui:onCostTipsBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCostTipsBtnClick", pSender, event)
end

function ChangeServer2025InfoView_ui:onCostClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCostClick2", pSender, event)
end

function ChangeServer2025InfoView_ui:onAddItemBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddItemBtn2Click", pSender, event)
end

function ChangeServer2025InfoView_ui:onApplyTipClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onApplyTipClick", pSender, event)
end

function ChangeServer2025InfoView_ui:onClickCondition(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCondition", pSender, event)
end

function ChangeServer2025InfoView_ui:onClickLimit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLimit", pSender, event)
end

function ChangeServer2025InfoView_ui:onClickKingRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickKingRank", pSender, event)
end

function ChangeServer2025InfoView_ui:onSearchBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSearchBtnClick", pSender, event)
end

function ChangeServer2025InfoView_ui:onConfirmClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onConfirmClick2", pSender, event)
end

function ChangeServer2025InfoView_ui:onVipConfirmClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onVipConfirmClick", pSender, event)
end

function ChangeServer2025InfoView_ui:onClickApply(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickApply", pSender, event)
end

function ChangeServer2025InfoView_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

function ChangeServer2025InfoView_ui:onClickFinal(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFinal", pSender, event)
end

return ChangeServer2025InfoView_ui

