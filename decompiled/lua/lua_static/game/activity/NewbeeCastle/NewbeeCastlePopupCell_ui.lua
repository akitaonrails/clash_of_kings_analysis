----------------------------
-- Author: Elex
-- Date: 2017-06-01 Thursday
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
local NewbeeCastlePopupCell_ui = class("NewbeeCastlePopupCell_ui")

--#ui propertys


--#function
function NewbeeCastlePopupCell_ui:create(owner, viewType)
	local ret = NewbeeCastlePopupCell_ui.new()
	CustomUtility:LoadUi("NewbeeCastlePopupCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewbeeCastlePopupCell_ui:initLang()
end

function NewbeeCastlePopupCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewbeeCastlePopupCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewbeeCastlePopupCell_ui

