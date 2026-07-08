----------------------------
-- Author: Elex
-- Date: 2019-03-01 Friday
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
local TacticalDepUnLockItem_ui = class("TacticalDepUnLockItem_ui")

--#ui propertys


--#function
function TacticalDepUnLockItem_ui:create(owner, viewType, paramTable)
	local ret = TacticalDepUnLockItem_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("TacticalDepUnLockItem.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TacticalDepUnLockItem_ui:initLang()
end

function TacticalDepUnLockItem_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TacticalDepUnLockItem_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TacticalDepUnLockItem_ui:onClickSelf(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelf", pSender, event)
end

return TacticalDepUnLockItem_ui

