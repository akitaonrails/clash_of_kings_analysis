----------------------------
-- Author: Elex
-- Date: 2024-12-04 Wednesday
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
local ChristmasSockSendGiftView_ui = class("ChristmasSockSendGiftView_ui")

--#ui propertys


--#function
function ChristmasSockSendGiftView_ui:create(owner, viewType, paramTable)
	local ret = ChristmasSockSendGiftView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ChristmasSockSendGiftView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChristmasSockSendGiftView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
	LabelSmoker:setText(self.m_buttonLabel, "42600013")
	LabelSmoker:setText(self.m_greetingLabel, "9461627")
	LabelSmoker:setText(self.m_giftLabel, "9461627")
end

function ChristmasSockSendGiftView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasSockSendGiftView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChristmasSockSendGiftView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function ChristmasSockSendGiftView_ui:onClickSure(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSure", pSender, event)
end

return ChristmasSockSendGiftView_ui

