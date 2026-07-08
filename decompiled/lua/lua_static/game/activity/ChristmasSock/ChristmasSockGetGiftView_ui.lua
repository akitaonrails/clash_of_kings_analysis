----------------------------
-- Author: Elex
-- Date: 2023-12-14 Thursday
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
local ChristmasSockGetGiftView_ui = class("ChristmasSockGetGiftView_ui")

--#ui propertys


--#function
function ChristmasSockGetGiftView_ui:create(owner, viewType, paramTable)
	local ret = ChristmasSockGetGiftView_ui.new()
	CustomUtility:LoadUi("ChristmasSockGetGiftView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChristmasSockGetGiftView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
	LabelSmoker:setText(self.m_greetingLabel, "9461627")
	LabelSmoker:setText(self.m_greeting, "9461627")
	LabelSmoker:setText(self.m_userName, "9461627")
	LabelSmoker:setText(self.m_buttonLabel, "101313")
end

function ChristmasSockGetGiftView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasSockGetGiftView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChristmasSockGetGiftView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function ChristmasSockGetGiftView_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

return ChristmasSockGetGiftView_ui

