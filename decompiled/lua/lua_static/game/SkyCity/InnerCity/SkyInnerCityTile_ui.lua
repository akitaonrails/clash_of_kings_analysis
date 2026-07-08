----------------------------
-- Author: Elex
-- Date: 2024-09-24 Tuesday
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
local SkyInnerCityTile_ui = class("SkyInnerCityTile_ui")

--#ui propertys


--#function
function SkyInnerCityTile_ui:create(owner, viewType, paramTable)
	local ret = SkyInnerCityTile_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyInnerCityTile.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyInnerCityTile_ui:initLang()
	ButtonSmoker:setText(self.m_cancleBtn, "115021")
	ButtonSmoker:setText(self.m_confirmBtn, "115302")
end

function SkyInnerCityTile_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyInnerCityTile_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyInnerCityTile_ui:onCancelClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCancelClick", pSender, event)
end

function SkyInnerCityTile_ui:onConfirmClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onConfirmClick", pSender, event)
end

return SkyInnerCityTile_ui

