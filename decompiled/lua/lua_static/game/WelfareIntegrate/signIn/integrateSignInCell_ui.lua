----------------------------
-- Author: Elex
-- Date: 2018-07-18 Wednesday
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
local integrateSignInCell_ui = class("integrateSignInCell_ui")

--#ui propertys


--#function
function integrateSignInCell_ui:create(owner, viewType, paramTable)
	local ret = integrateSignInCell_ui.new()
	CustomUtility:LoadUi("integrateSignInCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateSignInCell_ui:initLang()
end

function integrateSignInCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateSignInCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return integrateSignInCell_ui

