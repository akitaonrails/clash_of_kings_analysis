----------------------------
-- Author: Elex
-- Date: 2024-02-01 Thursday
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
local GoodsLockModuleLockNode_ui = class("GoodsLockModuleLockNode_ui")

--#ui propertys


--#function
function GoodsLockModuleLockNode_ui:create(owner, viewType, paramTable)
	local ret = GoodsLockModuleLockNode_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("GoodsLockModuleLockNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function GoodsLockModuleLockNode_ui:initLang()
end

function GoodsLockModuleLockNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GoodsLockModuleLockNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GoodsLockModuleLockNode_ui:onLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLock", pSender, event)
end

function GoodsLockModuleLockNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_needGoodsList", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 6, "FestivalActivitiesRewardCell")
end

function GoodsLockModuleLockNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return GoodsLockModuleLockNode_ui

