----------------------------
-- Author: Elex
-- Date: 2017-07-03 17:22:48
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
local BankRecordCell_ui = class("BankRecordCell_ui")

--#ui propertys


--#function
function BankRecordCell_ui:create(owner, viewType)
	local ret = BankRecordCell_ui.new()
	CustomUtility:LoadUi("BankRecordCell_Lua.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BankRecordCell_ui:initLang()
end

function BankRecordCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BankRecordCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return BankRecordCell_ui

