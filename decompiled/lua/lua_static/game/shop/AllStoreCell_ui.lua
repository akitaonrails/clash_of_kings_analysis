----------------------------
-- Author: Elex
-- Date: 2017-08-14 Monday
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
local AllStoreCell_ui = class("AllStoreCell_ui")

--#ui propertys


--#function
function AllStoreCell_ui:create(owner, viewType)
	local ret = AllStoreCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("AllStoreCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllStoreCell_ui:initLang()
end

function AllStoreCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllStoreCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllStoreCell_ui:onEnterClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onEnterClick", pSender, event)
end

return AllStoreCell_ui

