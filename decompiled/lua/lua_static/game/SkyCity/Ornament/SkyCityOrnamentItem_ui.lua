----------------------------
-- Author: Elex
-- Date: 2024-05-22 Wednesday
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
local SkyCityOrnamentItem_ui = class("SkyCityOrnamentItem_ui")

--#ui propertys


--#function
function SkyCityOrnamentItem_ui:create(owner, viewType, paramTable)
	local ret = SkyCityOrnamentItem_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SkyCityOrnamentItem.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityOrnamentItem_ui:initLang()
end

function SkyCityOrnamentItem_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityOrnamentItem_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SkyCityOrnamentItem_ui

