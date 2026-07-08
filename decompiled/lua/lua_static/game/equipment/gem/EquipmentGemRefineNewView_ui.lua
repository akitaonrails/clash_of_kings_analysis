----------------------------
-- Author: Elex
-- Date: 2024-08-13 Tuesday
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
local EquipmentGemRefineNewView_ui = class("EquipmentGemRefineNewView_ui")

--#ui propertys


--#function
function EquipmentGemRefineNewView_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemRefineNewView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(306, true)
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("EquipmentGemRefineNewView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemRefineNewView_ui:initLang()
	LabelSmoker:setText(self.m_labelEmpty, "52132229")
	LabelSmoker:setText(self.m_labelRefineTitle, "350405")
	LabelSmoker:setText(self.m_labelRefineDesc, "350405")
	LabelSmoker:setText(self.m_labelItemName1, "350405")
	LabelSmoker:setText(self.m_labelItemName2, "350405")
	LabelSmoker:setText(self.m_pLabelTTF18, "111661")
	LabelSmoker:setText(self.m_pLabelTTF38, "52132226")
	LabelSmoker:setText(self.m_labelTitle, "52132212")
	ButtonSmoker:setText(self.m_btnAll, "102145")
	ButtonSmoker:setText(self.m_btnDecompose, "52132216")
	ButtonSmoker:setText(self.m_btnRefine, "52132211")
	ButtonSmoker:setText(self.m_btnRefineResult, "110031")
	ButtonSmoker:setText(self.m_btnMerge, "119028")
	ButtonSmoker:setText(self.m_btnTab1, "52132216")
	ButtonSmoker:setText(self.m_btnTab2, "52132217")
	ButtonSmoker:setText(self.m_btnTab3, "52132219")
end

function EquipmentGemRefineNewView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemRefineNewView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemRefineNewView_ui:onClickBtnAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAll", pSender, event)
end

function EquipmentGemRefineNewView_ui:onClickBtnDecompose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDecompose", pSender, event)
end

function EquipmentGemRefineNewView_ui:onClickBtnRefineSel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRefineSel", pSender, event)
end

function EquipmentGemRefineNewView_ui:onClickBtnRefine(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRefine", pSender, event)
end

function EquipmentGemRefineNewView_ui:onClickBtnAdd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAdd", pSender, event)
end

function EquipmentGemRefineNewView_ui:onClickBtnAdd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAdd", pSender, event)
end

function EquipmentGemRefineNewView_ui:onClickBtnAdd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAdd", pSender, event)
end

function EquipmentGemRefineNewView_ui:onClickBtnShare(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnShare", pSender, event)
end

function EquipmentGemRefineNewView_ui:onClickBtnRefineResult(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRefineResult", pSender, event)
end

function EquipmentGemRefineNewView_ui:onClickBtnRefresh(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRefresh", pSender, event)
end

function EquipmentGemRefineNewView_ui:onClickBtnMerge(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnMerge", pSender, event)
end

function EquipmentGemRefineNewView_ui:onClickTabBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabBtn", pSender, event)
end

function EquipmentGemRefineNewView_ui:onClickTabBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabBtn", pSender, event)
end

function EquipmentGemRefineNewView_ui:onClickTabBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabBtn", pSender, event)
end

function EquipmentGemRefineNewView_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

function EquipmentGemRefineNewView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function EquipmentGemRefineNewView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

return EquipmentGemRefineNewView_ui

