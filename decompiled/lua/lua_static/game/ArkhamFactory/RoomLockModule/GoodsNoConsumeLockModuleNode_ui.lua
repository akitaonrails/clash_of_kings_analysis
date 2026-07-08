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
local GoodsNoConsumeLockModuleNode_ui = class("GoodsNoConsumeLockModuleNode_ui")

--#ui propertys


--#function
function GoodsNoConsumeLockModuleNode_ui:create(owner, viewType, paramTable)
	local ret = GoodsNoConsumeLockModuleNode_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("GoodsNoConsumeLockModuleNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function GoodsNoConsumeLockModuleNode_ui:initLang()
end

function GoodsNoConsumeLockModuleNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GoodsNoConsumeLockModuleNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GoodsNoConsumeLockModuleNode_ui:onLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLock", pSender, event)
end

function GoodsNoConsumeLockModuleNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_needGoodsList", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 6, "FestivalActivitiesRewardCell")
end

function GoodsNoConsumeLockModuleNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return GoodsNoConsumeLockModuleNode_ui

