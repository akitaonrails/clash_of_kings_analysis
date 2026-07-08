----------------------------
-- Author: Elex
-- Date: 2024-08-08 Thursday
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
local EquipmentGemRefineView_ui = class("EquipmentGemRefineView_ui")

--#ui propertys


--#function
function EquipmentGemRefineView_ui:create(owner, viewType, paramTable)
	local ret = EquipmentGemRefineView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(306, true)
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("EquipmentGemRefineView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EquipmentGemRefineView_ui:initLang()
	LabelSmoker:setText(self.m_labelEmpty, "52132229")
	LabelSmoker:setText(self.m_labelRefineTitle, "350405")
	LabelSmoker:setText(self.m_labelRefineDesc, "350405")
	LabelSmoker:setText(self.m_labelItemName1, "350405")
	LabelSmoker:setText(self.m_labelItemName2, "350405")
	LabelSmoker:setText(self.m_pLabelTTF18, "111661")
	LabelSmoker:setText(self.m_pLabelTTF38, "52132226")
	LabelSmoker:setText(self.m_labelGemSite0, "119014")
	LabelSmoker:setText(self.m_labelGemSite1, "119015")
	LabelSmoker:setText(self.m_labelGemSite2, "119016")
	LabelSmoker:setText(self.m_labelGemSite3, "119017")
	LabelSmoker:setText(self.m_labelGemSite4, "119018")
	LabelSmoker:setText(self.m_labelGemSite5, "119019")
	LabelSmoker:setText(self.m_labelGemColor0, "221293")
	LabelSmoker:setText(self.m_labelGemColor1, "221294")
	LabelSmoker:setText(self.m_labelGemColor2, "221295")
	LabelSmoker:setText(self.m_labelGemColor3, "221296")
	LabelSmoker:setText(self.m_labelGemColor4, "221297")
	LabelSmoker:setText(self.m_labelGemColor5, "221298")
	LabelSmoker:setText(self.m_labelGemType0, "128000")
	LabelSmoker:setText(self.m_labelGemType1, "128001")
	LabelSmoker:setText(self.m_labelGemAll, "102145")
	LabelSmoker:setText(self.m_labelTitle, "52132212")
	ButtonSmoker:setText(self.m_btnAll, "102145")
	ButtonSmoker:setText(self.m_btnDecompose, "52132216")
	ButtonSmoker:setText(self.m_btnRefine, "52132211")
	ButtonSmoker:setText(self.m_btnRefineResult, "110031")
	ButtonSmoker:setText(self.m_btnMerge, "119028")
	ButtonSmoker:setText(self.m_btnTab1, "52132216")
	ButtonSmoker:setText(self.m_btnTab2, "52132217")
	ButtonSmoker:setText(self.m_btnTab3, "52132219")
	ButtonSmoker:setText(self.m_btnGemOk, "101274")
	MarqueeSmoker:setText(self.m_pMarquee25, "52034871")
	MarqueeSmoker:setText(self.m_pMarquee26, "221054")
	MarqueeSmoker:setText(self.m_pMarquee27, "115232")
end

function EquipmentGemRefineView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentGemRefineView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentGemRefineView_ui:onClickBtnAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAll", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnDecompose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDecompose", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnRefineSel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRefineSel", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnRefine(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRefine", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnAdd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAdd", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnAdd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAdd", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnAdd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAdd", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnShare(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnShare", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnRefineResult(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRefineResult", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnAddGoods3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAddGoods3", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnRefresh(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRefresh", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnMerge(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnMerge", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function EquipmentGemRefineView_ui:onClickTabBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabBtn", pSender, event)
end

function EquipmentGemRefineView_ui:onClickTabBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabBtn", pSender, event)
end

function EquipmentGemRefineView_ui:onClickTabBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabBtn", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnFilter(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFilter", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnGemSite(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemSite", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnGemSite(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemSite", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnGemSite(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemSite", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnGemSite(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemSite", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnGemSite(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemSite", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnGemSite(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemSite", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnGemColor(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemColor", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnGemColor(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemColor", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnGemColor(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemColor", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnGemColor(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemColor", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnGemColor(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemColor", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnGemColor(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemColor", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnGemType(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemType", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnGemType(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemType", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnAllGem(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAllGem", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnGemOk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemOk", pSender, event)
end

function EquipmentGemRefineView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

return EquipmentGemRefineView_ui

