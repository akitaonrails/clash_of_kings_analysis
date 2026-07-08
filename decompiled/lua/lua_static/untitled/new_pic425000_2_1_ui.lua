----------------------------
-- Author: Elex
-- Date: 2026-04-09 Thursday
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
local new_pic425000_2_1_ui = class("new_pic425000_2_1_ui")

--#ui propertys


--#function
function new_pic425000_2_1_ui:create(owner, viewType, paramTable)
	local ret = new_pic425000_2_1_ui.new()
	CustomUtility:DoRes(1007, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(22, true)
	CustomUtility:LoadUi("new_pic425000_2_1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function new_pic425000_2_1_ui:initLang()
end

function new_pic425000_2_1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function new_pic425000_2_1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return new_pic425000_2_1_ui

