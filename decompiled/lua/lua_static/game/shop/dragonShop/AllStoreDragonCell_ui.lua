----------------------------
-- Author: Elex
-- Date: 2017-10-25 Wednesday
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
local AllStoreDragonCell_ui = class("AllStoreDragonCell_ui")

--#ui propertys


--#function
function AllStoreDragonCell_ui:create(owner, viewType)
	local ret = AllStoreDragonCell_ui.new()
	CustomUtility:LoadUi("AllStoreDragonCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllStoreDragonCell_ui:initLang()
end

function AllStoreDragonCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllStoreDragonCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllStoreDragonCell_ui:onGetClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetClick", pSender, event)
end

return AllStoreDragonCell_ui

