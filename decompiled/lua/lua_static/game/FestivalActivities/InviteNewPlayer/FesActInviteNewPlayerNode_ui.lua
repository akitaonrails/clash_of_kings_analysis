----------------------------
-- Author: Elex
-- Date: 2019-03-12 Tuesday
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
local FesActInviteNewPlayerNode_ui = class("FesActInviteNewPlayerNode_ui")

--#ui propertys


--#function
function FesActInviteNewPlayerNode_ui:create(owner, viewType, paramTable)
	local ret = FesActInviteNewPlayerNode_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("FesActInviteNewPlayerNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FesActInviteNewPlayerNode_ui:initLang()
	ButtonSmoker:setText(self.m_exchangeBtn, "106228")
end

function FesActInviteNewPlayerNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FesActInviteNewPlayerNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FesActInviteNewPlayerNode_ui:onClickGoBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoBtn", pSender, event)
end

function FesActInviteNewPlayerNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.InviteNewPlayer.FesActInviteNewPlayerCell", 1, 10, "FesActInviteNewPlayerCell")
end

function FesActInviteNewPlayerNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FesActInviteNewPlayerNode_ui

