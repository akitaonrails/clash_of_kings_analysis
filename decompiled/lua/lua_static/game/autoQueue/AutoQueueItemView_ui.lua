----------------------------
-- Author: Elex
-- Date: 2019-10-29 Tuesday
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
local AutoQueueItemView_ui = class("AutoQueueItemView_ui")

--#ui propertys


--#function
function AutoQueueItemView_ui:create(owner, viewType, paramTable)
	local ret = AutoQueueItemView_ui.new()
	CustomUtility:LoadUi("AutoQueueItemView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AutoQueueItemView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "681284")
	ButtonSmoker:setText(self.m_pControlButton22, "115035")
end

function AutoQueueItemView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AutoQueueItemView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AutoQueueItemView_ui:onClickSave(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSave", pSender, event)
end

function AutoQueueItemView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTabView", "game.autoQueue.AutoQueueItemCell", 1, 3, "AutoQueueItemCell")
end

function AutoQueueItemView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AutoQueueItemView_ui

