----------------------------
-- Author: Elex
-- Date: 2025-05-06 Tuesday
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
local SpringGiftFestivalOption_ui = class("SpringGiftFestivalOption_ui")

--#ui propertys


--#function
function SpringGiftFestivalOption_ui:create(owner, viewType, paramTable)
	local ret = SpringGiftFestivalOption_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SpringGiftFestivalOption.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SpringGiftFestivalOption_ui:initLang()
	ButtonSmoker:setText(self.m_btnBuy, "confirm")
end

function SpringGiftFestivalOption_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SpringGiftFestivalOption_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SpringGiftFestivalOption_ui:onSwitch1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch1Click", pSender, event)
end

function SpringGiftFestivalOption_ui:onSwitch2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch2Click", pSender, event)
end

function SpringGiftFestivalOption_ui:onSwitch3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch3Click", pSender, event)
end

function SpringGiftFestivalOption_ui:onControlButton115(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton115", pSender, event)
end

function SpringGiftFestivalOption_ui:onBuyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyBtn", pSender, event)
end

function SpringGiftFestivalOption_ui:onClickCehckBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCehckBox", pSender, event)
end

return SpringGiftFestivalOption_ui

