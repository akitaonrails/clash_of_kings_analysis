----------------------------
-- Author: Elex
-- Date: 2019-03-04 Monday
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
local VoidBattlefieldTaskRewardView_ui = class("VoidBattlefieldTaskRewardView_ui")

--#ui propertys


--#function
function VoidBattlefieldTaskRewardView_ui:create(owner, viewType, paramTable)
	local ret = VoidBattlefieldTaskRewardView_ui.new()
	CustomUtility:LoadUi("VoidBattlefieldTaskRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function VoidBattlefieldTaskRewardView_ui:initLang()
end

function VoidBattlefieldTaskRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function VoidBattlefieldTaskRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function VoidBattlefieldTaskRewardView_ui:onOkClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkClick", pSender, event)
end

function VoidBattlefieldTaskRewardView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function VoidBattlefieldTaskRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.VoidBattlefield.VoidBattlefieldTaskRewardCell", 2, 10, "VoidBattlefieldTaskRewardCell")
end

function VoidBattlefieldTaskRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return VoidBattlefieldTaskRewardView_ui

