----------------------------
-- Author: Elex
-- Date: 2019-04-08 Monday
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
local KingReturnActRewardView_ui = class("KingReturnActRewardView_ui")

--#ui propertys


--#function
function KingReturnActRewardView_ui:create(owner, viewType, paramTable)
	local ret = KingReturnActRewardView_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("KingReturnActRewardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingReturnActRewardView_ui:initLang()
end

function KingReturnActRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnActRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnActRewardView_ui:onClickGetMore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetMore", pSender, event)
end

function KingReturnActRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.toNewServer.ReturnOfKing_V2.KingReturnActRewardCell", 1, 3, "KingReturnActRewardCell")
	TableViewSmoker:createView(self, "m_listActView", "game.activity.toNewServer.ReturnOfKing_V2.KingReturnActRewardCell", 1, 3, "KingReturnActRewardCell")
end

function KingReturnActRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingReturnActRewardView_ui

