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
local HolyLandArmyDetail_ui = class("HolyLandArmyDetail_ui")

--#ui propertys


--#function
function HolyLandArmyDetail_ui:create(owner, viewType, paramTable)
	local ret = HolyLandArmyDetail_ui.new()
	CustomUtility:LoadUi("HolyLandArmyDetail.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandArmyDetail_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
	LabelSmoker:setText(self.m_pLabelTTF34, "53107863")
	LabelSmoker:setText(self.m_pLabelTTF35, "53107861")
end

function HolyLandArmyDetail_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandArmyDetail_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandArmyDetail_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return HolyLandArmyDetail_ui

