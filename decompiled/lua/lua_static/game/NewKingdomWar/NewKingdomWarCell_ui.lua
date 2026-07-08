----------------------------
-- Author: Elex
-- Date: 2017-09-20 Wednesday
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
local NewKingdomWarCell_ui = class("NewKingdomWarCell_ui")

--#ui propertys


--#function
function NewKingdomWarCell_ui:create(owner, viewType)
	local ret = NewKingdomWarCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("NewKingdomWarCell.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewKingdomWarCell_ui:initLang()
end

function NewKingdomWarCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewKingdomWarCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewKingdomWarCell_ui

