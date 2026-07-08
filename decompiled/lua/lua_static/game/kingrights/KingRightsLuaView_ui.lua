----------------------------
-- Author: Elex
-- Date: 2026-05-12 Tuesday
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
local KingRightsLuaView_ui = class("KingRightsLuaView_ui")

--#ui propertys


--#function
function KingRightsLuaView_ui:create(owner, viewType, paramTable)
	local ret = KingRightsLuaView_ui.new()
	CustomUtility:DoRes(307, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingRightsLuaView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingRightsLuaView_ui:initLang()
end

function KingRightsLuaView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingRightsLuaView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingRightsLuaView_ui:onClickDestroy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDestroy", pSender, event)
end

function KingRightsLuaView_ui:onClickDonate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonate", pSender, event)
end

function KingRightsLuaView_ui:onClickArrow(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickArrow", pSender, event)
end

function KingRightsLuaView_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function KingRightsLuaView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

return KingRightsLuaView_ui

