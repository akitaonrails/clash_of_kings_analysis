----------------------------
-- Author: Elex
-- Date: 2026-03-19 Thursday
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
local SkyBattleKillEffectView_ui = class("SkyBattleKillEffectView_ui")

--#ui propertys


--#function
function SkyBattleKillEffectView_ui:create(owner, viewType, paramTable)
	local ret = SkyBattleKillEffectView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SkyBattleKillEffectView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyBattleKillEffectView_ui:initLang()
end

function SkyBattleKillEffectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyBattleKillEffectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyBattleKillEffectView_ui:onButtonOpenDes(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonOpenDes", pSender, event)
end

return SkyBattleKillEffectView_ui

