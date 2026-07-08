----------------------------
-- Author: Elex
-- Date: 2023-08-14 Monday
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
local CrownSmallCell2023_ui = class("CrownSmallCell2023_ui")

--#ui propertys


--#function
function CrownSmallCell2023_ui:create(owner, viewType, paramTable)
	local ret = CrownSmallCell2023_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CrownSmallCell2023.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CrownSmallCell2023_ui:initLang()
end

function CrownSmallCell2023_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CrownSmallCell2023_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CrownSmallCell2023_ui

