----------------------------
-- Author: Elex
-- Date: 2020-07-10 Friday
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
local MiniNode_ui = class("MiniNode_ui")

--#ui propertys


--#function
function MiniNode_ui:create(owner, viewType, paramTable)
	local ret = MiniNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftDuelMiniNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MiniNode_ui:initLang()
end

function MiniNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MiniNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MiniNode_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

return MiniNode_ui

