----------------------------
-- Author: Elex
-- Date: 2022-12-08 Thursday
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
local DragonBattleS10WarmUpAni_ui = class("DragonBattleS10WarmUpAni_ui")

--#ui propertys


--#function
function DragonBattleS10WarmUpAni_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS10WarmUpAni_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS10WarmUpAni.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS10WarmUpAni_ui:initLang()
	ButtonSmoker:setText(self.m_okBtn, "101274")
end

function DragonBattleS10WarmUpAni_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS10WarmUpAni_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS10WarmUpAni_ui:onClickOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOK", pSender, event)
end

function DragonBattleS10WarmUpAni_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

return DragonBattleS10WarmUpAni_ui

