----------------------------
-- Author: Elex
-- Date: 2017-07-04 10:30:05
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
local BankRecordView_ui = class("BankRecordView_ui")

--#ui propertys


--#function
function BankRecordView_ui:create(owner, viewType)
	local ret = BankRecordView_ui.new()
	CustomUtility:LoadUi("BankRecordView_Lua.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BankRecordView_ui:initLang()
end

function BankRecordView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BankRecordView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return BankRecordView_ui

