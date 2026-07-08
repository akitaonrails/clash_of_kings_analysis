----------------------------
-- Author: Elex
-- Date: 2024-03-06 Wednesday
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
local SkyCityGoodItem_ui = class("SkyCityGoodItem_ui")

--#ui propertys


--#function
function SkyCityGoodItem_ui:create(owner, viewType, paramTable)
	local ret = SkyCityGoodItem_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyCityGoodItem.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityGoodItem_ui:initLang()
end

function SkyCityGoodItem_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityGoodItem_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SkyCityGoodItem_ui

