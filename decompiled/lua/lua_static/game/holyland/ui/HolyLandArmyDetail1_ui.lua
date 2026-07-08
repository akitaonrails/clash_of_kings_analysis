----------------------------
-- Author: Elex
-- Date: 2025-10-29 Wednesday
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
local HolyLandArmyDetail1_ui = class("HolyLandArmyDetail1_ui")

--#ui propertys


--#function
function HolyLandArmyDetail1_ui:create(owner, viewType, paramTable)
	local ret = HolyLandArmyDetail1_ui.new()
	CustomUtility:LoadUi("HolyLandArmyDetail1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandArmyDetail1_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "53107858")
	LabelSmoker:setText(self.m_pLabelTTF35, "53107861")
end

function HolyLandArmyDetail1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandArmyDetail1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandArmyDetail1_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return HolyLandArmyDetail1_ui

