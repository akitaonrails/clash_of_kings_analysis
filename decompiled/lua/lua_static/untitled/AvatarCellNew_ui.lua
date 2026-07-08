----------------------------
-- Author: Elex
-- Date: 2024-04-12 Friday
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
local AvatarCellNew_ui = class("AvatarCellNew_ui")

--#ui propertys


--#function
function AvatarCellNew_ui:create(owner, viewType, paramTable)
	local ret = AvatarCellNew_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AvaShopV2Cell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AvatarCellNew_ui:initLang()
	LabelSmoker:setText(self.m_labelLike, "350171")
end

function AvatarCellNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AvatarCellNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AvatarCellNew_ui:onBuyGiftClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyGiftClick1", pSender, event)
end

function AvatarCellNew_ui:onUseGiftClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseGiftClick1", pSender, event)
end

function AvatarCellNew_ui:onBuySkinClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuySkinClick1", pSender, event)
end

function AvatarCellNew_ui:onUseSkinClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseSkinClick1", pSender, event)
end

function AvatarCellNew_ui:onBuyGiftClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyGiftClick2", pSender, event)
end

function AvatarCellNew_ui:onUseGiftClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseGiftClick2", pSender, event)
end

function AvatarCellNew_ui:onBuySkinClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuySkinClick2", pSender, event)
end

function AvatarCellNew_ui:onUseSkinClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseSkinClick2", pSender, event)
end

function AvatarCellNew_ui:onBuyGiftClick3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyGiftClick3", pSender, event)
end

function AvatarCellNew_ui:onUseGiftClick3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseGiftClick3", pSender, event)
end

function AvatarCellNew_ui:onBuySkinClick3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuySkinClick3", pSender, event)
end

function AvatarCellNew_ui:onUseSkinClick3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseSkinClick3", pSender, event)
end

function AvatarCellNew_ui:onFuMoBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFuMoBtnClick", pSender, event)
end

function AvatarCellNew_ui:onFuMoUseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFuMoUseBtnClick", pSender, event)
end

function AvatarCellNew_ui:onBuyButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButton1Click", pSender, event)
end

function AvatarCellNew_ui:onUseButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseButton1Click", pSender, event)
end

function AvatarCellNew_ui:onBuyButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButton2Click", pSender, event)
end

function AvatarCellNew_ui:onUseButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseButton2Click", pSender, event)
end

function AvatarCellNew_ui:onCheckButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCheckButtonClick", pSender, event)
end

function AvatarCellNew_ui:onClickBtnLike(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLike", pSender, event)
end

return AvatarCellNew_ui

