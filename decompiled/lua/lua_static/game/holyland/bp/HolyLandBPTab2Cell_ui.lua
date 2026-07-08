----------------------------
-- Author: Elex
-- Date: 2025-08-08 Friday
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
local HolyLandBPTab2Cell_ui = class("HolyLandBPTab2Cell_ui")

--#ui propertys


--#function
function HolyLandBPTab2Cell_ui:create(owner, viewType, paramTable)
	local ret = HolyLandBPTab2Cell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandBPTab2Cell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandBPTab2Cell_ui:initLang()
end

function HolyLandBPTab2Cell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandBPTab2Cell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandBPTab2Cell_ui:onBtnGoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGoClick", pSender, event)
end

function HolyLandBPTab2Cell_ui:onBtnGetRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGetRewardClick", pSender, event)
end

return HolyLandBPTab2Cell_ui

