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
local AlchemyWorkShopIllustratedView_ui = class("AlchemyWorkShopIllustratedView_ui")

--#ui propertys


--#function
function AlchemyWorkShopIllustratedView_ui:create(owner, viewType, paramTable)
	local ret = AlchemyWorkShopIllustratedView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AlchemyWorkShopIllustratedView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AlchemyWorkShopIllustratedView_ui:initLang()
	LabelSmoker:setText(self.m_lblGet, "52791968")
	LabelSmoker:setText(self.m_lblNeed, "672599")
	ButtonSmoker:setText(self.m_btnGet, "105086")
	ButtonSmoker:setText(self.m_btnActive, "5600167")
	ButtonSmoker:setText(self.m_btnIsActive, "9000060")
	ButtonSmoker:setText(self.m_btnDecompose, "9200691")
	ButtonSmoker:setText(self.m_btnQuickDecompose, "672600")
end

function AlchemyWorkShopIllustratedView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AlchemyWorkShopIllustratedView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AlchemyWorkShopIllustratedView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function AlchemyWorkShopIllustratedView_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function AlchemyWorkShopIllustratedView_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function AlchemyWorkShopIllustratedView_ui:onClickBtnActive(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnActive", pSender, event)
end

function AlchemyWorkShopIllustratedView_ui:onClickBtnIsActive(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnIsActive", pSender, event)
end

function AlchemyWorkShopIllustratedView_ui:onClickBtnDecompose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDecompose", pSender, event)
end

function AlchemyWorkShopIllustratedView_ui:onClickBtnDecompose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDecompose", pSender, event)
end

return AlchemyWorkShopIllustratedView_ui

