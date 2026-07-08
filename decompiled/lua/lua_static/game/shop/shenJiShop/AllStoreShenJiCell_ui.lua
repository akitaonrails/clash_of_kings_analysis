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
local AllStoreShenJiCell_ui = class("AllStoreShenJiCell_ui")

--#ui propertys


--#function
function AllStoreShenJiCell_ui:create(owner, viewType)
	local ret = AllStoreShenJiCell_ui.new()
	CustomUtility:LoadUi("AllStoreShenJiCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllStoreShenJiCell_ui:initLang()
end

function AllStoreShenJiCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllStoreShenJiCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllStoreShenJiCell_ui:onGetClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetClick", pSender, event)
end

return AllStoreShenJiCell_ui

