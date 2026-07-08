----------------------------
-- Author: Elex
-- Date: 2025-02-24 Monday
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
local DragonBagNewView_ui = class("DragonBagNewView_ui")

--#ui propertys


--#function
function DragonBagNewView_ui:create(owner, viewType, paramTable)
	local ret = DragonBagNewView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBagNewView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBagNewView_ui:initLang()
	LabelSmoker:setText(self.m_notOpenTxt, "169964")
end

function DragonBagNewView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBagNewView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBagNewView_ui:onClickCoin(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCoin", pSender, event)
end

function DragonBagNewView_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function DragonBagNewView_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

function DragonBagNewView_ui:onClickBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn3", pSender, event)
end

function DragonBagNewView_ui:onClickBtn4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn4", pSender, event)
end

function DragonBagNewView_ui:onClickFilterBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFilterBtn", pSender, event)
end

function DragonBagNewView_ui:onSwitchClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitchClicked", pSender, event)
end

function DragonBagNewView_ui:onCommonClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCommonClicked", pSender, event)
end

function DragonBagNewView_ui:onHideClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHideClicked", pSender, event)
end

function DragonBagNewView_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

function DragonBagNewView_ui:onBtnRedAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRedAll", pSender, event)
end

return DragonBagNewView_ui

