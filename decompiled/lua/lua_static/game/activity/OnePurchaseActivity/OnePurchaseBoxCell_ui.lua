----------------------------
-- Author: Elex
-- Date: 2017-09-06 18:20:48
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
local OnePurchaseBoxCell_ui = class("OnePurchaseBoxCell_ui")

--#ui propertys


--#function
function OnePurchaseBoxCell_ui:create(owner, viewType)
	local ret = OnePurchaseBoxCell_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:LoadUi("OnePurchaseBoxCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OnePurchaseBoxCell_ui:initLang()
end

function OnePurchaseBoxCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OnePurchaseBoxCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return OnePurchaseBoxCell_ui

