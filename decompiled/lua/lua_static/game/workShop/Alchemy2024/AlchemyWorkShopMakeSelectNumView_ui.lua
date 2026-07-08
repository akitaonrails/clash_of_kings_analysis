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
local AlchemyWorkShopMakeSelectNumView_ui = class("AlchemyWorkShopMakeSelectNumView_ui")

--#ui propertys


--#function
function AlchemyWorkShopMakeSelectNumView_ui:create(owner, viewType, paramTable)
	local ret = AlchemyWorkShopMakeSelectNumView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AlchemyWorkShopMakeSelectNumView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AlchemyWorkShopMakeSelectNumView_ui:initLang()
	LabelSmoker:setText(self.m_title, "52791975")
	LabelSmoker:setText(self.m_subTitle1, "52791976")
	LabelSmoker:setText(self.m_subTitle2, "52791977")
	ButtonSmoker:setText(self.m_okBtn, "105260")
end

function AlchemyWorkShopMakeSelectNumView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AlchemyWorkShopMakeSelectNumView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AlchemyWorkShopMakeSelectNumView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function AlchemyWorkShopMakeSelectNumView_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function AlchemyWorkShopMakeSelectNumView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function AlchemyWorkShopMakeSelectNumView_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

return AlchemyWorkShopMakeSelectNumView_ui

