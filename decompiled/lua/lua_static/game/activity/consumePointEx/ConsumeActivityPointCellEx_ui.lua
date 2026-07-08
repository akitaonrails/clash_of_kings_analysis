----------------------------
-- Author: Elex
-- Date: 2018-08-27 Monday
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
local ConsumeActivityPointCellEx_ui = class("ConsumeActivityPointCellEx_ui")

--#ui propertys


--#function
function ConsumeActivityPointCellEx_ui:create(owner, viewType, paramTable)
	local ret = ConsumeActivityPointCellEx_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(502, true)
	CustomUtility:LoadUi("ConsumeActivityPointCellEx.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ConsumeActivityPointCellEx_ui:initLang()
end

function ConsumeActivityPointCellEx_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ConsumeActivityPointCellEx_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ConsumeActivityPointCellEx_ui

