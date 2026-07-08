----------------------------
-- Author: Elex
-- Date: 2019-07-09 Tuesday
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
local AllyApplyNode_ui = class("AllyApplyNode_ui")

--#ui propertys


--#function
function AllyApplyNode_ui:create(owner, viewType, paramTable)
	local ret = AllyApplyNode_ui.new()
	CustomUtility:LoadUi("AllyApplyNode.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllyApplyNode_ui:initLang()
end

function AllyApplyNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllyApplyNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllyApplyNode_ui:onClickSet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSet", pSender, event)
end

function AllyApplyNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.CommonPopup.ChangeServer.ChangeServerApplyCell", 1, 5, "ChangeServerApplyCell")
end

function AllyApplyNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllyApplyNode_ui

