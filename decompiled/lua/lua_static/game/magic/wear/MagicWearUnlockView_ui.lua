----------------------------
-- Author: Elex
-- Date: 2018-12-13 Thursday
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
local MagicWearUnlockView_ui = class("MagicWearUnlockView_ui")

--#ui propertys


--#function
function MagicWearUnlockView_ui:create(owner, viewType, paramTable)
	local ret = MagicWearUnlockView_ui.new()
	CustomUtility:LoadUi("MagicWearUnlockView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicWearUnlockView_ui:initLang()
	LabelSmoker:setText(self.m_informationTxt, "102104")
end

function MagicWearUnlockView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicWearUnlockView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicWearUnlockView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function MagicWearUnlockView_ui:onStarUpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onStarUpClick", pSender, event)
end

function MagicWearUnlockView_ui:onClickInformation(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInformation", pSender, event)
end

return MagicWearUnlockView_ui

