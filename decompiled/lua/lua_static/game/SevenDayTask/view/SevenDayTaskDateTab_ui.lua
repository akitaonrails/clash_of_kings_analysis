----------------------------
-- Author: Elex
-- Date: 2022-07-14 Thursday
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
local SevenDayTaskDateTab_ui = class("SevenDayTaskDateTab_ui")

--#ui propertys


--#function
function SevenDayTaskDateTab_ui:create(owner, viewType, paramTable)
	local ret = SevenDayTaskDateTab_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SevenDayTaskDateTab.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SevenDayTaskDateTab_ui:initLang()
end

function SevenDayTaskDateTab_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SevenDayTaskDateTab_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SevenDayTaskDateTab_ui:touchHandle(pSender, event)
	ButtonSmoker:forwardFunction(self, "touchHandle", pSender, event)
end

return SevenDayTaskDateTab_ui

