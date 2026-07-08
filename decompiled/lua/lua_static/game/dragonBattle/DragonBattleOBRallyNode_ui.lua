----------------------------
-- Author: Elex
-- Date: 2019-04-25 Thursday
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
local DragonBattleOBRallyNode_ui = class("DragonBattleOBRallyNode_ui")

--#ui propertys


--#function
function DragonBattleOBRallyNode_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleOBRallyNode_ui.new()
	CustomUtility:LoadUi("DragonBattleOBRallyNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonBattleOBRallyNode_ui:initLang()
end

function DragonBattleOBRallyNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleOBRallyNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleOBRallyNode_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function DragonBattleOBRallyNode_ui:onControlButton20(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton20", pSender, event)
end

function DragonBattleOBRallyNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.dragonBattle.DragonBattleOBRallyCell", 1, 4, "DragonBattleOBRallyCell")
end

function DragonBattleOBRallyNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonBattleOBRallyNode_ui

