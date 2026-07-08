----------------------------
-- Author: Elex
-- Date: 2025-11-04 Tuesday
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
local HolyLandCityInfo_ui = class("HolyLandCityInfo_ui")

--#ui propertys


--#function
function HolyLandCityInfo_ui:create(owner, viewType, paramTable)
	local ret = HolyLandCityInfo_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandCityInfo.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandCityInfo_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF36, "53108049")
end

function HolyLandCityInfo_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandCityInfo_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandCityInfo_ui:onEditTipsClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onEditTipsClicked", pSender, event)
end

return HolyLandCityInfo_ui

