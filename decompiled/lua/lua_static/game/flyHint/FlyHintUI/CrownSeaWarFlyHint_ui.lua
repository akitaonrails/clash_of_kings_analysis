----------------------------
-- Author: Elex
-- Date: 2022-06-30 Thursday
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
local CrownSeaWarFlyHint_ui = class("CrownSeaWarFlyHint_ui")

--#ui propertys


--#function
function CrownSeaWarFlyHint_ui:create(owner, viewType, paramTable)
	local ret = CrownSeaWarFlyHint_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CrownSeaWarFlyHint.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CrownSeaWarFlyHint_ui:initLang()
end

function CrownSeaWarFlyHint_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CrownSeaWarFlyHint_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CrownSeaWarFlyHint_ui

