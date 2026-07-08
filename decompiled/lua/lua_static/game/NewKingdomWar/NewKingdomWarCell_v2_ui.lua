----------------------------
-- Author: Elex
-- Date: 2018-03-14 Wednesday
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
local NewKingdomWarCell_v2_ui = class("NewKingdomWarCell_v2_ui")

--#ui propertys


--#function
function NewKingdomWarCell_v2_ui:create(owner, viewType)
	local ret = NewKingdomWarCell_v2_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("NewKingdomWarCell_v2.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewKingdomWarCell_v2_ui:initLang()
end

function NewKingdomWarCell_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewKingdomWarCell_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewKingdomWarCell_v2_ui

