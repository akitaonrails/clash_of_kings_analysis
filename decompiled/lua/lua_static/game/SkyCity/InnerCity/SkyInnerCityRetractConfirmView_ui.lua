----------------------------
-- Author: Elex
-- Date: 2024-04-07 Sunday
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
local SkyInnerCityRetractConfirmView_ui = class("SkyInnerCityRetractConfirmView_ui")

--#ui propertys


--#function
function SkyInnerCityRetractConfirmView_ui:create(owner, viewType, paramTable)
	local ret = SkyInnerCityRetractConfirmView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyInnerCityRetractConfirmView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyInnerCityRetractConfirmView_ui:initLang()
end

function SkyInnerCityRetractConfirmView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyInnerCityRetractConfirmView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyInnerCityRetractConfirmView_ui:onBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnClick", pSender, event)
end

return SkyInnerCityRetractConfirmView_ui

