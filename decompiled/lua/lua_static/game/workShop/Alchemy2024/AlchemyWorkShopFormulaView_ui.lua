----------------------------
-- Author: Elex
-- Date: 2024-07-31 Wednesday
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
local AlchemyWorkShopFormulaView_ui = class("AlchemyWorkShopFormulaView_ui")

--#ui propertys


--#function
function AlchemyWorkShopFormulaView_ui:create(owner, viewType, paramTable)
	local ret = AlchemyWorkShopFormulaView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AlchemyWorkShopFormulaView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AlchemyWorkShopFormulaView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "672602")
	LabelSmoker:setText(self.m_lblTitle1, "672604")
	LabelSmoker:setText(self.m_lblTitle2, "672605")
	LabelSmoker:setText(self.m_lblGet, "52791968")
	LabelSmoker:setText(self.m_lblNeed, "672599")
	ButtonSmoker:setText(self.m_btnGet, "4250101")
end

function AlchemyWorkShopFormulaView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AlchemyWorkShopFormulaView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AlchemyWorkShopFormulaView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function AlchemyWorkShopFormulaView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function AlchemyWorkShopFormulaView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function AlchemyWorkShopFormulaView_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

return AlchemyWorkShopFormulaView_ui

