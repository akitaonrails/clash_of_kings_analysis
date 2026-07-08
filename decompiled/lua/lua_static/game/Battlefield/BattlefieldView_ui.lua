----------------------------
-- Author: Elex
-- Date: 2018-08-24 Friday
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
local BattlefieldView_ui = class("BattlefieldView_ui")

--#ui propertys


--#function
function BattlefieldView_ui:create(owner, viewType, paramTable)
	local ret = BattlefieldView_ui.new()
	CustomUtility:LoadUi("BattlefieldView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattlefieldView_ui:initLang()
end

function BattlefieldView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattlefieldView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattlefieldView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function BattlefieldView_ui:onTagButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTagButton1Click", pSender, event)
end

function BattlefieldView_ui:onTagButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTagButton2Click", pSender, event)
end

return BattlefieldView_ui

