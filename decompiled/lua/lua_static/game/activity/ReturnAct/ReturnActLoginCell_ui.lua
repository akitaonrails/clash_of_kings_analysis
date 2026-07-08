----------------------------
-- Author: Elex
-- Date: 2022-06-14 Tuesday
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
local ReturnActLoginCell_ui = class("ReturnActLoginCell_ui")

--#ui propertys


--#function
function ReturnActLoginCell_ui:create(owner, viewType, paramTable)
	local ret = ReturnActLoginCell_ui.new()
	CustomUtility:LoadUi("ReturnActLoginCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ReturnActLoginCell_ui:initLang()
end

function ReturnActLoginCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ReturnActLoginCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ReturnActLoginCell_ui

