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
local AlchemyWorkShopView_ui = class("AlchemyWorkShopView_ui")

--#ui propertys


--#function
function AlchemyWorkShopView_ui:create(owner, viewType, paramTable)
	local ret = AlchemyWorkShopView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AlchemyWorkShopView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AlchemyWorkShopView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "9711222")
end

function AlchemyWorkShopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AlchemyWorkShopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AlchemyWorkShopView_ui:onProduceBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onProduceBtnClick", pSender, event)
end

function AlchemyWorkShopView_ui:onIllustratedBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onIllustratedBtnClick", pSender, event)
end

function AlchemyWorkShopView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function AlchemyWorkShopView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

return AlchemyWorkShopView_ui

