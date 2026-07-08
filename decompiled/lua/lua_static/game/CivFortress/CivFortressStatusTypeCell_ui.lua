----------------------------
-- Author: Elex
-- Date: 2017-12-19 Tuesday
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
local CivFortressStatusTypeCell_ui = class("CivFortressStatusTypeCell_ui")

--#ui propertys


--#function
function CivFortressStatusTypeCell_ui:create(owner, viewType)
	local ret = CivFortressStatusTypeCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("CivFortressStatusTypeCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivFortressStatusTypeCell_ui:initLang()
end

function CivFortressStatusTypeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivFortressStatusTypeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CivFortressStatusTypeCell_ui

