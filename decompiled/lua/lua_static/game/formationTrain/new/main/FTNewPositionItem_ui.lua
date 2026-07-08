----------------------------
-- Author: Elex
-- Date: 2020-12-21 Monday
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
local FTNewPositionItem_ui = class("FTNewPositionItem_ui")

--#ui propertys


--#function
function FTNewPositionItem_ui:create(owner, viewType, paramTable)
	local ret = FTNewPositionItem_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTNewPositionItem.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTNewPositionItem_ui:initLang()
end

function FTNewPositionItem_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTNewPositionItem_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTNewPositionItem_ui:onClickSelf(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelf", pSender, event)
end

return FTNewPositionItem_ui

