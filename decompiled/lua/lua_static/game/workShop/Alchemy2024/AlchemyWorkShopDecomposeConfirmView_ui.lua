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
local AlchemyWorkShopDecomposeConfirmView_ui = class("AlchemyWorkShopDecomposeConfirmView_ui")

--#ui propertys


--#function
function AlchemyWorkShopDecomposeConfirmView_ui:create(owner, viewType, paramTable)
	local ret = AlchemyWorkShopDecomposeConfirmView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AlchemyWorkShopDecomposeConfirmView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AlchemyWorkShopDecomposeConfirmView_ui:initLang()
	LabelSmoker:setText(self.m_des, "52791972")
	LabelSmoker:setText(self.m_subTitle1, "52791973")
	LabelSmoker:setText(self.m_subTitle2, "52791974")
	ButtonSmoker:setText(self.m_okBtn, "105260")
end

function AlchemyWorkShopDecomposeConfirmView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AlchemyWorkShopDecomposeConfirmView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AlchemyWorkShopDecomposeConfirmView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function AlchemyWorkShopDecomposeConfirmView_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

return AlchemyWorkShopDecomposeConfirmView_ui

