----------------------------
-- Author: Elex
-- Date: 2025-12-25 Thursday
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
local StarrySkyStar_ui = class("StarrySkyStar_ui")

--#ui propertys


--#function
function StarrySkyStar_ui:create(owner, viewType, paramTable)
	local ret = StarrySkyStar_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("NightCityStarrySkyStar.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StarrySkyStar_ui:initLang()
end

function StarrySkyStar_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StarrySkyStar_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return StarrySkyStar_ui

