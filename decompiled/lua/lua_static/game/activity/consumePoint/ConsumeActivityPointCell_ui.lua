----------------------------
-- Author: Elex
-- Date: 2019-06-05 Wednesday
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
local ConsumeActivityPointCell_ui = class("ConsumeActivityPointCell_ui")

--#ui propertys


--#function
function ConsumeActivityPointCell_ui:create(owner, viewType, paramTable)
	local ret = ConsumeActivityPointCell_ui.new()
	CustomUtility:DoRes(101, true)
	CustomUtility:DoRes(502, true)
	CustomUtility:LoadUi("ConsumeActivityPointCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ConsumeActivityPointCell_ui:initLang()
end

function ConsumeActivityPointCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ConsumeActivityPointCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ConsumeActivityPointCell_ui

