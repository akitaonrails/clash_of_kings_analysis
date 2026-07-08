----------------------------
-- Author: Elex
-- Date: 2019-08-12 Monday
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
local MergeServerMainView_ui = class("MergeServerMainView_ui")

--#ui propertys


--#function
function MergeServerMainView_ui:create(owner, viewType, paramTable)
	local ret = MergeServerMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(100, true)
	CustomUtility:LoadUi("MergeServerMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MergeServerMainView_ui:initLang()
end

function MergeServerMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MergeServerMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MergeServerMainView_ui:onClickDesc(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDesc", pSender, event)
end

function MergeServerMainView_ui:onCilckGoto1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCilckGoto1", pSender, event)
end

function MergeServerMainView_ui:onCilckGoto2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCilckGoto2", pSender, event)
end

function MergeServerMainView_ui:onCilckGoto3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCilckGoto3", pSender, event)
end

function MergeServerMainView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function MergeServerMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.MergeServerActivity.MergeServerMainCell", 0, 5, "MergeServerMainCell")
end

function MergeServerMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MergeServerMainView_ui

