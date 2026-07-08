----------------------------
-- Author: Elex
-- Date: 2018-11-09 Friday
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
local ToNewServerChooseView_V2_ui = class("ToNewServerChooseView_V2_ui")

--#ui propertys


--#function
function ToNewServerChooseView_V2_ui:create(owner, viewType, paramTable)
	local ret = ToNewServerChooseView_V2_ui.new()
	CustomUtility:LoadUi("ToNewServerChooseView_V2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ToNewServerChooseView_V2_ui:initLang()
end

function ToNewServerChooseView_V2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ToNewServerChooseView_V2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ToNewServerChooseView_V2_ui:onClickOldServer(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOldServer", pSender, event)
end

function ToNewServerChooseView_V2_ui:onClickNewServer(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNewServer", pSender, event)
end

function ToNewServerChooseView_V2_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function ToNewServerChooseView_V2_ui:onClickActBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickActBtn", pSender, event)
end

function ToNewServerChooseView_V2_ui:onClickInfoBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfoBtn", pSender, event)
end

function ToNewServerChooseView_V2_ui:initTableView()
	TableViewSmoker:createView(self, "m_oldServerTblView", "game.activity.toNewServer.ReturnOfKing_V2.RewardTblCell", 1, 3, "KingReturnRewardTblCell")
	TableViewSmoker:createView(self, "m_newServerTblView", "game.activity.toNewServer.ReturnOfKing_V2.RewardTblCell", 1, 3, "KingReturnRewardTblCell")
end

function ToNewServerChooseView_V2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ToNewServerChooseView_V2_ui

