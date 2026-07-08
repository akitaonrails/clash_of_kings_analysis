----------------------------
-- Author: Elex
-- Date: 2019-06-13 Thursday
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
local KingdomHeroHeadNode_ui = class("KingdomHeroHeadNode_ui")

--#ui propertys


--#function
function KingdomHeroHeadNode_ui:create(owner, viewType, paramTable)
	local ret = KingdomHeroHeadNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingdomHeroHeadNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingdomHeroHeadNode_ui:initLang()
end

function KingdomHeroHeadNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomHeroHeadNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingdomHeroHeadNode_ui:onClickCell(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCell", pSender, event)
end

return KingdomHeroHeadNode_ui

