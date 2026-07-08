----------------------------
-- Author: Elex
-- Date: 2019-04-08 Monday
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
local LuaFlyHintGuideView_ui = class("LuaFlyHintGuideView_ui")

--#ui propertys


--#function
function LuaFlyHintGuideView_ui:create(owner, viewType, paramTable)
	local ret = LuaFlyHintGuideView_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:LoadUi("LuaFlyHintGuideView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LuaFlyHintGuideView_ui:initLang()
end

function LuaFlyHintGuideView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LuaFlyHintGuideView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LuaFlyHintGuideView_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function LuaFlyHintGuideView_ui:onClickGoTo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoTo", pSender, event)
end

return LuaFlyHintGuideView_ui

