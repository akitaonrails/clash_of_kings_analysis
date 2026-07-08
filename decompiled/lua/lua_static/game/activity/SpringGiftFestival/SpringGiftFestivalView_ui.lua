----------------------------
-- Author: Elex
-- Date: 2025-09-28 Sunday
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
local SpringGiftFestivalView_ui = class("SpringGiftFestivalView_ui")

--#ui propertys


--#function
function SpringGiftFestivalView_ui:create(owner, viewType, paramTable)
	local ret = SpringGiftFestivalView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SpringGiftFestivalView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SpringGiftFestivalView_ui:initLang()
end

function SpringGiftFestivalView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SpringGiftFestivalView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SpringGiftFestivalView_ui:onControlButton2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton2", pSender, event)
end

function SpringGiftFestivalView_ui:onSwitch1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch1Click", pSender, event)
end

function SpringGiftFestivalView_ui:onSwitch2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch2Click", pSender, event)
end

function SpringGiftFestivalView_ui:onSwitch1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch1Click", pSender, event)
end

function SpringGiftFestivalView_ui:onSwitch2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch2Click", pSender, event)
end

function SpringGiftFestivalView_ui:onSwitch3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch3Click", pSender, event)
end

function SpringGiftFestivalView_ui:onControlButton69(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton69", pSender, event)
end

function SpringGiftFestivalView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

return SpringGiftFestivalView_ui

