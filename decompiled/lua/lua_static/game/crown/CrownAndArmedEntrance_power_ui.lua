----------------------------
-- Author: Elex
-- Date: 2024-09-12 Thursday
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
local CrownAndArmedEntrance_power_ui = class("CrownAndArmedEntrance_power_ui")

--#ui propertys


--#function
function CrownAndArmedEntrance_power_ui:create(owner, viewType, paramTable)
	local ret = CrownAndArmedEntrance_power_ui.new()
	CustomUtility:DoRes(209, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CrownAndArmedEntrance_power.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CrownAndArmedEntrance_power_ui:initLang()
end

function CrownAndArmedEntrance_power_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CrownAndArmedEntrance_power_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CrownAndArmedEntrance_power_ui:onClickCrownEnterBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCrownEnterBtn", pSender, event)
end

function CrownAndArmedEntrance_power_ui:onClickArmedEnterBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickArmedEnterBtn", pSender, event)
end

return CrownAndArmedEntrance_power_ui

