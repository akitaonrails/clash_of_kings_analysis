-- @Author: tangwen
-- @Date:   2019-06-03 15:59:06
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-28 15:03:34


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
local BasinItem_ui = class("BasinItem_ui")

--#ui propertys


--#function
function BasinItem_ui:create(owner, viewType, paramTable)
	local ret = BasinItem_ui.new()
	CustomUtility:LoadUi("BasinItem.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	return ret
end

function BasinItem_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BasinItem_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BasinItem_ui:onCleanup()
	NodeSmoker:forwardFunction(self, "onCleanup")
end

function BasinItem_ui:onItemClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onItemClick", pSender, event)
end



return BasinItem_ui

