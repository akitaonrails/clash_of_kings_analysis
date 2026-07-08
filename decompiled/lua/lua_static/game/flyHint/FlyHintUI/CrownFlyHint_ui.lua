----------------------------
-- Author: Elex
-- Date: 2019-04-04 Thursday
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
local CrownFlyHint_ui = class("CrownFlyHint_ui")

--#ui propertys


--#function
function CrownFlyHint_ui:create(owner, viewType, paramTable)
	local ret = CrownFlyHint_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CrownFlyHint.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CrownFlyHint_ui:initLang()
end

function CrownFlyHint_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CrownFlyHint_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CrownFlyHint_ui

