----------------------------
-- Author: Elex
-- Date: 2017-05-02 18:56:18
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
local DragonSendGiftView_New_ui = class("DragonSendGiftView_New_ui")

--#ui propertys


--#function
function DragonSendGiftView_New_ui:create(owner, viewType)
	local ret = DragonSendGiftView_New_ui.new()
	CustomUtility:LoadUi("DragonSendGiftView_New.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonSendGiftView_New_ui:initLang()
end

function DragonSendGiftView_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonSendGiftView_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonSendGiftView_New_ui:keypressedBtnNext(pSender, event)
	ButtonSmoker:forwardFunction(self, "keypressedBtnNext", pSender, event)
end

function DragonSendGiftView_New_ui:keypressedBtnLast(pSender, event)
	ButtonSmoker:forwardFunction(self, "keypressedBtnLast", pSender, event)
end

function DragonSendGiftView_New_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function DragonSendGiftView_New_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function DragonSendGiftView_New_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

function DragonSendGiftView_New_ui:onBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyClick", pSender, event)
end

return DragonSendGiftView_New_ui

