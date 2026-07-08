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
local AutoQueueFormatView_ui = class("AutoQueueFormatView_ui")

--#ui propertys


--#function
function AutoQueueFormatView_ui:create(owner, viewType, paramTable)
	local ret = AutoQueueFormatView_ui.new()
	CustomUtility:LoadUi("AutoQueueFormatView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AutoQueueFormatView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "681280")
	ButtonSmoker:setText(self.m_pControlButton22, "115035")
end

function AutoQueueFormatView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AutoQueueFormatView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AutoQueueFormatView_ui:onClickSave(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSave", pSender, event)
end

function AutoQueueFormatView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTabView", "game.autoQueue.AutoQueueFormatCell", 1, 4, "AutoQueueFormatCell")
end

function AutoQueueFormatView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AutoQueueFormatView_ui

