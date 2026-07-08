----------------------------
-- Author: Elex
-- Date: 2023-11-02 Thursday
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
local DragonBattleWarListView_New_ui = class("DragonBattleWarListView_New_ui")

--#ui propertys


--#function
function DragonBattleWarListView_New_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleWarListView_New_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleWarListView_New.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleWarListView_New_ui:initLang()
end

function DragonBattleWarListView_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleWarListView_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleWarListView_New_ui:onSureClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSureClick", pSender, event)
end

function DragonBattleWarListView_New_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

return DragonBattleWarListView_New_ui

