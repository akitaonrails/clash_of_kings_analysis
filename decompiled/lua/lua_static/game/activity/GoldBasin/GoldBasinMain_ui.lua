----------------------------
-- Author: Elex
-- Date: 2019-06-27 Thursday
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
local GoldBasinMain_ui = class("GoldBasinMain_ui")

--#ui propertys


--#function
function GoldBasinMain_ui:create(owner, viewType, paramTable)
	local ret = GoldBasinMain_ui.new()
	CustomUtility:LoadUi("GoldBasinMain.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GoldBasinMain_ui:initLang()
end

function GoldBasinMain_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GoldBasinMain_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

-- function GoldBasinMain_ui:onCleanup()
-- 	NodeSmoker:forwardFunction(self, "onCleanup")
-- end

function GoldBasinMain_ui:onSwitch2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch2Click", pSender, event)
end

function GoldBasinMain_ui:onSwitch1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch1Click", pSender, event)
end

return GoldBasinMain_ui

