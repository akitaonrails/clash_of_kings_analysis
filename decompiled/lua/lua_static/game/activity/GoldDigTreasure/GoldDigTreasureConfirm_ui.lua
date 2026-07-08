----------------------------
-- Author: Elex
-- Date: 2023-08-01 Tuesday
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
local GoldDigTreasureConfirm_ui = class("GoldDigTreasureConfirm_ui")

--#ui propertys


--#function
function GoldDigTreasureConfirm_ui:create(owner, viewType, paramTable)
	local ret = GoldDigTreasureConfirm_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("GoldDigTreasureConfirm.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GoldDigTreasureConfirm_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "107527")
	ButtonSmoker:setText(self.m_btnCancel, "cancel_btn_label")
	ButtonSmoker:setText(self.m_btnOK, "confirm")
end

function GoldDigTreasureConfirm_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GoldDigTreasureConfirm_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GoldDigTreasureConfirm_ui:onCancelBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancelBtnClick", pSender, event)
end

function GoldDigTreasureConfirm_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

return GoldDigTreasureConfirm_ui

