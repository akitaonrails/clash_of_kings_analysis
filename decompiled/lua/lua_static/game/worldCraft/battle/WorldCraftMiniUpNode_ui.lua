----------------------------
-- Author: Elex
-- Date: 2020-07-24 Friday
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
local WorldCraftMiniUpNode_ui = class("WorldCraftMiniUpNode_ui")

--#ui propertys


--#function
function WorldCraftMiniUpNode_ui:create(owner, viewType, paramTable)
	local ret = WorldCraftMiniUpNode_ui.new()
	CustomUtility:DoRes(208, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftMiniUpNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WorldCraftMiniUpNode_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF65, "45000769")
end

function WorldCraftMiniUpNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WorldCraftMiniUpNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WorldCraftMiniUpNode_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

return WorldCraftMiniUpNode_ui

