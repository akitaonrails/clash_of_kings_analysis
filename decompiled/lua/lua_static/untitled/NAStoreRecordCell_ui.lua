----------------------------
-- Author: Elex
-- Date: 2023-06-19 Monday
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
local NAStoreRecordCell_ui = class("NAStoreRecordCell_ui")

--#ui propertys


--#function
function NAStoreRecordCell_ui:create(owner, viewType, paramTable)
	local ret = NAStoreRecordCell_ui.new()
	CustomUtility:LoadUi("NAStoreRecordCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NAStoreRecordCell_ui:initLang()
end

function NAStoreRecordCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NAStoreRecordCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NAStoreRecordCell_ui:onButtonRush(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonRush", pSender, event)
end

return NAStoreRecordCell_ui

