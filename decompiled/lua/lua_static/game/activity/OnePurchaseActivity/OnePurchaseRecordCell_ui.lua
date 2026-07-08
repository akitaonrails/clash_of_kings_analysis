----------------------------
-- Author: Elex
-- Date: 2017-09-06 20:20:28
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
local OnePurchaseRecordCell_ui = class("OnePurchaseRecordCell_ui")

--#ui propertys


--#function
function OnePurchaseRecordCell_ui:create(owner, viewType)
	local ret = OnePurchaseRecordCell_ui.new()
	CustomUtility:LoadUi("OnePurchaseRecordCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OnePurchaseRecordCell_ui:initLang()
end

function OnePurchaseRecordCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OnePurchaseRecordCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return OnePurchaseRecordCell_ui

