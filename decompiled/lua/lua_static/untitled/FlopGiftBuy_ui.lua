----------------------------
-- Author: Elex
-- Date: 2025-04-07 Monday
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
local FlopGiftBuy_ui = class("FlopGiftBuy_ui")

--#ui propertys


--#function
function FlopGiftBuy_ui:create(owner, viewType, paramTable)
	local ret = FlopGiftBuy_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FlopGiftBuy.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FlopGiftBuy_ui:initLang()
end

function FlopGiftBuy_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FlopGiftBuy_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FlopGiftBuy_ui:onBtnSelect1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSelect1", pSender, event)
end

function FlopGiftBuy_ui:onBtnSelect2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSelect2", pSender, event)
end

function FlopGiftBuy_ui:onBtnSelect3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSelect3", pSender, event)
end

function FlopGiftBuy_ui:onBtnBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnBuy", pSender, event)
end

function FlopGiftBuy_ui:onBtnRefresh(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRefresh", pSender, event)
end

function FlopGiftBuy_ui:onBtnOneKey(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnOneKey", pSender, event)
end

return FlopGiftBuy_ui

