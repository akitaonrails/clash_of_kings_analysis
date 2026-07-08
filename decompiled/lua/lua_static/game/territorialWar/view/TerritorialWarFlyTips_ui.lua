----------------------------
-- Author: Elex
-- Date: 2022-09-07 Wednesday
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
local TerritorialWarFlyTips_ui = class("TerritorialWarFlyTips_ui")

--#ui propertys


--#function
function TerritorialWarFlyTips_ui:create(owner, viewType, paramTable)
	local ret = TerritorialWarFlyTips_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TerritorialWarFlyTips.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TerritorialWarFlyTips_ui:initLang()
end

function TerritorialWarFlyTips_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TerritorialWarFlyTips_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TerritorialWarFlyTips_ui

