----------------------------
-- Author: Elex
-- Date: 2025-03-31 Monday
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
local GoldBasinNafu_ui = class("GoldBasinNafu_ui")

--#ui propertys


--#function
function GoldBasinNafu_ui:create(owner, viewType, paramTable)
	local ret = GoldBasinNafu_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SingleFestival2019Shop.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GoldBasinNafu_ui:initLang()
end

function GoldBasinNafu_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GoldBasinNafu_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GoldBasinNafu_ui:onControlButton2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton2", pSender, event)
end

function GoldBasinNafu_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

return GoldBasinNafu_ui

