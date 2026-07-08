----------------------------
-- Author: Elex
-- Date: 2023-05-30 Tuesday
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
local BackServerInviteView_ui = class("BackServerInviteView_ui")

--#ui propertys


--#function
function BackServerInviteView_ui:create(owner, viewType, paramTable)
	local ret = BackServerInviteView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("BackServerInviteView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BackServerInviteView_ui:initLang()
end

function BackServerInviteView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BackServerInviteView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BackServerInviteView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function BackServerInviteView_ui:onOkClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkClick", pSender, event)
end

function BackServerInviteView_ui:onNoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNoClick", pSender, event)
end

function BackServerInviteView_ui:initTableView()
	TableViewSmoker:createView(self, "m_list", "game.activity.backserver.invite.BackServerInviteCell", 1, 4, "BackServerInviteCell")
end

function BackServerInviteView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BackServerInviteView_ui

